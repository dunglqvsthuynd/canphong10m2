class_name CatArt
## Mướp's drawn animation sheet: walk x8, idle x4, loaf x4, eat x4.
static var _texture: Texture2D
static var _frames: Array = []

static func ready() -> bool:
	if _texture == null and ResourceLoader.exists("res://assets/characters/muop-animation-2d.png"):
		_texture = load("res://assets/characters/muop-animation-2d.png")
	if _frames.is_empty() and FileAccess.file_exists("res://assets/characters/muop-animation-2d.json"):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/muop-animation-2d.json"))
		if data is Dictionary: _frames = data.get("frames", [])
	return _texture != null and _frames.size() == 20

static func frame_index(how: String, t: float) -> int:
	if Settings.reduce_motion: t = 0.0
	match how:
		"walk", "pounce": return int(t * 10.0) % 8
		"eat", "lick": return 16 + int(t * 6.0) % 4
		"loaf": return 12 + int(t * 0.8) % 4
		_:
			var phase := fposmod(t, 6.0)
			return 8 + (0 if phase < 4.0 else 1 if phase < 4.6 else 2 if phase < 4.8 else 3 if phase < 5.4 else 0)

static func draw(ci: CanvasItem, at: Vector2, k: float, how: String, t: float) -> bool:
	if not ready(): return false
	var frame: Dictionary = _frames[frame_index(how, t)]
	var r: Array = frame.rect
	var source := Rect2(r[0], r[1], r[2], r[3])
	var s := 0.2 * k
	var offset := Vector2(frame.offset[0], frame.offset[1]) * s
	var breath := 0.0 if Settings.reduce_motion else sin(t * 1.7) * 0.3 * k
	var hop := 0.0
	if how == "pounce" and not Settings.reduce_motion:
		hop = sin(clampf((fposmod(t, 1.3) - 0.85) / 0.45, 0.0, 1.0) * PI) * 8.0 * k
	var size := source.size * s
	if how in ["sit", "loaf"]:
		offset.y -= breath
		size.y += breath
	ci.draw_texture_rect_region(_texture, Rect2(at + offset - Vector2(0, hop), size), source)
	return true
