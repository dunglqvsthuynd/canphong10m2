extends Node
## Story-driven atmosphere: real choices, actual endings, and three distinct reading surfaces.
var game: Node
var out: String
var bad := 0

func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.enabled = false
	SaveManager.path = "user://test_story_tones.json"
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = true
	Settings.text_speed = 0.0
	GameState.new_game("nu")
	GameState.s.phase = "free"
	GameState.s.stress = 25
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await frames()
	check(Atmosphere.TONES.size() == 3, "exactly three atmospheres")
	check(Atmosphere.tone() == "vui", "quiet evening is relaxed")
	GameState.apply([["buy_plant"], ["cat_in"], ["item", "rug", "center"], ["item", "lamp", "bed"]])
	GameState.s.cat.stage = 2
	game._refresh()
	await shot("vui-room")
	check(Ending.find(Ending.resolve("home")).tone == "vui", "caring route leads to warm ending")
	game._set_play(false)
	GameState.s.day = 13
	game._refresh()
	DialogueRunner.start("day_13", "talk")
	await line("vui-dialogue", "vui")
	Atmosphere.forced = ""
	GameState.s.dialogue = {}
	GameState.s.shut = 13
	GameState.s.stress = 70
	check(Atmosphere.tone() == "buon", "withdrawal is grief, not automatically horror")
	check(Ending.find(Ending.resolve("home")).tone == "buon", "Quen rồi remains a sad ending")
	game._set_play(true)
	game.alley.hide()
	await shot("buon-room")
	game._set_play(false)
	var sad: Dictionary = Ending.find("quen_roi").scenes[-1].duplicate()
	sad.merge({"speaker": "", "choices": [], "tone": "buon"}, true)
	game._stage(sad)
	game.dialogue.show_node(sad)
	await shot("buon-dialogue")
	game.dialogue.hide()
	Atmosphere.forced = ""
	GameState.s.shut = 18
	DialogueRunner.start("knock")
	await line("kinh-di-knock", "kinh_di")
	DialogueRunner.advance()
	await line("recognized-voice", "buon")
	DialogueRunner.advance()
	await line("kinh-di-choice", "kinh_di")
	DialogueRunner.choose(0)
	await line("opened-door", "vui")
	DialogueRunner.advance()
	DialogueRunner.advance()
	Atmosphere.forced = ""
	check(Atmosphere.tone() == "buon", "after scene, residual sadness follows actual state")
	GameState.s.shut = 21
	GameState.s.flags.knock = "silent"
	check(Atmosphere.tone() == "kinh_di", "ignoring the knock sustains dread")
	game.dialogue.hide()
	game._set_play(true)
	await shot("kinh-di-room")
	game._set_play(false)
	GameState.s.flags.knock = "fine"
	check(Atmosphere.tone() == "buon", "different answer sustains sadness instead")
	GameState.s.shut = 13
	check(Ending.resolve("leave") == "phong_khac", "horror ending has a real branch condition")
	var e := Ending.find("phong_khac")
	check(e.tone == "kinh_di", "repeated room ending is psychological horror")
	var n: Dictionary = e.scenes[-1].duplicate()
	n.merge({"speaker": "", "choices": [], "tone": e.tone}, true)
	game._stage(n)
	game.dialogue.show_node(n)
	await shot("kinh-di-ending")
	print("STORY ATMOSPHERES: 3 styles, real knock branches and endings, %d errors" % bad)
	get_tree().quit(1 if bad else 0)

func line(file: String, expected: String) -> void:
	var n := DialogueRunner.current()
	game._stage(n)
	game.dialogue.show_node(n)
	await frames()
	check(Atmosphere.tone() == expected, file + " story tone")
	if file == "kinh-di-knock": check(not game.room._lamp_on, "knock begins with the light off")
	if file == "opened-door": check(game.room._lamp_on, "opening door restores light")
	check(game.dialogue._panel.get_theme_stylebox("panel").bg_color == UiKit.story_palette().paper, file + " reading surface")
	await shot(file)
	game.dialogue.hide()

func check(ok: bool, what: String) -> void:
	if not ok:
		bad += 1
		print("FAIL: " + what)

func frames() -> void:
	for i in 8: await get_tree().process_frame

func shot(file: String) -> void:
	await get_tree().create_timer(0.25).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/" + file + ".png")
