class_name SceneArt
extends Control
## Các cảnh ngoài phòng (tài sản tạm vẽ bằng code), chọn bằng "bg" trong hội thoại.

const KINDS: Array[String] = ["alley", "porch", "lunch", "office", "bus", "home", "dinner", "stairs"]

var kind: String = "alley":
	set(v):
		kind = v
		queue_redraw()

var speaker: String = ""   ## ai đang nói: người đó mấp máy môi, gật nhẹ
var _t: float = 0.0
var reading_top: float = -1.0:
	set(value):
		if is_equal_approx(reading_top, value): return
		reading_top = value
		queue_redraw()


func _process(delta: float) -> void:
	modulate = {"vui": Color(1.05, 1.0, 0.92), "buon": Color(0.66, 0.76, 0.95), "kinh_di": Color(0.44, 0.57, 0.57)}[Atmosphere.tone()]
	if visible and not Settings.reduce_motion:
		_t += delta
		queue_redraw()

func _draw() -> void:
	if WorldArt.background(self, kind, size):
		_illustrated_foreground()
		return
	match kind:
		"porch": _porch()
		"lunch": _lunch()
		"office": _office()
		"bus": _bus()
		"home": _supper(Color("c4875e"), Color("7a4f45"), "mom")
		"dinner": _supper(Color("a3705f"), Color("6b4a4a"), "linh")
		"stairs": _stairs()
		_: _alley()

## Painted architecture, live actors and interactive story props remain separate.
func _illustrated_foreground() -> void:
	var w := size.x
	var g := (size.y - 430.0) * 0.6
	var baseline := reading_top + 16.0 if reading_top > 0 else size.y * 0.73
	match kind:
		"alley":
			_pots(Vector2(w * 0.5 - 250, baseline - 42))
			CharacterArt.person(self, Vector2(w * 0.62, baseline), "granny", _t, CharacterArt.speaker_id(speaker) == "granny")
		"porch":
			if Content.has_day(GameState.s.day) and DayDirector.info().weather == "rain": _story_rain()
			if GameState.s.cat.where == "helper" and GameState.s.day >= 10:
				WorldArt.polygon(self, PackedVector2Array([Vector2(170, g + 60), Vector2(340, g + 60), Vector2(340, g + 78), Vector2(170, g + 78)]), Color("b68a53"), 1.5)
				for x: float in [180, 328]: draw_line(Vector2(x, g + 78), Vector2(x, g + 136), Color("77543b"), 8, true)
				cat(self, Vector2(262, g + 60), 1.7, "loaf", _t)
			else:
				if GameState.s.cat.where == "porch":
					WorldArt.polygon(self, PackedVector2Array([Vector2(80, g + 40), Vector2(230, g + 40), Vector2(230, g + 150), Vector2(80, g + 150)]), Color("ad8258"), 1.6)
					draw_arc(Vector2(420, g + 168), 23, 0, TAU, 30, Color("ede6d2"), 5, true)
				cat(self, Vector2(320, g + 170), 2.0, "sit", _t)
		"lunch":
			_person(Vector2(w * 0.27, g + 46), CharacterArt.an_id())
			_person(Vector2(w * 0.73, g + 46), "linh")
			WorldArt.table(self, w, g, true)
			_story_dishes(g, false)
		"office":
			_person(Vector2(w * 0.24, baseline), CharacterArt.an_id())
			_person(Vector2(w * 0.76, baseline), "linh")
		"home", "dinner":
			if kind == "home" and GameState.val("flags.day7") == "photo":
				var where := WorldArt.scene_point(size, Vector2(0.21, 0.34))
				var photo := Rect2(where - Vector2(18, 22), Vector2(36, 44))
				draw_style_box(UiKit.outlined(Color("f0e4c9"), WorldArt.INK, 1, 0), photo)
				WorldArt.room_shell(self, Rect2(photo.position + Vector2(4, 7), Vector2(28, 28)))
			_an(Vector2(w * 0.27, g + 46))
			_person(Vector2(w * 0.73, g + 46), "mom" if kind == "home" else "linh")
			WorldArt.table(self, w, g)
			_story_dishes(g, true)
			if kind == "dinner" and GameState.s.cat.where == "room": cat(self, Vector2(w * 0.5, g + 200), 1.7, "sit", _t)
		"bus":
			for i in 4:
				var x := fposmod(i * 170.0 - _t * 95, w)
				draw_circle(Vector2(x, g - 270), 4, Color(1, 0.84, 0.49, 0.45), true, -1.0, true)
			_an(Vector2(w * 0.5, g + 130))
			draw_style_box(UiKit.outlined(Color("976b68"), Color("634e4b"), 18, 0), Rect2(w * 0.5 - 150, g + 130, 300, 70))
			if GameState.s.ended == "ba_dua":
				draw_line(Vector2(w * 0.5, g + 125), Vector2(w * 0.5, g + 91), Color("6f8b52"), 23, true)
				WorldArt.polygon(self, PackedVector2Array([Vector2(w * 0.5 - 20, g + 119), Vector2(w * 0.5 + 20, g + 119), Vector2(w * 0.5 + 15, g + 151), Vector2(w * 0.5 - 15, g + 151)]), Color("b97955"))
				cat(self, Vector2(w * 0.83, g + 200), 1.7, "sit", _t)
				for i in 6: draw_line(Vector2(w * 0.83 - 60 + i * 24, g + 100), Vector2(w * 0.83 - 60 + i * 24, g + 206), Color("c9c2ad"), 3, true)
			else:
				draw_style_box(UiKit.outlined(Color("73858a"), WorldArt.INK, 8, 0), Rect2(w * 0.5 - 48, g + 74, 96, 78))
		"stairs":
			_an(Vector2(w * 0.36, baseline))
			if CharacterArt.speaker_id(speaker) == "uncle": _person(Vector2(w * 0.78, baseline), "uncle")

func _story_rain() -> void:
	for i in 36:
		var x := Atmosphere._rnd(i + 43) * size.x
		var y := fposmod(Atmosphere._rnd(i + 83) * size.y + _t * 360, size.y)
		draw_line(Vector2(x, y), Vector2(x - 4, y + 20), Color(0.83, 0.9, 0.94, 0.2), 1.3, true)

func _story_dishes(ground: float, supper: bool) -> void:
	var w := size.x
	for x: float in [w * 0.28, w * 0.72]:
		var c := Vector2(x, ground + 76)
		WorldArt.polygon(self, PackedVector2Array([c + Vector2(-31, -8), c + Vector2(31, -8), c + Vector2(19, 16), c + Vector2(-19, 16)]), Color("efe8d8"), 1.3)
		WorldArt.ellipse(self, c + Vector2(0, -8), Vector2(31, 9), Color("f6eedb"))
		WorldArt.ellipse(self, c + Vector2(0, -8), Vector2(25, 6), Color("d9b774"))
		for side: float in [0, 4]: draw_line(c + Vector2(20 + side, -8), c + Vector2(56 + side, -35), Color("79583d"), 2, true)
	if supper:
		for q: Array in [[0.43, Color("77935e")], [0.58, Color("cb8b4e")]]:
			var c := Vector2(w * q[0], ground + 94)
			WorldArt.ellipse(self, c, Vector2(26, 10), Color("efe8d8"))
			WorldArt.ellipse(self, c, Vector2(20, 6), q[1])


## Hành lang trước cửa phòng, mái hiên và Mướp.
func _porch() -> void:
	var w := size.x
	var g := (size.y - 430.0) * 0.6  # đủ cao để khung chữ không che nhân vật
	var rain: bool = Content.has_day(GameState.s.day) and DayDirector.info().weather == "rain"
	draw_rect(Rect2(0, 0, w, size.y), Color("35405c") if rain else Color("4b4a70"))
	for k in 5:
		draw_rect(Rect2(k * w / 5.0 + 14, g - 330 - (k % 3) * 40, w / 5.0 - 24, 340 + (k % 3) * 40), Color("2c3450") if rain else Color("3e3d60"))
		draw_rect(Rect2(k * w / 5.0 + 44, g - 250 - (k % 2) * 30, 30, 40), Color("e9bf72") if k % 2 == 0 else Color("4a4d6d"))
	if rain:
		for k in 60:
			var x := fposmod(sin(k * 12.9898) * 43758.5453, 1.0) * w
			var y := fposmod(sin(k * 78.233) * 24634.6345, 1.0) * (g + 60)
			y = fmod(y + _t * 620.0, g + 60)
			draw_line(Vector2(x, y), Vector2(x - 5, y + 26), Color(0.8, 0.88, 1, 0.35), 2, true)
	draw_rect(Rect2(0, g - 430, w, 30), Color("5b4a56"))      # mép mái hiên
	draw_rect(Rect2(0, g + 40, w, size.y), Color("7a6670"))   # sàn
	for k in 5: draw_line(Vector2(0, g + 40 + k * k * 22), Vector2(w, g + 40 + k * k * 22), Color("6b5862"), 3)
	draw_rect(Rect2(0, g - 50, w, 14), Color("4a3d4b"))       # lan can
	for k in 12: draw_rect(Rect2(k * w / 12.0 + 20, g - 40, 8, 84), Color("4a3d4b"))
	draw_rect(Rect2(w - 210, g - 400, 210, 500), Color("6b4f48"))
	draw_rect(Rect2(w - 192, g - 382, 192, 482), Color("9c6b53"))
	draw_circle(Vector2(w - 168, g - 120), 9, Color("e9c46a"), true, -1.0, true)
	draw_rect(Rect2(w - 216, g - 380, 12, 480), Color("ffd98a", 0.8))  # khe cửa sáng đèn
	draw_colored_polygon(PackedVector2Array([Vector2(w - 212, g + 100), Vector2(w - 400, g + 230), Vector2(w - 250, g + 230)]), Color(1, 0.85, 0.5, 0.18))
	if GameState.s.cat.where == "helper" and GameState.s.day >= 10:
		draw_rect(Rect2(170, g + 60, 170, 20), Color("c29a62"))
		draw_rect(Rect2(170, g - 50, 16, 180), Color("a98350"))
		draw_rect(Rect2(324, g + 60, 16, 70), Color("a98350"))
		cat(self, Vector2(262, g + 60), 1.7, "loaf", _t)
		return
	if GameState.s.cat.where == "porch":
		draw_colored_polygon(PackedVector2Array([Vector2(80, g + 40), Vector2(230, g + 40), Vector2(230, g + 150), Vector2(80, g + 150)]), Color("8a6a48"))
		draw_rect(Rect2(66, g + 26, 178, 16), Color("c39a6b"))
		draw_circle(Vector2(420, g + 176), 24, Color("d5dee0"), true, -1.0, true)
	cat(self, Vector2(320, g + 170), 2.0, "sit", _t)


## Quán trưa: hai người, một bàn inox.
func _lunch() -> void:
	var w := size.x
	var g := (size.y - 430.0) * 0.6  # đủ cao để khung chữ không che nhân vật
	draw_rect(Rect2(0, 0, w, size.y), Color("c98f63"))
	draw_rect(Rect2(0, g - 60, w, size.y), Color("7f5b50"))
	draw_rect(Rect2(50, g - 400, 250, 170), Color("f4e2b8"))
	for k in 4: draw_rect(Rect2(74, g - 376 + k * 34, 150 + (k % 2) * 40, 10), Color("b5614c"))
	draw_arc(Vector2(w - 150, g - 320), 66, 0, TAU, 32, Color("6b4b49"), 6, true)
	for k in 3:
		var a := _t * 5.0 + k * TAU / 3.0
		draw_line(Vector2(w - 150, g - 320), Vector2(w - 150, g - 320) + Vector2.from_angle(a) * 54, Color("8d6a60"), 20, true)
	_person(Vector2(w * 0.27, g + 30), CharacterArt.an_id())
	_person(Vector2(w * 0.73, g + 30), "linh")
	draw_colored_polygon(PackedVector2Array([Vector2(90, g + 40), Vector2(w - 90, g + 40), Vector2(w - 40, g + 130), Vector2(40, g + 130)]), Color("c5ccd2"))
	draw_rect(Rect2(40, g + 130, w - 80, 16), Color("9aa3ac"))
	for x: float in [w * 0.3, w * 0.7]:
		draw_colored_polygon(PackedVector2Array([Vector2(x - 40, g + 64), Vector2(x + 40, g + 64), Vector2(x + 22, g + 98), Vector2(x - 22, g + 98)]), Color("f3f1ea"))
		draw_rect(Rect2(x - 34, g + 60, 68, 9), Color("d8a24f"))
		draw_line(Vector2(x + 14, g + 60), Vector2(x + 62, g + 26), Color("7a5644"), 5, true)


## Góc lấy nước ở công ty.
func _office() -> void:
	var w := size.x
	var g := (size.y - 430.0) * 0.6  # đủ cao để khung chữ không che nhân vật
	draw_rect(Rect2(0, 0, w, size.y), Color("8797a6"))
	draw_rect(Rect2(0, g + 60, w, size.y), Color("5e6875"))
	for k in 3:
		draw_rect(Rect2(40 + k * 220, g - 420, 190, 200), Color("c7dbe4"))
		draw_line(Vector2(135 + k * 220, g - 420), Vector2(135 + k * 220, g - 220), Color("8797a6"), 8)
	draw_rect(Rect2(w / 2 - 50, g - 90, 100, 190), Color("e9edf0"))
	draw_rect(Rect2(w / 2 - 38, g - 190, 76, 100), Color("8fc3da"))
	draw_rect(Rect2(w / 2 - 26, g - 50, 52, 40), Color("5e6875"))
	var q := fmod(_t * 0.8, 1.0)
	draw_circle(Vector2(w / 2, g - 44 + q * 28), 4, Color("8fc3da"), true, -1.0, true)
	_person(Vector2(w * 0.24, g + 90), CharacterArt.an_id())
	_person(Vector2(w * 0.76, g + 90), "linh")


func _an(o: Vector2) -> void: _person(o, CharacterArt.an_id())


## Ghế cạnh cửa kính xe, đèn đường trôi qua.
func _bus() -> void:
	var w := size.x
	var g := (size.y - 430.0) * 0.6
	var sad := Atmosphere.tone() in ["buon", "kinh_di"]
	draw_rect(Rect2(0, 0, w, size.y), Color("4b4660"))
	draw_rect(Rect2(40, g - 400, w - 80, 380), Color("23304a") if sad else Color("e2976c"))
	for k in 6:
		var x := fposmod(k * 150.0 - _t * 90.0, w + 60.0) - 30.0
		if x > 50 and x < w - 130: draw_rect(Rect2(x, g - 180 - (k % 3) * 50, 80, 160 + (k % 3) * 50), Color("1a2338") if sad else Color("b56f5c"))
	for k in 5:
		var x := fposmod(k * 170.0 - _t * 260.0, w) 
		if x > 60 and x < w - 60: draw_circle(Vector2(x, g - 300), 9, Color("ffd98a", 0.9), true, -1.0, true)
	draw_rect(Rect2(w / 2 - 8, g - 400, 16, 380), Color("4b4660"))
	draw_rect(Rect2(0, g + 40, w, size.y), Color("35314a"))
	draw_rect(Rect2(w * 0.5 - 130, g - 90, 260, 300), Color("7a4f5e"))
	_an(Vector2(w * 0.5, g + 130))
	draw_rect(Rect2(w * 0.5 - 150, g + 130, 300, 90), Color("8d5d6c"))
	var s := GameState.s
	if GameState.val("ended") == "ba_dua":
		draw_line(Vector2(w * 0.5, g + 126), Vector2(w * 0.5, g + 86), Color("5f9a5c"), 28, true)
		draw_rect(Rect2(w * 0.5 - 22, g + 118, 44, 34), Color("c4694a"))
		cat(self, Vector2(w * 0.83, g + 200), 1.7, "sit", _t)
		for k in 6: draw_line(Vector2(w * 0.83 - 60 + k * 24, g + 100), Vector2(w * 0.83 - 60 + k * 24, g + 206), Color("c9c2d6"), 4, true)
		draw_rect(Rect2(w * 0.83 - 66, g + 92, 132, 12), Color("c9c2d6"))
	else:
		draw_rect(Rect2(w * 0.5 - 52, g + 70, 104, 84), Color("5d6f8a"))
		draw_rect(Rect2(w * 0.5 - 30, g + 100, 60, 36), Color("506079"))


## Bữa tối có hai người, đèn treo ấm.
func _supper(wall: Color, floor_: Color, identity: String) -> void:
	var w := size.x
	var g := (size.y - 430.0) * 0.6
	draw_rect(Rect2(0, 0, w, size.y), wall)
	draw_rect(Rect2(0, g - 30, w, size.y), floor_)
	draw_line(Vector2(w / 2, 0), Vector2(w / 2, g - 330), Color("4a3b45"), 5)
	for r: float in [230.0, 150.0, 90.0]: draw_circle(Vector2(w / 2, g - 290), r, Color(1, 0.86, 0.5, 0.10), true, -1.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(w / 2 - 34, g - 340), Vector2(w / 2 + 34, g - 340), Vector2(w / 2 + 72, g - 286), Vector2(w / 2 - 72, g - 286)]), Color("ffd98a"))
	if kind == "home":
		draw_rect(Rect2(40, g - 330, 130, 300), Color("dfe5e2"))
		draw_line(Vector2(40, g - 220), Vector2(170, g - 220), Color("aeb9b6"), 4)
		if GameState.val("flags.day7") == "photo": draw_rect(Rect2(66, g - 306, 74, 58), Color("a57a66")); draw_rect(Rect2(74, g - 298, 58, 42), Color("ffd98a"))
	else:
		draw_rect(Rect2(50, g - 360, 150, 190), Color("d9b48c"))
		draw_rect(Rect2(62, g - 348, 126, 166), Color("3c4468"))
		draw_rect(Rect2(90, g - 270, 28, 34), Color("ffd98a"))
	_an(Vector2(w * 0.27, g + 30))
	_person(Vector2(w * 0.73, g + 30), identity)
	draw_colored_polygon(PackedVector2Array([Vector2(90, g + 40), Vector2(w - 90, g + 40), Vector2(w - 40, g + 130), Vector2(40, g + 130)]), Color("a9785a"))
	draw_rect(Rect2(40, g + 130, w - 80, 16), Color("7d5743"))
	for q: Array in [[0.28, 74, Color("f3f1ea")], [0.72, 74, Color("f3f1ea")], [0.42, 62, Color("6d9a5e")], [0.58, 66, Color("e2894a")], [0.5, 96, Color("d8a24f")]]:
		var c := Vector2(w * q[0], g + q[1])
		draw_colored_polygon(PackedVector2Array([c + Vector2(-36, -6), c + Vector2(36, -6), c + Vector2(20, 18), c + Vector2(-20, 18)]), Color("f3f1ea"))
		draw_rect(Rect2(c + Vector2(-31, -10), Vector2(62, 9)), q[2])
		for k in 2: draw_arc(c + Vector2(-8 + k * 16, -26 - fposmod(_t * 14.0 + k * 9, 20.0)), 7, -PI / 2, PI / 2, 8, Color(1, 1, 1, 0.22), 3, true)
	if kind == "dinner" and GameState.s.cat.where == "room": cat(self, Vector2(w * 0.5, g + 200), 1.7, "sit", _t)


## Cầu thang khu trọ, An ở lưng chừng.
func _stairs() -> void:
	var w := size.x
	var g := (size.y - 430.0) * 0.6
	draw_rect(Rect2(0, 0, w, size.y), Color("4f4a63"))
	draw_rect(Rect2(w - 210, g - 40, 150, 260), Color("ffd98a"))
	for r: float in [260.0, 180.0]: draw_circle(Vector2(w - 135, g + 120), r, Color(1, 0.85, 0.5, 0.08), true, -1.0, true)
	for k in 9:
		var y := g - 250 + k * 56
		draw_rect(Rect2(0, y, 60 + k * 62, size.y), Color("6b6076").darkened(0.05 * (k % 2)))
		draw_rect(Rect2(0, y, 60 + k * 62, 8), Color("8c7f97"))
	draw_line(Vector2(30, g - 400), Vector2(w - 40, g + 160), Color("3a3448"), 12, true)
	for k in 7: draw_line(Vector2(60 + k * 92, g - 374 + k * 76), Vector2(60 + k * 92, g - 230 + k * 82), Color("3a3448"), 6, true)
	_an(Vector2(w * 0.40, g + 66))
	if CharacterArt.speaker_id(speaker) == "uncle": _person(Vector2(w * 0.78, g + 100), "uncle")


func _person(o: Vector2, identity: String) -> void:
	var talking := CharacterArt.speaker_id(speaker) == identity and speaker != ""
	CharacterArt.person(self, o, identity, _t, talking)


## Mướp, vẽ lên bất kỳ canvas nào. o là điểm chạm đất. kiểu: "sit", "loaf"
static func cat(ci: CanvasItem, o: Vector2, k: float, how: String, t: float, flip: bool = false) -> void:
	if flip:  # vẽ gương quanh điểm chạm đất
		ci.draw_set_transform(Vector2(o.x * 2.0, 0), 0.0, Vector2(-1, 1))
		cat(ci, o, k, how, t, false)
		ci.draw_set_transform(Vector2.ZERO)
		return
	if CatArt.draw(ci, o, k, how, t): return
	var fur := Color("a88d6c")
	var dark := Color("655247")
	var light := Color("eee1c8")
	var tail := sin(t * 1.7) * 5.0
	var ear := 3.0 if fmod(t, 5.3) > 5.1 else 0.0
	var shut_eyes := how in ["loaf", "lick", "eat"] or fmod(t, 3.7) > 3.55
	var head: Vector2
	if how in ["walk", "pounce", "eat"]:
		var st := sin(t * 13.0) * 6.0 if how == "walk" else 0.0
		var hop := absf(sin(t * 13.0)) * 1.5 if how == "walk" else (9.0 if how == "pounce" else 0.0)
		var body := o + Vector2(0, -15 - hop) * k
		for q: Array in [[-10.0, st], [-7.0, -st], [9.0, -st], [12.0, st]]:
			ci.draw_line(body + Vector2(q[0], 3) * k, o + Vector2(q[0] + q[1] + (-8.0 if how == "pounce" and q[0] < 0 else 0.0), -hop * 0.6) * k, fur.darkened(0.08), 4.5 * k, true)
		ci.draw_line(body + Vector2(-10, 0) * k, body + Vector2(12, 0) * k, fur, 15 * k, true)
		ci.draw_circle(body + Vector2(-10, 0) * k, 7.5 * k, fur, true, -1.0, true)
		ci.draw_circle(body + Vector2(12, 0) * k, 7.5 * k, fur, true, -1.0, true)
		for x: float in [-3.0, 3.0, 9.0]: ci.draw_line(body + Vector2(x, -7) * k, body + Vector2(x + 1, -1) * k, dark, 2 * k, true)
		ci.draw_polyline(PackedVector2Array([body + Vector2(17, -2) * k, body + Vector2(25, -10) * k, body + Vector2(26 + tail * 0.6, -21) * k]), dark, 5 * k, true)
		head = body + (Vector2(-17, 7 + sin(t * 9.0) * 1.5) if how == "eat" else Vector2(-16, -8)) * k
	elif how == "sit" or how == "lick":
		ci.draw_polyline(PackedVector2Array([o + Vector2(14, -5) * k, o + Vector2(28, -7) * k, o + Vector2(33 + tail * 0.3, -18) * k]), dark, 6 * k, true)
		ci.draw_circle(o + Vector2(2, -13) * k, 14 * k, fur, true, -1.0, true)
		ci.draw_line(o + Vector2(-5, -20) * k, o + Vector2(-6, -3) * k, fur, 9 * k, true)
		ci.draw_line(o + Vector2(4, -20) * k, o + Vector2(4, -3) * k, fur, 9 * k, true)
		ci.draw_circle(o + Vector2(-1, -16) * k, 6 * k, light, true, -1.0, true)
		for q: float in [-24.0, -18.0]: ci.draw_line(o + Vector2(8, q) * k, o + Vector2(15, q + 5) * k, dark, 2 * k, true)
		head = o + Vector2(-1, -34) * k
		if how == "lick":  # liếm chân trước
			var q := 0.5 + 0.5 * sin(t * 5.0)
			ci.draw_line(o + Vector2(-5, -18) * k, o + Vector2(-11, -25 - q * 3.0) * k, fur, 7 * k, true)
			head = o + Vector2(-4, -32 + q * 2.0) * k
	else:
		ci.draw_line(o + Vector2(-12, -9) * k, o + Vector2(14, -9) * k, fur, (18 + sin(t * 2.0) * 1.2) * k, true)
		ci.draw_circle(o + Vector2(-12, -9) * k, 9 * k, fur, true, -1.0, true)
		ci.draw_circle(o + Vector2(14, -10) * k, 10 * k, fur, true, -1.0, true)
		ci.draw_polyline(PackedVector2Array([o + Vector2(22, -5) * k, o + Vector2(14, 0) * k, o + Vector2(-2 + tail * 0.4, 0) * k]), dark, 5 * k, true)
		for x: float in [2.0, 8.0, 14.0]: ci.draw_line(o + Vector2(x, -18) * k, o + Vector2(x + 2, -11) * k, dark, 2 * k, true)
		head = o + Vector2(-15, -17) * k
	for sx: float in [-1.0, 1.0]:
		ci.draw_colored_polygon(PackedVector2Array([head + Vector2(sx * 10, -3) * k, head + Vector2(sx * 9 + (ear if sx > 0 else 0.0), -16) * k, head + Vector2(sx * 1.5, -9) * k]), fur)
	for sx: float in [-1.0, 1.0]:
		ci.draw_colored_polygon(PackedVector2Array([head + Vector2(sx * 8.3, -5) * k, head + Vector2(sx * 8, -12.8) * k, head + Vector2(sx * 3, -8) * k]), Color("c39783"))
	ci.draw_circle(head, 11 * k, fur, true, -1.0, true)
	ci.draw_circle(head + Vector2(0, 4) * k, 5.5 * k, light, true, -1.0, true)
	for x: float in [-3.5, 0.0, 3.5]: ci.draw_line(head + Vector2(x, -10) * k, head + Vector2(x * 0.8, -5.5) * k, dark, 1.6 * k, true)
	for sx: float in [-4.6, 4.6]:
		if shut_eyes: ci.draw_line(head + Vector2(sx - 2, 0) * k, head + Vector2(sx + 2, 0) * k, Color("3a3040"), 1.5 * k, true)
		else:
			ci.draw_circle(head + Vector2(sx, 0) * k, 2.5 * k, Color("d9c25a"), true, -1.0, true)
			ci.draw_circle(head + Vector2(sx, 0) * k, 1.4 * k, Color("2b2438"), true, -1.0, true)
	ci.draw_circle(head + Vector2(0, 3) * k, 1.3 * k, Color("b77866"), true, -1.0, true)
	for side: float in [-1.0, 1.0]:
		ci.draw_line(head + Vector2(side * 3, 5) * k, head + Vector2(side * 12, 3) * k, Color(light, 0.85), 0.8 * k, true)
		ci.draw_line(head + Vector2(side * 3, 6) * k, head + Vector2(side * 12, 7) * k, Color(light, 0.85), 0.8 * k, true)
		ci.draw_line(head + Vector2(side * 7, -3) * k, head + Vector2(side * 10, -1) * k, dark, 1.3 * k, true)


func _alley() -> void:
	var w := size.x
	var h := size.y
	var g := h * 0.27   # Framing keeps the seated seller visible above a long dialogue panel.
	var cx := w * 0.5
	var bands := 24
	for i in bands:
		var t := i / float(bands)
		draw_rect(Rect2(0, g * t, w, g / bands + 1), Color("3b3a63").lerp(Color("ef9f74"), pow(t, 1.4)))
	draw_colored_polygon(PackedVector2Array([Vector2(0, h), Vector2(w, h), Vector2(w, g + 60), Vector2(cx + 90, g - 60), Vector2(cx - 90, g - 60), Vector2(0, g + 60)]), Color("6a5866"))
	draw_colored_polygon(PackedVector2Array([Vector2(0, g + 60), Vector2(cx - 90, g - 60), Vector2(cx - 90, g - 280), Vector2(0, g - 480)]), Color("6d5a75"))
	draw_colored_polygon(PackedVector2Array([Vector2(w, g + 60), Vector2(cx + 90, g - 60), Vector2(cx + 90, g - 240), Vector2(w, g - 430)]), Color("594b68"))
	draw_rect(Rect2(cx - 90, g - 190, 180, 130), Color("85677a"))
	for q: Array in [[60, -330, 90, 100], [180, -270, 60, 76]]:
		draw_rect(Rect2(q[0], g + q[1], q[2], q[3]), Color("f2c879"))
		draw_line(Vector2(q[0] + q[2] / 2.0, g + q[1]), Vector2(q[0] + q[2] / 2.0, g + q[1] + q[3]), Color("6d5a75"), 5)
	draw_rect(Rect2(w - 150, g - 260, 84, 96), Color("4a3e59"))
	# dây điện và đèn đường
	for k in 3:
		draw_polyline(PackedVector2Array([Vector2(0, g - 500 + k * 16), Vector2(cx, g - 420 + k * 18), Vector2(w, g - 470 + k * 14)]), Color("2c2740"), 2.5, true)
	draw_line(Vector2(w - 190, g + 20), Vector2(w - 190, g - 380), Color("332c45"), 9)
	draw_line(Vector2(w - 190, g - 380), Vector2(w - 260, g - 392), Color("332c45"), 7)
	for r: float in [150.0, 100.0, 56.0, 20.0]:
		draw_circle(Vector2(w - 262, g - 380), r, Color(1, 0.85, 0.5, 0.09 if r > 20 else 1.0), true, -1.0, true)
	for k in 5:  # thiêu thân quanh đèn, lá rơi
		draw_circle(Vector2(w - 262, g - 380) + Vector2(cos(_t * (1.7 + k * 0.4) + k) * (26 + k * 9), sin(_t * (2.3 + k * 0.3) + k * 2.0) * (18 + k * 7)), 2.2, Color(1, 0.95, 0.75, 0.8), true, -1.0, true)
	for k in 4:
		var q := fposmod(_t * 0.09 + k * 0.27, 1.0)
		var at := Vector2(80 + k * 170 + sin(_t * 1.3 + k) * 40, lerpf(g - 420, g + 200, q))
		draw_line(at, at + Vector2.from_angle(_t * 1.5 + k) * 11, Color("c98a4a", 0.8), 5, true)
	_pots(Vector2(cx - 250, g + 120))
	_granny(Vector2(cx - 20, g + 130))


func _pots(o: Vector2) -> void:
	draw_rect(Rect2(o + Vector2(-20, 0), Vector2(210, 14)), Color("8a634d"))
	draw_rect(Rect2(o + Vector2(-20, 74), Vector2(250, 14)), Color("8a634d"))
	for k in 4:
		var c := o + Vector2(8 + k * 48, 0)
		WorldArt.foliage(self, c + Vector2(0, -30), 0.88, Color("658556").lightened(0.04 * k))
		_pot(c, 1.0)
	for k in 5:
		var small := k == 4
		var c := o + Vector2(4 + k * 48, 74)
		var r := 9.0 if small else 14.0
		draw_line(c + Vector2(0, -24), c + Vector2(0, -34 if small else -52), Color("5f9a5c"), r * 2, true)
		draw_circle(c + Vector2(0, -34 if small else -52), r, Color("5f9a5c"), true, -1.0, true)
		_pot(c, 0.65 if small else 0.9)


func _pot(c: Vector2, k: float) -> void:
	WorldArt.polygon(self, PackedVector2Array([c + Vector2(-20, -30) * k, c + Vector2(20, -30) * k, c + Vector2(14, 0) * k, c + Vector2(-14, 0) * k]), Color("bd7953"))
	WorldArt.ellipse(self, c + Vector2(0, -31) * k, Vector2(21, 6) * k, Color("d4996b"))
	WorldArt.ellipse(self, c + Vector2(0, -31) * k, Vector2(16, 3) * k, Color("70503b"))


func _granny(o: Vector2) -> void:
	# A seated adult figure, using the same painted identity as her dialogue portrait.
	draw_rect(Rect2(o + Vector2(28, 30), Vector2(104, 12)), Color("a75649"))
	for x: float in [34.0, 118.0]: draw_rect(Rect2(o + Vector2(x, 40), Vector2(9, 48)), Color("89483e"))
	for q: Array in [[Vector2(61, 25), Vector2(43, 83)], [Vector2(95, 25), Vector2(100, 83)]]:
		draw_line(o + q[0], o + q[1], Color("4d4850"), 19, true)
		draw_circle(o + q[1], 9, Color("463d3c"), true, -1.0, true)
	CharacterArt.person(self, o + Vector2(80, 76), "granny", _t, CharacterArt.speaker_id(speaker) == "granny")
