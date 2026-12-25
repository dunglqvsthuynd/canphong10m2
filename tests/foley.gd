extends Node
## Tiếng động (chạy --headless nên không kêu ra loa): mỗi việc phải có tiếng, vòng lặp tắt đúng lúc, chạm thì An rảo bước, tắt tiếng thì im.
var bad := 0


func err(t: String) -> void:
	bad += 1
	print("LỖI ", t)


func _w(t: float) -> void: await get_tree().create_timer(t).timeout


func _loops() -> Array: return Foley._loops.keys().filter(func(n: String) -> bool: return Foley._loops[n].volume_linear > 0.05)


func _ready() -> void:
	SaveManager.enabled = false
	Settings.reduce_motion = false
	Settings.text_speed = 0.0
	Settings.sound = 0.7
	Engine.time_scale = 2.0
	GameState.new_game("nu")
	GameState.s.merge({"day": 14, "phase": "free", "coins": 300}, true)
	GameState.apply([["buy_plant"], ["cat_in"], ["item", "mug", "table"], ["item", "cat_toy", "floor"]])
	GameState.s.cat.stage = 2
	reparent.call_deferred(get_tree().root)
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().current_scene = null
	get_tree().change_scene_to_file("res://scenes/room.tscn")
	await _w(1.0)
	var g := get_tree().current_scene
	var need := {"cook_noodle": ["buoc", "thia"], "drink": ["uong"], "read": ["giay"], "wash_face": [], "shower": [], "tidy": ["thung"], "cat_sit": ["buoc"], "cat_care": ["hat"], "cat_call": ["meo"], "plant_water": []}
	var ring := {"wash_face": "voi", "shower": "tam", "plant_water": "rot", "cat_sit": "gu"}
	for id: String in need:
		GameState.s.merge({"phase": "free", "turns": 3, "done": []}, true)
		GameState.s.plant.moisture = 10
		g._set_play(true)
		Foley.count = {}
		var heard := {}
		g._do(ActivityController.find(id))
		var end := Time.get_ticks_msec() + 9000
		while g.busy and Time.get_ticks_msec() < end:
			for n: String in _loops(): heard[n] = true
			if g.mini.visible and g.mini._on: g.mini._finish("good", 0.1, "Xong")
			if g.dialogue.visible:
				await _w(1.6)
				for n: String in _loops(): heard[n] = true
				g.dialogue.tap()
			await get_tree().process_frame
		for n: String in need[id]:
			if not Foley.count.has(n): err("%s thiếu tiếng %s, có %s" % [id, n, Foley.count])
		if ring.has(id) and not heard.has(ring[id]): err("%s thiếu vòng %s, có %s" % [id, ring[id], heard.keys()])
		await _w(1.2)
		var left := _loops().filter(func(n: String) -> bool: return n not in ["phong", "de"])
		if not left.is_empty(): err("%s xong mà còn kêu %s" % [id, left])
	# chạm cho An rảo bước
	for quick: bool in [false, true]:
		GameState.s.merge({"phase": "free", "turns": 3, "done": []}, true)
		await _w(3.0)
		g._set_play(true)
		var t0 := Time.get_ticks_msec()
		g._do(ActivityController.find("rest"))
		await _w(0.2)
		if quick:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = true
			e.position = Vector2(300, 300)
			Input.parse_input_event(e)
		while not g.dialogue.visible: await get_tree().process_frame
		var s := (Time.get_ticks_msec() - t0) / 1000.0 * 2.0
		print("  %s: %.1f giây tới câu kể" % ["chạm" if quick else "không chạm", s])
		if quick and s > 2.8: err("chạm mà vẫn chậm")
		await _w(0.4)
		g.dialogue.tap()
		await _w(0.4)
	# mọi nút đều kêu, tắt tiếng thì im
	Foley.count = {}
	g._open_settings()
	await _w(0.4)
	var b: Button = g.sheet.body.find_children("*", "Button", true, false)[0]
	b.pressed.emit()
	if not Foley.count.has("cham"): err("nút không kêu")
	Settings.sound = 0.0
	Foley.play("tot")
	await _w(2.5)
	if not _loops().is_empty(): err("tắt tiếng mà còn %s" % [_loops()])
	for n in ["bat", "chon", "truot", "tivi", "xe", "cho", "chim"]: Foley._load(n)
	print("XONG tiếng động, lỗi ", bad)
	get_tree().quit(1 if bad else 0)
