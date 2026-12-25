class_name CaseClueArt
extends Control
## The bell clue is a picture to read, rather than a code printed in the dialogue.
const FONT = preload("res://assets/fonts/BeVietnamPro-Regular.ttf")

func _ready() -> void:
	custom_minimum_size.y = 220
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var paper := Rect2(Vector2(4, 4), size - Vector2(8, 8))
	draw_style_box(UiKit.outlined(Color("c7b791"), Color("756042"), 1, 0), paper)
	var counts := [3, 1, 4, 2]
	for i in 4:
		var x := (i + 0.5) * size.x / 4
		var y := size.y * 0.66
		for k in counts[i]:
			var bird := Vector2(x - 17 + (k % 2) * 35, y - 28 - (k / 2) * 40)
			if counts[i] == 1: bird.x = x
			draw_circle(bird, 10, Color("4f4b37"))
			draw_circle(bird + Vector2(8, -8), 6, Color("4f4b37"))
			draw_colored_polygon(PackedVector2Array([bird + Vector2(11, -9), bird + Vector2(21, -6), bird + Vector2(11, -3)]), Color("4f4b37"))
			draw_line(bird + Vector2(-7, 2), bird + Vector2(-18, -4), Color("4f4b37"), 4, true)
		for k in 5:
			draw_arc(Vector2(x, y + k * 2), 42 - k * 3, 0.12, PI - 0.12, 22, Color("786245"), 2, true)
		var roman: String = ["I", "II", "III", "IV"][i]
		draw_string(FONT, Vector2(x - 15, size.y - 21), roman, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("514632"))
		if i < 3: draw_line(Vector2((i + 1) * size.x / 4, 22), Vector2((i + 1) * size.x / 4, size.y - 20), Color(0.3, 0.25, 0.16, 0.2), 1)
