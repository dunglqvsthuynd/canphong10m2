extends Control
## Larger feel-check reel: walk entry/exit, both identities, pet and read/sip.
class Figure extends RoomPresenter:
	var identity := "nu"
	var mode := "walk"
	var elapsed := 0.0
	func _ready() -> void: pass
	func _process(delta: float) -> void:
		elapsed += delta
		_t += delta
		_act_t += delta
		if mode == "walk":
			_walking = (elapsed >= .8 and elapsed < 4.0) or elapsed >= 5.0
			_face = 1.0 if elapsed < 5.0 else -1.0
			_step_dir = Vector2(_face, .2).normalized()
			_walk_blend = move_toward(_walk_blend, 1.0 if _walking else 0.0, delta * 6)
			if _walking: _gait += delta
		elif mode == "pet": act = "pet"
		else:
			var next := "read" if elapsed < 4.0 else "drink"
			if act != next:
				act = next
				_act_t = 0.0
		_update_body_pose(delta)
		queue_redraw()
	func _draw() -> void:
		var previous: String = GameState.s.style
		GameState.s.style = identity
		_draw_an()
		if mode == "pet": SceneArt.cat(self, _cat_pos, 1.0, "sit", _t)
		GameState.s.style = previous

func _ready() -> void:
	SaveManager.enabled = false
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = false
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	GameState.new_game("nu")
	GameState.s.phase = "free"
	for i in 4:
		var card := Panel.new()
		card.position = Vector2(12 + i % 2 * 354, 12 + i / 2 * 630)
		card.size = Vector2(342, 618)
		card.clip_contents = true
		card.add_theme_stylebox_override("panel", UiKit.box(Color("eee4d2"), 14, 0))
		add_child(card)
		var label := UiKit.label(["An nữ · chu kỳ bước", "An nam · chu kỳ bước", "Nghiêng người vuốt Mướp", "Đọc sách · nâng và hạ cốc"][i], -8, Color("514438"))
		label.position = Vector2(18, 20)
		label.size = Vector2(306, 70)
		card.add_child(label)
		var figure := Figure.new()
		figure.identity = "nu" if i % 2 == 0 else "nam"
		figure.mode = "walk" if i < 2 else "pet" if i == 2 else "read-drink"
		figure.pose = "" if i < 2 else "cat" if i == 2 else "sit"
		figure._gait = .25
		figure._cat_pos = figure.p(figure._an.x, figure._an.y) + Vector2(26, 7)
		figure._cat_goal = figure._cat_pos
		var zoom := 3.0 if i < 2 else 3.5
		figure.scale = Vector2.ONE * zoom
		figure.position = Vector2(164, 550 if i < 2 else 475) - figure.p(figure._an.x, figure._an.y) * zoom
		card.add_child(figure)
	await get_tree().create_timer(8.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	print("SHOWCASE: entry/exit and mirrored gait, two identities, pet/read/drink body transitions")
	get_tree().quit()
