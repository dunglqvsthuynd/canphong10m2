extends Node
## Review every illustrated location using real story text and stateful props.
var game: Node

func _ready() -> void:
	var out := OS.get_cmdline_user_args()[0]
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.enabled = false
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = true
	Settings.text_speed = 0.0
	GameState.new_game("nu")
	GameState.s.merge({"phase": "free", "day": 14, "stress": 25}, true)
	GameState.apply([["buy_plant"], ["cat_in"]])
	GameState.s.flags.day7 = "photo"
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	game._set_play(false)
	var nodes: Array = []
	for day in range(1, 16): nodes.append_array(Content.day(day).nodes.values())
	for filename in DirAccess.get_files_at("res://data/dialogues"):
		if filename.ends_with(".json"): nodes.append_array(Content.load_json("res://data/dialogues/" + filename).nodes.values())
	for ending in Ending.all(): nodes.append_array(ending.scenes)
	for kind in SceneArt.KINDS:
		var sample := {"text": "", "speaker": ""}
		for node in nodes:
			if node.get("bg", "") == kind and node.get("text", "") != "":
				sample = node
				break
		GameState.s.ended = "ba_dua" if kind == "bus" else ""
		GameState.s.cat.where = "helper" if kind == "porch" else "room"
		var node := {"bg": kind, "speaker": sample.get("speaker", ""), "text": sample.text, "choices": [], "tone": "vui"}
		game._stage(node)
		game.hud.hide()
		game.dialogue.show_node(node)
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out + "/" + kind + ".png")
		game.dialogue.hide()
	print("ENVIRONMENTS: all 8 illustrated locations rendered with story actors and props")
	get_tree().quit()
