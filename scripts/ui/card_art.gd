class_name CardArt
extends Control
## Hình động phía sau thẻ chữ: mặt trời lặn lúc vào tối, trăng sao lúc ngủ, khe cửa khép khi thua, đốm sáng khi kết.

var kind: String = "day":
	set(v):
		kind = v
		_t = 0.0
var _t: float = 0.0


func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	_t = _t + delta if not Settings.reduce_motion else 3.0
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var into := ease(clampf(_t / 2.2, 0.0, 1.0), 0.4)
	match kind:
		"day":
			var ground := h * 0.3
			var y := lerpf(ground - 150.0, ground - 26.0, into)
			for r: float in [150.0, 110.0, 76.0]: draw_circle(Vector2(w / 2, y), r, Color(1, 0.62, 0.35, 0.09), true, -1.0, true)
			draw_circle(Vector2(w / 2, y), 46, Color("f2a565"), true, -1.0, true)
			# Dãy nhà phải sẫm hơn nền thẻ, không thì mặt trời trông như bị cắt cụt.
			var town := Color("0d1d25")
			var bg := Color("172c35")
			draw_polygon(PackedVector2Array([Vector2(0, ground), Vector2(w, ground), Vector2(w, ground + 150), Vector2(0, ground + 150)]), PackedColorArray([town, town, bg, bg]))
			for k in 9:
				var bh := 26.0 + 58.0 * Atmosphere._rnd(k + 3.0)
				draw_rect(Rect2(k * w / 9.0, ground - bh, w / 9.0 + 1, bh + 2), town)
				if _t > 0.5 + k * 0.17 and k % 2 == 0: draw_rect(Rect2(k * w / 9.0 + 26, ground - bh + 14, 12, 14), Color("ffd98a"))  # từng nhà lên đèn
		"night":
			var c := Vector2(w / 2, h * 0.2 + 16.0 * (1.0 - into))
			draw_circle(c, 70, Color(0.8, 0.85, 1, 0.06 * into), true, -1.0, true)
			draw_circle(c, 34, Color(Color("e9e4d0"), into), true, -1.0, true)
			draw_circle(c + Vector2(15, -8), 30, Color("172c35"), true, -1.0, true)
			for k in 18:
				var a := (0.35 + 0.35 * sin(_t * (1.0 + Atmosphere._rnd(k)) + k)) * into
				draw_circle(Vector2(Atmosphere._rnd(k + 1.0) * w, h * 0.05 + Atmosphere._rnd(k + 9.0) * h * 0.27), 2.2, Color(1, 0.96, 0.85, a), true, -1.0, true)
		"lose":
			var gap := lerpf(120.0, 5.0, clampf(_t / 3.0, 0.0, 1.0)) if _t < 3.0 else 5.0 + sin(_t * 1.4) * 1.5
			draw_rect(Rect2(w / 2 - 70, h * 0.1, 140, h * 0.22), Color("201a26"))
			draw_rect(Rect2(w / 2 + 70 - gap, h * 0.1 + 5, gap, h * 0.22 - 5), Color("ffd98a", 0.85))
			draw_colored_polygon(PackedVector2Array([Vector2(w / 2 + 70 - gap, h * 0.32), Vector2(w / 2 + 70, h * 0.32), Vector2(w / 2 + 70 + gap * 0.9, h * 0.37), Vector2(w / 2 + 40 - gap, h * 0.37)]), Color(1, 0.85, 0.5, 0.16))
		"end":
			var col: Color = EndingSheet.COLORS[Atmosphere.tone()]
			for k in 28:
				var q := fposmod(Atmosphere._rnd(k) + _t * 0.06 * (0.5 + Atmosphere._rnd(k + 4.0)), 1.0)
				draw_circle(Vector2(Atmosphere._rnd(k + 8.0) * w + sin(_t + k) * 14.0, h * (1.0 - q)), 2.0 + 3.0 * Atmosphere._rnd(k + 2.0), Color(col, 0.4 * sin(q * PI)), true, -1.0, true)
			var half := 130.0 * into
			for y: float in [h * 0.36, h * 0.66]: draw_line(Vector2(w / 2 - half, y), Vector2(w / 2 + half, y), Color(col, 0.6), 2.0, true)
