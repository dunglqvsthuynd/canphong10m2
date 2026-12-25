class_name MiniLate
extends RefCounted
## Các trò của tối 6-15, dùng chung khung và biến của MiniGame (m). Phần lớn chơi ngay trong câu chuyện (dữ liệu "mini" của một câu thoại).

const GUIDE := {
	"pairs": "Lật hai ô. Giống nhau thì giữ lại.",
	"catch": "Chạm vào từng món trước khi nó đi mất.",
	"photo": "Khung hình cứ nghiêng qua nghiêng lại. Chạm lúc phòng đứng thẳng. Chụp ba tấm.",
	"carry": "Chậu nghiêng bên nào thì giữ tay ở bên kia để đỡ lại.",
	"coax": "Mắt nó nhắm thì giữ tay để nhích tới. Mắt mở thì thả ra, đứng yên.",
	"count": "Nhìn các cửa sổ. Lúc rèm khép, còn mấy nhà sáng đèn?",
	"cut": "Đặt tay ở chấm tròn, kéo dao theo nét đứt.",
	"pet": "Vuốt dọc lưng Mướp, chậm thôi.",
	"split": "Kéo vạch để chia cơm thành hai phần bằng nhau, rồi chạm Chốt.",
	"tune": "Kéo núm tìm chỗ hết rè, rồi giữ yên một chút.",
	"nod": "Chạm để gật đầu lúc chấm tròn tới vòng.",
	"sun": "Kéo An theo vệt nắng.",
	"peel": "Kéo từng miếng băng keo ra, chậm thôi kẻo rách giấy.",
	"wand": "Kéo cục len chạy quanh Mướp. Gần cho nó thích, đừng để nó vồ trúng."}
const NIGHT := Color("16272f")

var m: MiniGame
var look := ""             ## kiểu đồ của trò "catch"
var finger := Vector2.ZERO
var speed := 0.0           ## tốc độ tay, điểm/giây
var _way := 0.0
var path: Array[Vector2] = []
var spot := Vector2.ZERO   ## chỗ của Mướp / của An


func _init(host: MiniGame) -> void: m = host


@warning_ignore("integer_division")
func setup(act: Dictionary) -> void:
	var w := m.pad.size.x
	var h := m.pad.size.y
	look = act.get("look", "")
	finger = Vector2(w, h) / 2.0
	speed = 0.0
	_way = 0.0
	path = []
	spot = finger
	match m.kind:
		"pairs":
			var deck := [0, 0, 1, 1, 2, 2, 3, 3] + ([4, 4, 5, 5] if m.lv >= 2 else [])
			deck.shuffle()
			for k: int in deck: m.things.append({"k": k, "up": false, "done": false})
		"catch":
			var count := 5 if look == "pen" else 6
			for i in count:
				var from := Vector2(w * 0.5, h * 0.3)
				var to := Vector2(w * randf_range(0.1, 0.9), h * 0.92)
				match look:
					"pen": to = Vector2(w * [0.06, 0.94, 0.25, 0.75, 0.5][i], h * [0.55, 0.6, 0.93, 0.93, 0.95][i])
					"paper":
						from = Vector2(-20.0, h * randf_range(0.2, 0.7))
						to = Vector2(w + 30.0, h * randf_range(0.2, 0.7))
					_:
						from = Vector2(w * (0.12 + 0.152 * i), h * 0.42)
						to = from
				m.things.append({"from": from, "to": to, "at": 0.5 + i * 0.75, "got": false})
			if look == "cloth": m.things.shuffle()
			if look == "pen": Foley.play("but_lan")
			for i in count: m.things[i].at = 0.5 + i * (0.75 - 0.06 * m.lv)
		"count":
			var order := range(9)
			order.shuffle()
			var out: int = [2, 2, 3, 3, 4][m.lv]   # bao nhiêu nhà sáng rồi lại tắt; còn lại luôn là bốn
			for i in 4 + out: m.marks.append({"pane": order[i], "on": 0.4 + i * (0.45 if m.lv < 2 else 0.4), "off": 99.0})
			for i in out: m.marks[1 + i * (3 if out == 2 else 2)].off = 4.4 - (out - 1 - i) * 0.55
			m.pick = 1 if m.lv == 0 else randi() % 4   # đáp án nằm ở ô nào
		"cut":
			for i in 14: path.append(Vector2(w * 0.32, h * (0.88 - 0.03 * i)))
			for i in 19: path.append(Vector2(w * 0.5 - cos(PI * i / 18.0) * w * 0.18, h * 0.46 - sin(PI * i / 18.0) * h * 0.3))
			for i in 14: path.append(Vector2(w * 0.68, h * (0.49 + 0.03 * i)))
		"split":
			var bump := randf_range(-1.0, 1.0)
			for i in 40:
				var x := i / 39.0
				m.marks.append(sin(PI * x) * (0.55 + 0.4 * bump * (x - 0.5)) + 0.16 * sin(x * 9.0 + bump * 3.0) * sin(PI * x) + 0.05)
			m.a = 0.2
		"tune":
			m.b = randf_range(0.3, 0.8)
			m.marks = [m.b]
			m.a = 0.05
		"nod":
			for i in 6 + m.lv / 2: m.marks.append({"at": 1.6 + i * (1.05 - 0.07 * m.lv) + (0.3 if i in [2, 5] else 0.0), "hit": false})
		"peel":
			for q: Vector2 in [Vector2(0.27, 0.2), Vector2(0.73, 0.2), Vector2(0.27, 0.8), Vector2(0.73, 0.8)]: m.things.append({"at": Vector2(w * q.x, h * q.y), "pull": 0.0, "torn": false})
		"sun": spot = Vector2(w * 0.5, h * 0.62)
		"wand": spot = Vector2(w * 0.25, h * 0.7)


# ---------- tay ----------

func down(at: Vector2) -> void:
	finger = at
	speed = 0.0
	_way = 0.0
	match m.kind:
		"pairs": _flip(at)
		"catch":
			var best := 82.0
			var got := -1
			for i in m.things.size():
				if m.things[i].got or not _alive(i): continue
				var d := at.distance_to(_where(i))
				if d < best:
					best = d
					got = i
			if got >= 0:
				m.things[got].got = true
				Foley.hit("giay" if look == "paper" else ("dat" if look == "pen" else "lau"), 0.9, 12)
				m.things[got].spot = _where(got)
				m.n += 1
				if m.n == m.things.size(): m._finish("good", 0.8, "Đủ cả")
		"photo":
			if m._t < m.b: return
			m.marks.append(absf(angle()))
			Foley.hit("may_anh", 1.0, 15)
			m.b = m._t + 0.55
			m.c = m._t
			if m.marks.size() == 3:
				var best: float = m.marks.min()
				m._finish("good" if best < 0.035 else ("ok" if best < 0.09 else "bad"), 1.0, "Có một tấm thẳng" if best < 0.035 else "Chọn tấm đỡ nhất")
		"count":
			if m._t < 5.2: return
			for i in 4:
				if _answer(i).grow(6).has_point(at):
					var off := absi(i - m.pick)
					m._finish("good" if off == 0 else ("ok" if off == 1 else "bad"), 1.0, "Đúng, bốn nhà" if off == 0 else "Thật ra là bốn")
		"split":
			if _lock().grow(8).has_point(at):
				Foley.play("dat")
				var d := absf(share() - 0.5)
				m._finish("good" if d < 0.035 - 0.004 * m.lv else ("ok" if d < 0.1 else "bad"), 1.1, "Đều nhau" if d < 0.035 else ("Lệch một muỗng" if d < 0.1 else "Một phần to, một phần nhỏ"))
			else: move(at)
		"tune", "cut": move(at)
		"nod":
			for q: Dictionary in m.marks:
				if not q.hit and absf(m._t - float(q.at)) < 0.24 - 0.022 * m.lv:
					q.hit = true
					m.n += 1
					Foley.hit("bat", 0.8, 12)
					m.c = m._t
					return
			m.miss += 1
			m.c = m._t
			Foley.play("truot", 0.4)
		"peel":
			var near := 80.0
			for i in m.things.size():
				var d := at.distance_to(m.things[i].at)
				if m.things[i].pull < 1.0 and d < near:
					near = d
					m.pick = i


func move(at: Vector2) -> void:
	var from := finger
	_way += from.distance_to(at)
	finger = at
	match m.kind:
		"split": m.a = clampf((at.x - 30.0) / (m.pad.size.x - 60.0), 0.02, 0.98)
		"tune": m.a = clampf((at.x - 40.0) / (m.pad.size.x - 80.0), 0.0, 1.0)
		"cut":
			var steps := maxi(1, int(from.distance_to(at) / 8.0))
			for s in range(1, steps + 1):
				var q := from.lerp(at, float(s) / steps)
				if m.n >= path.size() or q.distance_to(path[m.n]) > 62.0: continue
				var off := 999.0
				for z in path: off = minf(off, z.distance_to(q))
				m.b += off
				m.c += 1.0
				m.marks.append(q)
				while m.n < path.size() and q.distance_to(path[m.n]) < 34.0: m.n += 1
			if m.n >= path.size():
				var avg := m.b / maxf(1.0, m.c)
				m._finish("good" if avg < 11.0 - 0.5 * m.lv else ("ok" if avg < 19.0 else "bad"), 1.0, "Thành cái cửa")


func up(_at: Vector2) -> void:
	if m.kind == "peel": m.pick = -1


# ---------- chạy ----------

func run(dt: float) -> void:
	speed = lerpf(speed, _way / dt, 1.0 - exp(-dt * 12.0))
	_way = 0.0
	var w := m.pad.size.x
	var h := m.pad.size.y
	match m.kind:
		"cut":
			if m._hold and speed > 40.0: Foley.hold("roc_giay", 0.9)
		"count":
			for q: Dictionary in m.marks:
				for k: String in ["on", "off"]:
					if m._t >= float(q[k]) and m._t - dt < float(q[k]): Foley.play("cong_tac", 0.5)
		"pairs":
			if m.marks.size() == 2 and m._t > m.c:
				for i: int in m.marks: m.things[i].up = false
				m.marks = []
		"catch":
			if m._t > float(m.things[-1].at) + _life() + 0.2: m._finish("ok" if m.n * 2 >= m.things.size() else "bad", 0.8, "Được %d trên %d" % [m.n, m.things.size()])
		"carry":
			m.c += dt / 8.0
			m.b += (m.a * (1.5 + 0.12 * m.lv) + (1.0 + 0.12 * m.lv) * 0.9 * sin(m._t * 1.3) + 0.5 * sin(m._t * 2.9 + 1.0)) * dt
			if m._hold: m.b += (2.6 if finger.x > w / 2.0 else -2.6) * dt
			m.b *= exp(-dt * 0.9)
			m.a += m.b * dt
			if absf(m.a) >= 1.0:
				m.miss += 1
				m.a = 0.0
				m.b = 0.0
				Foley.hit("truot", 0.7, 45)
			if m.c >= 1.0: m._finish("good" if m.miss == 0 else ("ok" if m.miss == 1 else "bad"), 0.9, "Tới nơi rồi")
		"coax":
			var e := eye()
			if e < 0.9: m.pick = -1
			if m._hold:
				if e < 0.9: m.a += dt * 0.17
				elif m.pick < 0 and fmod(_clock(), 2.7) > 2.1:  # cho một nhịp để kịp thả tay
					m.pick = 0
					m.miss += 1
					Foley.hit("meo_1", 0.7, 30)
					m.a = maxf(0.0, m.a - 0.12)
			if m.a >= 1.0: m._finish("good" if m.miss == 0 else ("ok" if m.miss <= 2 else "bad"), 1.0, "Gần rồi")
		"pet":
			var on := m._hold and finger.distance_to(Vector2(w * 0.5, h * 0.52)) < w * 0.34
			if on and speed > _calm(): m.c += dt
			elif on and speed > 60.0:
				m.a += dt / 5.0
				Foley.hold("gu", 0.4 + m.a * 0.6)
			if m.a >= 1.0: m._finish("good" if m.c < 0.35 else ("ok" if m.c < 1.3 else "bad"), 1.0, "Grừ… grừ…")
		"tune":
			if m.lv >= 2: m.b = float(m.marks[0]) + 0.02 * m.lv * sin(m._t * 0.7)   # sóng trôi, phải theo
			var far := clampf(absf(m.a - m.b) / 0.3, 0.0, 1.0)
			Foley.hold("re", far)
			Foley.hold("bai_hat", (1.0 - far) * 0.9)
			m.c = m.c + dt if absf(m.a - m.b) < 0.035 - 0.003 * m.lv else 0.0
			if m.c >= 0.9: m._finish("good" if m._t < 9.0 else ("ok" if m._t < 18.0 else "bad"), 1.0, "Hết rè")
		"nod":
			if m._t > float(m.marks[-1].at) + 0.6: m._finish("good" if m.n >= m.marks.size() - 1 and m.miss <= 1 else ("ok" if m.n >= 3 else "bad"), 0.8, "Ừ, ừ" if m.n >= 3 else "Hả?")
		"sun":
			if m._hold: spot.x = move_toward(spot.x, clampf(finger.x, 50.0, w - 50.0), dt * 260.0)
			m.c += dt / 9.0
			if absf(spot.x - sun_x()) < w * 0.15: m.a += dt / 9.0
			if m.c >= 1.0: m._finish("good" if m.a > 0.8 else ("ok" if m.a > 0.5 else "bad"), 0.9, "Ấm" if m.a > 0.5 else "Nắng đi trước rồi")
		"peel":
			if m.pick < 0 or not m._hold: return
			var q: Dictionary = m.things[m.pick]
			if speed > 1000.0 - 90.0 * m.lv and not q.torn:
				q.torn = true
				m.miss += 1
				Foley.hit("giay", 1.0, 40)
			q.pull = maxf(q.pull, clampf((finger.distance_to(q.at) - 10.0) / 120.0, 0.0, 1.0))
			if q.pull >= 1.0:
				m.pick = -1
				Foley.hit("bang_keo", 0.9, 12)
				if m.things.all(func(z: Dictionary) -> bool: return z.pull >= 1.0): m._finish("good" if m.miss == 0 else ("ok" if m.miss == 1 else "bad"), 0.9, "Gỡ xong")
		"wand":
			if m.c > 0.0:   # nó đang ôm cục len
				m.c -= dt
				return
			var d := spot.distance_to(finger)
			var burst := fmod(m._t, 1.7) > 1.25
			spot = spot.move_toward(finger, dt * (430.0 + 35.0 * m.lv if burst else 90.0 + 14.0 * m.lv))
			spot = spot.clamp(Vector2(70, h * 0.4), Vector2(w - 70, h - 14))
			if d < 230.0: m.a += dt / 7.0
			if d < 34.0:
				m.n += 1
				m.a += 0.08
				Foley.hit("meo_1", 0.8, 25)
				m.c = 0.9
			if m.a >= 1.0: m._finish("good" if m.n <= 1 else ("ok" if m.n <= 3 else "bad"), 0.9, "Mệt rồi")


func _flip(at: Vector2) -> void:
	if m.marks.size() >= 2: return
	for i in m.things.size():
		if m.things[i].up or not _card(i).has_point(at): continue
		m.things[i].up = true
		Foley.play("giay", 0.7)
		m.marks.append(i)
		if m.marks.size() < 2: return
		if m.things[m.marks[0]].k == m.things[i].k:
			for j: int in m.marks: m.things[j].done = true
			Foley.hit("bat", 0.8, 12)
			m.marks = []
			if m.things.all(func(q: Dictionary) -> bool: return q.done): m._finish("good" if m.miss <= (5 if m.things.size() == 8 else 9) else ("ok" if m.miss <= (9 if m.things.size() == 8 else 15) else "bad"), 0.9, "Đủ cả")
		else:
			m.miss += 1
			m.c = m._t + 0.75
		return


func angle() -> float:
	var q := m._t * (1.0 + 0.1 * m.lv)
	return 0.2 * sin(q * 1.7) + 0.05 * sin(q * 3.9)
func _clock() -> float: return m._t * (1.0 + 0.05 * m.lv) + 0.13 * m.lv * sin(m._t * 0.9)
func _calm() -> float: return 1100.0 - 90.0 * m.lv
func sun_x() -> float: return m.pad.size.x * (0.5 + 0.3 * sin(m._t * (0.75 + 0.09 * m.lv)))
func _life() -> float: return (2.6 if look == "cloth" else 2.2) * (1.0 - 0.09 * m.lv)


## 0 = nhắm, 1 = mở. Nhịp 2,7 giây: nhắm, hé dần để báo trước, rồi mở hẳn.
func eye() -> float:
	# nhịp thở của nó không đều nữa khi lên mức
	var q := fmod(_clock(), 2.7)
	return 0.0 if q < 1.4 else (minf(1.0, (q - 1.4) / 0.4) if q < 1.8 else 1.0)


func _alive(i: int) -> bool: return m._t >= float(m.things[i].at) and m._t <= float(m.things[i].at) + _life()


func _where(i: int) -> Vector2:
	var q: Dictionary = m.things[i]
	var t := clampf((m._t - float(q.at)) / _life(), 0.0, 1.0)
	var p := (q.from as Vector2).lerp(q.to, 1.0 - (1.0 - t) * (1.0 - t) if look == "pen" else t)
	if look == "paper": p.y += sin(t * 9.0 + i) * 26.0
	return p


func _card(i: int) -> Rect2:
	var w := m.pad.size.x / 4.0
	var h := m.pad.size.y / (m.things.size() / 4.0)
	@warning_ignore("integer_division")
	return Rect2(w * (i % 4) + 8, h * (i / 4) + 8, w - 16, h - 16)


func _window(i: int) -> Rect2:
	var w := m.pad.size.x / 3.0
	var h := m.pad.size.y / 3.0
	@warning_ignore("integer_division")
	return Rect2(w * (i % 3) + w * 0.25, h * (i / 3) + h * 0.14, w * 0.5, h * 0.72)


func _answer(i: int) -> Rect2:
	var w := m.pad.size.x / 4.0
	return Rect2(w * i + 12, m.pad.size.y * 0.42, w - 24, 96)


func _lock() -> Rect2: return Rect2(m.pad.size.x / 2.0 - 85, m.pad.size.y - 74, 170, 64)


## Phần cơm nằm bên trái vạch.
func share() -> float:
	var left := 0.0
	var all := 0.0
	for i in 40:
		all += m.marks[i]
		left += float(m.marks[i]) * clampf(m.a * 40.0 - i, 0.0, 1.0)
	return left / all


# ---------- vẽ ----------

func paint(w: float, h: float) -> void:
	match m.kind:
		"pairs": _paint_pairs()
		"catch": _paint_catch(w, h)
		"photo": _paint_photo(w, h)
		"carry": _paint_carry(w, h)
		"coax": _paint_coax(w, h)
		"count": _paint_count(w, h)
		"cut": _paint_cut(w, h)
		"pet": _paint_pet(w, h)
		"split": _paint_split(w, h)
		"tune": _paint_tune(w, h)
		"nod": _paint_nod(w, h)
		"sun": _paint_sun(w, h)
		"peel": _paint_peel(w, h)
		"wand": _paint_wand(w, h)


func _box(r: Rect2, c: Color, round_by: int = 8) -> void: m.pad.draw_style_box(UiKit.box(c, round_by, 0), r)
func _dot(at: Vector2, r: float, c: Color) -> void: m.pad.draw_circle(at, r, c, true, -1.0, true)
func _line(p: Vector2, q: Vector2, c: Color, wide: float = 4.0) -> void: m.pad.draw_line(p, q, c, wide, true)


func _bar(w: float, h: float, v: float) -> void:
	_box(Rect2(24, h - 24, w - 48, 12), Color("47616a"), 6)
	_box(Rect2(24, h - 24, maxf(12.0, (w - 48) * clampf(v, 0.0, 1.0)), 12), UiKit.SAGE, 6)


func _paint_pairs() -> void:
	for i in m.things.size():
		var q: Dictionary = m.things[i]
		var r := _card(i)
		_box(r, Color("e9dcc0") if q.up else Color("35525b"), 12)
		var o := r.get_center()
		if not q.up:
			m._text("?", Vector2(r.position.x, o.y + 14), r.size.x, 40, Color(UiKit.CREAM, 0.35))
			continue
		match int(q.k):
			0:   # tấm thảm
				_box(Rect2(o - Vector2(46, 28), Vector2(92, 56)), Color("a5574a"), 6)
				for k in 3: m.pad.draw_rect(Rect2(o + Vector2(-46, -18 + k * 14), Vector2(92, 5)), Color("e6bf80"))
			1:   # bức tranh
				_box(Rect2(o - Vector2(38, 44), Vector2(76, 88)), Color("6a5646"), 4)
				m.pad.draw_rect(Rect2(o - Vector2(29, 35), Vector2(58, 70)), Color("9cc3cc"))
				m.pad.draw_colored_polygon(PackedVector2Array([o + Vector2(-29, 35), o + Vector2(-4, -8), o + Vector2(29, 35)]), Color("6f9a68"))
			2:   # đệm ngồi
				m._blob(o + Vector2(0, 8), 46, 28, Color("4f7f88"))
				m._blob(o, 46, 26, Color("7fb0b5"))
				_dot(o, 5, Color("4f7f88"))
			3:   # cây đèn
				m._thing(2, o, false)
			4: m._thing(1, o, false)   # cái bát
			5: m._thing(3, o, false)   # cái chảo
		if q.done: m.pad.draw_rect(r.grow(-5), Color(UiKit.SAGE, 0.9), false, 4.0)


func _paint_catch(w: float, h: float) -> void:
	if look == "cloth":
		_line(Vector2(0, h * 0.24), Vector2(w, h * 0.24), Color("a9bdbb"), 3)
		for i in 18:
			var q := fmod(m._t * 1.1 + i * 0.173, 1.0)
			_line(Vector2(fmod(i * 97.0, w), q * h), Vector2(fmod(i * 97.0, w) - 5, q * h + 26), Color(0.75, 0.86, 0.92, 0.25), 2)
	elif look == "pen": _box(Rect2(w * 0.4, h * 0.06, w * 0.2, h * 0.2), Color("8a6644"), 8)
	for i in m.things.size():
		var q: Dictionary = m.things[i]
		var on := _alive(i)
		if look != "cloth" and not on and not q.got: continue
		var p: Vector2 = q.get("spot", _where(i))
		var left := clampf(1.0 - (m._t - float(q.at)) / _life(), 0.0, 1.0)
		var fade := 0.3 if q.got else 1.0
		match look:
			"pen":
				var dir := ((q.to as Vector2) - (q.from as Vector2)).normalized().rotated(PI / 2.0) * 34.0
				_line(p - dir, p + dir, Color([Color("5f93b5"), Color("c25b4b"), Color("6f9a68"), UiKit.AMBER, Color("9c7fb0")][i], fade), 14)
				_line(p + dir, p + dir * 1.25, Color(UiKit.CREAM, fade), 7)
			"paper":
				m.pad.draw_set_transform(p, sin(m._t * 3.0 + i) * 0.5)
				_box(Rect2(-28, -36, 56, 72), Color(UiKit.CREAM, fade), 3)
				for k in 3: m.pad.draw_rect(Rect2(-18, -20 + k * 16, 36, 4), Color(0.4, 0.45, 0.45, 0.5 * fade))
				m.pad.draw_set_transform(Vector2.ZERO)
			_:
				if q.got: continue
				var wet := 0.0 if m._t < float(q.at) else 1.0 - left
				var c := Color([Color("d9826a"), Color("e6bf80"), Color("8fb3bd"), Color("a5bcab"), Color("c9a0b5"), Color("e9dcc0")][i]).darkened(wet * 0.55)
				_box(Rect2(p + Vector2(-30, -52), Vector2(60, 84)), c, 8)
				for s: float in [-1.0, 1.0]: _line(p + Vector2(s * 26, -44), p + Vector2(s * 44, -10), c, 18)
		if on and not q.got: m.pad.draw_arc(p, 60, -PI / 2.0, -PI / 2.0 + TAU * left, 36, UiKit.AMBER, 5.0, true)


func _paint_photo(w: float, h: float) -> void:
	var tilt := angle()
	m.pad.draw_set_transform(Vector2(w, h) / 2.0, tilt)
	_box(Rect2(-w, -h, w * 2, h * 1.18), Color("c9ab84"), 0)
	m.pad.draw_rect(Rect2(-w, h * 0.18, w * 2, h), Color("a8663f"))
	m.pad.draw_rect(Rect2(-w * 0.12, -h * 0.34, w * 0.24, h * 0.32), Color("5b4a3c"))
	m.pad.draw_rect(Rect2(-w * 0.1, -h * 0.31, w * 0.2, h * 0.26), Color("f2a565"))
	_line(Vector2(0, -h * 0.31), Vector2(0, -h * 0.05), Color("5b4a3c"), 5)
	m.pad.draw_rect(Rect2(-w * 0.42, h * 0.08, w * 0.24, h * 0.18), Color("6d9a90"))
	m.pad.draw_rect(Rect2(w * 0.2, -h * 0.04, w * 0.2, h * 0.24), Color("5f8f98"))
	m.pad.draw_set_transform(Vector2.ZERO)
	var ok := absf(tilt) < 0.035
	for p: Vector2 in [Vector2(30, 24), Vector2(w - 30, 24), Vector2(30, h - 24), Vector2(w - 30, h - 24)]:
		var c := UiKit.AMBER if ok else UiKit.CREAM
		_line(p, p + Vector2(46.0 if p.x < w / 2.0 else -46.0, 0), c, 5)
		_line(p, p + Vector2(0, 46.0 if p.y < h / 2.0 else -46.0), c, 5)
	for i in 3: _dot(Vector2(w / 2.0 - 30 + i * 30, h - 26), 9, UiKit.AMBER if i < m.marks.size() else Color(0, 0, 0, 0.35))
	if not m.marks.is_empty(): m.pad.draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, clampf(0.6 - (m._t - m.c) * 2.5, 0.0, 0.6)))


func _paint_carry(w: float, h: float) -> void:
	for i in 6: m.pad.draw_rect(Rect2(fposmod(i * w / 5.0 - m.c * w * 2.0, w * 1.2) - w * 0.1, h * 0.8, w * 0.11, 10), Color(UiKit.CREAM, 0.14))
	m.pad.draw_set_transform(Vector2(w / 2.0, h * 0.76), m.a * 0.6)
	_box(Rect2(-54, -86, 108, 86), Color("b9694a"), 12)
	m.pad.draw_rect(Rect2(-62, -92, 124, 20), Color("cf7f5c"))
	m._blob(Vector2(0, -124), 40, 42, Color("6f9a68"))
	for i in 6: _line(Vector2(-25 + i * 10, -140 + (i % 3) * 14), Vector2(-27 + i * 10, -150 + (i % 3) * 14), Color("e9efd2"), 2.5)
	m.pad.draw_set_transform(Vector2.ZERO)
	for s: float in [-1.0, 1.0]:
		var p := Vector2(w * (0.5 + 0.36 * s), h * 0.5)
		var on := m._hold and signf(finger.x - w / 2.0) == s
		_dot(p, 44, Color(UiKit.AMBER, 0.85) if on else Color(UiKit.CREAM, 0.12))
		m.pad.draw_colored_polygon(PackedVector2Array([p + Vector2(s * 18, 0), p + Vector2(-s * 10, -18), p + Vector2(-s * 10, 18)]), NIGHT if on else UiKit.CREAM)
	_bar(w, h, m.c)


func _paint_coax(w: float, h: float) -> void:
	var o := Vector2(w * 0.76, h * 0.5)
	var e := eye()
	m._blob(o + Vector2(0, 66), 104, 22, Color(0, 0, 0, 0.25))
	var fur := Color("a87f52")
	m._blob(o + Vector2(0, 40), 74, 46, fur)
	m._blob(o, 60, 50, fur)
	for s: float in [-1.0, 1.0]:
		m.pad.draw_colored_polygon(PackedVector2Array([o + Vector2(s * 54, -14), o + Vector2(s * 46, -76), o + Vector2(s * 12, -46)]), fur)
		m._blob(o + Vector2(s * 25, -4), 15, maxf(2.5, 15.0 * e), Color("f3d47a") if e > 0.0 else Color("5e4327"))
		if e > 0.4: m._blob(o + Vector2(s * 25, -4), 5, 13.0 * e, Color("1b2426"))
	for k in 3: _line(o + Vector2(-14 + k * 14, -46), o + Vector2(-10 + k * 10, -28), Color("5e4327"), 5)
	for s: float in [-1.0, 1.0]:
		for k in 2: _line(o + Vector2(s * 70, 34 + k * 16), o + Vector2(s * 46, 30 + k * 16), Color("5e4327"), 5)
	_dot(o + Vector2(0, 16), 5, Color("d99a8c"))
	var x := lerpf(w * 0.1, w * 0.54, clampf(m.a, 0.0, 1.0))
	var y := h * 0.68
	_box(Rect2(-20, y - 16, x - 20, 40), Color("b0762f"), 16)
	_box(Rect2(x - 60, y - 24, 78, 50), Color("e3b48e"), 22)
	m._blob(Vector2(x + 34, y + 22), 34, 11, Color("c9dde0"))
	m._blob(Vector2(x + 34, y + 16), 22, 8, Color("a8663f"))
	if e >= 0.9: m._text("đứng yên!", Vector2(0, 44), w, 28, UiKit.AMBER)
	_bar(w, h, m.a)


func _paint_count(w: float, h: float) -> void:
	var shut := m._t >= 4.7
	for i in 9:
		var lit := false
		for q: Dictionary in m.marks:
			if q.pane == i: lit = m._t >= q.on and m._t < q.off
		if shut and m._said == "": lit = false
		var r := _window(i)
		_box(r.grow(6), Color("5b4a3c"), 6)
		_box(r, Color("ffd27d") if lit else Color("1f323b"), 3)
		_line(r.position + Vector2(r.size.x / 2.0, 0), Vector2(r.get_center().x, r.end.y), Color("5b4a3c"), 4)
	if m._t < 5.2 or m._said != "": return
	m.pad.draw_rect(Rect2(0, 0, w, h), Color(0.04, 0.1, 0.12, 0.7))
	m._text("Còn mấy nhà sáng?", Vector2(0, h * 0.3), w, 32, UiKit.CREAM)
	for i in 4:
		_box(_answer(i), Color("35525b"), 14)
		m._text(str(4 - m.pick + i), Vector2(_answer(i).position.x, _answer(i).get_center().y + 15), _answer(i).size.x, 42, UiKit.AMBER)


func _paint_cut(w: float, h: float) -> void:
	_box(Rect2(w * 0.16, h * 0.06, w * 0.68, h * 0.88), Color("b98f5e"), 6)
	m.pad.draw_rect(Rect2(w * 0.16, h * 0.06, w * 0.68, 16), Color("a17a4c"))
	for i in range(0, path.size() - 1, 2): _line(path[i], path[i + 1], Color("5a3a22") if i >= m.n else Color("5a3a22", 0.25), 5)
	if m.marks.size() > 1: m.pad.draw_polyline(PackedVector2Array(m.marks), Color("3a2415"), 6.0, true)
	if m.n < path.size():
		_dot(path[m.n], 20.0 + 3.0 * sin(m._t * 5.0), Color(UiKit.CREAM, 0.9))
		_dot(path[m.n], 9, Color("c25b4b"))


func _paint_pet(w: float, h: float) -> void:
	var tense := m._hold and speed > _calm()
	m._blob(Vector2(w * 0.5, h * 0.82), w * 0.3, 20, Color("7a4a3c"))
	if not CatArt.draw(m.pad, Vector2(w * 0.5, h * 0.84), 5.6 * minf(1.0, h / 290.0), "sit" if tense else "loaf", m._t): m._blob(Vector2(w * 0.5, h * 0.62), 110, 60, Color("8b8f88"))
	if m._hold: _box(Rect2(finger - Vector2(34, 22), Vector2(68, 44)), Color("e3b48e", 0.85), 20)
	if m._hold and speed > 60.0 and not tense:
		for i in 3: m.pad.draw_arc(Vector2(w * 0.5, h * 0.4), 90.0 + i * 24.0 + fmod(m._t * 30.0, 24.0), -2.3, -0.85, 20, Color(UiKit.AMBER, 0.45 - i * 0.12), 4.0, true)
	if tense: m._text("chậm thôi", Vector2(0, 42), w, 28, UiKit.AMBER)
	_bar(w, h, m.a)


func _paint_split(w: float, h: float) -> void:
	var base := h - 92.0
	var tall := base - 30.0
	_box(Rect2(20, base - 6, w - 40, 14), Color("8fb3bd"), 7)
	var step := (w - 60.0) / 40.0
	for i in 40:
		var y: float = tall * float(m.marks[i])
		var left := i + 0.5 < m.a * 40.0
		m.pad.draw_rect(Rect2(30 + i * step, base - 6 - y, step + 1.0, y), Color("f4ecd8") if left else Color("ecd9ad"))
	var x := 30.0 + (w - 60.0) * m.a
	_line(Vector2(x, 14), Vector2(x, base + 8), Color("c25b4b"), 6)
	_dot(Vector2(x, 24), 18, Color("c25b4b"))
	_box(_lock(), UiKit.AMBER, 14)
	m._text("Chốt", Vector2(_lock().position.x, _lock().get_center().y + 10), _lock().size.x, 28, UiKit.INK)


func _paint_tune(w: float, h: float) -> void:
	var far := clampf(absf(m.a - m.b) / 0.3, 0.0, 1.0)
	var pts := PackedVector2Array()
	for i in 80:
		var x := i / 79.0
		var rough := sin(i * 12.9898 + floorf(m._t * 24.0) * 7.1) * far * 52.0
		pts.append(Vector2(30 + (w - 60) * x, h * 0.36 + sin(x * 18.0 + m._t * 4.0) * 34.0 * (1.0 - far) + rough))
	m.pad.draw_polyline(pts, UiKit.AMBER.lerp(UiKit.DIM, far), 4.0, true)
	var y := h * 0.76
	_box(Rect2(40, y - 6, w - 80, 12), Color("47616a"), 6)
	for i in 21: _line(Vector2(40 + (w - 80) * i / 20.0, y - 34), Vector2(40 + (w - 80) * i / 20.0, y - (18.0 if i % 5 else 12.0)), Color(UiKit.CREAM, 0.4), 3)
	var k := Vector2(40 + (w - 80) * m.a, y)
	_dot(k, 30, UiKit.CREAM)
	if m.c > 0.0: m.pad.draw_arc(k, 40, -PI / 2.0, -PI / 2.0 + TAU * minf(1.0, m.c / 0.9), 32, UiKit.AMBER, 6.0, true)


func _paint_nod(w: float, h: float) -> void:
	var o := Vector2(w * 0.24, h * 0.56)
	var dip := clampf(1.0 - (m._t - m.c) * 4.0, 0.0, 1.0) * 12.0 if m.c > 0.0 else 0.0
	_line(Vector2(o.x, o.y), Vector2(w, o.y), Color(UiKit.CREAM, 0.12), 6)
	m.pad.draw_arc(o, 40, 0, TAU, 40, UiKit.AMBER, 6.0, true)
	var head := Vector2(w * 0.24, h * 0.2 + dip)
	_dot(head, 32, Color("75503f"))
	m._blob(head + Vector2(4, 7), 23, 24, Color("e3b48e"))
	for q: Dictionary in m.marks:
		var x := o.x + (float(q.at) - m._t) * w * 0.34
		if x > w + 40 or x < -40: continue
		if q.hit:
			if absf(m._t - float(q.at)) < 0.5: _dot(o, 26, Color(UiKit.AMBER, 0.8))
		else:
			_box(Rect2(x - 32, o.y - 24, 64, 48), Color("a5bcab"), 22)
			for k in 3: _dot(Vector2(x - 14 + k * 14, o.y), 4, NIGHT)
	m._text("%d / %d" % [m.n, m.marks.size()], Vector2(0, h - 28), w, 24, UiKit.DIM)


func _paint_sun(w: float, h: float) -> void:
	for r in 4:
		for k in 7: m.pad.draw_rect(Rect2(k * w / 6.0 - (r % 2) * w / 12.0 + 2, r * h / 4.0 + 2, w / 6.0 - 4, h / 4.0 - 4), Color("8f5a3d", 0.5))
	var x := sun_x()
	var half := w * 0.15
	m.pad.draw_colored_polygon(PackedVector2Array([Vector2(x - half + 26, 0), Vector2(x + half + 26, 0), Vector2(x + half - 26, h), Vector2(x - half - 26, h)]), Color(1, 0.8, 0.42, 0.5))
	var warm := absf(spot.x - x) < half
	m._blob(spot + Vector2(0, 26), 62, 13, Color(0, 0, 0, 0.22))
	_box(Rect2(spot + Vector2(-34, -14), Vector2(94, 38)), Color("d39a43") if warm else Color("93713e"), 18)
	_dot(spot + Vector2(-46, 0), 25, Color("3a2b26"))
	_dot(spot + Vector2(-42, 5), 17, Color("e3b48e"))
	_bar(w, h, m.c)


func _paint_peel(w: float, h: float) -> void:
	_box(Rect2(w * 0.22, h * 0.1, w * 0.56, h * 0.8), Color("d9d0b8"), 4)
	m._text("TÌM CHỦ MÈO", Vector2(0, h * 0.36), w, 30, Color("6a6250"))
	for k in 3: m.pad.draw_rect(Rect2(w * 0.33, h * (0.46 + 0.09 * k), w * (0.34 - 0.06 * k), 6), Color("6a6250", 0.45))
	for i in m.things.size():
		var q: Dictionary = m.things[i]
		var o: Vector2 = q.at
		if q.torn: m.pad.draw_colored_polygon(PackedVector2Array([o + Vector2(-26, -12), o + Vector2(20, -20), o + Vector2(28, 10), o + Vector2(4, 22), o + Vector2(-18, 14)]), Color("33505a"))
		if q.pull >= 1.0: continue
		var to := finger if i == m.pick and m._hold else o
		if to != o: _line(o, to, Color("e6cf8f", 0.8), 30)
		m.pad.draw_set_transform(o, -0.6 if i in [0, 3] else 0.6)
		_box(Rect2(-44, -16, 88, 32), Color("e6cf8f"), 3)
		m.pad.draw_set_transform(Vector2.ZERO)
	if m.pick >= 0 and speed > 800.0 - 90.0 * m.lv: m._text("chậm thôi", Vector2(0, h * 0.58 + 60), w, 28, Color("a5432f"))


func _paint_wand(w: float, h: float) -> void:
	for r in 3:
		for k in 7: m.pad.draw_rect(Rect2(k * w / 6.0 - (r % 2) * w / 12.0 + 2, h * (0.34 + r * 0.22) + 2, w / 6.0 - 4, h * 0.22 - 4), Color("8f5a3d", 0.45))
	m._blob(spot, 58, 9, Color(0, 0, 0, 0.22))
	var held := m.c > 0.0
	var toy := spot + Vector2(0, -14) if held else finger
	var how := "loaf" if held else ("pounce" if fmod(m._t, 1.7) > 1.25 else "walk")
	var turn := -1.0 if toy.x < spot.x else 1.0
	m.pad.draw_set_transform(spot, 0.0, Vector2(turn, 1.0))
	if not CatArt.draw(m.pad, Vector2.ZERO, 2.4, how, m._t): m._blob(Vector2(0, -30), 60, 34, Color("8b8f88"))
	m.pad.draw_set_transform(Vector2.ZERO)
	_line(Vector2(w * 0.5, -10), toy, Color("d9e2e2", 0.6), 3)
	_dot(toy, 19, Color("c25b4b"))
	for k in 3: m.pad.draw_arc(toy, 6.0 + k * 5.0, k * 1.3, k * 1.3 + 2.4, 12, Color("e9a08f"), 2.5, true)
	if held: m._text("bắt được rồi", Vector2(0, 42), w, 26, UiKit.AMBER)
	_bar(w, h, m.a)
