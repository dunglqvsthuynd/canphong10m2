class_name Deck
extends PanelContainer
## Bệ điều khiển ở nửa dưới: tâm trạng, lưới các chỗ trong phòng, hàng nút chung.

signal spot(id: String)

const SHORT := {"door": "Cửa", "kitchen": "Bếp", "bath": "Tắm", "bed": "Nệm", "table": "Bàn", "window": "Cửa sổ",
	"floor": "Sàn", "boxes": "Thùng", "plant": "Gai", "cat": "Mướp"}
const ORDER: Array[String] = ["kitchen", "bath", "bed", "table", "window", "plant", "cat", "floor", "boxes", "door"]

var room: RoomPresenter
var _mood: Label
var _grid: GridContainer
var _remaining: Label
var _sleep: Button
var _look := ""
var _keys: Array = []


func _init(r: RoomPresenter, nav: Array) -> void:
	room = r
	set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	grow_vertical = GROW_DIRECTION_BEGIN
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	add_child(v)
	var status := HBoxContainer.new()
	status.add_theme_constant_override("separation", 12)
	v.add_child(status)
	_mood = UiKit.label("", -5, UiKit.CREAM)
	status.add_child(_mood)
	_remaining = UiKit.label("", -8, UiKit.SAGE)
	_remaining.size_flags_horizontal = SIZE_SHRINK_END
	_remaining.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_remaining.autowrap_mode = TextServer.AUTOWRAP_OFF
	status.add_child(_remaining)
	v.add_child(UiKit.rule())
	_grid = GridContainer.new()
	_grid.size_flags_vertical = SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	v.add_child(_grid)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	for i in nav.size():
		var b := UiKit.button(nav[i][0], nav[i][1])
		b.add_theme_font_size_override("font_size", 22)
		b.custom_minimum_size.y = 76
		if i == nav.size() - 1:
			_sleep = b
			UiKit.primary(b)
		else:
			b.add_theme_stylebox_override("normal", UiKit.box(Color(1, 1, 1, 0.035), 12, 8))
		h.add_child(b)


## Gọi khi bệ hiện lại sau một cảnh.
func appear() -> void: Motion.cascade(_grid.get_children(), 0.015, 0.99)


func refresh() -> void:
	_look = Atmosphere.tone()
	if _sleep: UiKit.primary(_sleep)
	_remaining.add_theme_color_override("font_color", UiKit.story_palette().accent)
	if _mood.text != GameState.mood() and _mood.text != "": Motion.pop(_mood, 1.06)
	_mood.text = GameState.mood()
	_remaining.text = "Còn %d việc" % int(GameState.s.turns)
	add_theme_stylebox_override("panel", UiKit.panel_box())
	var now := ORDER.filter(func(k: String) -> bool: return room.spots().has(k))
	if now != _keys:
		_keys = now
		for c in _grid.get_children():
			_grid.remove_child(c)
			c.queue_free()
		_grid.columns = 4 if now.size() <= 8 else 5
		for k: String in now:
			var t := Tile.new(k)
			t.pressed.connect(func() -> void: spot.emit(k))
			Motion.springy(t)
			_grid.add_child(t)
	for t: Tile in _grid.get_children(): t.look()

func _process(_delta: float) -> void:
	if is_visible_in_tree() and _look != Atmosphere.tone(): refresh()


## Một chỗ trong phòng: hình nhỏ, tên, chấm vàng nếu tối nay còn việc làm được.
class Tile extends Button:
	var key: String
	var live: bool = false
	var _t: float = 0.0
	var _hit: float = 0.0   ## vừa bấm: hình lắc một nhịp

	func _init(k: String) -> void:
		key = k
		size_flags_horizontal = SIZE_EXPAND_FILL
		size_flags_vertical = SIZE_EXPAND_FILL
		custom_minimum_size = Vector2(0, 104)
		tooltip_text = RoomPresenter.NAMES[key]
		add_theme_stylebox_override("normal", UiKit.outlined(Color(1, 1, 1, 0.035), Color(1, 1, 1, 0.09), 12, 6))
		add_theme_stylebox_override("hover", UiKit.outlined(Color(1, 1, 1, 0.09), UiKit.SAGE, 12, 6))
		add_theme_stylebox_override("pressed", UiKit.box(Color(1, 1, 1, 0.14), 12, 6))

	func _ready() -> void:
		_t = get_index() * 0.35
		button_down.connect(func() -> void: _hit = 1.0)

	func _process(delta: float) -> void:
		if Settings.reduce_motion or not is_visible_in_tree(): return
		_t += delta
		_hit = maxf(0.0, _hit - delta * 2.2)
		if live or _hit > 0.0: queue_redraw()

	func look() -> void:
		live = false
		for a: Dictionary in ActivityController.at_spot(key):
			if ActivityController.cost(a) > 0 and ActivityController.blocked(a) == "": live = true
		queue_redraw()

	func _draw() -> void:
		var ink := UiKit.CREAM if live else Color(UiKit.CREAM, 0.5)
		var c := Vector2(size.x / 2.0, size.y / 2.0 - 16)
		draw_set_transform(c, sin(_hit * 14.0) * 0.22 * _hit)
		_icon(Vector2.ZERO, ink)
		draw_set_transform(Vector2.ZERO)
		var font := get_theme_font("font")
		var fs := 20
		var text: String = SHORT[key]
		draw_string(font, Vector2(0, size.y / 2.0 + 40), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs, ink)

	func _line(pts: Array, c: Color, closed: bool = false) -> void:
		var a := PackedVector2Array(pts)
		if closed: a.append(a[0])
		draw_polyline(a, c, 3.0, true)

	func _icon(o: Vector2, c: Color) -> void:
		match key:
			"kitchen":
				_line([o + Vector2(-16, -4), o + Vector2(-13, 15), o + Vector2(13, 15), o + Vector2(16, -4)], c, true)
				_line([o + Vector2(-22, 0), o + Vector2(-16, 0)], c)
				_line([o + Vector2(16, 0), o + Vector2(22, 0)], c)
				for x: float in [-6.0, 6.0]: draw_arc(o + Vector2(x, -14 - sin(_t * 2.0 + x) * 2.0), 5, -PI / 2, PI / 2, 8, c, 2.5, true)
			"bath":
				_line([o + Vector2(-14, 17), o + Vector2(-14, -16), o + Vector2(6, -16), o + Vector2(6, -8)], c)
				_line([o + Vector2(-4, -8), o + Vector2(16, -8)], c)
				for q: Vector2 in [Vector2(-1, 1), Vector2(6, 3), Vector2(13, 1), Vector2(2, 11), Vector2(10, 12)]: draw_circle(o + Vector2(q.x, 1 + fposmod(q.y + _t * 9.0, 14.0)), 2, c, true, -1.0, true)
			"bed":
				_line([o + Vector2(-22, -10), o + Vector2(-22, 14)], c)
				_line([o + Vector2(-22, 8), o + Vector2(22, 8), o + Vector2(22, 14)], c)
				_line([o + Vector2(22, 8), o + Vector2(20, -2), o + Vector2(-6, -2), o + Vector2(-6, 8)], c)
				draw_circle(o + Vector2(-14, 0), 5, c, false, 2.5, true)
			"table":
				_line([o + Vector2(-22, -4), o + Vector2(22, -4)], c)
				_line([o + Vector2(-16, -4), o + Vector2(-18, 15)], c)
				_line([o + Vector2(16, -4), o + Vector2(18, 15)], c)
				_line([o + Vector2(-5, -5), o + Vector2(-6, -15), o + Vector2(6, -15), o + Vector2(5, -5)], c)
			"window":
				_line([o + Vector2(-16, -18), o + Vector2(16, -18), o + Vector2(16, 12), o + Vector2(-16, 12)], c, true)
				_line([o + Vector2(0, -18), o + Vector2(0, 12)], c)
				_line([o + Vector2(-16, -3), o + Vector2(16, -3)], c)
				_line([o + Vector2(-21, 16), o + Vector2(21, 16)], c)
			"plant":
				_line([o + Vector2(-11, 3), o + Vector2(-8, 17), o + Vector2(8, 17), o + Vector2(11, 3)], c, true)
				draw_arc(o + Vector2(0, -8), 9, PI * 0.9, PI * 2.1, 14, c, 3.0, true)
				_line([o + Vector2(-9, -6), o + Vector2(-8, 3)], c)
				_line([o + Vector2(9, -6), o + Vector2(8, 3)], c)
				_line([o + Vector2(0, -12), o + Vector2(0, -2)], c)
			"cat":
				_line([o + Vector2(-15, 2), o + Vector2(-15, -16), o + Vector2(-6, -9), o + Vector2(6, -9), o + Vector2(15, -16), o + Vector2(15, 2)], c)
				draw_arc(o + Vector2(0, 2), 15, 0, PI, 18, c, 3.0, true)
				for x: float in [-6.0, 6.0]:
					if fmod(_t, 4.0) > 3.8: draw_line(o + Vector2(x - 3, 0), o + Vector2(x + 3, 0), c, 2.0, true)
					else: draw_circle(o + Vector2(x, 0), 2.4, c, true, -1.0, true)
				_line([o + Vector2(-3, 8), o + Vector2(0, 10), o + Vector2(3, 8)], c)
			"floor":
				_line([o + Vector2(0, -12), o + Vector2(23, 2), o + Vector2(0, 16), o + Vector2(-23, 2)], c, true)
				_line([o + Vector2(-11, -5), o + Vector2(12, 9)], c)
				_line([o + Vector2(11, -5), o + Vector2(-12, 9)], c)
			"boxes":
				_line([o + Vector2(-18, -6), o + Vector2(18, -6), o + Vector2(18, 16), o + Vector2(-18, 16)], c, true)
				_line([o + Vector2(-18, -6), o + Vector2(-24, -15)], c)
				_line([o + Vector2(18, -6), o + Vector2(24, -15)], c)
				_line([o + Vector2(-5, 3), o + Vector2(5, 3)], c)
			"door":
				_line([o + Vector2(-13, 17), o + Vector2(-13, -18), o + Vector2(13, -18), o + Vector2(13, 17)], c)
				_line([o + Vector2(-20, 17), o + Vector2(20, 17)], c)
				draw_circle(o + Vector2(7, 0), 2.6, c, true, -1.0, true)
