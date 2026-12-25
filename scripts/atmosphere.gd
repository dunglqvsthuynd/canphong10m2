class_name Atmosphere
extends Control
## Ba sắc thái đi theo truyện: nhàn nhã, u buồn, kinh dị tâm lý.
## Hai lớp cùng loại: lớp sau (màu nền) và lớp trước (hạt, viền tối).

const TONES: Array[String] = ["vui", "buon", "kinh_di"]
const BACK := {"vui": [Color("53695b"), Color("263e39")],
	"buon": [Color("30475e"), Color("172b3a")], "kinh_di": [Color("1c2b2d"), Color("0a1318")]}
const ROOM := {"vui": Color(1.0, 0.97, 0.88), "buon": Color(0.76, 0.84, 0.96), "kinh_di": Color(0.53, 0.65, 0.66)}
const EDGE := {"vui": Color(0.08, 0.17, 0.14, 0.08), "buon": Color(0.03, 0.07, 0.16, 0.38), "kinh_di": Color(0.01, 0.025, 0.035, 0.76)}

static var forced: String = ""   ## cảnh hoặc cái kết đang chạy có thể tự định sắc thái

var front: bool = false
var _top := Color("1c1a2b")
var _low := Color("1c1a2b")
var _edge := Color(0, 0, 0, 0)
var _t: float = 0.0
var _first: bool = true


static func tone() -> String:
	if forced != "": return normalize(forced)
	var s := GameState.s
	# A finished story keeps its own atmosphere when resumed from a save.
	if s.get("ended", "") != "":
		var ending := Ending.find(s.ended)
		if not ending.is_empty(): return normalize(ending.tone)
	# Fear follows the unanswered knock, not sadness or rain on their own.
	if int(s.shut) >= 21 and s.get("phase", "") != "over" and GameState.val("flags.knock") == "silent": return "kinh_di"
	if Withdrawal.level(s) > 0 or int(s.stress) >= 54: return "buon"
	return "vui"

static func normalize(value: String) -> String:
	# Compatibility with old scene tags and development save files.
	if value == "yen": return "vui"
	if value == "u_uat": return "buon"
	return value if value in TONES else "buon"


static func room_light() -> Color:
	var c: Color = ROOM[tone()]
	return c.darkened(0.25) if Withdrawal.level(GameState.s) >= 3 and forced == "" else c


func _init(is_front: bool = false) -> void:
	front = is_front
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func _process(delta: float) -> void:
	var now := tone()
	var k := 1.0 if _first or Settings.reduce_motion else 1.0 - exp(-delta * 1.6)
	_first = false
	_top = _top.lerp(BACK[now][0], k)
	_low = _low.lerp(BACK[now][1], k)
	_edge = _edge.lerp(EDGE[now], k)
	if not Settings.reduce_motion: _t += delta
	queue_redraw()


static func _rnd(k: float) -> float: return fposmod(sin(k * 12.9898 + 4.1) * 43758.5453, 1.0)


func _draw() -> void:
	var w := size.x
	var h := size.y
	var now := tone()
	if not front:
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, h), Vector2(0, h)]), PackedColorArray([_top, _top, _low, _low]))
		if Content.has_day(GameState.s.day) and DayDirector.info().weather == "rain": _rain(w, h)
		if now == "vui":  # quầng nắng cuối ngày sau căn phòng
			for i in 26: draw_circle(Vector2(w * 0.5, h * 0.36), 90.0 + i * 20.0, Color(1, 0.74, 0.4, 0.011), true, -1.0, true)
		return
	match now:
		"vui": _motes(w, h, 16, Color(1, 0.86, 0.5, 0.6), 3.2, -12.0)
		"buon": _motes(w, h, 8, Color(0.7, 0.81, 0.9, 0.35), 2.0, 5.0)
		"kinh_di": _motes(w, h, 14, Color(0.64, 0.71, 0.66, 0.45), 2.5, 9.0)
	_vignette(w, h, 1.0 + (sin(_t * 1.4) * 0.12 if now == "kinh_di" else 0.0))


func _motes(w: float, h: float, n: int, c: Color, r: float, speed: float) -> void:
	for i in n:
		var x := _rnd(i) * w + sin(_t * 0.5 + i) * 24.0
		var y := fposmod(_rnd(i + 50.0) * h + _t * speed * (0.5 + _rnd(i + 90.0)), h)
		var a := 0.35 + 0.3 * sin(_t * (0.8 + _rnd(i + 7.0)) + i * 2.0)
		var q := r * (0.5 + _rnd(i + 20.0))
		if speed < -20.0: draw_circle(Vector2(x, y), q * 3.0, Color(c, a * 0.14), true, -1.0, true)
		draw_circle(Vector2(x, y), q, Color(c, a * c.a), true, -1.0, true)


func _rain(w: float, h: float) -> void:
	for i in 46:
		var x := _rnd(i) * w
		var y := fposmod(_rnd(i + 31.0) * h + _t * (420.0 + 160.0 * _rnd(i + 5.0)), h + 60.0) - 30.0
		draw_line(Vector2(x, y), Vector2(x - 5, y + 30), Color(0.7, 0.82, 1, 0.16), 2.0, true)


## Viền quanh màn hình, đậm dần ra mép.
func _vignette(w: float, h: float, k: float) -> void:
	if _edge.a < 0.01: return
	var c := Vector2(w * 0.5, h * 0.42)
	var clear := Color(_edge, 0.0)
	var full := Color(_edge, clampf(_edge.a * k, 0.0, 1.0))
	var n := 40
	for i in n:
		var a := Vector2.from_angle(TAU * i / n)
		var b := Vector2.from_angle(TAU * (i + 1) / n)
		var inner := Vector2(w * 0.44, h * 0.24)
		var outer := Vector2(w * 1.05, h * 0.78)
		draw_polygon(PackedVector2Array([c + a * inner, c + b * inner, c + b * outer, c + a * outer]), PackedColorArray([clear, clear, full, full]))
