extends Node
## Chụp ba sắc thái theo truyện và các cảnh kết để so bằng mắt; kiểm tra nhạc chuyển đúng bản.

func _ready() -> void:
	var out := OS.get_cmdline_user_args()[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.path = "user://test_look.json"
	SaveManager.enabled = false
	Settings.music = 0.002
	Settings.sound = 0.002
	Settings.text_speed = 0.0
	var bad := 0
	var game: Node
	for q: Array in [["vui", 25, 0], ["buon", 62, 12], ["kinh_di", 62, 21]]:
		GameState.new_game("nu")
		GameState.s.day = 14
		GameState.s.phase = "free"
		GameState.s.stress = q[1]
		GameState.s.shut = q[2]
		if q[0] == "kinh_di": GameState.s.flags.knock = "silent"
		GameState.s.counts = {"tidy": 1}
		GameState.apply([["buy_plant"], ["cat_in"], ["item", "rug", "center"], ["item", "lamp", "bed"]])
		GameState.s.cat.stage = 2
		if game: game.queue_free()
		game = load("res://scenes/room.tscn").instantiate()
		add_child(game)
		await get_tree().create_timer(3.2).timeout
		await _shot(out, "tone_" + str(q[0]))
		var on: Array = Music._beds.keys().filter(func(k: String) -> bool: return Music._beds[k].playing)
		if on != [q[0]]:
			bad += 1
			print("NHẠC SAI ", q[0], " đang phát ", on)
	game._set_play(false)
	GameState.s.shut = 0
	for q: Array in [["bus", "vui", "chia"], ["bus", "vui", "ba_dua"], ["bus", "kinh_di", ""], ["home", "vui", ""], ["home", "buon", ""], ["dinner", "vui", ""], ["stairs", "kinh_di", ""]]:
		GameState.s.ended = q[2]
		var node := {"speaker": "", "text": "Thử cảnh %s, sắc thái %s." % [q[0], q[1]], "choices": [], "bg": q[0], "tone": q[1]}
		game._stage(node)
		game.hud.hide()
		game.dialogue.show_node(node)
		await get_tree().create_timer(1.6).timeout
		await _shot(out, "%s_%s%s" % [q[0], q[1], q[2]])
	print("XONG ảnh không khí, lỗi nhạc: ", bad)
	get_tree().quit(1 if bad else 0)


func _shot(out: String, n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
