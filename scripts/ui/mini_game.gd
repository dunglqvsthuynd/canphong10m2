class_name MiniGame
extends Control
## Trò chơi nhỏ 10-20 giây, chơi bằng một ngón tay. Không có thua: "bad" chỉ đổi câu kể (và nấu cháy thì chưa xong nhiệm vụ).
## await play(kind, việc) -> "good" | "ok" | "bad" | "skip" (làm nhanh) | "quit" (thôi, không mất sức)

signal ended(how: String)

const GUIDE := {
	"stove": "Giữ tay để tăng lửa, thả ra để giảm. Giữ kim trong vùng vàng.",
	"slice": "Chạm lúc dao ngang vạch để cắt.",
	"unpack": "Nhớ bóng của từng món rồi kéo nó về đúng chỗ.",
	"rain": "Chọn một giọt. Giọt đứng lại thì chạm cho nó chạy tiếp.",
	"lights": "Nhìn thứ tự đèn sáng, rồi chạm lại đúng thứ tự.",
	"pour": "Giữ để rót, thả ra khi nước tới vạch.",
	"knock": "Gõ đúng nhịp đã thấy trên kính. Nghỉ một chút giữa các nhóm."}
const CODE: Array[int] = [2, 1, 2]
const THINGS: Array[String] = ["sách", "bát", "đèn", "chảo"]

var kind := ""
var pad: Control
var _panel: PanelContainer
var _title: Label
var _guide: Label
var _skip: Button
var _later: Button
var riddle := MiniPuzzle.new(self)   ## câu đố của cái tủ gầm cầu thang
var lv := 0           ## mức khó 0..4 của lượt này
static var force_lv := -1   ## bài kiểm tra ép một mức
var late := MiniLate.new(self)   ## các trò của tối 6-15
var _steps: Array = []
var _on := false      ## đang nhận tay
var _t := 0.0
var _hold := false
var _said := ""       ## chữ lớn giữa khung lúc xong
var _knock: AudioStreamPlayer
# mỗi trò dùng vài biến trong số này
var a := 0.0
var b := 0.0
var c := 0.0
var marks: Array = []
var things: Array = []
var pick := -1
var n := 0
var miss := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	_panel = PanelContainer.new()
	_panel.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_panel.grow_vertical = GROW_DIRECTION_BEGIN
	add_child(_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_panel.add_child(v)
	_title = UiKit.label("", 0, UiKit.CREAM)
	_title.add_theme_font_override("font", UiKit.BOLD)
	v.add_child(_title)
	_guide = UiKit.label("", -6, UiKit.SAGE)
	v.add_child(_guide)
	pad = Control.new()
	pad.size_flags_vertical = SIZE_EXPAND_FILL
	pad.custom_minimum_size.y = 290
	pad.clip_contents = true
	pad.draw.connect(_paint)
	pad.gui_input.connect(_touch)
	v.add_child(pad)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	_later = UiKit.button("Để lát nữa", leave)
	h.add_child(_later)
	_skip = UiKit.button("Làm nhanh", func() -> void:
		if MiniPuzzle.GUIDE.has(kind): riddle.hint()
		else: _finish("skip", 0.0))
	h.add_child(_skip)
	_knock = AudioStreamPlayer.new()
	_knock.stream = load("res://assets/audio/go_cua.wav")
	add_child(_knock)
	hide()


## Ra khỏi game lúc đang giữ tay thì coi như đã thả.
func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]: _hold = false


static func kind_of(act: Dictionary) -> String:
	var k: String = act.get("mini", "")
	if k == "window": return "rain" if DayDirector.info().get("weather", "") == "rain" else "lights"
	return k


## Càng về cuối càng khó; làm tốt một trò thì lần sau nó khó thêm một bậc, làm hỏng thì dễ lại một bậc.
static func level(k: String) -> int:
	if force_lv >= 0: return force_lv
	if not Settings.harder or k == "knock": return 0
	var d := int(GameState.s.day)
	return clampi((1 if d <= 3 else (2 if d <= 7 else 3)) + GameState.num("flags.gioi_" + k), 0, 4)


## act cần "label"; "story": chơi giữa câu chuyện nên không để lát nữa được, chỉ có làm nhanh.
func play(k: String, act: Dictionary) -> String:
	kind = k
	lv = level(k)
	_steps = act.get("steps", [])
	_title.text = act.label
	_guide.text = act.get("guide", GUIDE.get(k, MiniLate.GUIDE.get(k, MiniPuzzle.GUIDE.get(k, ""))))
	_skip.visible = k != "knock"
	_later.visible = not act.get("story", false)
	_skip.text = "Gợi ý" if MiniPuzzle.GUIDE.has(k) else "Làm nhanh"
	_panel.add_theme_stylebox_override("panel", UiKit.panel_box())
	var ins := UiKit.insets(get_viewport())
	_panel.offset_left = 24
	_panel.offset_right = -24
	_panel.offset_bottom = -ins.y
	_panel.offset_top = -ins.y - maxf(780.0 if MiniPuzzle.GUIDE.has(k) else 600.0, UiKit.deck_height(get_viewport()))
	a = 0.0; b = 0.0; c = 0.0; _t = 0.0; n = 0; miss = 0; pick = -1
	marks = []; things = []
	_hold = false
	_said = ""
	show()
	_on = false
	await get_tree().process_frame
	await get_tree().process_frame
	if not visible: return "quit"  # bấm Back ngay lúc đang mở
	_setup()
	if MiniLate.GUIDE.has(kind): late.setup(act)
	elif MiniPuzzle.GUIDE.has(kind): riddle.setup()
	_on = true
	if not Motion.off(): Motion.rise(_panel)
	return await ended


func leave() -> void:
	if visible and _said == "": _finish("quit", 0.0)


func _finish(how: String, wait: float = 1.0, text: String = "") -> void:
	if not visible or _said != "": return
	_on = false
	match how:
		"good": Foley.hit("tot", 0.9, 30)
		"ok": Foley.hit("tot", 0.5, 20)
		"bad": Foley.hit("truot", 0.9, 60)
	if how in ["good", "bad"] and not MiniPuzzle.GUIDE.has(kind):
		var key := "gioi_" + kind
		GameState.s.flags[key] = clampi(int(GameState.s.flags.get(key, 0)) + (1 if how == "good" else -1), -1, 1)
	_said = text if text != "" else " "
	if wait > 0.0: await get_tree().create_timer(wait).timeout
	hide()
	ended.emit(how)


func _setup() -> void:
	var w := pad.size.x
	var h := pad.size.y
	match kind:
		"unpack":
			var slots := [0, 1, 2, 3]
			slots.shuffle()
			for i in 4:
				marks.append(Vector2(w * (0.14 + 0.24 * i), h * 0.24))
				things.append({"kind": i, "slot": slots[i], "at": Vector2(w * (0.14 + 0.24 * ((i * 3 + 1) % 4)), h * 0.78), "done": false})
			for q: Dictionary in things: q.home = q.at
		"rain": marks = [0.0, 0.0]
		"pour": c = randf_range(0.5, 0.84) if lv > 0 else 0.66
		"lights": _new_lights()
		"slice": b = 1.0


@warning_ignore("integer_division")
func _new_lights() -> void:
	marks = [0, 1, 2, 3, 4, 5]
	marks.shuffle()
	marks.resize(4 + lv / 2)
	n = 0
	_t = 0.0


# ---------- tay ----------

func _touch(e: InputEvent) -> void:
	if not _on: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		pad.accept_event()
		_hold = e.pressed
		if e.pressed: _down(e.position)
		else: _up(e.position)
	elif e is InputEventMouseMotion and _hold and MiniLate.GUIDE.has(kind): late.move(e.position)
	elif e is InputEventMouseMotion and _hold and kind == "unpack" and pick >= 0:
		things[pick].at = (e.position as Vector2).clamp(Vector2(30, 30), pad.size - Vector2(30, 30))


func _down(at: Vector2) -> void:
	match kind:
		"slice":
			marks.append(_blade())
			Foley.hit("cat_banh", 1.0, 15)
			miss += int(100.0 * absf(_blade() - 0.2 * marks.size()))
			if marks.size() == 4: _finish("good" if miss <= 9 + lv else ("ok" if miss <= 24 else "bad"), 1.1, "Xong ổ bánh")
		"unpack":
			var near := 95.0
			for i in things.size():
				if not things[i].done and at.distance_to(things[i].at) < near:
					near = at.distance_to(things[i].at)
					pick = i
			if pick >= 0: Foley.play("cham")
		"rain":
			if pick < 0:
				pick = 0 if at.x < pad.size.x / 2.0 else 1
				_t = 0.0
			elif _stuck(): c = _t  # giục đúng lúc đứng lại
			else: b = maxf(0.0, b) + 0.35  # chạm lúc đang chạy thì nhòe, chậm lại
		"lights": _lamp(at)
		"knock":
			things.append(_t)
			_thud()
		_:
			if MiniPuzzle.GUIDE.has(kind): riddle.down(at)
			else: late.down(at)


func _up(at: Vector2) -> void:
	if MiniLate.GUIDE.has(kind): late.up(at)
	if kind == "pour" and a > 0.04 and n == 0:
		n = 1
		b = 0.35  # nước còn chảy thêm một nhịp
	if kind == "unpack" and pick >= 0:
		var q: Dictionary = things[pick]
		pick = -1
		for i in 4:
			if (marks[i] as Vector2).distance_to(q.at) < 80.0:
				if i == q.slot:
					q.at = marks[i]
					q.done = true
					Foley.hit("dat", 0.9, 12)
					if things.all(func(z: Dictionary) -> bool: return z.done):
						_finish("good" if miss == 0 else ("ok" if miss <= 2 else "bad"), 0.9, "Gọn rồi")
				else:
					miss += 1
					c = _t
					q.at = q.home
					Foley.hit("truot", 0.5, 25)
				return


func _lamp(at: Vector2) -> void:
	if _t < _shown(): return
	for i in 6:
		if _pane(i).grow(6).has_point(at):
			pick = i
			c = _t
			if i == marks[n]:
				n += 1
				Foley.hit("bat", 0.8, 10)
				if n == marks.size(): _finish("good" if miss == 0 else "ok", 0.9, "Đúng rồi")
			else:
				miss += 1
				Foley.hit("truot", 0.5, 25)
				if miss >= 2: _finish("bad", 0.9, "Quên mất rồi")
				else:
					_guide.text = "Nhầm một nhà. Nhìn lại lần nữa nhé."
					n = 0
					_t = -0.7
			return


func _thud() -> void:
	c = _t
	Foley.buzz(18)
	if Settings.sound <= 0.0: return
	_knock.volume_linear = minf(1.0, Settings.sound * 1.4)
	_knock.play()
	var stamp := _t
	await get_tree().create_timer(0.2).timeout
	if c == stamp: _knock.stop()


# ---------- chạy ----------

func _process(delta: float) -> void:
	if not visible: return
	delta = minf(delta, 0.05)  # máy giật thì trò chơi chậm lại, không cháy oan
	_t += delta
	if _on: _run(delta)
	pad.queue_redraw()


func _run(dt: float) -> void:
	match kind:
		"stove":
			a = clampf(a + (0.55 if _hold else -0.42) * dt, 0.0, 1.0)
			var z := _zone()
			Foley.hold("soi", 0.15 + a * 0.75)
			Foley.hold("xeo", clampf((a - z) * 4.0, 0.0, 1.0))
			if a > z + _half():
				c += dt * 0.3
				b += dt / 9.0
			elif a >= z - _half(): b += dt / 6.5
			else: b += dt / 30.0
			if c >= 1.0: _finish("bad", 1.1, "Khét rồi")
			elif b >= 1.0: _finish("good" if c < 0.12 else ("ok" if c < 0.6 else "bad"), 1.1, "Chín rồi" if c < 0.6 else "Hơi khét")
		"rain":
			if pick < 0: return
			b = maxf(0.0, b - dt)
			if not _stuck() and b <= 0.0: marks[pick] += dt * 0.2
			marks[1 - pick] += dt * (0.125 + 0.007 * lv + 0.05 * sin(_t * 1.7))
			if marks[0] >= 1.0 or marks[1] >= 1.0:
				var d: float = marks[pick] - marks[1 - pick]
				_finish("good" if d > 0.06 else ("ok" if d > -0.06 else "bad"), 1.1, "Về trước" if d > 0.06 else ("Nhập làm một" if d > -0.06 else "Về sau"))
		"pour":
			if _hold and n == 0 or n == 1: Foley.hold("rot", 0.9)
			if _hold and n == 0: a += dt * (0.27 + 0.05 * lv)
			elif n == 1:
				a += dt * 0.12
				b -= dt
				if b <= 0.0: _finish("good" if absf(a - c) < _near() else ("ok" if absf(a - c) < 0.16 else "bad"), 1.0, "Vừa đủ" if absf(a - c) < _near() else ("Tạm được" if absf(a - c) < 0.16 else ("Hơi ít" if a < c else "Nhiều quá")))
			if a >= 1.0: _finish("bad", 1.0, "Tràn rồi")
		"knock":
			if things.is_empty() or _t - float(things[-1]) < 1.5: return
			if groups(things) == CODE:
				_finish("good", 0.8, "…")
				return
			things = []
			n += 1
			_guide.text = "Không ai trả lời. Hình như chưa đúng nhịp." if n < 3 else "Hai cái, nghỉ. Một cái, nghỉ. Hai cái."
			if n >= 4:
				_skip.text = "Gõ hộ An"
				_skip.show()
		_:
			if MiniPuzzle.GUIDE.has(kind): riddle.run(dt)
			else: late.run(dt)


## Các lần gõ thành nhóm: cách nhau quá xa so với nhịp nhanh nhất thì sang nhóm mới.
static func groups(times: Array) -> Array[int]:
	var out: Array[int] = [1]
	var fast := 9.0
	for i in range(1, times.size()): fast = minf(fast, times[i] - times[i - 1])
	for i in range(1, times.size()):
		if times[i] - times[i - 1] > maxf(0.42, fast * 1.7): out.append(1)
		else: out[-1] += 1
	return out


func _zone() -> float: return 0.6 + (0.12 + 0.015 * lv) * sin(_t * (0.9 + 0.17 * lv))
func _half() -> float: return 0.13 - 0.013 * lv     ## nửa bề rộng vùng lửa vừa
func _near() -> float: return 0.06 - 0.005 * lv     ## sai số khi rót
func _blade() -> float: return 0.5 - 0.46 * cos(_t * (1.5 + 0.12 * lv))
## Từ mức 1, bóng trên kệ chỉ hiện lúc đầu và một thoáng sau mỗi lần đặt nhầm.
func _ghosts() -> bool: return lv == 0 or _t < 3.6 - 0.4 * lv or (miss > 0 and _t - c < 1.2)
func _beat() -> float: return 0.62 - 0.04 * lv
func _stuck() -> bool: return fmod(_t, 1.5) > 0.9 and _t - c > 0.62
func _shown() -> float: return 0.6 + marks.size() * _beat()


func _pane(i: int) -> Rect2:
	var w := pad.size.x / 3.0
	var h := pad.size.y / 2.0
	@warning_ignore("integer_division")
	return Rect2(w * (i % 3) + w * 0.18, h * (i / 3) + h * 0.12, w * 0.64, h * 0.74)


# ---------- vẽ ----------

func _paint() -> void:
	var w := pad.size.x
	var h := pad.size.y
	pad.draw_style_box(UiKit.box(Color(0.03, 0.08, 0.1, 0.45), 16, 0), Rect2(0, 0, w, h))
	match kind:
		"stove": _paint_stove(w, h)
		"slice": _paint_slice(w, h)
		"unpack": _paint_unpack(w, h)
		"rain": _paint_rain(w, h)
		"lights": _paint_lights()
		"pour": _paint_pour(w, h)
		"knock": _paint_knock(w, h)
		_:
			if _on or _said != "":
				if MiniPuzzle.GUIDE.has(kind): riddle.paint(w, h)
				else: late.paint(w, h)
	if _said.strip_edges() != "":
		pad.draw_style_box(UiKit.box(Color(0.05, 0.12, 0.14, 0.85), 14, 0), Rect2(w * 0.2, h * 0.38, w * 0.6, 74))
		_text(_said, Vector2(0, h * 0.38 + 49), w, 34, UiKit.AMBER)


func _text(t: String, at: Vector2, w: float, fs: int, col: Color) -> void:
	pad.draw_string(UiKit.BOLD, at, t, HORIZONTAL_ALIGNMENT_CENTER, w, fs, col)


func _blob(at: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 28: pts.append(at + Vector2(cos(TAU * i / 28.0) * rx, sin(TAU * i / 28.0) * ry))
	pad.draw_colored_polygon(pts, col)


func _paint_stove(w: float, h: float) -> void:
	var o := Vector2(w * 0.38, h * 0.62)
	_blob(o + Vector2(0, 74), 128, 20, Color("22343a"))
	_blob(o + Vector2(0, 72), 104, 14, Color("5a3b34").lerp(Color("ff8a4a"), a))
	pad.draw_style_box(UiKit.box(Color("8a9a9e"), 26, 0), Rect2(o.x - 104, o.y - 42, 208, 110))
	for s: float in [-1.0, 1.0]: pad.draw_line(o + Vector2(s * 104, -8), o + Vector2(s * 138, -14), Color("4c5a5e"), 14.0, true)
	_blob(o + Vector2(0, -42), 104, 24, Color("6d7c80"))
	var soup := Color("e8c27a").lerp(Color("4a3626"), clampf(c * 1.1, 0.0, 1.0))
	_blob(o + Vector2(0, -40), 94, 19, soup)
	for i in 3:  # đồ ăn vào nồi theo từng bước
		if b > 0.12 + i * 0.27: _blob(o + Vector2(-46 + i * 46, -40 + sin(_t * 3.0 + i) * 3.0 * a), 16, 6, [Color("fff3d6"), Color("8fb06a"), Color("f0a65a")][i].darkened(c * 0.6))
	for i in int(a * 9.0):
		var q := fmod(_t * (0.8 + a) + i * 0.37, 1.0)
		_blob(o + Vector2(sin(i * 2.4) * 78.0, -40 - q * 8.0), 6.0 * (1.0 - q) + 2.0, 3.5, Color(1, 1, 1, 0.55 * (1.0 - q)))
	var smoke := Color(0.92, 0.95, 0.93).lerp(Color(0.18, 0.16, 0.16), clampf(c * 1.4, 0.0, 1.0))
	for i in 4:
		var q := fmod(_t * 0.4 + i * 0.25, 1.0)
		pad.draw_circle(o + Vector2(-48 + i * 32 + sin(_t + i) * 8, -66 - q * 84), 9.0 + q * 13.0, Color(smoke, (0.08 + 0.3 * a) * (1.0 - q)), true, -1.0, true)
	var g := Rect2(w - 104, 26, 34, h - 74)   # thước lửa
	pad.draw_style_box(UiKit.box(Color("47616a"), 17, 0), g)
	var z := _zone()
	pad.draw_style_box(UiKit.box(UiKit.AMBER, 10, 0), Rect2(g.position.x + 4, g.end.y - g.size.y * (z + _half()), 26, g.size.y * _half() * 2.0))
	var y := g.end.y - g.size.y * a
	pad.draw_colored_polygon(PackedVector2Array([Vector2(g.end.x + 26, y - 14), Vector2(g.end.x + 26, y + 14), Vector2(g.end.x + 2, y)]), UiKit.CREAM)
	pad.draw_line(Vector2(g.position.x, y), Vector2(g.end.x, y), UiKit.CREAM, 5.0)
	pad.draw_style_box(UiKit.box(Color("47616a"), 7, 0), Rect2(24, h - 28, w - 48, 14))
	pad.draw_style_box(UiKit.box(UiKit.SAGE, 7, 0), Rect2(24, h - 28, maxf(14.0, (w - 48) * minf(b, 1.0)), 14))
	if not _steps.is_empty(): _text(str(_steps[mini(int(b * _steps.size()), _steps.size() - 1)]), Vector2(0, 38), w - 110, 26, UiKit.CREAM)


func _paint_slice(w: float, h: float) -> void:
	var r := Rect2(w * 0.1, h * 0.34, w * 0.8, h * 0.36)
	pad.draw_style_box(UiKit.box(Color("7b5a3c"), 14, 0), Rect2(w * 0.04, h * 0.62, w * 0.92, h * 0.16))
	pad.draw_style_box(UiKit.box(Color("c98d4e"), 48, 0), r)
	pad.draw_style_box(UiKit.box(Color("e0ac6c"), 36, 0), r.grow_individual(-14, -10, -14, -34))
	for i in range(1, 5):
		var x := r.position.x + r.size.x * 0.2 * i
		for k in 6: pad.draw_line(Vector2(x, r.position.y - 20 + k * 27), Vector2(x, r.position.y - 8 + k * 27), Color(UiKit.CREAM, 0.95 if i == marks.size() + 1 else 0.35), 4.0)
	for m: float in marks: pad.draw_line(Vector2(r.position.x + r.size.x * m, r.position.y + 2), Vector2(r.position.x + r.size.x * m, r.end.y - 2), Color("5a3a22"), 7.0)
	if marks.size() < 4:
		var x := r.position.x + r.size.x * _blade()
		pad.draw_colored_polygon(PackedVector2Array([Vector2(x - 5, r.position.y - 14), Vector2(x + 5, r.position.y - 14), Vector2(x + 5, h * 0.1), Vector2(x - 26, h * 0.1)]), Color("d9e2e2"))
		pad.draw_style_box(UiKit.box(Color("3c4a4e"), 8, 0), Rect2(x - 26, 4, 32, h * 0.1))


func _thing(k: int, at: Vector2, ghost: bool) -> void:
	var q := func(col: Color) -> Color: return Color(UiKit.CREAM, 0.16) if ghost else col
	match k:
		0:
			pad.draw_style_box(UiKit.box(q.call(Color("a5574a")), 6, 0), Rect2(at - Vector2(30, 38), Vector2(60, 76)))
			if not ghost: pad.draw_rect(Rect2(at + Vector2(-20, -24), Vector2(40, 8)), Color("ead9b8"))
		1:
			var pts := PackedVector2Array()
			for i in 15: pts.append(at + Vector2(-cos(PI * i / 14.0) * 42, -16 + sin(PI * i / 14.0) * 40))
			pad.draw_colored_polygon(pts, q.call(Color("8fb3bd")))
			if not ghost: _blob(at + Vector2(0, -16), 42, 9, Color("c9dde0"))
		2:
			pad.draw_colored_polygon(PackedVector2Array([at + Vector2(-18, -38), at + Vector2(18, -38), at + Vector2(34, 2), at + Vector2(-34, 2)]), q.call(UiKit.AMBER))
			pad.draw_rect(Rect2(at + Vector2(-4, 2), Vector2(8, 28)), q.call(Color("6a5646")))
			pad.draw_rect(Rect2(at + Vector2(-20, 28), Vector2(40, 8)), q.call(Color("6a5646")))
		3:
			pad.draw_circle(at + Vector2(-10, 6), 32, q.call(Color("4c5a5e")), true, -1.0, true)
			pad.draw_line(at + Vector2(16, -14), at + Vector2(40, -36), q.call(Color("4c5a5e")), 12.0, true)
			if not ghost: pad.draw_circle(at + Vector2(-10, 6), 23, Color("35434a"), true, -1.0, true)


func _paint_unpack(w: float, h: float) -> void:
	pad.draw_rect(Rect2(12, h * 0.24 + 44, w - 24, 12), Color("8a6644"))
	pad.draw_style_box(UiKit.box(Color("a98256"), 10, 0), Rect2(16, h * 0.62, w - 32, h * 0.34))
	pad.draw_rect(Rect2(16, h * 0.62, w - 32, 12), Color("8a6644"))
	for q: Dictionary in things:
		if _ghosts(): _thing(q.kind, marks[q.slot], true)
		else: _text("?", marks[q.slot] + Vector2(-40, 18), 80, 44, Color(UiKit.CREAM, 0.22))
	for i in things.size():
		if i != pick: _thing(things[i].kind, things[i].at, false)
	if pick >= 0: _thing(things[pick].kind, things[pick].at + Vector2(0, -8), false)


func _paint_rain(w: float, h: float) -> void:
	for i in 16:
		var q := fmod(_t * (0.5 + 0.05 * (i % 4)) + i * 0.173, 1.0)
		pad.draw_line(Vector2(fmod(i * 97.0, w), q * h), Vector2(fmod(i * 97.0, w) - 5, q * h + 24), Color(0.75, 0.86, 0.92, 0.16), 2.0)
	pad.draw_line(Vector2(20, h - 24), Vector2(w - 20, h - 24), Color(UiKit.CREAM, 0.5), 3.0)
	for i in marks.size():
		var x := w * (0.3 + 0.4 * i)
		var y := 34.0 + (h - 66.0) * minf(1.0, marks[i])
		var mine := i == pick
		var col := UiKit.AMBER if mine else Color("bcd6e2")
		pad.draw_line(Vector2(x, 20), Vector2(x + sin(y * 0.05) * 5.0, y), Color(col, 0.3), 9.0, true)
		var r := 21.0 + (3.0 * sin(_t * 14.0) if mine and _on and _stuck() else 0.0)
		pad.draw_colored_polygon(PackedVector2Array([Vector2(x - r * 0.8, y - 7), Vector2(x, y - r * 1.9), Vector2(x + r * 0.8, y - 7)]), col)
		pad.draw_circle(Vector2(x, y), r, col, true, -1.0, true)
		pad.draw_circle(Vector2(x - 7, y - 5), 5, Color(1, 1, 1, 0.7), true, -1.0, true)
		if mine and _on and _stuck(): _text("chạm!", Vector2(x + 30, y + 10), 110, 26, UiKit.CREAM)


func _paint_lights() -> void:
	var step := int(floorf((_t - 0.6) / _beat())) if _t >= 0.6 else -1
	for i in 6:
		var lit := false
		if _t < _shown(): lit = step >= 0 and step < marks.size() and marks[step] == i and fmod(_t - 0.6, _beat()) < _beat() * 0.74
		else: lit = marks.slice(0, n).has(i) or (pick == i and _t - c < 0.25 and _t >= c)
		var r := _pane(i)
		pad.draw_style_box(UiKit.box(Color("5b4a3c"), 8, 0), r.grow(7))
		pad.draw_style_box(UiKit.box(Color("ffd27d") if lit else Color("1f323b"), 4, 0), r)
		pad.draw_line(r.position + Vector2(r.size.x / 2, 0), r.position + Vector2(r.size.x / 2, r.size.y), Color("5b4a3c"), 5.0)
		pad.draw_line(r.position + Vector2(0, r.size.y / 2), r.position + Vector2(r.size.x, r.size.y / 2), Color("5b4a3c"), 5.0)


func _paint_pour(w: float, h: float) -> void:
	var r := Rect2(w * 0.36, h * 0.4, w * 0.28, h * 0.5)
	pad.draw_style_box(UiKit.box(Color("b9694a"), 12, 0), r)
	pad.draw_rect(Rect2(r.position + Vector2(-10, -4), Vector2(r.size.x + 20, 20)), Color("cf7f5c"))
	var g := Rect2(r.end.x + 46, r.position.y, 30, r.size.y)   # ống đo
	pad.draw_style_box(UiKit.box(Color("47616a"), 10, 0), g)
	var f := g.size.y * minf(a, 1.0)
	pad.draw_style_box(UiKit.box(Color("7fb6cf"), 10, 0), Rect2(g.position.x, g.end.y - f, 30, f))
	var y := g.end.y - g.size.y * c
	pad.draw_rect(Rect2(g.position.x - 12, y - g.size.y * _near(), 54, g.size.y * _near() * 2.0), Color(UiKit.AMBER, 0.55))
	_blob(Vector2(r.get_center().x, r.position.y - 34), 38, 40, Color("6f9a68"))
	for i in 6: pad.draw_line(Vector2(r.get_center().x - 25 + i * 10, r.position.y - 50 + (i % 3) * 14), Vector2(r.get_center().x - 27 + i * 10, r.position.y - 60 + (i % 3) * 14), Color("e9efd2"), 2.5)
	var run := (_hold and n == 0 and _on) or n == 1 and _said == ""
	var s := Vector2(w * 0.2, h * 0.16)
	pad.draw_set_transform(s, 0.5 if run else 0.0)
	pad.draw_style_box(UiKit.box(Color("8fb3bd"), 14, 0), Rect2(-54, -26, 84, 66))
	pad.draw_line(Vector2(26, 14), Vector2(68, -14), Color("8fb3bd"), 12.0, true)
	pad.draw_set_transform(Vector2.ZERO)
	if run:
		for i in 7:
			var q := fmod(_t * 2.2 + i / 7.0, 1.0)
			pad.draw_circle(Vector2(lerpf(s.x + 68, r.position.x + 24, q), lerpf(s.y + 22, r.position.y, q * q)), 6, Color("a9d5e6"), true, -1.0, true)
	if a >= 1.0: _blob(Vector2(r.get_center().x, r.end.y + 6), r.size.x * 0.75, 12, Color("7fb6cf"))


func _paint_knock(w: float, h: float) -> void:
	for row in 5:
		for col in 6:
			pad.draw_rect(Rect2(col * w / 5.0 - (row % 2) * w / 10.0 + 3, row * h / 5.0 + 3, w / 5.0 - 6, h / 5.0 - 6), Color(1, 1, 1, 0.035))
	var o := Vector2(w / 2.0, h * 0.44)
	var hit := clampf(1.0 - (_t - c) * 4.0, 0.0, 1.0) if not things.is_empty() else 0.0
	for i in 3: pad.draw_arc(o, 50.0 + i * 30.0 + (1.0 - hit) * 26.0, 0, TAU, 40, Color(UiKit.AMBER, 0.6 * hit / (i + 1.0)), 4.0, true)
	pad.draw_style_box(UiKit.box(Color("e3b48e").darkened(0.12 * hit), 24, 0), Rect2(o - Vector2(46, 34) * (1.0 - 0.08 * hit), Vector2(92, 68) * (1.0 - 0.08 * hit)))
	for i in 4: pad.draw_line(o + Vector2(-34 + i * 22, -30), o + Vector2(-34 + i * 22, 4), Color("b98a68"), 3.0, true)
	var x := w / 2.0 - 90.0
	var g := groups(things) if not things.is_empty() else ([] as Array[int])
	for q in g:
		for k in q:
			pad.draw_circle(Vector2(x, h - 34), 9, UiKit.AMBER, true, -1.0, true)
			x += 26.0
		x += 24.0
