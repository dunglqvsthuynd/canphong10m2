class_name WalkingArt
## Twelve painted whole-body poses per identity. Phase follows ground distance.
const PATH := "res://assets/characters/an-walk-cycle-2d.png"
const META := "res://assets/characters/an-walk-cycle-2d.json"
const STRIDE := 78.0
static var _texture: Texture2D
static var _frames: Array = []
static var _scales: Array = []

static func ready() -> bool:
	if _texture == null and ResourceLoader.exists(PATH): _texture = load(PATH)
	if _frames.is_empty() and FileAccess.file_exists(META):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(META))
		if data is Dictionary:
			if not data.get("transparent", false): return false
			_frames = data.get("frames", [])
			_scales = data.get("scales", [])
	return _texture != null and _frames.size() == 24 and _scales.size() == 2

static func frame_index(phase: float) -> int:
	return int(floor(fposmod(phase, 1.0) * 12.0))

static func draw(ci: CanvasItem, at: Vector2, id: String, phase: float, facing: float, alpha: float) -> void:
	if not ready() or alpha <= 0.001: return
	var sex := 1 if id == "an_m" else 0
	var frame: Dictionary = _frames[sex * 12 + frame_index(phase)]
	var r: Array = frame.rect
	var source := Rect2(r[0], r[1], r[2], r[3])
	var scale := float(_scales[sex])
	var offset := Vector2(frame.offset[0], frame.offset[1]) * scale
	ci.draw_set_transform(at, 0.0, Vector2(-1.0 if facing < -0.1 else 1.0, 1.0))
	ci.draw_texture_rect_region(_texture, Rect2(offset, source.size * scale), source, Color(1, 1, 1, alpha))
	ci.draw_set_transform(Vector2.ZERO)
