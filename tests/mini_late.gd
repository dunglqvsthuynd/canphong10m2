extends Node
## Các trò của tối 6-15: máy chơi bằng sự kiện chạm, tốt rồi hỏng; sau đó đi qua mọi câu chuyện có trò và thử tải lại giữa chừng.
## -- <thư mục ảnh> [chuyen]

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
	e.position = get_viewport().get_screen_transform() * (m.pad.global_position + p)
	e.pressed = down
	Input.parse_input_event(e)
	await get_tree().process_frame


func _drag(p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.position = get_viewport().get_screen_transform() * (m.pad.global_position + p)
	Input.parse_input_event(e)
	await get_tree().process_frame


func _tap(p: Vector2) -> void:
	await _touch(p, true)
	await _touch(p, false)


func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])


func bot(good: bool, snap: String) -> void:
	var l := m.late
	var w := m.pad.size.x
	var h := m.pad.size.y
	var mid := Vector2(w, h) / 2.0
	var end := Time.get_ticks_msec() + 26000
	var held := false
	var known := {}
	var right := m.pick
	var shot := snap == ""
	var nodded := {}
	while m.visible and m._said == "" and Time.get_ticks_msec() < end:
		if not shot and m._t > (5.4 if m.kind == "count" else (0.5 if m.kind == "tune" else 2.3)):
			shot = true
			await _shot(snap)
		match m.kind:
			"pairs":
				if m.marks.size() == 2:
					await get_tree().process_frame
					continue
				var open := []
				for i in m.things.size():
					if not m.things[i].up: open.append(i)
				var i: int = open[0]
				if good and m.marks.size() == 1:
					for j: int in open:
						if known.has(j) and m.things[j].k == m.things[m.marks[0]].k: i = j
					if known.size() < m.things.size():
						for j: int in open:
							if not known.has(j) and i == open[0]: i = j
				elif not good and m.marks.size() == 1:
					for j: int in open:
						if (m.things[j].k == m.things[m.marks[0]].k) == (m.miss >= 10): i = j
				if m.marks.is_empty() or m.marks[0] != i:
					known[i] = true
					await _tap(l._card(i).get_center())
			"catch":
				if good:
					for i in m.things.size():
						if m.visible and m._said == "" and l._alive(i) and not m.things[i].got: await _tap(l._where(i))
			"photo":
				if m._t >= m.b and (absf(l.angle()) < 0.02 if good else absf(l.angle()) > 0.15): await _tap(mid)
			"carry":
				if good:
					held = true
					var side := w * 0.9 if m.a + m.b * 0.5 < 0.0 else w * 0.1
					await _touch(Vector2(side, h / 2.0), true)
					await _touch(Vector2(side, h / 2.0), false)
					await _touch(Vector2(side, h / 2.0), true)
			"coax":
				var want := l.eye() < 0.9 if good else true
				if want != held:
					held = want
					await _touch(mid, held)
			"count":
				if m._t > 5.6: await _tap(l._answer(right if good else (0 if right >= 2 else 3)).get_center())
			"cut":
				if not held:
					held = true
					await _touch(l.path[0], true)
				elif m.n < l.path.size(): await _drag(l.path[m.n] + (Vector2.ZERO if good else (Vector2(0, -32) if m.n in range(14, 33) else Vector2(32, 0))))
			"pet":
				if not held:
					held = true
					await _touch(mid, true)
				else: await _drag(mid + Vector2(sin(m._t * (3.0 if good else (28.0 if m.c < 1.5 else 3.0))) * 90.0, 0))
			"split":
				if m.a < 0.25:
					var goal := 0.02
					while goal < 0.98:
						m.a = goal
						if l.share() >= (0.5 if good else 0.8): break
						goal += 0.005
					m.a = 0.2
					await _touch(Vector2(30 + (w - 60) * 0.2, h * 0.3), true)
					await _drag(Vector2(30 + (w - 60) * goal, h * 0.3))
					await _touch(Vector2(30 + (w - 60) * goal, h * 0.3), false)
					if snap != "":
						shot = true
						await _shot(snap)
				await _tap(l._lock().get_center())
			"tune":
				if m._t < 0.7: pass
				elif good or m._t > 19.0:
					if not held:
						held = true
						await _touch(Vector2(40, h * 0.76), true)
					else: await _drag(Vector2(40 + (w - 80) * m.b, h * 0.76))
			"nod":
				if good:
					for q: Dictionary in m.marks:
						if not q.hit and absf(m._t - float(q.at)) < 0.08 and not nodded.has(q.at):
							nodded[q.at] = true
							await _tap(mid)
			"sun":
				if not held:
					held = true
					await _touch(mid, true)
				else: await _drag(Vector2(l.sun_x() if good else w - l.sun_x(), h / 2.0))
			"peel":
				for q: Dictionary in m.things.duplicate():
					if not m.visible or m._said != "": break
					await _touch(q.at, true)
					var far := 0.0
					while far < 150.0 and m._said == "":
						far += 4.0 if good else 60.0
						await _drag(q.at + (mid - q.at).normalized() * minf(far, 150.0))
						if not shot and far > 60.0:
							shot = true
							await _shot(snap)
					await _w(0.1)
					await _touch(q.at, false)
			"wand":
				if not held:
					held = true
					await _touch(mid, true)
				elif good:   # giữ cách Mướp chừng 150 điểm, tới mép thì vòng qua đầu nó
					var side := 1.0 if l.spot.x < w / 2.0 else -1.0
					await _drag((l.spot + Vector2(side * 170.0, -70)).clamp(Vector2(20, 20), Vector2(w - 20, h - 20)))
				else: await _drag(l.spot)
		await get_tree().process_frame
	if held: await _touch(mid, false)
	if m.visible and m._said == "": err("%s chơi mãi không xong" % m.kind)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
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
	await _w(0.4)
	m = game.mini
	if args.size() > 1 and args[1] == "chuyen": await _story()
	else:
		var kinds := MiniLate.GUIDE.keys()
		var part := int(args[1]) if args.size() > 1 else 0
		for k in kinds.size():
			if k % 4 != part: continue
			for look: String in (["pen", "paper", "cloth"] if kinds[k] == "catch" else [""]):
				for good: bool in ([true] if MiniGame.force_lv > 0 else [true, false]):
					var got: Array = []
					var run := func() -> void: got.append(await m.play(kinds[k], {"label": "Thử " + kinds[k], "look": look}))
					run.call()
					await _w(0.15)
					await bot(good, kinds[k] + look if good != (look != "") else "")
					await _w(1.3)
					if got != (["good"] if good else ["bad"]) and not (kinds[k] == "pairs" and got == ["ok"]): err("%s %s chơi %s ra %s (miss %s a %s b %s c %s n %s)" % [kinds[k], look, "tốt" if good else "hỏng", got, m.miss, m.a, m.b, m.c, m.n])
	print("XONG trò tối 6-15 %s, lỗi %d" % [args.slice(1), bad])
	get_tree().quit(1 if bad else 0)


## Mỗi câu chuyện có trò: mở được, xong thì có câu kể, tải lại đúng câu đó thì không bắt chơi lại.
func _story() -> void:
	var count := 0
	for d in range(6, 16):
		var nodes: Dictionary = Content.dialogue("day_%02d" % d).nodes
		for id: String in nodes:
			if not nodes[id].has("mini"): continue
			count += 1
			for how: String in ["good", "bad", "skip", "back"]:
				GameState.new_game("nu")
				GameState.s.merge({"day": d, "phase": "scene", "dialogue": {"ref": "day_%02d" % d, "node": id}}, true)
				game._refresh()
				var g: Dictionary = nodes[id].mini
				if how in ["good", "bad"] and Notes.line(g.get("line", g.kind), how) == "": err("thiếu câu kể %s %s" % [g.kind, how])
				var done := [false]
				var run := func() -> void:
					await game._play_dialogue()
					done[0] = true
				run.call()
				var end := Time.get_ticks_msec() + 6000
				var played := false
				var told := how in ["skip", "back"]
				while not done[0] and Time.get_ticks_msec() < end:
					if m.visible and m._on:
						if played and GameState.s.dialogue.node == id: err("%s %s bắt chơi hai lần" % [d, id])
						if GameState.s.dialogue.node == id: played = true
						if game.dialogue.visible: err("%s %s: thoại chồng lên trò" % [d, id])
						if m._later.visible: err("trong chuyện mà còn nút để lát nữa")
						if how == "back": game._back()
						else: m._finish(how, 0.0)
					elif game.dialogue.visible:
						if how in ["good", "bad"] and Notes.line(g.get("line", g.kind), how) in game.dialogue._text.text: told = true
						if game.dialogue._choices.visible: game.dialogue._answer(0)
						else: game.dialogue.tap()
					await get_tree().process_frame
				if not done[0]: err("%s %s %s: kẹt" % [d, id, how])
				if not played: err("%s %s: trò không mở" % [d, id])
				if not told: err("%s %s %s: không thấy câu kể" % [d, id, how])
				if game.sheet.visible: game.sheet.close()
				if how == "good":   # tải lại giữa câu
					GameState.s.merge({"phase": "scene", "dialogue": {"ref": "day_%02d" % d, "node": id}}, true)
					if await game._story_mini(g) != "": err("tải lại mà kể lần nữa")
	print("  %d câu chuyện có trò" % count)
