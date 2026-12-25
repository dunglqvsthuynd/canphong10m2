extends Node
## Người chơi phá: chạm loạn, bấm đúp, vuốt, Back bất chợt, từ menu trở đi. Tìm chỗ kẹt, chỗ không có lối ra, lỗi script.
## godot --path . res://tests/monkey.tscn -- <thư mục> <hạt> [tối bắt đầu]

var rng := RandomNumberGenerator.new()
var out: String
var sd := 0
var bad := 0
var seen_bad := {}
var last_key := ""
var same := 0
var idle_t := 0.0
var days := {}
var taps := 0


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	sd = int(a[1])
	rng.seed = sd
	seed(sd)
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	SaveManager.path = "user://test_monkey_%d.json" % sd
	Input.emulate_mouse_from_touch = true
	Input.emulate_touch_from_mouse = true
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = false
	Settings.text_speed = 90.0
	Engine.time_scale = 3.0
	if a.size() > 2:
		GameState.new_game("nu")
		GameState.s.merge({"day": int(a[2]), "phase": "intro"}, true)
		SaveManager.save()
	reparent.call_deferred(get_tree().root)
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().current_scene = null  # để đổi màn không xóa mất người chơi phá
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn" if a.size() < 3 else "res://scenes/room.tscn")
	_go()


func _touch(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = get_viewport().get_screen_transform() * p
	e.pressed = down
	Input.parse_input_event(e)


func _tap(p: Vector2, hold: float = 0.05) -> void:
	taps += 1
	_touch(p, true)
	await get_tree().create_timer(hold).timeout
	_touch(p, false)
	await get_tree().process_frame


func report(t: String) -> void:
	if seen_bad.has(t): return
	seen_bad[t] = true
	bad += 1
	print("BUG[%d] tối %s: %s" % [sd, GameState.s.day, t])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/bug_%d_%d.png" % [out, sd, bad])


func _buttons() -> Array:
	var v := get_viewport().get_visible_rect()
	return get_tree().current_scene.find_children("*", "BaseButton", true, false).filter(func(b: BaseButton) -> bool:
		if not b.is_visible_in_tree() or b.disabled or b.mouse_filter == Control.MOUSE_FILTER_IGNORE: return false
		var c := b.get_global_rect().get_center()
		var p: Node = b.get_parent()
		while p:
			if p is ScrollContainer and not (p as Control).get_global_rect().has_point(c): return false
			p = p.get_parent()
		return v.has_point(c))


func _go() -> void:
	var stop := Time.get_ticks_msec() + 52000
	while Time.get_ticks_msec() < stop:
		await get_tree().create_timer(rng.randf_range(0.05, 0.5)).timeout
		var g := get_tree().current_scene
		if g == null: continue
		days[int(GameState.s.day)] = true
		var bs := _buttons()
		var game := "dialogue" in g
		if game: bs = bs.filter(func(b: BaseButton) -> bool:
			if g.card.visible: return false
			if g.sheet.visible: return g.sheet.is_ancestor_of(b)
			if g.mini.visible: return g.mini.is_ancestor_of(b)
			if g.dialogue.visible: return g.dialogue.is_ancestor_of(b)
			return true)
		var r := rng.randf()
		var size := get_viewport().get_visible_rect().size
		var spot := Vector2(rng.randf() * size.x, rng.randf_range(60, size.y - 20))
		if r < 0.03 and game: get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		elif r < 0.10:  # vuốt
			_touch(spot, true)
			for i in 6:
				var e := InputEventScreenDrag.new()
				spot.y -= 45
				e.position = get_viewport().get_screen_transform() * spot
				e.relative = Vector2(0, -45)
				Input.parse_input_event(e)
				await get_tree().process_frame
			_touch(spot, false)
		elif r < 0.72 and not bs.is_empty():
			var b: BaseButton = bs[rng.randi() % bs.size()]
			var at := b.get_global_rect().get_center()
			await _tap(at)
			if rng.randf() < 0.3: await _tap(at)   # bấm đúp
		elif game and g.mini.visible and r < 0.9: await _tap(g.mini.pad.get_global_rect().get_center() + Vector2(rng.randf_range(-250, 250), rng.randf_range(-120, 120)), rng.randf_range(0.05, 0.8))
		else: await _tap(spot)
		if game and is_instance_valid(g) and g == get_tree().current_scene: await _check(g)
	var last: int = days.keys().max() if not days.is_empty() else 0
	print("XONG phá[%d]: %d cú chạm, tới tối %d, giấy %d, bug %d" % [sd, taps, last, Notes.found(), bad])
	get_tree().quit(1 if bad else 0)


func _check(g: Node) -> void:
	var key := "%s|%s|%s|%s|%s|%s|%s" % [GameState.s.day, GameState.s.phase, GameState.s.dialogue, g.sheet.visible, g.sheet._title.text, g.dialogue.visible, g.dialogue._text.text]
	key += "|%s|%s|%s|%s" % [g.card.visible, g.card_text.text, g.mini.visible, g.mini.kind]
	same = same + 1 if key == last_key else 0
	last_key = key
	var showing: bool = g.card.visible or g.sheet.visible or g.dialogue.visible or g.mini.visible
	if g.busy and not showing:
		if idle_t == 0.0: idle_t = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - idle_t > 5000: report("màn đứng yên, không có gì để bấm (dáng %s)" % g.room.pose)
	else: idle_t = 0.0
	if same > 45 and (g.dialogue.visible or g.card.visible) and not g.sheet.visible: report("bấm mãi không qua: " + (g.dialogue._text.text if g.dialogue.visible else "thẻ " + g.card_text.text).left(60))
	if g.sheet.visible and same > 2:
		if _buttons().filter(func(b: BaseButton) -> bool: return g.sheet.is_ancestor_of(b)).is_empty(): report("bảng không thấy lối ra: " + g.sheet._title.text)
		if g.sheet._panel.modulate.a < 0.95: report("bảng còn mờ: " + g.sheet._title.text)
	if not g.busy and not showing and same > 3:
		if g.room.act != "": report("rảnh mà An còn làm %s" % g.room.act)
		if g.room.modulate.get_luminance() < 0.35: report("rảnh mà phòng tối")
		if not g.bar.visible: report("rảnh mà mất bệ điều khiển")
	var n := 0
	for c: Control in [g.sheet, g.dialogue, g.mini]: n += int(c.visible)
	if n > 1: report("hai khung chồng nhau: bảng %s, thoại %s, trò %s" % [g.sheet.visible, g.dialogue.visible, g.mini.visible])
