extends Node
## Isolated visual review and interaction regression checks; never touches the player's save.
var out: String
var game: Control
var bad := 0

func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.path = "user://ui_review_only.json"
	SaveManager.enabled = false
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = true
	Settings.text_speed = 0.0
	var menu: Control = load("res://scenes/main_menu.tscn").instantiate()
	add_child(menu)
	await shot("menu")
	menu._pick_style()
	await shot("new-game")
	menu.queue_free()
	await get_tree().process_frame
	GameState.new_game("nu")
	GameState.s.phase = "free"
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await shot("room")
	game._set_play(false)
	var n: Dictionary = Content.day(1).nodes.msg
	var choices := []
	for i in n.choices.size(): choices.append({"index": i, "text": n.choices[i].text, "enabled": true, "note": ""})
	game.dialogue.show_node({"speaker": "Mẹ", "text": n.text, "choices": choices})
	await shot("dialogue")
	game.dialogue.hide()
	Settings.font_size = 33
	UiKit.theme()
	var long_node := {"speaker": "Chị Linh", "text": "“Em ở gần đây không? Phòng ốc sao?”", "choices": []}
	for i in 9: long_node.choices.append({"index": i, "text": "Kể chuyện căn phòng và những điều nhỏ đã đổi khác.", "enabled": i != 1, "note": "An không nói nổi" if i == 1 else "vì có Gai"})
	game.dialogue.show_node(long_node)
	await shot("long-choices")
	var d: DialoguePanel = game.dialogue
	if d._panel.position.y < 0: fail("long passage is outside viewport")
	if d._scroll.get_v_scroll_bar().max_value <= d._scroll.size.y: fail("long choices do not scroll")
	(d._choices.get_child(8) as Button).grab_focus()
	await get_tree().process_frame
	await get_tree().process_frame
	await shot("last-choice")
	var b: Control = d._choices.get_child(8)
	if not d._scroll.get_global_rect().encloses(b.get_global_rect()): fail("focused choice is hidden")
	d.hide()
	Settings.text_speed = 25.0
	d.show_node({"speaker": "", "text": "Một câu dài để kiểm tra thao tác chạm hiện hết chữ rồi mới được chuyển câu.", "choices": []})
	await get_tree().create_timer(0.4).timeout
	var answers := [0]
	d.answered.connect(func(_i: int) -> void: answers[0] += 1)
	d.tap()
	if answers[0] != 0 or d._text.visible_ratio < 1.0: fail("first tap must reveal, not advance")
	d.tap()
	if answers[0] != 0: fail("double tap skipped passage")
	await get_tree().create_timer(0.18).timeout
	d.tap()
	d.tap()
	if answers[0] != 1: fail("passage answered more than once")
	d.hide()
	Settings.font_size = 28
	UiKit.theme()
	GameState.apply([["msg", "mom", "Ăn gì chưa con?"], ["reply", "mom", "Con sắp ăn đây."]])
	game._set_play(true)
	game._open_phone()
	await shot("phone")
	game.sheet.close()
	GameState.s.flags.box_open = true
	GameState.s.journal = {"1": "Ngày đầu đi làm. Đã nói với mẹ là mình mệt."}
	game._open_journal()
	await shot("journal")
	game.sheet.close()
	game._open_settings()
	await shot("settings")
	print("UI REVIEW: %d errors" % bad)
	get_tree().quit(1 if bad else 0)

func fail(t: String) -> void:
	bad += 1
	print("FAIL: " + t)

func shot(n: String) -> void:
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/" + n + ".png")

