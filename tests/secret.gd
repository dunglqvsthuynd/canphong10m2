extends Node
## Kết ẩn: báo trước, bỏ qua được, xem hết được, mở lại vẫn không có An và Mướp, có thông tin hỗ trợ.

var bad := 0
var game: Node
var out: String


func ok(c: bool, t: String) -> void:
	if not c:
		bad += 1
		print("LỖI ", t)


func _open() -> void:
	if game: game.queue_free()
	await get_tree().process_frame
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await get_tree().create_timer(0.4).timeout


func _state() -> void:
	GameState.new_game("nu")
	GameState.s.merge({"day": 12, "phase": "over", "stress": 80, "shut": 24, "knocked": true, "hid": 4, "idle": 5}, true)
	GameState.apply([["cat_in"]])
	GameState.put("flags.knock", "silent")


func _run(choice: int) -> void:
	var n := 0
	var end := Time.get_ticks_msec() + 40000
	while not game.sheet.visible:
		if Time.get_ticks_msec() > end:
			ok(false, "kẹt")
			return
		if game.dialogue.visible:
			await get_tree().create_timer(1.3).timeout
			ok(Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).encloses(game.dialogue._panel.get_global_rect()), "tràn")
			if choice == 1: await _shot("%d" % n)
			n += 1
			if game.dialogue._choices.visible: game.dialogue._answer(choice)
			else: game.dialogue.tap()
		elif game.card.visible:
			if game.card.modulate.a >= 1.0: game.card_tapped.emit()
		await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout


func _text() -> String:
	return "\n".join(game.sheet.body.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text))


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.path = "user://test_secret.json"
	SaveManager.enabled = false
	Settings.reduce_motion = false
	Settings.text_speed = 0.0
	Settings.music = 0.0
	Settings.sound = 0.002
	Settings.font_size = 33
	_state()
	await _open()
	await _run(1)
	ok(GameState.s.ended == "bat_can", "xem tiếp ra " + str(GameState.s.ended))
	ok("096 306 1414" in _text() and not "Ở lại sau cùng" in _text(), "bảng cuối")
	ok(not Music.hush, "nhạc còn bị tắt")
	await _shot("bang")
	await _open()  # tắt mở lại sau kết
	ok(game.sheet.visible and game.room._empty(), "mở lại phòng vẫn có người")
	_state()
	await _open()
	await _run(0)
	ok(GameState.s.ended == "dia_trong", "bỏ qua ra " + str(GameState.s.ended))
	ok(not "096" in _text(), "bảng cuối của kết khác")
	print("XONG kết ẩn, lỗi ", bad)
	get_tree().quit(1 if bad else 0)


func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
