extends Node
## Exercise real activity buttons and controller, recording the actual game scene.
var game: Control
var bad := 0
var out := ""

func _ready() -> void:
	SaveManager.enabled = false
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.text_speed = 0.0
	Settings.reduce_motion = false
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	out = OS.get_cmdline_user_args()[0]
	GameState.new_game("nu")
	GameState.s.merge({"day": 10, "phase": "free", "stress": 25, "counts": {"tidy": 1, "shower": 1}}, true)
	GameState.apply([["buy_plant"], ["cat_in"], ["item", "rug", "center"], ["item", "mug", "table"]])
	GameState.s.cat.stage = 2
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await get_tree().create_timer(.5).timeout
	for activity: String in ["drink", "read", "cat_sit"]:
		var a := ActivityController.find(activity)
		game._open_spot(a.spot)
		await get_tree().create_timer(.6).timeout
		var pressed := false
		for button: Button in game.sheet.body.find_children("*", "Button", true, false):
			if button.text.begins_with(a.label) and not button.disabled:
				button.pressed.emit()
				pressed = true
				break
		if not pressed:
			fail("Missing activity button: " + activity)
			continue
		var walked := false
		var acted := false
		var answered := false
		var deadline := Time.get_ticks_msec() + 15000
		while Time.get_ticks_msec() < deadline:
			walked = walked or game.room._walking
			acted = acted or game.room.act == RoomPresenter.ACTS[activity][1]
			if game.dialogue.visible:
				await get_tree().create_timer(1.8).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(out + "/" + activity + ".png")
				game.dialogue.tap()
				answered = true
				break
			await get_tree().process_frame
		if not walked or not acted or not answered: fail("Incomplete in-game motion: " + activity)
		deadline = Time.get_ticks_msec() + 10000
		while (game.busy or game.room._walking) and Time.get_ticks_msec() < deadline:
			await get_tree().process_frame
		if game.busy or game.room._walking: fail("Activity failed to return control: " + activity)
		await get_tree().create_timer(.4).timeout
	if not WalkingArt.ready(): fail("Game did not load painted walk cycle")
	print("IN-GAME ANIMATION: actual room scene, actual activity buttons, walk/action/dialogue/return for drink/read/cat_sit; %d errors" % bad)
	get_tree().quit(1 if bad else 0)

func fail(message: String) -> void:
	bad += 1
	push_error(message)
