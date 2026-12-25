class_name WorldArt
## Environment art direction shared by the room and the story scenes.
const INK := Color("584032")
const WOOD := Color("b48658")
const SCENES := ["alley", "porch", "lunch", "office", "bus", "home", "dinner", "stairs"]
static var _room: Texture2D
static var _scenes: Texture2D

static func room_shell(ci: CanvasItem, bounds: Rect2) -> bool:
	if _room == null and ResourceLoader.exists("res://assets/environment/room-shell-2d.png"):
		_room = load("res://assets/environment/room-shell-2d.png")
	if _room == null: return false
	var scale := bounds.size / Vector2(702, 580)
	# Anchor painted planes to the gameplay geometry. AI art never moves a hotspot.
	for q: Array in [
		[[Vector2(7, 390), Vector2(381, 577), Vector2(381, 590), Vector2(7, 403)], Color("72513d")],
		[[Vector2(381, 577), Vector2(689, 423), Vector2(689, 436), Vector2(381, 590)], Color("5d4437")]]:
		var points := PackedVector2Array()
		for p: Vector2 in q[0]: points.append(bounds.position + p * scale)
		polygon(ci, points, q[1])
	var planes := [
		[[Vector2(7, 164), Vector2(315, 10), Vector2(315, 236), Vector2(7, 390)], [Vector2(0.012, 0.300), Vector2(0.481, 0.026), Vector2(0.481, 0.431), Vector2(0.012, 0.694)]],
		[[Vector2(315, 10), Vector2(689, 197), Vector2(689, 423), Vector2(315, 236)], [Vector2(0.481, 0.026), Vector2(0.986, 0.342), Vector2(0.986, 0.733), Vector2(0.481, 0.431)]],
		[[Vector2(315, 236), Vector2(689, 423), Vector2(381, 577), Vector2(7, 390)], [Vector2(0.481, 0.431), Vector2(0.986, 0.733), Vector2(0.481, 0.974), Vector2(0.012, 0.694)]]]
	for plane: Array in planes:
		var points := PackedVector2Array()
		for p: Vector2 in plane[0]: points.append(bounds.position + p * scale)
		ci.draw_polygon(points, PackedColorArray([Color.WHITE]), PackedVector2Array(plane[1]), _room)
	ci.draw_polyline(PackedVector2Array([bounds.position + Vector2(7, 164) * scale, bounds.position + Vector2(315, 10) * scale, bounds.position + Vector2(689, 197) * scale]), Color("74503b"), 5, true)
	return true

static func background(ci: CanvasItem, kind: String, size: Vector2) -> bool:
	if _scenes == null and ResourceLoader.exists("res://assets/environment/story-backgrounds-2d.png"):
		_scenes = load("res://assets/environment/story-backgrounds-2d.png")
	var index := SCENES.find(kind)
	if _scenes == null or index < 0: return false
	var unit := _scenes.get_size() / Vector2(4, 2)
	var source := Rect2(Vector2(index % 4, index / 4) * unit + Vector2(3, 3), unit - Vector2(6, 6))
	# Crop within a single cell, preserving perspective on both phones and tablets.
	var scale := maxf(size.x / source.size.x, size.y / source.size.y)
	var visible := size / scale
	source.position += (source.size - visible) / 2.0
	source.size = visible
	ci.draw_texture_rect_region(_scenes, Rect2(Vector2.ZERO, size), source)
	return true

static func scene_point(size: Vector2, normalized: Vector2) -> Vector2:
	if _scenes == null: return size * normalized
	var unit := _scenes.get_size() / Vector2(4, 2) - Vector2(6, 6)
	var scale := maxf(size.x / unit.x, size.y / unit.y)
	return size / 2.0 + (normalized - Vector2(0.5, 0.5)) * unit * scale

static func polygon(ci: CanvasItem, points: PackedVector2Array, color: Color, width: float = 1.1) -> void:
	ci.draw_colored_polygon(points, color)
	if color.a < 0.92 or points.size() < 3: return
	var outline := points.duplicate()
	outline.append(points[0])
	ci.draw_polyline(outline, Color(INK, 0.68), width, true)

static func grain(ci: CanvasItem, points: PackedVector2Array, color: Color) -> void:
	if points.size() != 4: return
	var area := absf((points[1] - points[0]).cross(points[3] - points[0]))
	if area < 280 or color.r < color.g * 1.07 or color.g < color.b * 1.04: return
	for t: float in [0.22, 0.46, 0.71]:
		var a := points[0].lerp(points[3], t)
		var b := points[1].lerp(points[2], t)
		var margin := (b - a) * 0.11
		ci.draw_polyline(PackedVector2Array([a + margin, a.lerp(b, 0.44) + Vector2(0, 0.7), b - margin]), Color(INK, 0.13), 0.9, true)

static func ellipse(ci: CanvasItem, at: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 32: points.append(at + Vector2(cos(i * TAU / 32), sin(i * TAU / 32)) * radius)
	polygon(ci, points, color)

static func foliage(ci: CanvasItem, at: Vector2, scale: float, color: Color) -> void:
	ci.draw_line(at, at + Vector2(0, -43) * scale, Color("557245"), 2 * scale, true)
	for i in 6:
		var side := -1.0 if i % 2 == 0 else 1.0
		var base := at + Vector2(0, -12 - i * 5) * scale
		var tip := base + Vector2(side * (20 - i), -14) * scale
		var across := Vector2(-(tip - base).y, (tip - base).x).normalized() * 6 * scale
		polygon(ci, PackedVector2Array([base, base.lerp(tip, 0.48) + across, tip, base.lerp(tip, 0.54) - across]), color.lightened(i * 0.025))
		ci.draw_line(base, tip, Color("425e39"), 0.8, true)

static func table(ci: CanvasItem, width: float, ground: float, steel: bool = false) -> void:
	var leg := Color("879793") if steel else Color("855b3f")
	for side: float in [-1, 1]:
		var x := 62.0 if side < 0 else width - 62.0
		var end := x + 13.0 * side
		polygon(ci, PackedVector2Array([Vector2(x - 5, ground + 126), Vector2(x + 6, ground + 126), Vector2(end + 5, ground + 326), Vector2(end - 5, ground + 326)]), leg, 1.4)
	var top := PackedVector2Array([Vector2(70, ground + 38), Vector2(width - 70, ground + 38), Vector2(width - 28, ground + 126), Vector2(28, ground + 126)])
	polygon(ci, top, Color("bdc4bf") if steel else WOOD, 1.8)
	grain(ci, top, WOOD)
	polygon(ci, PackedVector2Array([Vector2(28, ground + 126), Vector2(width - 28, ground + 126), Vector2(width - 28, ground + 141), Vector2(28, ground + 141)]), Color("929f9b") if steel else Color("916546"), 1.4)

static func pet(ci: CanvasItem, at: Vector2, scale: float, t: float) -> bool:
	if CharacterArt.atlas() == null: return false
	var breath := 0.0 if Settings.reduce_motion else sin(t * 1.7) * 0.3
	ci.draw_texture_rect_region(CharacterArt.atlas(), Rect2(at + Vector2(-21, -52.5 - breath) * scale, Vector2(42, 52.5 + breath) * scale), CharacterArt.cell("cat"))
	return true
