extends Node
## Chơi thật bảy trò chơi nhỏ bằng ngón tay (sự kiện chạm), cả chơi tốt lẫn chơi hỏng, rồi giải trọn chuyện giấy của T. qua giao diện.

var bad := 0
var out: String
var game: Node
var m: MiniGame


func err(t: String) -> void:
	bad += 1
	print("LỖI ", t)


func _w(t: float) -> void: await get_tree().create_timer(t).timeout


func _touch(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = get_viewport().get_screen_transform() * p
	e.pressed = down
	Input.parse_input_event(e)
	await get_tree().process_frame


func _drag(p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.position = get_viewport().get_screen_transform() * p
	Input.parse_input_event(e)
	await get_tree().process_frame


func _tap(p: Vector2) -> void:
	await _touch(p, true)
	await _touch(p, false)


func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])


## Máy chơi như người: chỉ nhìn trạng thái đang hiện, chỉ chạm.
func bot(good: bool, snap: String) -> void:
	var o := m.pad.global_position
	var mid := o + m.pad.size / 2.0
	var end := Time.get_ticks_msec() + 24000
	var down := false
	var shot := snap == ""
	while m.visible and m._said == "" and Time.get_ticks_msec() < end:
		if not shot and m._t > (0.8 if m.kind == "slice" else 1.6):
			shot = true
			await _shot(snap)
		match m.kind:
			"stove":
				var want := m.a < m._zone() if good else true
				if want != down:
					down = want
					await _touch(mid, down)
			"slice":
				if absf(m._blade() - 0.2 * (m.marks.size() + 1)) < 0.03 or (not good and m._t > 0.6): await _tap(mid)
			"unpack":
				for q: Dictionary in m.things.duplicate():
					if q.done: continue
					var tries := [q.slot] if good else [(q.slot + 1) % 4, q.slot]
					for s: int in tries:
						if q.done or not m.visible: break
						var from: Vector2 = o + q.at
						await _touch(from, true)
						for k in 6: await _drag(from.lerp(o + m.marks[s], (k + 1) / 6.0))
						if snap != "" and not shot:
							shot = true
							await _shot(snap)
						await _touch(o + m.marks[s], false)
			"rain":
				if m.pick < 0: await _tap(o + Vector2(m.pad.size.x * 0.3, 80))
				elif good and m._stuck(): await _tap(mid)
				elif not good: await _tap(mid)
			"lights":
				if m._t > m._shown() + 0.1:
					var i: int = m.marks[m.n] if good else (m.marks[m.n] + 1) % 6
					await _tap(o + m._pane(i).get_center())
			"pour":
				if not down:
					down = true
					await _touch(mid, true)
				elif good and m.a > m.c - 0.04 and m.n == 0: await _touch(mid, false)
			"knock":
				if m.things.is_empty():
					for gap: float in ([0.2, 0.7, 0.7, 0.2, 0.0] if good else [0.2, 0.2, 0.2, 0.0]):
						await _tap(mid)
						await _w(gap)
					if snap != "": await _shot(snap)
					shot = true
					if not good:
						await _w(2.0)
						return
		await get_tree().process_frame
	if down: await _touch(mid, false)
	if m.visible and m._said == "": err("%s chơi mãi không xong" % m.kind)


func _until_free() -> void:
	var end := Time.get_ticks_msec() + 15000
	while game.busy and Time.get_ticks_msec() < end:
		if game.mini.visible: return
		if game.card.visible: game.card_tapped.emit()
		elif game.dialogue.visible:
			if game.dialogue._choices.visible: game.dialogue._answer(0)
			else: game.dialogue.tap()
		await get_tree().process_frame
	if game.busy: err("kẹt, chưa trả quyền chơi")


func _day(d: int) -> void:
	GameState.s.merge({"day": d, "phase": "free", "turns": 3, "turns_max": 3, "done": [], "dialogue": {}}, true)
	game._refresh()
	game._set_play(true)


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	SaveManager.path = "user://test_mini.json"
	SaveManager.enabled = false
	Input.emulate_mouse_from_touch = true
	Settings.reduce_motion = true
	MiniGame.force_lv = 0
	for x in OS.get_cmdline_user_args():
		if x.begins_with("muc"): MiniGame.force_lv = int(x.substr(3))
	Settings.text_speed = 0.0
	Settings.music = 0.0
	Settings.sound = 0.0
	GameState.new_game("nu")
	GameState.s.phase = "free"
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await _w(0.5)
	m = game.mini
	if "tro" in OS.get_cmdline_user_args():
		for id: String in ["cook_noodle", "cook_bread", "tidy", "window_sit", "window_rain", "plant_water"]:
			for good in ([true] if MiniGame.force_lv > 0 else [true, false]):
				_day(4 if id == "window_rain" else 5)
				var a := ActivityController.find("window_sit" if id == "window_rain" else id)
				var got: Array = []
				var run := func() -> void: got.append(await m.play(MiniGame.kind_of(a), a))
				run.call()
				await _w(0.15)
				await bot(good, id if good else "")
				await _w(1.4)
				var fine: bool = got == ["good"] if good else (got == ["bad"] or got == ["ok"])
				if not fine: err("%s chơi %s ra %s" % [id, "tốt" if good else "hỏng", got])
	else:
		_day(1)
		await _shot("toi_1")
		var goals: Array = [Notes.goal()]
		for step: Array in [[1, "note_1"], [1, "cook_noodle"], [2, "note_2"], [2, "tidy"], [3, "note_3"], [3, "window_sit"], [4, "note_4"], [5, "note_5"]]:
			_day(step[0])
			var a := ActivityController.find(step[1])
			if not ActivityController.at_spot(a.spot).has(a): err("tối %d chưa thấy %s" % step)
			game._do(a)
			if a.has("mini"):
				while not (m.visible and m._on): await get_tree().process_frame
				if m.kind == "knock":
					await bot(false, "")
					if m._skip.visible or not m.visible: err("gõ sai mà vẫn qua")
				await bot(true, "tuong" if m.kind == "knock" else "")
				await _w(1.3)
			await _until_free()
			if goals[-1] != Notes.goal(): goals.append(Notes.goal())
			if step[1] == "note_1":
				await _w(0.2)
				await _shot("nhiem_vu")
		print("nhiệm vụ: ", goals)
		if Notes.found() != 5 or Ending.resolve("home") != "go_tuong": err("giải xong mà chưa mở kết: %d %s" % [Notes.found(), Ending.resolve("home")])
		game._open_journal()
		await _w(0.4)
		await _shot("so")
	print("XONG trò chơi, lỗi ", bad)
	get_tree().quit(1 if bad else 0)
