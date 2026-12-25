extends Control
## Enlarged real room rig, sampled at fixed poses and walking phases.
class Figure extends RoomPresenter:
	var animated := false
	func _ready() -> void: pass
	func _process(delta: float) -> void:
		if not animated: return
		_t += delta
		_act_t += delta
		if _walking: _gait += delta * 1.25
		_update_body_pose(delta)
		queue_redraw()
	func _draw() -> void:
		_draw_an()
		if act == "pet": SceneArt.cat(self, _cat_pos, 1.0, "sit", _t)

const POSES_REVIEW := [
	["Đứng nghỉ", "", "", 0.0], ["Bước · trái", "", "walk", 0.12], ["Bước · phải", "", "walk", 0.62],
	["Ngồi", "sit", "", 0.0], ["Đọc sách", "read_bed", "read", 0.0], ["Uống nước", "sit", "drink", 0.0],
	["Vuốt Mướp", "cat", "pet", 0.0], ["Nấu ăn", "cook", "cook", 0.0], ["Điện thoại", "phone", "", 0.0]]

func _ready() -> void:
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.enabled = false
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = false
	if not BodyArt.ready():
		push_error("Missing painted body atlas or its 24 regions")
		get_tree().quit(1)
		return
	GameState.new_game(OS.get_cmdline_user_args()[1] if OS.get_cmdline_user_args().size() > 1 else "nu")
	var animate := OS.get_cmdline_user_args().size() > 2 and OS.get_cmdline_user_args()[2] == "animate"
	GameState.s.phase = "free"
	for i in POSES_REVIEW.size():
		var sample: Array = POSES_REVIEW[i]
		var card := Panel.new()
		card.position = Vector2(12 + i % 3 * 236, 12 + i / 3 * 416)
		card.size = Vector2(224, 404)
		card.clip_contents = true
		card.add_theme_stylebox_override("panel", UiKit.box(Color("eee4d2"), 12, 0))
		add_child(card)
		var label := UiKit.label(sample[0], -8, Color("4f433b"))
		label.position = Vector2(12, 14)
		label.size = Vector2(200, 40)
		card.add_child(label)
		var figure := Figure.new()
		figure.animated = animate
		var anchor_pose: Array = RoomPresenter.POSES[sample[1]]
		figure._an = Vector2(anchor_pose[0], anchor_pose[1])
		figure.pose = sample[1]
		figure.act = sample[2] if sample[2] != "walk" else ""
		figure._walking = sample[2] == "walk"
		figure._walk_blend = 1.0 if figure._walking else 0.0
		figure._gait = sample[3]
		figure._step_dir = Vector2(1, 0.28).normalized()
		figure._face = 1.0
		figure._t = 2.1
		figure._act_t = 1.2
		figure._settle = 1.0
		if sample[2] == "pet":
			figure._cat_pos = figure.p(figure._an.x, figure._an.y) + Vector2(30, 7)
			figure._cat_goal = figure._cat_pos
		var close := OS.get_cmdline_user_args().size() > 2 and OS.get_cmdline_user_args()[2] == "close"
		var zoom := 3.3 if close else 1.65
		figure.scale = Vector2.ONE * zoom
		figure.position = Vector2(112, 470 if close else 340) - figure.p(figure._an.x, figure._an.y) * zoom
		card.add_child(figure)
	if animate: await get_tree().create_timer(6.0).timeout
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	print("BODY REVIEW: nine poses rendered using room rig")
	get_tree().quit()
