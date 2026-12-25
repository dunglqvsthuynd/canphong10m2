class_name CaseArt
extends Control
## Scene geometry and picking share a single coordinate system.

signal picked(id: String)
signal keyboard_focus_changed(title: String)
var state: CaseState
var scene_id := "room":
	set(value):
		if scene_id == value: return
		scene_id = value
		_keyboard_index = -1
		_keyboard_mode = false
		queue_redraw()
var props_visible := true
var hovered := ""
var _keyboard_mode := false
var _keyboard_index := -1
var t := 0.0
var font: Font = preload("res://assets/fonts/BeVietnamPro-Regular.ttf")
var atlas: Texture2D = preload("res://assets/environment/nguoi-o-lai-atlas.png")
var props: Texture2D = preload("res://assets/environment/nguoi-o-lai-props-clean.png")
var room_texture: Texture2D = preload("res://assets/environment/nguoi-o-lai-room-v2.png")
static var regions: Dictionary = {}
var _hit_images: Dictionary = {}
const SPRITES := ["photo", "mirror", "drawer", "tin", "lamp", "chest", "door", "bells", "thread", "panel", "scissors", "bowl", "tap", "jar", "radio", "notice", "book", "letter", "driver", "ghost"]
const GOLD := Color("c8ac79")
const PAPER := Color("dfd2b7")
const OUTLINE := Color("0b1418")
const WOOD := Color("3c302a")

func _ready() -> void:
	if regions.is_empty():
		# Explicit atlas crops keep neighboring silhouettes out of narrow sprites.
		var crops := [[25, 64, 262, 222], [355, 13, 168, 280], [575, 111, 248, 165], [851, 78, 249, 191], [1192, 16, 132, 278], [20, 341, 282, 215], [370, 303, 147, 274], [575, 346, 242, 184], [844, 337, 270, 224], [1133, 302, 246, 286], [76, 594, 140, 237], [310, 642, 228, 155], [577, 610, 217, 192], [845, 609, 246, 220], [1129, 611, 254, 206], [47, 862, 198, 240], [279, 880, 286, 210], [594, 867, 213, 218], [942, 847, 54, 257], [1218, 838, 87, 269]]
		for i in SPRITES.size():
			var crop: Array = crops[i]
			regions[SPRITES[i]] = Rect2(crop[0], crop[1], crop[2], crop[3])
	mouse_default_cursor_shape = CURSOR_ARROW
	clip_contents = true
	mouse_exited.connect(func() -> void: hovered = ""; queue_redraw())

func _process(delta: float) -> void:
	if not visible or Settings.reduce_motion: return
	t += delta
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.is_echo():
		var objects := ordered_objects()
		if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_down"):
			_keyboard_mode = true
			var direction := -1 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up") else 1
			_keyboard_index = posmod(_keyboard_index + direction, objects.size())
			keyboard_focus_changed.emit(objects[_keyboard_index].name)
			queue_redraw()
			accept_event()
		elif e.is_action_pressed("ui_accept") and _keyboard_mode and _keyboard_index >= 0:
			picked.emit(objects[_keyboard_index].id)
			accept_event()
	if e is InputEventMouseMotion:
		if _keyboard_mode:
			_keyboard_mode = false
			keyboard_focus_changed.emit("")
			queue_redraw()
		hovered = _pick(e.position)
		mouse_default_cursor_shape = CURSOR_POINTING_HAND if hovered != "" else CURSOR_ARROW
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if _keyboard_mode:
			_keyboard_mode = false
			keyboard_focus_changed.emit("")
			queue_redraw()
		var id := _pick(e.position)
		if id != "": picked.emit(id)
		accept_event()

func object_rect(obj: Dictionary) -> Rect2:
	var r: Array = obj.rect
	return Rect2(Vector2(r[0], r[1]) * size, Vector2(r[2], r[3]) * size)

func visible_rect(obj: Dictionary) -> Rect2:
	var r := object_rect(obj)
	if scene_id == "room" or obj.art == "altar" or obj.id == "water_place": return r
	var texture := object_texture(obj)
	if texture == null: return r
	var dimensions := texture.get_size()
	dimensions *= minf(r.size.x / dimensions.x, r.size.y / dimensions.y)
	return Rect2(Vector2(r.get_center().x - dimensions.x / 2, r.end.y - dimensions.y) if obj.has("take") else r.get_center() - dimensions / 2, dimensions)

func _contains(obj: Dictionary, pos: Vector2) -> bool:
	if obj.has("take") and state and state.has("taken_" + str(obj.id)): return false
	var r := visible_rect(obj)
	if not r.has_point(pos): return false
	if scene_id == "room" or obj.art == "altar" or obj.id == "water_place": return true
	var key := scene_id + ":" + str(obj.id) + (":full" if state and state.has("offer_water") else "")
	if not _hit_images.has(key):
		var texture := object_texture(obj)
		if texture == null: return true
		_hit_images[key] = texture.get_image()
	var image: Image = _hit_images[key]
	if image == null: return true
	var uv := (pos - r.position) / r.size
	var pixel := Vector2i(uv * Vector2(image.get_size()))
	# A small neighbourhood helps fingers hit thin silhouettes; transparent margins stay inert.
	var radius := maxi(1, int(6 * image.get_width() / r.size.x))
	for y in range(maxi(0, pixel.y - radius), mini(image.get_height(), pixel.y + radius + 1), maxi(1, radius / 2)):
		for x in range(maxi(0, pixel.x - radius), mini(image.get_width(), pixel.x + radius + 1), maxi(1, radius / 2)):
			if image.get_pixel(x, y).a > 0.3: return true
	return false

func _pick(pos: Vector2) -> String:
	if scene_id == "shrine" and state and state.has("offerings") and state.selected == "":
		if object_rect(CaseData.object_by_id("shrine", "meal")).has_point(pos): return "meal"
	var objects := ordered_objects()
	for i in range(objects.size() - 1, -1, -1):
		if _contains(objects[i], pos): return objects[i].id
	return ""

func contact_point(obj: Dictionary) -> Vector2:
	if scene_id == "room":
		return {"drawer": Vector2(0.44, 0.39), "exit": Vector2(0.44, 0.42), "lamp": Vector2(0.54, 0.45)}.get(obj.id, Vector2(0.5, 0.5))
	if obj.art == "door": return Vector2(0.66, 0.32)
	return {"tap": Vector2(0.30, 0.82), "radio": Vector2(0.16, 0.31), "panel": Vector2(0.62, 0.56), "fire_place": Vector2(0.50, 0.43)}.get(obj.id, Vector2(0.5, 0.5))

static func object_layer(obj: Dictionary) -> int:
	if obj.has("layer"): return int(obj.layer)
	if obj.art in ["door", "photo", "mirror", "notice", "panel", "altar"]: return 0
	if obj.art in ["chest", "jar", "thread", "altar"]: return 2
	return 1

static func depth_before(a: Dictionary, b: Dictionary) -> bool:
	var first := object_layer(a)
	var second := object_layer(b)
	if first != second: return first < second
	var ay: float = a.rect[1] + a.rect[3]
	var by: float = b.rect[1] + b.rect[3]
	if not is_equal_approx(ay, by): return ay < by
	return str(a.id) < str(b.id)

func ordered_objects() -> Array:
	var objects: Array = CaseData.ROOMS[scene_id].objects.duplicate()
	objects.sort_custom(depth_before)
	return objects

func object_texture(obj: Dictionary, detail: bool = false) -> Texture2D:
	if scene_id == "room":
		var texture := AtlasTexture.new()
		texture.atlas = room_texture
		var r: Array = obj.rect
		if detail and obj.id == "exit": r = [0.935, 0.37, 0.05, 0.085]
		if detail and obj.id == "drawer": r = [0.465, 0.49, 0.14, 0.11]
		texture.region = Rect2(Vector2(r[0], r[1]) * room_texture.get_size(), Vector2(r[2], r[3]) * room_texture.get_size())
		return texture
	if obj.has("take"): return CaseItems.texture(obj.take)
	if obj.id == "water_place" and state and state.has("offer_water"): return CaseItems.texture("water")
	if obj.id == "rice_place": return CaseItems.texture("bowl")
	if obj.art == "altar" or obj.id == "water_place":
		var texture := AtlasTexture.new()
		texture.atlas = atlas
		var unit := atlas.get_size() / Vector2(3, 2)
		var r: Array = obj.rect
		texture.region = Rect2(Vector2(r[0] * unit.x, unit.y + r[1] * unit.y), Vector2(r[2], r[3]) * unit)
		return texture
	var kind: String = {"altar": "bowl", "lantern": "lamp"}.get(obj.art, obj.art)
	if regions.has(kind):
		var texture := AtlasTexture.new()
		texture.atlas = props
		texture.region = regions[kind]
		if detail and kind == "door":
			texture.region = Rect2(texture.region.position + texture.region.size * Vector2(0.52, 0.40), texture.region.size * Vector2(0.42, 0.45))
		return texture
	return null

func _draw() -> void:
	if size.x <= 0 or size.y <= 0: return
	var scale_v := size / Vector2(720, 720)
	draw_set_transform(Vector2.ZERO, 0, scale_v)
	var index: int = {"room": 0, "hall": 1, "kitchen": 2, "shrine": 3, "archive": 4, "roof": 5}[scene_id]
	var unit := atlas.get_size() / Vector2(3, 2)
	var region := Rect2(Vector2(index % 3, index / 3) * unit + Vector2(1, 1), unit - Vector2(2, 2))
	if scene_id == "room": draw_texture_rect(room_texture, Rect2(0, 0, 720, 720), false, Color(0.72, 0.79, 0.76))
	else: draw_texture_rect_region(atlas, Rect2(0, 0, 720, 720), region, Color(0.86, 0.91, 0.92))
	if scene_id == "room" and state and state.has("lit") and props_visible:
		for i in 4:
			draw_texture_rect(CaseIcons.texture(["moon", "mountain", "river", "star"][i], 48), Rect2(329 + i * 40, 219, 26, 26), false, Color(0.16, 0.14, 0.11, 0.75))
		var flame := Vector2(463, 276)
		for i in range(4, 0, -1): draw_circle(flame, i * 12, Color(0.9, 0.5, 0.16, 0.008))
		draw_circle(flame, 3, Color("bd935c"))
	if scene_id == "room" and state and state.has("mirror_clean"):
		text_at(Vector2(198, 215), "17 / 08", 21, Color("aaa58e"))
	if scene_id == "room" and state and state.has("hall_open"):
		draw_texture_rect(CaseItems.texture("handle"), Rect2(675, 280, 35, 27), false, Color(0.64, 0.67, 0.56))
	# Atmospheric shadows, texture grain and floor-light, without flashing.
	for i in 42:
		var yy := float(i) * 19
		draw_line(Vector2(0, yy), Vector2(720, yy + sin(i * 3.7) * 6), Color(0, 0, 0, 0.025), 1)
	for i in 10:
		var alpha := 0.018 + float(i) * 0.004
		draw_rect(Rect2(i * 5, i * 4, 720 - i * 10, 720 - i * 8), Color(0.01, 0.025, 0.03, alpha), false, 6)
	var objects: Array = ordered_objects() if props_visible else []
	# Painted architecture -> wall props -> movable props -> foreground -> weather -> labels.
	for obj: Dictionary in objects:
		var a: Array = obj.rect
		var r := Rect2(a[0] * 720, a[1] * 720, a[2] * 720, a[3] * 720)
		var faded := state != null and obj.has("take") and state.has("taken_" + str(obj.id))
		if scene_id != "room" and not faded and obj.art != "bed": _prop(r, obj.art, obj)
	# Weather belongs above the scene but below interaction labels.
	for i in 22:
		var xx := fposmod(i * 83.71 + sin(t * 0.2 + i) * 16, 720)
		var yy := fposmod(i * 101.43 + t * (8.0 if scene_id != "roof" else 70.0), 720)
		if scene_id in ["roof", "hall"]:
			draw_line(Vector2(xx, yy), Vector2(xx - 3, yy + 13), Color(0.7, 0.8, 0.8, 0.12), 1, true)
		else: draw_circle(Vector2(xx, yy), 1.1, Color(0.9, 0.8, 0.6, 0.13))
	# No hotspot dots, outlines or item-name labels: the painting is the search surface.
	# A frame exists only after a player explicitly switches to arrow-key navigation.
	if _keyboard_mode and has_focus() and _keyboard_index >= 0 and _keyboard_index < objects.size():
		var r: Array = objects[_keyboard_index].rect
		draw_rect(Rect2(r[0] * 720, r[1] * 720, r[2] * 720, r[3] * 720), Color(0.7, 0.63, 0.46, 0.38), false, 1)
	draw_set_transform(Vector2.ZERO)

func box(r: Rect2, color: Color, edge: Color = OUTLINE) -> void:
	draw_rect(r, color)
	draw_rect(r, edge, false, 2)

func text_at(p: Vector2, value: String, font_size: int, color: Color) -> void:
	draw_string(font, p, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func _smoke(p: Vector2) -> void:
	var points := PackedVector2Array()
	for i in 16: points.append(p + Vector2(sin(t + i * 0.35) * 8, -i * 6))
	draw_polyline(points, Color(0.7, 0.75, 0.7, 0.13), 2, true)

func _prop(r: Rect2, kind: String, obj: Dictionary) -> void:
	if kind == "altar": return # The painted table itself is the ritual surface.
	if obj.id == "water_place":
		if state and state.has("offer_water"):
			draw_texture_rect(CaseItems.texture("water"), r, false, Color(0.58, 0.65, 0.61))
		else: _ellipse(Rect2(r.get_center() - r.size * Vector2(0.37, 0.06), r.size * Vector2(0.74, 0.12)), Color(0.04, 0.06, 0.05, 0.18))
		return
	if obj.id == "rice_place":
		draw_texture_rect(CaseItems.texture("bowl"), r, false, Color(0.58, 0.65, 0.61))
		if state and state.has("offer_rice"):
			for i in 17:
				var p := r.get_center() + Vector2(sin(i * 2.1) * r.size.x * 0.25, cos(i * 1.7) * r.size.y * 0.06 - r.size.y * 0.12)
				_ellipse(Rect2(p, Vector2(3, 1.5)), Color("b6b398"))
		return
	if obj.has("take") and kind != "bed":
		var texture := CaseItems.texture(obj.take)
		var contact := Vector2(r.get_center().x, r.end.y - 4)
		_ellipse(Rect2(contact - Vector2(r.size.x * 0.34, 4), Vector2(r.size.x * 0.68, 8)), Color(0.01, 0.02, 0.02, 0.18))
		var image_size := texture.get_size()
		image_size *= minf(r.size.x / image_size.x, r.size.y / image_size.y)
		draw_texture_rect(texture, Rect2(Vector2(r.get_center().x - image_size.x / 2, r.end.y - image_size.y), image_size), false, Color(0.58, 0.65, 0.61))
		return
	var sprite_kind: String = {"lantern": "lamp", "altar": "bowl"}.get(kind, kind)
	var lit: bool = kind == "lantern" or (state and ((obj.id == "lamp" and state.has("lit")) or (obj.id == "fire_place" and state.has("offer_fire"))))
	if regions.has(sprite_kind):
		var source: Rect2 = regions[sprite_kind]
		var factor := minf(r.size.x / source.size.x, r.size.y / source.size.y)
		var target := Rect2(r.get_center() - source.size * factor / 2, source.size * factor)
		var tint := Color(0.64, 0.71, 0.70)
		if kind in ["lamp", "lantern"]: tint = Color(0.82, 0.76, 0.64) if lit else Color(0.40, 0.48, 0.44)
		if kind == "ghost":
			target.position.y += sin(t * 0.65) * 1.5
			tint = Color(0.53, 0.66, 0.71, 0.92)
		if kind == "thread" and state and state.has(str(obj.get("flag", ""))): tint.a = 0.25
		draw_texture_rect_region(props, target, source, tint)
		if kind in ["lamp", "lantern"] and lit:
			for radius in range(5, 0, -1): draw_circle(target.get_center() - Vector2(0, target.size.y * 0.16), radius * 9, Color(1, 0.55, 0.17, 0.012))
		if kind == "mirror" and state and state.has("mirror_clean"):
			text_at(target.get_center() + Vector2(-36, 5), "17 / 08", 20, PAPER)
		if kind == "bells":
			for i in 4: text_at(Vector2(target.position.x + (i + 0.3) * target.size.x / 4, target.end.y + 19), str(i + 1), 17, GOLD)
		return
	var p := r.position
	var s := r.size
	draw_set_transform(p * size / Vector2(720, 720), 0, (size / Vector2(720, 720)) * s / Vector2(100, 100))
	# All props are drawn in a 100 by 100 local square.
	match kind:
		"door":
			box(Rect2(5, 0, 90, 100), Color("151e21"), Color("736449"))
			for x in [14, 54]: box(Rect2(x, 7, 32, 81), WOOD, Color("574331"))
			draw_circle(Vector2(78, 56), 4, GOLD)
		"bed":
			box(Rect2(0, 34, 100, 58), Color("423f36"))
			box(Rect2(0, 38, 100, 28), Color("717165"))
			box(Rect2(6, 8, 60, 39), Color("999889"), Color("494b44"))
			for y in [47, 54, 61]: draw_line(Vector2(69, y), Vector2(98, y), Color("525f5c"), 2)
		"mirror":
			box(Rect2(0, 0, 100, 100), Color("64513c"))
			box(Rect2(6, 5, 88, 90), Color("5b7275"), GOLD.darkened(0.3))
			draw_colored_polygon(PackedVector2Array([Vector2(7, 7), Vector2(80, 7), Vector2(7, 86)]), Color(0.9, 0.9, 0.8, 0.08))
			if state and state.has("mirror_clean"): text_at(Vector2(15, 57), "17 / 08", 17, PAPER)
			else:
				for i in 13: draw_circle(Vector2(fposmod(i * 31.3, 85) + 7, fposmod(i * 17.1, 85) + 7), 12, Color(0.25, 0.3, 0.28, 0.24))
		"photo":
			box(Rect2(2, 0, 96, 100), Color("5b4938"))
			box(Rect2(9, 7, 82, 84), Color("a99c7d"))
			for x in [26, 52, 76]:
				draw_circle(Vector2(x, 33), 8, Color("534c42"))
				box(Rect2(x - 10, 43, 20, 30), Color("384b4e"))
			text_at(Vector2(15, 84), "17.08", 10, WOOD)
		"drawer", "chest":
			box(Rect2(1, 5, 98, 90), Color("473b30"), Color("756148"))
			for y in [25, 60]: draw_line(Vector2(5, y), Vector2(95, y), OUTLINE, 2)
			for x in [12, 85]: box(Rect2(x, 9, 5, 80), Color("756044"))
			box(Rect2(43, 34, 14, 27), GOLD.darkened(0.3))
			draw_circle(Vector2(50, 45), 3, OUTLINE)
		"notice", "letter", "book":
			box(Rect2(3, 2, 94, 94), Color("a89b7a"), Color("5c4c39"))
			for y in range(20, 82, 11): draw_line(Vector2(13, y), Vector2(83 - (y % 3) * 9, y - 1), Color("5a5140"), 1)
			if obj.id == "notice": text_at(Vector2(11, 54), "3  1  4  2", 15, WOOD)
			if kind == "letter":
				draw_line(Vector2(40, 3), Vector2(54, 96), Color("423b31"), 2)
				draw_line(Vector2(3, 58), Vector2(96, 43), Color("423b31"), 2)
			if kind == "book": draw_line(Vector2(48, 0), Vector2(48, 97), WOOD, 3)
		"lamp", "lantern":
			_ellipse(Rect2(18, 72, 64, 25), Color("6b593c"))
			_ellipse(Rect2(23, 64, 54, 17), Color("8b744e"))
			_ellipse(Rect2(23, 8, 54, 64), Color(0.36, 0.48, 0.46, 0.38))
			draw_line(Vector2(31, 15), Vector2(30, 62), Color("7d8d80"), 2)
			draw_line(Vector2(69, 15), Vector2(70, 62), Color("7d8d80"), 2)
			_ellipse(Rect2(29, 5, 42, 8), Color("6f8075"))
			box(Rect2(37, 65, 26, 9), Color("967c4d"))
			draw_line(Vector2(50, 65), Vector2(50, 54), Color("1a2525"), 3)
			var burning: bool = kind == "lantern" or (state and ((obj.id == "lamp" and state.has("lit")) or (obj.id == "fire_place" and state.has("offer_fire"))))
			if burning:
				for radius in range(6, 0, -1): draw_circle(Vector2(50, 24), radius * 8, Color(1, 0.6, 0.2, 0.018))
				draw_colored_polygon(PackedVector2Array([Vector2(50, 4 + sin(t * 3) * 2), Vector2(41, 29), Vector2(50, 36), Vector2(59, 29)]), Color("e5ad60"))
				_smoke(Vector2(50, 0))
		"bells":
			for i in 4:
				var x := float(6 + i * 25)
				draw_line(Vector2(x + 7, 0), Vector2(x + 7, 25), GOLD.darkened(0.3), 1)
				box(Rect2(x, 27, 17, 41), Color("887348"))
				draw_circle(Vector2(x + 8, 70), 3, GOLD)
				text_at(Vector2(x + 3, 53), str(i + 1), 12, OUTLINE)
		"thread":
			for i in 7:
				draw_line(Vector2(i * 15, 0), Vector2(100 - i * 14, 100), Color("9b4c42"), 2, true)
				draw_line(Vector2(0, i * 14), Vector2(100, 100 - i * 14), Color("793c37"), 2, true)
			draw_arc(Vector2(50, 48), 15, 0, TAU, 20, Color("c66d50"), 3, true)
		"tin", "radio", "panel":
			box(Rect2(0, 7, 100, 83), Color("56605b") if kind != "tin" else Color("7d5b49"), Color("98907b"))
			box(Rect2(7, 16, 86, 60), Color("333e3e"))
			if kind == "radio":
				for x in range(13, 65, 5): draw_line(Vector2(x, 24), Vector2(x, 65), Color("778178"), 1)
				draw_circle(Vector2(80, 50), 9, GOLD)
			elif kind == "panel":
				text_at(Vector2(34, 58), "ϟ", 35, GOLD)
			else: text_at(Vector2(13, 52), "17 · 08", 16, GOLD)
		"bowl", "altar":
			draw_colored_polygon(PackedVector2Array([Vector2(6, 35), Vector2(94, 35), Vector2(75, 87), Vector2(27, 87)]), Color("aaa68d"))
			_ellipse(Rect2(5, 23, 90, 30), Color("c1bca1"))
			_ellipse(Rect2(13, 29, 74, 18), Color("546a69"))
		"jar":
			box(Rect2(16, 17, 69, 78), Color("77634b"))
			box(Rect2(9, 10, 82, 15), Color("a18c67"))
			text_at(Vector2(27, 67), "GẠO", 17, PAPER)
		"tap":
			draw_line(Vector2(55, 92), Vector2(55, 28), Color("89938a"), 12)
			draw_line(Vector2(55, 28), Vector2(17, 28), Color("89938a"), 12)
			draw_line(Vector2(15, 25), Vector2(15, 49), Color("89938a"), 10)
			draw_line(Vector2(40, 12), Vector2(72, 12), GOLD, 5)
		"ghost":
			var drift := sin(t * 0.65) * 1.4
			draw_colored_polygon(PackedVector2Array([Vector2(33, 33), Vector2(70, 33), Vector2(86, 97), Vector2(14, 97)]), Color("536a6c"))
			draw_circle(Vector2(51, 23 + drift), 17, Color("9b9c8b"))
			_ellipse(Rect2(30, 2 + drift, 42, 63), Color("172629"))
			for y in range(38, 95, 9): draw_line(Vector2(33, y), Vector2(69, y), Color(0.05, 0.1, 0.12, 0.14), 1)
		_:
			# Tools are legible silhouettes, repeated in the inventory.
			draw_line(Vector2(21, 79), Vector2(80, 18), Color("a6b0a5"), 5)
			if kind == "scissors":
				draw_line(Vector2(22, 18), Vector2(75, 80), Color("a6b0a5"), 4)
				for x in [23, 73]: draw_arc(Vector2(x, 79), 14, 0, TAU, 24, GOLD, 4, true)
			else: draw_line(Vector2(21, 79), Vector2(45, 54), Color("9b6446"), 12)
	draw_set_transform(Vector2.ZERO, 0, size / Vector2(720, 720))

func _ellipse(r: Rect2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 40: points.append(r.get_center() + Vector2(cos(i * TAU / 40), sin(i * TAU / 40)) * r.size / 2)
	draw_colored_polygon(points, color)


