class_name MiniPuzzle
extends RefCounted
## Sáu câu đố trong cái tủ gầm cầu thang (tối 6 trở đi). Khác trò chơi nhỏ: không có giờ, không thua, phải nghĩ mới ra.
## Bỏ dở thì lần sau vào vẫn còn nguyên. Mỗi lần bấm Gợi ý nói rõ thêm một bậc.

const GUIDE := {
	"so": "Đèn chào mấy lần.  Người trước mất mấy hôm.  Con số giữa trên kính.  Trước em có mấy người.",
	"ghep": "Chín mảnh ảnh xé. Chạm hai mảnh để đổi chỗ, chạm một mảnh hai lần để xoay.",
	"cau_dao": "Gạt một cái thì mấy cái bên cạnh cũng đổi theo. Bật đủ chín cái.",
	"thu_tu": "Ai vào phòng này trước, ai vào sau? Chạm hai người để đổi chỗ.",
	"mat_ma": "Bên kia tường gõ từng cặp: mấy cái, nghỉ, rồi mấy cái nữa. Mỗi cặp là một chữ.",
	"khoa": "Bốn số khác nhau, từ 1 tới 6. Không có manh mối. Thử, rồi nghe ổ khóa trả lời."}
const HINTS := {
	"so": ["Sổ tay còn giữ từng tờ giấy của T. Ba trong bốn số nằm ở đó.", "Tờ một, vệt chữ trên kính, tờ năm. Số còn lại do chị nhà bên nói lúc đưa tờ thứ năm.", "Chị nói: “Người trước em mất tám hôm.” Vậy là 2, 8, số giữa của 2 – 1 – 2, rồi số người từng ở."],
	"ghep": ["Mảnh có hai cạnh viền giấy là mảnh góc. Xếp bốn góc trước.", "Chữ đỏ nằm ở hàng trên cùng và hàng dưới cùng.", ""],
	"thu_tu": ["Chị vào sau Cây, mà Đàn lại đứng ngay trước Chị. Vậy Cây, Đàn, Chị theo thứ tự đó.", "Nồi vào trước Cây, không liền nhau. Nên giữa Nồi và Cây phải có người.", "Nồi không phải người đầu. Vậy đứng đầu chỉ có thể là Đèn, và Cây cách Đèn đúng hai người."],
	"mat_ma": ["Mười lần gõ thì có hai con số. Bảng chữ cũng có hai chiều.", "Số đầu đếm hàng từ trên xuống, số sau đếm cột từ trái sang.", ""]}
const CODE: Array[int] = [2, 8, 1, 9]
const NAMES: Array[String] = ["Đèn", "Nồi", "Dép", "Cây", "Đàn", "Chị"]   ## đúng thứ tự vào ở
const GRID := "ABCDEGHIKLMNOPQRSTUVXY"
const WORD := "TATCALAT"
const SHOWN := "TẤTCẢLÀT"
const GAPS: Array[int] = [3, 5, 7]   ## chỗ ngắt từ
const TRIES := 8

var m: MiniGame
var memo := {}             ## trò -> trạng thái đang dở
var s: Dictionary = {}
var told := 0
var shake := 0.0
var _photo: Texture2D


func _init(host: MiniGame) -> void: m = host


static func clues() -> Array:   ## [câu, đúng hay không với một thứ tự (người -> chỗ)]
	return [["Đàn vào ngay trước Chị.", func(p: Array) -> bool: return p[5] == p[4] + 1],
		["Giữa Cây và Đèn có đúng hai người.", func(p: Array) -> bool: return absi(p[3] - p[0]) == 3],
		["Nồi vào trước Cây, nhưng không liền nhau.", func(p: Array) -> bool: return p[1] < p[3] - 1],
		["Nồi không phải người đầu tiên.", func(p: Array) -> bool: return p[1] > 0],
		["Chị vào sau Cây.", func(p: Array) -> bool: return p[5] > p[3]]]


func setup() -> void:
	shake = 0.0
	if memo.has(m.kind):
		s = memo[m.kind]
		told = s.told
		s.wait = 0.0
		return
	told = 0
	s = {"told": 0, "wait": 0.0}
	match m.kind:
		"so": s.v = [0, 0, 0, 0]
		"ghep":
			s.v = range(9)
			while range(9).filter(func(i: int) -> bool: return s.v[i] == i).size() > 1: s.v.shuffle()
			s.r = []
			for i in 9: s.r.append(randi() % 4)
			s.pick = -1
			s.spun = false
		"cau_dao":
			s.need = [false, false, false, false, false, false, false, false, false]
			var order := range(9)
			order.shuffle()
			for i in 5: s.need[order[i]] = true
			s.show = -1
		"thu_tu":
			s.v = [5, 3, 0, 4, 2, 1]
			s.pick = -1
		"mat_ma":
			s.n = 0
			s.from = m._t
			s.wrong = -1
		"khoa": _new_lock()
	memo[m.kind] = s


func _new_lock() -> void:
	var d := [1, 2, 3, 4, 5, 6]
	d.shuffle()
	s.code = d.slice(0, 4)
	s.v = [1, 2, 3, 4]
	s.log = []


## Nói thêm một bậc; hết câu thì chỉ thẳng một bước.
func hint() -> void:
	if not m._on: return
	Foley.play("giay", 0.6)
	var list: Array = HINTS.get(m.kind, [])
	told += 1
	s.told = told
	var line: String = list[mini(told, list.size()) - 1] if not list.is_empty() else ""
	match m.kind:
		"ghep":
			if told >= 3:
				for i in 9:
					if s.v[i] == i and s.r[i] == 0: continue
					var j: int = s.v.find(i)
					_swap(i, j)
					s.r[i] = 0
					line = "An nhận ra mảnh này. Đặt đúng chỗ rồi."
					break
				_check_photo()
		"cau_dao":
			if told == 1: line = "Gạt một cái hai lần thì như chưa gạt. Nên mỗi cái chỉ cần gạt nhiều nhất một lần."
			else:
				s.show = s.need.find(true)
				line = "Cái đang có viền sáng là cái phải gạt."
		"mat_ma":
			if told >= 3: line = "Lần này là hàng %d, cột %d." % _pair(s.n)
		"khoa":
			var i := mini(told - 1, 3)
			line = "An áp tai vào cửa tủ. Ổ thứ %s kêu khác đi ở số %d." % [["nhất", "hai", "ba", "tư"][i], s.code[i]]
	m._guide.text = line


func _pair(i: int) -> Array:
	var k := GRID.find(WORD[i])
	@warning_ignore("integer_division")
	return [k / 5 + 1, k % 5 + 1]


func _win(text: String) -> void:
	memo.erase(m.kind)
	m._finish("good" if told == 0 else "ok", 1.4, text)


func _no(text: String) -> void:
	shake = 1.0
	m._guide.text = text
	Foley.hit("truot", 0.6, 35)


# ---------- tay ----------

func down(at: Vector2) -> void:
	match m.kind:
		"so":
			if _wheel(at, 9, 0): return
			if _go().grow(8).has_point(at):
				if s.v == CODE: _win("Tách")
				else: _no("Không nhúc nhích. Bốn câu khắc trên gỗ: đèn chào, người trước, trên kính, mấy người.")
		"khoa":
			if _wheel(at, 6, 1): return
			if _go().grow(8).has_point(at): _try()
		"ghep":
			for i in 9:
				if not _tile(i).has_point(at): continue
				Foley.play("giay", 0.6)
				if s.pick == i:
					s.r[i] = (int(s.r[i]) + 1) % 4
					s.spun = true
				elif s.pick >= 0 and not s.spun:
					_swap(s.pick, i)
					s.pick = -1
				else:   # vừa xoay xong mảnh trước thì chạm mảnh khác là cầm mảnh khác, không đổi chỗ
					s.pick = i
					s.spun = false
				_check_photo()
				return
		"cau_dao":
			for i in 9:
				if not _switch(i).grow(4).has_point(at): continue
				s.need[i] = not s.need[i]
				s.show = -1
				Foley.hit("cong_tac", 1.0, 15)
				if not s.need.has(true): _win("Sáng hết")
				return
		"thu_tu":
			for i in 6:
				if not _seat(i).grow(3).has_point(at): continue
				Foley.play("cham")
				if s.pick < 0: s.pick = i
				else:
					var q: int = s.v[i]
					s.v[i] = s.v[s.pick]
					s.v[s.pick] = q
					s.pick = -1
				return
			if _go().grow(8).has_point(at):
				var bad := broken().size()
				if bad == 0: _win("Khớp hết")
				else: _no("Còn %d dòng trên tường chưa khớp." % bad)
		"mat_ma":
			if _go().grow(8).has_point(at):
				s.from = m._t
				return
			for i in GRID.length():
				if not _letter(i).grow(2).has_point(at): continue
				if GRID[i] == WORD[s.n]:
					s.n += 1
					s.from = m._t + 0.6
					Foley.hit("bat", 0.8, 12)
					if s.n == WORD.length(): _win("Tất cả là T.")
				else:
					s.wrong = i
					s.wait = m._t + 0.5
					_no("Không phải chữ đó. Nghe lại nhé.")
					s.from = m._t + 0.9
				return


func _swap(i: int, j: int) -> void:
	var q: int = s.v[i]
	s.v[i] = s.v[j]
	s.v[j] = q
	q = s.r[i]
	s.r[i] = s.r[j]
	s.r[j] = q


func _check_photo() -> void:
	for i in 9:
		if s.v[i] != i or s.r[i] != 0: return
	s.pick = -1
	_win("Liền rồi")


func broken() -> Array:
	var seat := []
	for k in 6: seat.append(s.v.find(k))
	return clues().filter(func(c: Array) -> bool: return not c[1].call(seat))


func _wheel(at: Vector2, top: int, low: int) -> bool:
	for i in 4:
		for up in [true, false]:
			if _arrow(i, up).grow(4).has_point(at):
				s.v[i] = wrapi(int(s.v[i]) + (1 if up else -1), low, top + 1)
				Foley.hit("cong_tac", 0.5, 8)
				return true
	return false


func _try() -> void:
	var v: Array = s.v
	for i in 4:
		if v.count(v[i]) > 1:
			_no("Bốn số phải khác nhau.")
			return
	var right := 0
	var near := 0
	for i in 4:
		if v[i] == s.code[i]: right += 1
		elif s.code.has(v[i]): near += 1
	s.log.append([v.duplicate(), right, near])
	if right == 4:
		_win("Mở rồi")
		return
	Foley.hit("dat", 0.8, 20)
	m._guide.text = "%d số đúng chỗ, %d số đúng mà sai chỗ." % [right, near]
	if s.log.size() >= TRIES:
		_new_lock()
		told = 0
		s.told = 0
		_no("Ổ khóa kêu rẹt một vòng, tự đổi số. Làm lại từ đầu.")


# ---------- chạy ----------

func run(dt: float) -> void:
	shake = maxf(0.0, shake - dt * 3.0)
	if m.kind != "mat_ma": return
	for q: float in _beats():
		if m._t >= s.from + q and m._t - dt < s.from + q:
			m._thud()


## Mốc của từng tiếng gõ trong cặp hiện tại, tính từ s.from.
func _beats() -> Array[float]:
	var out: Array[float] = []
	var p := _pair(mini(s.n, WORD.length() - 1))
	var t := 0.4
	for k in int(p[0]):
		out.append(t)
		t += 0.36
	t += 0.6
	for k in int(p[1]):
		out.append(t)
		t += 0.36
	return out


# ---------- vẽ ----------

func _w() -> float: return m.pad.size.x
func _h() -> float: return m.pad.size.y
func _go() -> Rect2: return Rect2(_w() / 2.0 - 110, _h() - 76, 220, 64)


func _arrow(i: int, up: bool) -> Rect2:
	var c := _wheel_at(i)
	return Rect2(c.x - 46, c.y - 104 if up else c.y + 48, 92, 56)


func _wheel_at(i: int) -> Vector2: return Vector2(_w() * (0.17 + 0.22 * i), _h() * 0.42 if m.kind == "so" else _h() - 200)


func _tile(i: int) -> Rect2:
	var k := minf(_w(), _h()) / 3.0 - 4.0
	@warning_ignore("integer_division")
	return Rect2(_w() / 2.0 - k * 1.5 - 4 + (i % 3) * (k + 4), _h() / 2.0 - k * 1.5 - 4 + (i / 3) * (k + 4), k, k)


func _switch(i: int) -> Rect2:
	var k := minf(_w() * 0.8, _h() - 20.0) / 3.0
	@warning_ignore("integer_division")
	return Rect2(_w() / 2.0 - k * 1.5 + (i % 3) * k + 10, _h() / 2.0 - k * 1.5 + (i / 3) * k + 8, k - 20, k - 16)


func _seat(i: int) -> Rect2:
	var k := (_w() - 20.0) / 6.0
	return Rect2(10 + i * k + 4, 10, k - 8, 124)


func _letter(i: int) -> Rect2:
	var k := (_h() - 160.0) / 5.0
	var wide := minf(_w() / 5.0, 104.0)
	@warning_ignore("integer_division")
	return Rect2(_w() / 2.0 - wide * 2.5 + (i % 5) * wide + 4, 70 + (i / 5) * k + 3, wide - 8, k - 6)


func _button(r: Rect2, t: String) -> void:
	m.late._box(r, UiKit.AMBER, 14)
	m._text(t, Vector2(r.position.x, r.get_center().y + 10), r.size.x, 28, UiKit.INK)


func paint(w: float, h: float) -> void:
	var dx := sin(shake * 26.0) * 9.0 * shake
	match m.kind:
		"so":
			_paint_wheels(dx)
			_button(_go(), "Mở")
		"khoa": _paint_lock(w, dx)
		"ghep": _paint_photo()
		"cau_dao": _paint_switches()
		"thu_tu": _paint_order(w, dx)
		"mat_ma": _paint_code(w, h)


func _paint_wheels(dx: float) -> void:
	for i in 4:
		var c := _wheel_at(i) + Vector2(dx, 0)
		m.late._box(Rect2(c - Vector2(46, 44), Vector2(92, 88)), Color("d8c9a4"), 10)
		m._text(str(s.v[i]), Vector2(c.x - 46, c.y + 22), 92, 60, UiKit.INK)
		for up in [true, false]:
			var r := _arrow(i, up)
			var o := r.get_center()
			var y := -1.0 if up else 1.0
			m.late._box(r, Color("35525b"), 12)
			m.pad.draw_colored_polygon(PackedVector2Array([o + Vector2(-16, -y * 9), o + Vector2(16, -y * 9), o + Vector2(0, y * 11)]), UiKit.CREAM)


func _paint_lock(w: float, dx: float) -> void:
	_paint_wheels(dx)
	_button(_go(), "Thử")
	var top := 8.0
	var step := (_h() - 316.0) / 4.0
	if s.log.is_empty(): m._text("Còn %d lần thử" % TRIES, Vector2(0, top + step * 1.5), w, 26, UiKit.DIM)
	for i in s.log.size():
		var q: Array = s.log[i]
		@warning_ignore("integer_division")
		var x: float = 8.0 + (i / 4) * w / 2.0
		var y: float = top + (i % 4) * step
		m.late._box(Rect2(x, y, w / 2.0 - 16, step - 5), Color("2b444c"), 8)
		m._text("%d %d %d %d" % q[0], Vector2(x, y + step * 0.5 + 6), w * 0.19, 25, UiKit.CREAM)
		m._text("%d đúng, %d lệch" % [q[1], q[2]], Vector2(x + w * 0.19, y + step * 0.5 + 5), w * 0.31 - 20, 21, UiKit.AMBER)


func _paint_photo() -> void:
	if _photo == null: _photo = load("res://assets/puzzle/anh_xe.png")
	for i in 9:
		var r := _tile(i)
		var k: int = s.v[i]
		m.pad.draw_set_transform(r.get_center(), int(s.r[i]) * PI / 2.0)
		@warning_ignore("integer_division")
		m.pad.draw_texture_rect_region(_photo, Rect2(-r.size / 2.0, r.size), Rect2((k % 3) * 200, (k / 3) * 200, 200, 200))
		m.pad.draw_set_transform(Vector2.ZERO)
		if s.pick == i: m.pad.draw_rect(r.grow(-3), UiKit.AMBER, false, 7.0)


## Cái i đang bật khi số lần còn phải gạt trong vùng của nó là chẵn.
func lit(i: int) -> bool:
	var n := 0
	for j in 9:
		@warning_ignore("integer_division")
		if s.need[j] and absi(i % 3 - j % 3) + absi(i / 3 - j / 3) <= 1: n += 1
	return n % 2 == 0


func _paint_switches() -> void:
	for i in 9:
		var r := _switch(i)
		var on := lit(i)
		m.late._box(r, Color("e9dcc0") if on else Color("3a4a4e"), 14)
		if on: m.late._box(r.grow(-8), Color("ffd27d"), 10)
		var o := r.get_center()
		m.late._box(Rect2(o - Vector2(20, 38), Vector2(40, 76)), Color("5b4a3c"), 10)
		m.late._box(Rect2(o + Vector2(-15, -33 if on else 1), Vector2(30, 32)), UiKit.CREAM if on else Color("8f9a98"), 7)
		if s.show == i: m.pad.draw_rect(r.grow(3), Color("fff3cf"), false, 6.0)


func _paint_order(w: float, dx: float) -> void:
	for i in 6:
		var r := _seat(i)
		r.position.x += dx
		var on: bool = s.pick == i
		m.late._box(r, UiKit.AMBER if on else Color("e9dcc0"), 12)
		var k: int = s.v[i]
		_who(k, r.position + Vector2(r.size.x / 2.0, 48))
		m._text(NAMES[k], Vector2(r.position.x, r.end.y - 14), r.size.x, 24, UiKit.INK)
	m._text("vào trước", Vector2(10, 162), 130, 20, UiKit.DIM)
	m._text("vào sau", Vector2(w - 130, 162), 120, 20, UiKit.DIM)
	m.late._line(Vector2(146, 156), Vector2(w - 136, 156), UiKit.DIM, 3)
	var list := clues()
	var step := (_h() - 88.0 - 176.0) / list.size()
	for i in list.size():
		m.pad.draw_string(UiKit.BOLD, Vector2(22, 176 + step * (i + 0.65)), list[i][0], HORIZONTAL_ALIGNMENT_LEFT, w - 40, 24, UiKit.CREAM)
	_button(_go(), "Chốt")


func _who(k: int, o: Vector2) -> void:
	match k:
		0:
			m.late._dot(o + Vector2(0, -6), 20, Color("e8b04a"))
			m.late._box(Rect2(o + Vector2(-9, 12), Vector2(18, 14)), Color("6a5646"), 3)
		1:
			m.late._box(Rect2(o + Vector2(-24, -10), Vector2(48, 32)), Color("4b4347"), 8)
			m.late._line(o + Vector2(-34, -2), o + Vector2(34, -2), Color("4b4347"), 6)
		2:
			for x: float in [-14.0, 14.0]:
				m._blob(o + Vector2(x, 2), 11, 24, Color("3f7f86"))
				m.late._line(o + Vector2(x - 9, -4), o + Vector2(x + 9, -4), Color("e9dcc0"), 4)
		3:
			m._blob(o + Vector2(0, -8), 16, 20, Color("5f8a58"))
			m.late._box(Rect2(o + Vector2(-16, 8), Vector2(32, 20)), Color("b9694a"), 4)
		4:
			m._blob(o + Vector2(-6, 12), 20, 16, Color("a8663f"))
			m.late._line(o + Vector2(0, 6), o + Vector2(22, -28), Color("5b4a3c"), 7)
			m.late._dot(o + Vector2(-6, 12), 6, Color("3a2415"))
		_:
			m.late._dot(o + Vector2(0, -8), 22, Color("3a2b26"))
			m._blob(o + Vector2(0, -3), 15, 17, Color("e3b48e"))
			m._blob(o + Vector2(0, 24), 24, 9, Color("8f5f6a"))


func _paint_code(w: float, h: float) -> void:
	var step := 44.0
	var x := w / 2.0 - (WORD.length() + GAPS.size() * 0.5) * step / 2.0
	for i in WORD.length():
		if i in GAPS: x += step * 0.5
		m.late._line(Vector2(x + 5, 56), Vector2(x + step - 5, 56), UiKit.AMBER if i == s.n else UiKit.DIM, 5)
		if i < s.n: m._text(SHOWN[i], Vector2(x, 46), step, 36, UiKit.CREAM)
		x += step
	for i in GRID.length():
		var r := _letter(i)
		m.late._box(r, Color("8a4b40") if s.wrong == i and m._t < s.wait else Color("35525b"), 10)
		m._text(GRID[i], Vector2(r.position.x, r.get_center().y + 12), r.size.x, 32, UiKit.CREAM)
	var go := _go()
	_button(go, "Nghe lại")
	var ago := 9.0
	for q: float in _beats():
		if m._t >= s.from + q: ago = m._t - s.from - q
	for side: float in [-1.0, 1.0]:   # tường rung theo tiếng gõ, để không nghe được vẫn đếm được
		var c := Vector2(w / 2.0 + side * 190.0, h - 44)
		var hit := clampf(1.0 - ago * 4.0, 0.0, 1.0)
		m.pad.draw_arc(c, 14.0 + 22.0 * (1.0 - hit), 0, TAU, 30, Color(UiKit.AMBER, 0.15 + 0.85 * hit), 4.0 + 5.0 * hit, true)
