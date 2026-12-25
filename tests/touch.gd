extends Node
## Chạm thật (cảm ứng, không gọi hàm): bấm ô nào phải ra đúng ô đó, kể cả ngón tay xê dịch hoặc giữ lâu.

var bad := 0
var trace := false
var panel: DialoguePanel


func _ready() -> void:
	SaveManager.enabled = false
	Input.emulate_touch_from_mouse = true  # để ScrollContainer cư xử như trên điện thoại
	Input.emulate_mouse_from_touch = true
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	trace = "trace" in OS.get_cmdline_user_args()
	Settings.reduce_motion = true
	GameState.new_game("nu")
	panel = DialoguePanel.new()
	add_child(panel)
	await get_tree().process_frame
	print("cảm ứng: ", DisplayServer.is_touchscreen_available())
	var node := Ending.wish_node()
	for kind in ["gọn", "xê 6", "xê 18", "giữ lâu", "sau khi chạm ra ngoài"]:
		for pick in 4:
			await _one(node, kind, pick)
	# vuốt dài trên ô thì chỉ cuộn, không được chọn nhầm
	var got: Array = []
	var run := func() -> void: got.append(await panel.show_node(node))
	run.call()
	await _w(0.3)
	var p: Vector2 = (panel._choices.get_child(2) as Button).get_global_rect().get_center()
	await _touch(p, true)
	for i in 12:
		p.y -= 20
		await _drag(p, Vector2(0, -20))
	await _touch(p, false)
	await _w(0.2)
	if not got.is_empty():
		bad += 1
		print("LỖI vuốt mà lại chọn ", got)
	panel.hide()
	# bảng menu: bấm ô nào ra ô đó, không ô nào sáng sẵn
	var sheet := Sheet.new()
	add_child(sheet)
	for far in [0.0, 6.0, 18.0]:
		for pick in 4:
			var hit: Array = []
			sheet.open("Thử")
			for i in 14: sheet.option("Ô %d" % i, func() -> void: hit.append(i))
			await _w(0.3)
			var b: Button = sheet.body.get_child(pick)
			if sheet.body.get_children().any(func(c: Control) -> bool: return c.has_focus(true)):
				bad += 1
				print("LỖI bảng mở ra đã có ô sáng sẵn")
			var q := b.get_global_rect().get_center()
			await _touch(q, true)
			for i in 3 if far > 0 else 0:
				q.y += far / 3.0
				await _drag(q, Vector2(0, far / 3.0))
			await _touch(q, false)
			await _w(0.1)
			if hit != [pick]:
				bad += 1
				print("LỖI bảng, xê %d, bấm ô %d ra %s" % [far, pick, hit])
	print("XONG chạm, lỗi ", bad)
	get_tree().quit(1 if bad else 0)


func _w(t: float) -> void: await get_tree().create_timer(t).timeout


func _touch(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = get_viewport().get_screen_transform() * p
	e.pressed = down
	Input.parse_input_event(e)
	await get_tree().process_frame


func _drag(p: Vector2, by: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.position = get_viewport().get_screen_transform() * p
	e.relative = by
	Input.parse_input_event(e)
	await get_tree().process_frame


func _one(node: Dictionary, kind: String, pick: int) -> void:
	var got: Array = []
	var run := func() -> void: got.append(await panel.show_node(node))
	Settings.text_speed = 0.0
	run.call()
	await _w(0.3)
	var b: Button = panel._choices.get_child(pick)
	if trace and pick == 2:
		b.button_down.connect(func() -> void: print("  button_down"))
		b.button_up.connect(func() -> void: print("  button_up"))
		b.pressed.connect(func() -> void: print("  pressed"))
		b.gui_input.connect(func(e: InputEvent) -> void: print("  nút: ", e.as_text()))
	if kind == "sau khi chạm ra ngoài":
		var q := panel._text.get_global_rect().get_center()
		await _touch(q, true)
		await _touch(q, false)
		var f := get_viewport().gui_get_focus_owner()
		if f is Button:
			bad += 1
			print("LỖI chạm vào chữ mà ô “%s” tự sáng lên" % f.text)
		await _w(0.25)
	var p := b.get_global_rect().get_center()
	await _touch(p, true)
	var far := 18.0 if kind == "xê 18" else (6.0 if kind == "xê 6" else 0.0)
	for i in 3 if far > 0 else 0:
		p.y += far / 3.0
		await _drag(p, Vector2(0, far / 3.0))
	if kind == "giữ lâu": await _w(0.5)
	await _touch(p, false)
	await _w(0.1)
	if got != [int(node.choices[pick].index)]:
		bad += 1
		print("LỖI %s, bấm ô %d “%s”: ra %s" % [kind, pick, node.choices[pick].text, got])
		if got.is_empty(): panel.answered.emit(-1)
	await _w(0.05)
