class_name CaseSheetFrame
extends PanelContainer
## Quiet layered ink, old paper edges and a thread seal; no flashing decoration.
var kind := "paper"

func _ready() -> void:
	var colors: Array = {
		"artifact": [Color("1b2424"), Color("77664e")],
		"puzzle": [Color("251f1e"), Color("85634e")],
		"story": [Color("111e24"), Color("566a67")],
		"paper": [Color("252923"), Color("827359")],
	}.get(kind, [Color("1b2424"), Color("77664e")])
	var style := UiKit.outlined(colors[0], colors[1], 2, 23)
	style.shadow_size = 18
	style.shadow_color = Color(0, 0, 0, 0.45)
	add_theme_stylebox_override("panel", style)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _draw() -> void:
	if size.x < 30: return
	var edge := Color(0.64, 0.54, 0.38, 0.22)
	draw_rect(Rect2(Vector2(8, 8), size - Vector2(16, 16)), edge, false, 1)
	for corner: Vector2 in [Vector2(14, 14), Vector2(size.x - 14, 14), Vector2(14, size.y - 14), size - Vector2(14, 14)]:
		var sx := 1.0 if corner.x < size.x / 2 else -1.0
		var sy := 1.0 if corner.y < size.y / 2 else -1.0
		draw_line(corner, corner + Vector2(26 * sx, 0), edge, 2, true)
		draw_line(corner, corner + Vector2(0, 26 * sy), edge, 2, true)
	for i in 25:
		var y := 28 + fposmod(i * 71.9, maxf(1, size.y - 56))
		draw_line(Vector2(15, y), Vector2(size.x - 15, y + sin(i * 3.0) * 2), Color(0.6, 0.5, 0.34, 0.018), 1)
	if kind in ["artifact", "puzzle"]:
		draw_line(Vector2(size.x - 105, 0), Vector2(size.x - 90, 25), Color("784338"), 2, true)
		draw_arc(Vector2(size.x - 88, 24), 8, 0, TAU, 18, Color("884c3d"), 2, true)
