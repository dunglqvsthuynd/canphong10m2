class_name HotspotLayer
extends Control
## Chạm vào đồ vật trong phòng. Bàn phím: mũi tên để chuyển, Enter để chọn.

signal picked(spot: String)

const REACH := 64.0  ## ngón tay chạm lệch chừng này vẫn nhận

var room: RoomPresenter
var show_names: bool = false
var _sel: int = -1
var _t: float = 0.0


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL


func _process(delta: float) -> void:
	if not visible: return
	if not Settings.reduce_motion: _t += delta
	queue_redraw()


func _order() -> Array: return ["window", "plant", "bed", "floor", "cat", "table", "kitchen", "bath", "door", "boxes"].filter(func(k: String) -> bool: return room.spots().has(k))


func hit(at: Vector2) -> String:
	var q := at - room.position
	var spots := room.spots()
	# Tối đầu có nhãn tên: chạm sát nhãn nào thì lấy đúng nhãn đó.
	var dot := ""
	var dot_d := 30.0
	for k: String in spots if show_names else {}:
		if q.distance_to(room.anchor(k)) < dot_d:
			dot_d = q.distance_to(room.anchor(k))
			dot = k
	if dot != "": return dot
	for k: String in ["plant", "cat", "table", "boxes", "bed", "kitchen", "window", "bath", "door", "floor"]:
		if spots.has(k) and Geometry2D.is_point_in_polygon(q, spots[k]):
			return k
	var best := ""
	var near := REACH
	for k: String in spots:
		var d := q.distance_to(room.anchor(k))
		if d < near:
			near = d
			best = k
	return best


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
		_sel = -1
		var k := hit(e.position)
		if k != "":
			accept_event()
			picked.emit(k)
	elif e.is_action_pressed("ui_right") or e.is_action_pressed("ui_left"):
		var list := _order()
		_sel = wrapi(_sel + (1 if e.is_action_pressed("ui_right") else -1), 0, list.size()) if _sel >= 0 else 0
		accept_event()
	elif e.is_action_pressed("ui_accept") and _sel >= 0:
		accept_event()
		picked.emit(_order()[mini(_sel, _order().size() - 1)])


func _draw() -> void:
	var spots := room.spots()
	var list := _order()
	var font := get_theme_font("font")
	for i in list.size():
		var k: String = list[i]
		var c: Vector2 = room.position + room.anchor(k)
		var chosen := has_focus() and i == _sel
		if chosen:
			var pts := PackedVector2Array()
			for v: Vector2 in spots[k]: pts.append(v + room.position)
			pts.append(pts[0])
			draw_polyline(pts, Color("ffe9b8"), 4.0, true)
		if k == "door" and Notes.found() == 0:  # mẩu giấy dưới khe cửa
			var f := room.position + room.p(7.4, 0.35)
			draw_set_transform(f, -0.35)
			draw_rect(Rect2(-15, -8, 30, 16), Color("f1e9d9"))
			draw_line(Vector2(0, -8), Vector2(0, 8), Color("b9ae98"), 1.5)
			draw_set_transform(Vector2.ZERO)
		if show_names or chosen:
			var text: String = RoomPresenter.NAMES[k]
			var wd := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
			var x := clampf(c.x - wd / 2.0, 14, size.x - wd - 14)
			draw_style_box(UiKit.box(Color(0.09, 0.17, 0.20, 0.92), 8, 0), Rect2(x - 9, c.y - 15, wd + 18, 30))
			draw_string(font, Vector2(x, c.y + 7), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("fdf1dc"))
