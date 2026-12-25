class_name TurnDots
extends Control
## Sức còn lại trong tối: đốm đầy = còn, vòng rỗng = đã dùng (không chỉ dựa vào màu).

var _shown: int = -1
var _pop: float = 0.0   ## đốm vừa dùng đang tan ra
var _t: float = 0.0


func _init() -> void:
	custom_minimum_size = Vector2(116, 36)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	var now := int(GameState.s.turns)
	if _shown != now:
		if _shown > now and not Motion.off(): _pop = 1.0
		_shown = now
		queue_redraw()
	if _pop > 0.0:
		_pop = maxf(0.0, _pop - delta * 1.6)
		queue_redraw()
	if not Motion.off():
		_t += delta
		queue_redraw()


func _draw() -> void:
	for i in GameState.TURNS:
		var c := Vector2(18 + i * 38, 18)
		if i < int(GameState.s.turns):
			draw_circle(c, 13 + sin(_t * 1.8 + i) * 0.7, UiKit.AMBER, true, -1.0, true)
		elif i >= int(GameState.s.turns_max):  # sức đã mất vì thu mình
			for q: float in [-1.0, 1.0]: draw_line(c + Vector2(-6, -6 * q), c + Vector2(6, 6 * q), Color(UiKit.DIM, 0.5), 2.5, true)
		else:
			draw_arc(c, 11, 0, TAU, 24, UiKit.DIM, 2.5, true)
		if i == _shown and _pop > 0.0:
			draw_circle(c, 13.0 * _pop, UiKit.AMBER, true, -1.0, true)
			for k in 6: draw_circle(c + Vector2.from_angle(TAU * k / 6.0) * (10.0 + 24.0 * (1.0 - _pop)), 3.0 * _pop, UiKit.AMBER, true, -1.0, true)
