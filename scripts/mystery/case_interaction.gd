class_name CaseInteraction
extends Control
## Focused close-up; tap once, then a directed animation runs to completion.
signal completed
signal activated
signal flow_changed(enabled: bool)
signal cue_requested(id: String)
var item_id := "key"
var mode := "view"
var target_texture: Texture2D
var contact_uv := Vector2(0.5, 0.5)
var playing := false
var finished := false
var progress := 0.0
var _elapsed := 0.0
var _flow := false
var _cued := false
var _down := false
var revealed_text := ""
var burning := false
const GOLD := Color("a78e69")
const PAPER := Color("c7bda4")
const FONT = preload("res://assets/fonts/BeVietnamPro-Regular.ttf")
const LENGTHS := {"key": 1.9, "handle": 1.9, "driver": 2.5, "wipe": 2.8, "cut": 2.2, "ignite": 2.2, "fill": 2.8, "pour": 2.2, "locket": 2.7, "lift": 2.4, "collect": 1.2, "fuse": 2.2}

static func mode_for(item: String) -> String:
	return {"key": "key", "kitchen_key": "key", "shrine_key": "key", "archive_key": "key", "cloth": "wipe", "matches": "ignite", "handle": "handle", "scissors": "cut", "bowl": "fill", "water": "pour", "rice": "pour", "driver": "driver", "fuse": "fuse", "locket": "locket"}.get(item, "collect")

func _ready() -> void:
	custom_minimum_size.y = 320
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_force_pass_scroll_events = false
	focus_mode = Control.FOCUS_ALL
	clip_contents = true

func start() -> void:
	if playing or finished or mode == "view": return
	playing = true
	_elapsed = 0
	queue_redraw()

func duration() -> float:
	return 0.75 if Settings.reduce_motion else float(LENGTHS.get(mode, 1.8))

func _process(delta: float) -> void:
	if not playing: return
	_elapsed += delta
	progress = minf(1, _elapsed / duration())
	_set_flow(mode == "fill" and progress > 0.38 and progress < 0.88)
	if progress > 0.66 and not _cued:
		_cued = true
		cue_requested.emit({"key": "unlock", "handle": "unlock", "driver": "dat", "ignite": "match", "cut": "giay", "fuse": "dat", "collect": "pickup", "lift": "pickup"}.get(mode, "tap"))
	if progress >= 1:
		playing = false
		finished = true
		_set_flow(false)
		completed.emit()
	queue_redraw()

func _set_flow(enabled: bool) -> void:
	if enabled == _flow: return
	_flow = enabled
	flow_changed.emit(enabled)

func _exit_tree() -> void:
	_set_flow(false)

func _gui_input(e: InputEvent) -> void:
	if playing or finished: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _down = activation_rect().grow(12).has_point(e.position)
		else:
			if _down and activation_rect().grow(12).has_point(e.position): activated.emit()
			_down = false
		accept_event()
	elif e is InputEventKey and e.is_action_pressed("ui_accept"):
		activated.emit()
		accept_event()

func _fit(texture: Texture2D, bounds: Rect2) -> Rect2:
	if texture == null: return bounds
	var s := texture.get_size()
	s *= minf(bounds.size.x / s.x, bounds.size.y / s.y)
	return Rect2(bounds.get_center() - s / 2, s)

func target_picture_rect() -> Rect2:
	var bounds := Rect2(size * Vector2(0.13, 0.08), size * Vector2(0.74, 0.80))
	if mode in ["key", "handle", "driver", "ignite", "fill", "fuse"]:
		bounds = Rect2(size * Vector2(0.10, 0.10), size * Vector2(0.80, 0.72))
	if mode == "fill": bounds = Rect2(size * Vector2(0.27, 0.05), size * Vector2(0.56, 0.50))
	elif mode == "locket": bounds = Rect2(size * Vector2(0.58, 0.06), size * Vector2(0.28, 0.83))
	elif mode == "pour": bounds = Rect2(size * Vector2(0.46, 0.55), size * Vector2(0.42, 0.33))
	elif mode in ["collect", "lift"]: bounds = Rect2(size * Vector2(0.23, 0.27), size * Vector2(0.48, 0.41))
	return _fit(target_texture, bounds)

func target_position() -> Vector2:
	var r := target_picture_rect()
	return r.position + r.size * contact_uv

func surface() -> Rect2:
	var r := target_picture_rect()
	return Rect2(r.position + r.size * Vector2(0.15, 0.20), r.size * Vector2(0.70, 0.68))

func activation_rect() -> Rect2:
	return target_picture_rect()

func _phase(a: float, b: float) -> float:
	return smoothstep(a, b, progress)

func _picture(texture: Texture2D, rect: Rect2, alpha := 1.0) -> void:
	if texture != null: draw_texture_rect(texture, rect, false, Color(0.78, 0.82, 0.75, alpha))

func _item(id: String, center: Vector2, span: float, angle := 0.0, alpha := 1.0) -> void:
	var texture := CaseItems.texture(id)
	var r := _fit(texture, Rect2(-Vector2.ONE * span / 2, Vector2.ONE * span))
	draw_set_transform(center, angle)
	_picture(texture, r, alpha)
	draw_set_transform(Vector2.ZERO)

func _tool(id: String, tip: Vector2, angle: float, span := 135.0) -> void:
	# Each tip is authored in the same cropped image used by the inventory.
	var uv: Vector2 = {"key": Vector2(0.52, 0.93), "kitchen_key": Vector2(0.69, 0.92), "shrine_key": Vector2(0.49, 0.95), "archive_key": Vector2(0.51, 0.94), "driver": Vector2(0.08, 0.92), "handle": Vector2(0.27, 0.53), "scissors": Vector2(0.68, 0.12)}.get(id, Vector2(0.5, 0.5))
	var texture := CaseItems.texture(id)
	var s := texture.get_size()
	s *= span / maxf(s.x, s.y)
	draw_set_transform(tip, angle)
	_picture(texture, Rect2(-uv * s, s))
	draw_set_transform(Vector2.ZERO)

func _flame(p: Vector2, alpha := 1.0) -> void:
	for i in range(4, 0, -1): draw_circle(p, i * 10, Color(0.8, 0.48, 0.18, alpha * 0.015))
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -17), p + Vector2(-6, 2), p + Vector2(0, 7), p + Vector2(6, 2)]), Color(0.85, 0.62, 0.31, alpha))

func _draw() -> void:
	if size.x < 10: return
	var r := target_picture_rect()
	var contact := target_position()
	var tray := size * Vector2(0.20, 0.73)
	var p := progress
	if Settings.reduce_motion and playing:
		_picture(target_texture, r, 1 - 0.14 * sin(p * PI))
		if p > 0.15: _item(item_id, size * Vector2(0.25, 0.75), 125, 0, sin(p * PI))
		return
	if mode == "view":
		_picture(target_texture, r)
		if revealed_text != "": draw_string(FONT, r.get_center() + Vector2(-45, 8), revealed_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, PAPER)
		if burning: _flame(contact)
		return
	if mode == "wipe":
		_picture(target_texture, r)
		var glass := surface()
		draw_string(FONT, glass.get_center() + Vector2(-45, 8), "17 / 08", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, PAPER)
		var clean := _phase(0.10, 0.84)
		for y in 12:
			for x in 12:
				var index := y * 12 + (x if y % 2 == 0 else 11 - x)
				if index / 144.0 > clean or p < 0.10:
					draw_rect(Rect2(glass.position + Vector2(x, y) / 12 * glass.size, glass.size / 12 + Vector2.ONE), Color(0.17, 0.19, 0.16, 0.95))
		var sweep := glass.position + Vector2((0.5 - 0.43 * cos(clean * TAU * 5)), clean) * glass.size
		_item("cloth", tray.lerp(sweep, _phase(0, 0.12)).lerp(tray, _phase(0.88, 1)), 95)
	elif mode in ["collect", "lift"]:
		var bag := size * Vector2(0.85, 0.84)
		var start := r.get_center()
		if p > 0.48: _item("bag", bag, 95, 0, _phase(0.48, 0.62))
		if mode == "lift":
			_item("key", start.lerp(bag, _phase(0.62, 0.94)), 76, 0, 1 - _phase(0.92, 1))
			_picture(target_texture, Rect2(r.position - Vector2(0, 100 * _phase(0.02, 0.35)), r.size), 1 - _phase(0.60, 0.90))
		else: _item(item_id, start.lerp(bag, _phase(0.16, 0.88)), lerpf(170, 55, _phase(0.16, 0.88)), 0, 1 - _phase(0.86, 1))
	elif mode in ["key", "handle", "driver"]:
		_picture(target_texture, r)
		if mode == "driver":
			var cover := Rect2(r.position + r.size * Vector2(0.10, 0.22), r.size * Vector2(0.73, 0.57))
			cover.position.y += _phase(0.83, 1) * 36
			draw_style_box(UiKit.outlined(Color("38413c"), Color("756e57"), 3, 1), cover)
			draw_circle(contact, 7, GOLD)
			draw_line(contact - Vector2(4, 0), contact + Vector2(4, 0), Color("2a302d"), 2)
		var angle := -PI / 2 if mode == "key" else (0.7 if mode == "driver" else 0.0)
		var turn := _phase(0.48, 0.82) * (TAU if mode == "driver" else PI / 2)
		_tool(item_id, tray.lerp(contact, _phase(0.04, 0.42)), angle + turn, 160)
	elif mode == "ignite":
		_picture(target_texture, r)
		_item("matches", tray, 140)
		var scratch := tray + Vector2(34 + _phase(0.08, 0.29) * 55, -25)
		var tip := scratch.lerp(contact, _phase(0.36, 0.73))
		draw_line(tip + Vector2(-42, 32), tip, GOLD, 4, true)
		if p > 0.27 and p < 0.86: _flame(tip)
		if p > 0.72: _flame(contact, _phase(0.72, 0.88))
	elif mode == "fill":
		_picture(target_texture, r)
		var bowl := contact + Vector2(0, 110)
		_item("water" if p > 0.77 else "bowl", tray.lerp(bowl, _phase(0.03, 0.35)), 142)
		if p > 0.38 and p < 0.88:
			draw_line(contact, bowl - Vector2(0, 26), Color("899e96"), 4, true)
			draw_arc(bowl + Vector2(0, -20), 24 + sin(p * 40) * 3, 0, PI, 22, Color(0.6, 0.72, 0.67, 0.5), 1, true)
	elif mode == "pour":
		if item_id == "water":
			# A full bowl is placed on the offering table, never emptied into a second bowl.
			_item("water", tray.lerp(r.get_center(), _phase(0.08, 0.73)), 170)
		else:
			_picture(target_texture, r)
			var above := r.get_center() - Vector2(0, 125)
			_item("rice", tray.lerp(above, _phase(0.03, 0.33)), 150, _phase(0.37, 0.70) * 0.8)
			if p > 0.42:
				for i in 18:
					var fall := fposmod(p * 2.5 + i / 18.0, 1)
					var point := (above + Vector2(38, 15)).lerp(r.get_center(), fall)
					if p < 0.82: draw_line(point, point + Vector2(2, 4), PAPER, 2, true)
	elif mode == "cut":
		_picture(target_texture, r, 1 - _phase(0.57, 0.89) * 0.8)
		var c := r.get_center()
		for i in 3:
			var y := c.y - 40 + i * 40
			if p < 0.30 + i * 0.17: draw_line(Vector2(c.x - 90, y), Vector2(c.x + 90, y), Color("805045"), 3, true)
		var tip := Vector2(c.x, c.y - 60 + 125 * _phase(0.21, 0.72))
		_tool("scissors", tray.lerp(tip, _phase(0.03, 0.20)), 0.45, 150)
		if p > 0.75: _item("shrine_key", c, 100, 0, _phase(0.75, 0.92))
	elif mode == "fuse":
		_picture(target_texture, r)
		draw_style_box(UiKit.outlined(Color("1b2421"), Color("71684f"), 3, 1), Rect2(contact - Vector2(13, 50), Vector2(26, 100)))
		_tool("fuse", tray.lerp(contact, _phase(0.05, 0.58)), -0.8, 102)
		if p > 0.65: draw_circle(r.position + r.size * Vector2(0.86, 0.12), 4, Color("95a97f"))
	elif mode == "locket":
		_picture(target_texture, r)
		var photo := size * Vector2(0.39, 0.53)
		var center := tray.lerp(photo, _phase(0.04, 0.34))
		_item("locket", center, 240, 0, _phase(0.36, 0.53) * (1 - _phase(0.84, 1)))
		var full := CaseItems.texture("locket") as AtlasTexture
		if full != null and p < 0.53:
			var lid := AtlasTexture.new()
			lid.atlas = full.atlas
			lid.region = Rect2(full.region.position + full.region.size * Vector2(0, 0.16), full.region.size * Vector2(0.49, 0.82))
			_picture(lid, _fit(lid, Rect2(center - Vector2(70, 100), Vector2(140, 200))), 1 - _phase(0.36, 0.53))
