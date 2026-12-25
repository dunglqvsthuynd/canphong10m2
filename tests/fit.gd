extends Node
## Mọi đoạn chữ (kể cả biến thể) phải hiện trọn khi màn còn chỗ; chạm hơi trượt tay vẫn sang câu; cháy nồi không kể như nấu ngon.
var bad := 0


func _ready() -> void:
	SaveManager.enabled = false
	Settings.reduce_motion = true
	Settings.text_speed = 0.0
	Engine.max_fps = 0
	GameState.new_game("nu")
	var d := DialoguePanel.new()
	add_child(d)
	await get_tree().process_frame
	var seen := {}
	for dir: String in ["days", "dialogues"]:
		for f in DirAccess.get_files_at("res://data/" + dir):
			_collect(JSON.parse_string(FileAccess.get_file_as_string("res://data/%s/%s" % [dir, f])), f, seen)
	for t: String in seen:
		d.hide()
		d.show_node({"text": t, "choices": []})
		for i in 9: await get_tree().process_frame
		if d._overflow or d._scroll.get_v_scroll_bar().visible: _bug("cụt chữ %s: %s" % [seen[t], t.left(50)])
	for drift: float in [0.0, 8.0, 16.0]:   # chạm để đọc tiếp, tay hơi trượt
		var got := [false]
		var cb := func(_i: int) -> void: got[0] = true
		d.hide()
		d.show_node({"text": "Một câu.", "choices": []})
		d.answered.connect(cb, CONNECT_ONE_SHOT)
		await get_tree().create_timer(0.3).timeout
		var p := d._panel.get_global_rect().get_center()
		for k in 3:
			var e: InputEvent = InputEventMouseMotion.new() if k == 1 else InputEventMouseButton.new()
			if k == 1:
				e.relative = Vector2(0, drift)
				e.button_mask = MOUSE_BUTTON_MASK_LEFT
			else:
				e.button_index = MOUSE_BUTTON_LEFT
				e.pressed = k == 0
			e.global_position = get_viewport().get_screen_transform() * (p + Vector2(0, drift if k else 0.0))
			e.position = get_viewport().get_screen_transform() * (p + Vector2(0, drift if k else 0.0))
			Input.parse_input_event(e)
			await get_tree().process_frame
		await get_tree().process_frame
		if not got[0]: _bug("chạm trượt %d điểm không sang câu" % drift)
		if d.answered.is_connected(cb): d.answered.disconnect(cb)
	GameState.s.phase = "free"
	GameState.s.turns = 3
	var text := ActivityController.perform("cook_noodle", "bad")
	if "chín tới" in text or not ("Khét" in text or "đen thui" in text): _bug("cháy nồi mà kể: " + text)
	print("XONG chữ vừa khung: %d đoạn, %d lỗi" % [seen.size(), bad])
	get_tree().quit(1 if bad else 0)


func _bug(t: String) -> void:
	bad += 1
	print("LỖI ", t)


func _collect(o: Variant, f: String, seen: Dictionary) -> void:
	if o is Dictionary:
		if o.get("text") is String and not o.has("effects"): seen[o.text] = f
		for v: Variant in o.values(): _collect(v, f, seen)
	elif o is Array:
		for v: Variant in o: _collect(v, f, seen)
