extends CanvasLayer
## Vòng sóng nhỏ ở đúng chỗ ngón tay chạm, trên mọi màn hình.

var _rings: Array[Dictionary] = []
var _pad: Control


func _ready() -> void:
	layer = 20
	_pad = Control.new()
	_pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.draw.connect(_paint)
	add_child(_pad)


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not Settings.reduce_motion:
		_rings.append({"p": e.position, "t": 0.0})


func _process(delta: float) -> void:
	if _rings.is_empty(): return
	for r in _rings: r.t += delta * 2.4
	_rings = _rings.filter(func(r: Dictionary) -> bool: return r.t < 1.0)
	_pad.queue_redraw()


func _paint() -> void:
	for r in _rings:
		var a: float = 1.0 - r.t
		_pad.draw_arc(r.p, 14.0 + 40.0 * ease(r.t, 0.4), 0, TAU, 32, Color(1, 0.88, 0.6, 0.55 * a), 3.0 * a + 0.5, true)
		_pad.draw_circle(r.p, 12.0 * a, Color(1, 0.88, 0.6, 0.25 * a), true, -1.0, true)
