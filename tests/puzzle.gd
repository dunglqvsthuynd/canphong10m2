extends Node
## Sáu câu đố của cái tủ: máy giải bằng ngón tay qua đúng luồng game thật, thử cả làm sai, bỏ dở, xin gợi ý tới cùng. Có thư mục thì chụp ảnh.
var bad := 0
var out := ""
var game: Node
var m: MiniGame


func err(t: String) -> void:
	bad += 1
	print("LỖI ", t)


func _w(t: float) -> void: await get_tree().create_timer(t).timeout


func _tap(p: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = get_viewport().get_screen_transform() * (m.pad.global_position + p)
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame


func _shot(n: String) -> void:
	if out == "": return
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])


func _dial(want: Array, top: int, low: int) -> void:
	var r := m.riddle
	for i in 4:
		while r.s.v[i] != want[i]:
			var before: int = r.s.v[i]
			await _tap(r._arrow(i, want[i] > r.s.v[i]).get_center())
			if r.s.v[i] == before:
				err("vặn không ăn")
				return
	if top < low: err("sai")


## Người chơi giỏi: chỉ dùng luật, không nhìn đáp án (trừ ghép ảnh và nghe gõ là nhìn/đếm trực tiếp).
func _solve(k: String) -> void:
	var r := m.riddle
	match k:
		"so":
			await _tap(r._go().get_center())
			if m._said != "": err("0000 mà mở được")
			await _dial([2, 8, 1, 9], 9, 0)
			await _tap(r._go().get_center())
		"ghep":
			for i in 9:
				var j: int = r.s.v.find(i)
				if j != i and r.s.pick >= 0 and not r.s.spun: err("còn cầm mảnh cũ")
				if j != i:
					await _tap(r._tile(i).get_center())
					await _tap(r._tile(j).get_center())
				if r.s.r[i] != 0 and m._said == "":
					await _tap(r._tile(i).get_center())
					while r.s.r[i] != 0: await _tap(r._tile(i).get_center())
					if m._said != "": break
		"cau_dao":
			# giải bằng cách thử hết 512 tổ hợp trên những đèn đang thấy
			var lit := []
			for i in 9: lit.append(r.lit(i))
			for mask in 512:
				var ok := true
				for i in 9:
					var n := 0
					for j in 9:
						@warning_ignore("integer_division")
						if (mask >> j) & 1 and absi(i % 3 - j % 3) + absi(i / 3 - j / 3) <= 1: n += 1
					if (n % 2 == 0) != lit[i]: ok = false
				if not ok: continue
				for j in 9:
					if (mask >> j) & 1: await _tap(r._switch(j).get_center())
				break
		"thu_tu":
			await _tap(r._go().get_center())
			if m._said != "": err("xếp sai mà qua")
			for i in 6:
				if r.s.v[i] == i: continue
				var j: int = r.s.v.find(i)
				await _tap(r._seat(i).get_center())
				await _tap(r._seat(j).get_center())
			await _tap(r._go().get_center())
		"mat_ma":
			await _tap(r._letter(1).get_center())
			if r.s.n != 0: err("sai chữ mà qua")
			while m._said == "":
				var p := r._pair(r.s.n)
				await _tap(r._letter((int(p[0]) - 1) * 5 + int(p[1]) - 1).get_center())
		"khoa":
			var left := []
			for a in range(1, 7):
				for b in range(1, 7):
					for c in range(1, 7):
						for d in range(1, 7):
							if a != b and a != c and a != d and b != c and b != d and c != d: left.append([a, b, c, d])
			while m._said == "" and not left.is_empty():
				await _dial(left[0], 6, 1)
				await _tap(r._go().get_center())
				if r.s.log.is_empty(): return
				var q: Array = r.s.log[-1]
				await _shot("khoa_%d" % r.s.log.size())
				left = left.filter(func(x: Array) -> bool:
					var right := 0
					var near := 0
					for i in 4:
						if x[i] == q[0][i]: right += 1
						elif x.has(q[0][i]): near += 1
					return right == q[1] and near == q[2])


func _day(d: int) -> void:
	GameState.s.merge({"day": d, "phase": "free", "turns": 3, "turns_max": 3, "done": [], "dialogue": {}}, true)
	game._refresh()
	game._set_play(true)


func _open(i: int) -> void:
	game._do(ActivityController.find("rid_%d" % i))
	var end := Time.get_ticks_msec() + 6000
	while not (m.visible and m._on) and Time.get_ticks_msec() < end: await get_tree().process_frame
	if not m._on: err("câu %d không mở" % i)


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if not a.is_empty(): out = a[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	SaveManager.enabled = false
	Input.emulate_mouse_from_touch = true
	Settings.reduce_motion = true
	Settings.text_speed = 0.0
	Settings.music = 0.0
	Settings.sound = 0.0
	GameState.new_game("nu")
	GameState.s.phase = "free"
	GameState.s.flags["note"] = 5
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await _w(0.4)
	m = game.mini
	var kinds := MiniPuzzle.GUIDE.keys()
	for k in 6:
		_day(6 + k)
		await _open(k + 1)
		if m.kind != kinds[k]: err("câu %d ra trò %s" % [k + 1, m.kind])
		await _w(0.9)
		await _shot(kinds[k] + "_dau")
		# mọi chỗ bấm nằm trong khung và đủ to
		var r := m.riddle
		var spots: Array = []
		match m.kind:
			"so", "khoa":
				for i in 4: spots.append_array([r._arrow(i, true), r._arrow(i, false)])
			"ghep": for i in 9: spots.append(r._tile(i))
			"cau_dao": for i in 9: spots.append(r._switch(i))
			"thu_tu": for i in 6: spots.append(r._seat(i))
			"mat_ma": for i in 22: spots.append(r._letter(i))
		if m.kind not in ["ghep", "cau_dao"]: spots.append(r._go())
		for q: Rect2 in spots:
			if not Rect2(Vector2.ZERO, m.pad.size).encloses(q): err("%s tràn khung %s / %s" % [m.kind, q, m.pad.size])
			if minf(q.size.x, q.size.y) < 48.0: err("%s nút nhỏ %s" % [m.kind, q.size])
		# bỏ dở rồi vào lại phải còn nguyên
		if m.kind == "thu_tu":
			await _tap(r._seat(0).get_center())
			await _tap(r._seat(1).get_center())
			var was := str(r.s.v)
			m.leave()
			await _w(0.4)
			if game.busy: err("bỏ dở mà kẹt")
			await _open(k + 1)
			if str(r.s.v) != was: err("bỏ dở mất công")
		await _solve(m.kind)
		if m._said == "": err("%s giải đúng mà không xong" % kinds[k])
		await _shot(kinds[k] + "_xong")
		await _w(1.6)
		var end := Time.get_ticks_msec() + 9000
		while game.busy and Time.get_ticks_msec() < end:
			if game.dialogue.visible:
				if game.dialogue._choices.visible: game.dialogue._answer(0)
				else: game.dialogue.tap()
			await get_tree().process_frame
		if game.busy or Riddles.solved() != k + 1: err("câu %d xong mà kẹt hoặc chưa ghi" % (k + 1))
		if Riddles.goal() != "" and Riddles.rested(): err("một tối hai câu")
	game._open_journal()
	await _w(0.4)
	await _shot("so_tay")
	game.sheet.close()
	# xin gợi ý tới cùng thì trò nào cũng phải có lối ra
	for k: String in kinds:
		m.play(k, {"label": "Thử"})
		await _w(0.15)
		var said := {}
		for i in 30:
			if m._said != "": break
			m._skip.pressed.emit()
			if m._guide.text == "": err(k + " gợi ý trống")
			said[m._guide.text] = true
			await get_tree().process_frame
			if k == "cau_dao" and m.riddle.s.show >= 0: await _tap(m.riddle._switch(m.riddle.s.show).get_center())
		if k in ["ghep", "cau_dao"] and m._said == "": err(k + " gợi ý hết mà chưa ra")
		if said.size() < 2: err(k + " gợi ý không rõ dần")
		m.leave()
		await _w(1.6)
	# ổ khóa: hết tám lần thì đổi số, làm lại
	m.play("khoa", {"label": "Thử"})
	await _w(0.15)
	m.riddle.s.code = [3, 4, 5, 6]
	for i in 8:
		await _dial([1, 2, 3, 4], 6, 1)
		await _tap(m.riddle._go().get_center())
	if m._said != "" or not m.riddle.s.log.is_empty(): err("hết lượt mà không làm lại")
	print("XONG câu đố, lỗi ", bad)
	get_tree().quit(1 if bad else 0)
