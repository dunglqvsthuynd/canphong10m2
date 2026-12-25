extends Node
## Chạy từng động tác với chuyển động thật, chụp dải khung hình, và chắc là hình có đổi giữa hai khung.

func _ready() -> void:
	var out := OS.get_cmdline_user_args()[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.enabled = false
	Settings.reduce_motion = false
	Settings.music = 0.0
	Settings.sound = 0.0
	var args := OS.get_cmdline_user_args()
	GameState.new_game(args[2] if args.size() > 2 else "nu")
	GameState.s.merge({"day": 14, "phase": "free", "stress": 30, "counts": {"tidy": 1, "shower": 1}}, true)
	GameState.apply([["buy_plant"], ["cat_in"], ["item", "rug", "center"], ["item", "curtain", "window"], ["item", "mug", "table"]])
	GameState.s.cat.stage = 2
	GameState.s.last_dish = "noodle"
	var game: Node = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await get_tree().create_timer(0.6).timeout
	game._set_play(false)
	var room: RoomPresenter = game.room
	var bad := 0
	var all := ["cook_rice", "eat", "drink", "read", "wash_face", "shower", "sill_clean", "plant_water", "tidy", "cat_care", "cat_sit", "cat_play", "rest", "visit_cat", "home", "drop"]
	var half := int(OS.get_cmdline_user_args()[1])
	all = all.slice(half * 8, half * 8 + 8)
	for id: String in all:
		match id:
			"eat":
				await room.go("eat")
				room.act = "eat"
				room._act_t = 0.0
			"home": room.come_home()
			"drop":
				GameState.s.items["lamp"] = "bed"
				room.drop_in("lamp")
			_: await room.do_act(id)
		var strip: Image
		var first: Image
		var moved := false
		for k in 4:
			await get_tree().create_timer(0.27).timeout
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image()
			var s := im.get_width() / 720.0
			im = im.get_region(Rect2i(Rect2(room.position * s, RoomPresenter.SIZE * s)))
			im.convert(Image.FORMAT_RGB8)
			if k == 0:
				first = im
				strip = Image.create(im.get_width() * 4, im.get_height(), false, Image.FORMAT_RGB8)
			elif im.compute_image_metrics(first, false).max > 40: moved = true
			strip.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(k * im.get_width(), 0))
		strip.save_png("%s/%s.png" % [out, id])
		if not moved:
			bad += 1
			print("KHÔNG ĐỘNG: ", id)
		room.end_act()
		await room.go("")
	print("XONG 8 động tác, lỗi ", bad)
	get_tree().quit(1 if bad else 0)
