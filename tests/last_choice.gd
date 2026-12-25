extends Node
## Màn hỏi trước khi ngủ, câu khó khi cửa khép, và lần chọn cuối: bước tiếp / quay lại, bấm qua giao diện thật.

var bad := 0
var game: Node
var out: String


func ok(c: bool, t: String) -> void:
	if not c:
		bad += 1
		print("LỖI ", t)


func _open(d: int, phase: String, shut: int) -> void:
	if game: game.queue_free()
	await get_tree().process_frame
	GameState.new_game("nu")
	GameState.s.merge({"day": d, "phase": phase, "shut": shut, "turns_max": Withdrawal.turns({"shut": shut}), "turns": Withdrawal.turns({"shut": shut})}, true)
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await _w(0.5)


func _w(t: float) -> void: await get_tree().create_timer(t).timeout


func _shot(n: String) -> void:
	await _w(0.5)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])


func _end(answers: Array) -> void:
	var end := Time.get_ticks_msec() + 25000
	while not game.sheet.visible and Time.get_ticks_msec() < end:
		if game.dialogue.visible:
			await _w(0.2)
			if game.dialogue._choices.visible:
				if answers.size() == 1: await _shot("chon_cuoi_%d" % answers[0])
				game.dialogue._answer(answers.pop_front() if not answers.is_empty() else 0)
			else: game.dialogue.tap()
		elif game.card.visible and game.card.modulate.a >= 1.0: game.card_tapped.emit()
		await get_tree().process_frame
	ok(game.sheet.visible, "kết không chạy xong")


func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.path = "user://test_last.json"
	SaveManager.enabled = false
	Settings.reduce_motion = true
	Settings.text_speed = 0.0
	Settings.music = 0.0
	Settings.sound = 0.0
	for q: Array in [["Nằm yên", 0, 1], ["Trốn vào", 2, 0]]:
		await _open(6, "free", 0)
		game._ask_sleep()
		await _shot("ngu")
		for b: Button in game.sheet.body.find_children("*", "Button", true, false):
			if b.text.begins_with(q[0]):
				b.pressed.emit()
				break
		var end := Time.get_ticks_msec() + 5000
		while int(GameState.s.day) == 6 and Time.get_ticks_msec() < end: await get_tree().process_frame
		ok(int(GameState.s.shut) == q[1] and int(GameState.s.quiet) == q[2], "%s: cửa %s, yên %s" % [q[0], GameState.s.shut, GameState.s.quiet])
	await _open(12, "scene", 14)
	DialogueRunner.start("day_12", "ask")
	game._play_dialogue()
	await _shot("cau_kho")
	game.dialogue._answer(0)
	await _shot("noi_duoc")
	ok("mới gửi được" in game.dialogue._text.text, "câu khó")
	for q: Array in [[0, "vui"], [1, "buon"]]:
		await _open(16, "intro", 14)
		await _end([1, q[0]])
		ok(Ending.find(GameState.s.ended).tone == q[1], "chọn cuối %s ra %s" % [q[0], GameState.s.ended])
	print("XONG lần chọn cuối, lỗi ", bad)
	get_tree().quit(1 if bad else 0)
