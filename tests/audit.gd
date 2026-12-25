extends Node
## Rà toàn bộ nội dung trên một cỡ màn hình, chữ lớn nhất, có chuyển động (nhanh gấp 5):
## mọi câu thoại và lựa chọn phải nằm gọn trong màn hình; mọi việc làm xong phải trả quyền chơi và An về chỗ;
## mọi bảng mở được, nút Back đóng được; mọi kết chạy hết.

var game: Node
var bad: int = 0
var out: String


func err(t: String) -> void:
	bad += 1
	if bad < 40: print("LỖI ", t)


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.path = "user://test_audit_%d.json" % get_window().size.y
	SaveManager.enabled = false
	Settings.reduce_motion = false
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.text_speed = 0.0
	Settings.font_size = 33
	Engine.time_scale = 5.0
	await _open_game()
	# Tham số thứ hai chia bài: "a" chữ, bảng, kết; "0".."2" là một phần ba số việc; bỏ trống thì làm hết.
	var part := OS.get_cmdline_user_args()[1] if OS.get_cmdline_user_args().size() > 1 else ""
	if part in ["", "a"]:
		await _texts()
		await _sheets()
		await _ends()
	if part != "a":
		Engine.time_scale = 7.0
		third = int(part) if part != "" else -1
		await _acts()
	print("XONG rà %s: %d câu, %d việc, %d bảng, %d kết, lỗi %d" % [get_window().size, n_text, n_act, n_sheet, n_end, bad])
	get_tree().quit(1 if bad else 0)


var third := -1
var turn := 0
var n_text := 0
var n_act := 0
var n_sheet := 0
var n_end := 0


func _fresh() -> void:
	GameState.new_game("nu")
	GameState.s.merge({"day": 14, "phase": "free", "stress": 50, "coins": 500, "counts": {"tidy": 1, "shower": 1}}, true)
	GameState.apply([["buy_plant"], ["cat_in"], ["item", "rug", "center"], ["item", "curtain", "window"], ["item", "mug", "table"], ["item", "cat_toy", "floor"], ["item", "photo", "wall"]])
	GameState.s.cat.stage = 2


func _open_game() -> void:
	if game:
		game.queue_free()
		await get_tree().process_frame
	_fresh()
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await _until(func() -> bool: return not game.busy, "vào phòng")


func _until(f: Callable, what: String, seconds: float = 6.0) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000)
	while not f.call():
		if Time.get_ticks_msec() > end:
			err("kẹt: " + what)
			return false
		await get_tree().process_frame
	return true


func _inside(c: Control, what: String) -> void:
	var r := c.get_global_rect()
	var v := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).grow(1.0)
	if not v.encloses(r): err("tràn màn hình: %s %s" % [what, r])


func _texts() -> void:
	game._set_play(false)
	var files: Array[String] = []
	for d in range(1, 16): files.append(Content.day_path(d))
	for f in DirAccess.get_files_at("res://data/dialogues"): files.append("res://data/dialogues/" + f)
	var tall := 0.0
	var worst := {}
	for f in files:
		var nodes: Dictionary = Content.load_json(f).nodes
		for id: String in nodes:
			var n: Dictionary = nodes[id]
			var texts := [n.get("text", "")]
			for v: Dictionary in n.get("variants", []): texts.append(v.get("text", ""))
			var long: String = texts[0]
			for t: String in texts:
				if t.length() > long.length(): long = t
			var list := []
			for c: Dictionary in n.get("choices", []):
				# hai lựa chọn có điều kiện ngược nhau không bao giờ cùng hiện, nên chỉ tính lựa chọn game thật cho hiện
				if not GameState.check(c.get("if")): continue
				list.append({"index": 0, "text": c.text, "enabled": true, "note": c.get("why", "") if int(c.get("price", 0)) == 0 else "99 xu, chưa đủ"})
			var node := {"speaker": n.get("speaker", ""), "text": long, "choices": list}
			game._stage({"bg": n.get("bg", ""), "tone": n.get("tone", ""), "pose": n.get("pose", ""), "speaker": n.get("speaker", "")})
			game.dialogue.show_node(node)
			await get_tree().process_frame
			await get_tree().process_frame
			n_text += 1
			_inside(game.dialogue._panel, "%s/%s" % [f.get_file(), id])
			var h: float = game.dialogue._panel.size.y
			if h > tall:
				tall = h
				worst = {"node": node, "bg": n.get("bg", ""), "id": f.get_file() + "/" + id}
	game._stage({"bg": worst.bg})
	game.dialogue.show_node(worst.node)
	await _shot("cau_dai")
	print("câu cao nhất ", worst.id, " ", int(tall), " / ", int(get_viewport().get_visible_rect().size.y))
	game.dialogue.hide()
	game.alley.hide()
	Atmosphere.forced = ""
	game._set_play(true)


## Chạm cho qua mọi thẻ và câu tới khi game trả quyền.
func _drain(what: String) -> void:
	var end := Time.get_ticks_msec() + 9000
	while game.busy:
		if Time.get_ticks_msec() > end:
			err("kẹt: " + what)
			return
		if game.card.visible: game.card_tapped.emit()
		elif game.dialogue.visible:
			spoke = true
			_inside(game.dialogue._panel, what)
			if game.dialogue._choices.visible: game.dialogue._answer(_first(game.dialogue))
			else: game.dialogue.tap()
		await get_tree().process_frame


## Đợi An về chỗ và cửa khép, tối đa 5 giây.
func _home() -> void:
	var end := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < end and (game.room.pose != "" or game.room._walking or game.room.act != "" or game.room._door_open > 0.01): await get_tree().process_frame
	await get_tree().create_timer(0.2).timeout


func _first(d: DialoguePanel) -> int:
	return 0 if d._choices.get_child_count() else -1


var spoke := false


## Dựng trạng thái cho đúng điều kiện của việc.
func _meet(a: Dictionary) -> void:
	for c: Array in a.get("if", []):
		if c.size() == 3 and c[1] in ["==", ">=", "<="]: GameState.put(c[0], c[2])
	if not GameState.check(a.get("if")): err("chưa dựng được điều kiện của %s: %s" % [a.id, a.get("if")])


func _acts() -> void:
	for a: Dictionary in Content.activities():
		if a.get("action", "") != "" or a.has("mini"): continue
		turn += 1
		if third >= 0 and turn % 3 != third: continue
		_fresh()
		if a.id in ["porch_food", "visit_cat"]: GameState.s.cat.where = "porch" if a.id == "porch_food" else "helper"
		_meet(a)
		game._refresh()
		n_act += 1
		spoke = false
		game._do(a)
		await _drain("việc " + a.id)
		if not spoke: err("%s không chạy: %s" % [a.id, ActivityController.blocked(a)])
		await _home()
		if game.room.act != "": err("%s còn động tác %s" % [a.id, game.room.act])
		if game.room.pose != "" or game.room._walking: err("%s: An chưa về chỗ (%s)" % [a.id, game.room.pose])
		if game.room._door_open > 0.01: err("%s: cửa còn mở" % a.id)
		if not game.bar.visible: err("%s: bệ dưới không hiện lại" % a.id)
	# việc có trò chơi nhỏ: mở được, nằm gọn, xong thì về chỗ
	for a: Dictionary in Content.activities():
		if not a.has("mini"): continue
		turn += 1
		if third >= 0 and turn % 3 != third: continue
		for how: String in ["good", "bad", "quit"]:
			_fresh()
			_meet(a)
			n_act += 1
			spoke = false
			game._do(a)
			await _until(func() -> bool: return game.mini.visible and game.mini._on, "trò " + a.id)
			await get_tree().create_timer(0.5).timeout
			_inside(game.mini._panel, "trò " + a.id)
			if how == "quit": game._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
			else: game.mini._finish(how, 0.1, "Xong")
			await get_tree().process_frame
			await _drain("trò " + a.id)
			await _home()
			if spoke == (how == "quit"): err("trò %s %s: có kể %s" % [a.id, how, spoke])
			if how == "quit" and int(GameState.s.turns) != 3: err("bỏ %s mà mất sức" % a.id)
			if game.mini.visible or game.busy or game.room.act != "" or game.room.pose != "": err("trò %s %s chưa về chỗ: %s %s %s" % [a.id, how, game.busy, game.room.act, game.room.pose])


func _sheets() -> void:
	_fresh()
	game._set_play(true)
	var list := {"điện thoại": game._open_phone, "sổ": game._open_journal, "cài đặt": game._open_settings, "cửa hàng": game._open_shop, "bày đồ": game._open_decor, "ngủ": game._ask_sleep}
	for k: String in game.room.spots(): list["chỗ " + k] = game._open_spot.bind(k)
	for k: String in list:
		(list[k] as Callable).call()
		await get_tree().create_timer(0.8).timeout
		var late := Time.get_ticks_msec() + 2000  # máy khựng thì chờ thêm; mờ hẳn vẫn bị bắt
		while game.sheet.visible and game.sheet._panel.modulate.a < 0.99 and Time.get_ticks_msec() < late: await get_tree().process_frame
		if not game.sheet.visible: continue
		n_sheet += 1
		_inside(game.sheet._panel, "bảng " + k)
		if game.sheet._panel.modulate.a < 0.99: err("bảng %s còn mờ" % k)
		for b: Control in game.sheet.body.get_children():
			if b.modulate.a < 0.99 and game.sheet.body.get_child_count() <= 12: err("bảng %s: dòng còn mờ" % k)
			if b.size.x > game.sheet._scroll.size.x + 1.0: err("bảng %s: dòng rộng quá" % k)
		if k in ["cửa hàng", "cài đặt", "chỗ kitchen"]: await _shot("bang_" + {"cửa hàng": "shop", "cài đặt": "set", "chỗ kitchen": "kitchen"}[k])
		game._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		if game.sheet.visible: err("Back không đóng bảng " + k)
	await _shot("phong")
	for c: Control in game.bar.find_children("*", "Button", true, false): _inside(c, "bệ dưới")
	for c: Control in game.hud.find_children("*", "Label", true, false): _inside(c, "thanh trên " + (c as Label).text)


func _ends() -> void:
	for e: Dictionary in Ending.all():
		_fresh()
		GameState.s.ended = e.id
		game._set_play(false)
		n_end += 1
		var done := [false]
		var run := func() -> void:
			await game._play_ending(e)
			done[0] = true
		run.call()
		var end := Time.get_ticks_msec() + 9000
		while not done[0]:
			if Time.get_ticks_msec() > end:
				err("kẹt kết " + e.id)
				break
			if game.card.visible and game.card_text.text == e.title:
				for l: Control in [game.card_text, game.card_sub]: _inside(l, "thẻ kết " + e.id)
				game.card_tapped.emit()
			elif game.dialogue.visible:
				_inside(game.dialogue._panel, "kết " + e.id)
				game.dialogue.tap()
			await get_tree().process_frame
		game._ending_sheet()
		for i in 5: await get_tree().process_frame
		_inside(game.sheet._panel, "bảng kết " + e.id)
		game.sheet.close()


func _shot(n: String) -> void:
	await get_tree().create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
