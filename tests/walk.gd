extends Node
## Chơi chậm như người, có chuyển động, chụp mọi màn khác nhau để xem bằng mắt. -- <thư mục> <tối đầu> <số tối>
var out: String
var k := 0
var game: Node


func _w(t: float) -> void: await get_tree().create_timer(t).timeout


func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	k += 1
	var img := get_viewport().get_texture().get_image()
	img.resize(270, 270 * img.get_height() / img.get_width(), Image.INTERPOLATE_LANCZOS)
	img.save_png("%s/%03d_%s.png" % [out, k, n])


func _pass(tag: String) -> void:
	var stop := Time.get_ticks_msec() + 25000
	while game.busy and Time.get_ticks_msec() < stop:
		await _w(0.25)
		if game.card.visible and game.card.modulate.a >= 1.0:
			await _w(0.6)
			await _shot(tag + "_the")
			game.card_tapped.emit()
			await _w(0.7)
		elif game.mini.visible:
			if game.mini._later.visible: return
			await _w(1.4)
			await _shot(tag + "_tro_" + game.mini.kind)
			game.mini._finish("bad" if k % 2 else "good", 0.2, "Xong")
			await _w(0.4)
		elif game.dialogue.visible:
			await _w(0.7)
			await _shot(tag + "_" + str(GameState.s.dialogue.get("node", "ke")))
			if game.dialogue._choices.visible: game.dialogue._answer(game.dialogue._choices.get_child_count() - 1 if k % 2 else 0)
			else: game.dialogue.tap()


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	SaveManager.path = "user://test_walk_%s.json" % a[1]
	SaveManager.enabled = false
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = false
	Settings.text_speed = 0.0
	Engine.time_scale = 2.0
	GameState.new_game("nu")
	GameState.s.day = int(a[1])
	if int(a[1]) > 1: GameState.s.flags = {"note": mini(int(a[1]) - 1, 4), "did_cook": true, "did_tidy": true, "did_window": true, "box_open": true}
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	for i in int(a[2]):
		var d: int = GameState.s.day
		await _pass("t%d" % d)
		await _w(0.8)
		await _shot("t%d_phong" % d)
		for id: String in ["note_%d" % (Notes.found() + 1), ["cook_noodle", "tidy", "window_sit", "cook_bread", "plant_water"][d % 5], "rest", "shower"]:
			var act := ActivityController.find(id)
			if act.is_empty() or not ActivityController.at_spot(act.spot).has(act) or ActivityController.blocked(act) != "": continue
			game._open_spot(act.spot)
			await _w(0.5)
			await _shot("t%d_bang_%s" % [d, act.spot])
			game.sheet.close()
			game._do(act)
			await _w(0.6)
			if act.has("mini"):
				var stop := Time.get_ticks_msec() + 6000
				while not game.mini.visible and Time.get_ticks_msec() < stop: await _w(0.1)
				await _w(1.6)
				await _shot("t%d_tro_%s" % [d, id])
				game.mini._finish("bad" if d % 2 else "good", 0.3, "Xong")
				await _w(0.5)
			await _shot("t%d_lam_%s" % [d, id])
			await _pass("t%d_%s" % [d, id])
			await _w(0.4)
		game._open_journal()
		await _w(0.5)
		await _shot("t%d_so" % d)
		game.sheet.close()
		game._ask_sleep()
		await _w(0.5)
		await _shot("t%d_ngu" % d)
		game.sheet.close()
		game._sleep("")
		await _w(1.0)
		var stop2 := Time.get_ticks_msec() + 8000
		while GameState.s.day == d and Time.get_ticks_msec() < stop2: await _w(0.2)
	print("XONG đi bộ ", k)
	get_tree().quit()
