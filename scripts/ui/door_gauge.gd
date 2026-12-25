class_name DoorGauge
extends Control
## Cánh cửa của An: khe sáng càng hẹp là An càng thu mình.

var _shown: float = -1.0
var _glow: float = 0.0   ## > 0: vừa hé ra, sáng lên; < 0: vừa khép


func _process(delta: float) -> void:
	var goal := float(GameState.s.shut)
	if _shown < 0.0 or Motion.off(): _shown = goal
	if not is_equal_approx(_shown, goal):
		if _glow == 0.0:
			_glow = 1.0 if goal < _shown else -1.0
			Motion.pop(self, 1.15)
		_shown = move_toward(_shown, goal, delta * maxf(3.0, absf(goal - _shown) * 2.0))
		queue_redraw()
	elif _glow != 0.0:
		_glow = move_toward(_glow, 0.0, delta)
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(64, 74)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var open := 1.0 - maxf(_shown, 0.0) / Withdrawal.LOSE
	var r := Rect2(8, 2, 44, 66)
	if _glow > 0.0: draw_circle(Vector2(30, 35), 50, Color(1, 0.85, 0.5, 0.28 * _glow), true, -1.0, true)
	draw_rect(r.grow(4), Color("6b4f48").lerp(Color("241c2c"), maxf(0.0, -_glow)))
	draw_rect(r, Color("ffd98a") if open > 0.0 else Color("14121f"))
	var w := lerpf(44.0, 12.0, open)  # cánh cửa che bao nhiêu phần khung
	var skew := 9.0 * open
	var col := Color("9c6b53").lerp(Color("4d3c4a"), 1.0 - open)
	draw_colored_polygon(PackedVector2Array([Vector2(8, 2), Vector2(8 + w, 2 + skew), Vector2(8 + w, 68 + skew * 0.4), Vector2(8, 68)]), col)
	draw_circle(Vector2(8 + w - 5, 38), 2.6, Color("e9c46a"), true, -1.0, true)
