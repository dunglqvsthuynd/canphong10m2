extends Node
## Chơi cả tuần qua màn chơi thật bằng sự kiện chạm, chụp màn hình vào thư mục truyền sau "--".

var out := ""
var game: Node
var plan := {}
var with_plant := true
var shots := 0
var failed := false
var week := 1


var trace: Array = []
var synth := false


func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_WINDOW_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_WM_MOUSE_ENTER, NOTIFICATION_WM_MOUSE_EXIT]:
		trace.append("%d:%s" % [Engine.get_process_frames(), {NOTIFICATION_WM_WINDOW_FOCUS_IN: "FOCUS_IN", NOTIFICATION_WM_WINDOW_FOCUS_OUT: "FOCUS_OUT", NOTIFICATION_WM_MOUSE_ENTER: "ENTER", NOTIFICATION_WM_MOUSE_EXIT: "EXIT"}[what]])


func _input(e: InputEvent) -> void:
	if not synth and e is InputEventMouse: trace.append("%d:CHUỘT THẬT %s" % [Engine.get_process_frames(), e.as_text()])


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	if OS.get_environment("UI_NOISE") == "":  # cửa sổ kiểm tra không nhận chuột/bàn phím thật của người đang dùng máy
		get_window().set_flag(Window.FLAG_NO_FOCUS, true)
		get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	with_plant = args.size() < 2 or args[1] != "none"
	week = int(args[2]) if args.size() > 2 else 1
	SaveManager.path = "user://test_ui_%s%d%s.json" % ["plant" if with_plant else "none", week, OS.get_environment("UI_MOTION")]
	Settings.text_speed = 0.0
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = OS.get_environment("UI_MOTION") == ""
	if not Settings.reduce_motion: Engine.time_scale = 4.0
	GameState.new_game("nu" if with_plant else "nam")
	if week == 2:
		var s := GameState.s
		s.day = 8
		s.coins = 145
		s.counts = {"tidy": 1, "shower": 2, "cook_rice": 4, "window_sit": 3} if with_plant else {"rest": 4, "window_sit": 3}
		s.flags = {"box_open": true, "flyer": true, "linh_met": true, "mom_first": "tired"}
		if with_plant:
			GameState.apply([["buy_plant"], ["item", "mug", "table"], ["item", "rug", "center"]])
			s.plant.day = 2
		GameState.update_habits()
	if week == 3:
		for q: Array in [["day", 6], ["shut", 6], ["met", 2], ["flags", {"linh_met": true, "flyer": true}], ["counts", {"tidy": 1}]]: GameState.s[q[0]] = q[1]
		GameState.apply([["buy_plant"]])
	_watch()
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await _play()
	print("XONG %s: tối %d, %d ảnh, đồ %s, xu %d" % [SaveManager.path, GameState.s.day, shots, GameState.s.items, GameState.s.coins])
	get_tree().quit(1 if failed else 0)


## Không có tiến triển trong 8 giây thì coi là kẹt.
func _watch() -> void:
	var last := ""
	var still := 0
	while true:
		await get_tree().create_timer(1.0).timeout
		var now := "%s|%s|%d" % [JSON.stringify(GameState.s), game.busy, shots]
		still = still + 1 if now == last else 0
		last = now
		if still >= (8 if Settings.reduce_motion else 40):
			print("KẸT ở tối %d, phase %s, câu %s, busy %s" % [GameState.s.day, GameState.s.phase, GameState.s.dialogue, game.busy])
			await shot("ket")
			fail()
			return


func fail() -> void:
	failed = true
	get_tree().quit(1)


func wait(n: int = 3) -> void:
	for i in n: await get_tree().process_frame


func shot(name_: String) -> void:
	await wait(6)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name_])
	shots += 1


func click(at: Vector2) -> void:
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = at
		e.global_position = at
		e.pressed = down
		synth = true
		get_viewport().push_input(e, true)
		synth = false
		if down and OS.get_environment("UI_NOISE") != "" and randf() < 0.06:  # giả lập chuột thật chen ngang
			for d2: bool in [true, false]:
				var n := InputEventMouseButton.new()
				n.button_index = MOUSE_BUTTON_LEFT
				n.position = Vector2(randf() * 720, randf() * 1200)
				n.global_position = n.position
				n.pressed = d2
				get_viewport().push_input(n, true)
		trace.append("%d:bấm %s %s" % [Engine.get_process_frames(), down, at])
		await wait(1)


## Vuốt bằng ngón tay (sự kiện chạm thật) cho tới khi nút nằm trong khung cuộn.
func swipe_to(b: Button, sc: ScrollContainer) -> void:
	for i in 12:
		var r := sc.get_global_rect()
		if b.get_global_rect().get_center().y < r.end.y - 20: return
		var from := r.position + Vector2(r.size.x / 2, r.size.y - 50)
		var before := sc.scroll_vertical
		print("vuốt ", b.text, " tối ", GameState.s.day, " khung ", r, " nút ", b.get_global_rect())
		_touch(from, true)
		await wait(1)
		for k in 8:
			var e := InputEventScreenDrag.new()
			e.position = from - Vector2(0, 20 * (k + 1))
			e.relative = Vector2(0, -20)
			Input.parse_input_event(_to_window(e))
			await wait(1)
		_touch(from - Vector2(0, 160), false)
		await get_tree().create_timer(0.4).timeout
		if not game.sheet.visible: print("VUỐT LÀM ĐÓNG BẢNG"); return
		if sc.scroll_vertical <= before: print("VUỐT KHÔNG CUỘN ", b.text); return


func _touch(at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = down
	Input.parse_input_event(_to_window(e))


func _to_window(e: InputEvent) -> InputEvent: return e.xformed_by(get_viewport().get_final_transform())


func press(text: String, root: Node = null) -> bool:
	await wait(6)
	for b: Button in (root if root else game).find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled and b.text.begins_with(text):
			var sc: Node = b.get_parent()
			while sc and not sc is ScrollContainer: sc = sc.get_parent()
			if sc: await swipe_to(b, sc)
			await click(b.get_global_rect().get_center())
			await wait(3)
			return true
	print("DẤU VẾT ", trace.slice(-14))
	failed = true
	print("KHÔNG THẤY NÚT ", text, " tối ", GameState.s.day, " | bảng ", game.sheet.visible, " busy ", game.busy, " nút ", game.sheet.body.find_children("*", "Button", true, false).map(func(q: Button) -> String: return q.text))
	return false


## Chạy qua thẻ ngày và hội thoại tới khi được tự do.
func through(prefer: Array, snap: String = "") -> void:
	var first := true
	while true:
		await wait(2)
		if game.card.visible and game.card.modulate.a >= 1.0:
			await click(Vector2(360, 900))
		elif game.dialogue.visible:
			await get_tree().create_timer(0.16).timeout
			if not game.dialogue.visible: continue
			var bs: Array = game.dialogue._choices.get_children().filter(func(b: Button) -> bool: return not b.disabled)
			if snap != "" and (first or not bs.is_empty()):
				await shot(snap + ("_a" if first else "_chon"))
				if not first: snap = ""
				first = false
			if bs.is_empty(): await click(Vector2(360, 300))
			else:
				var b: Button = bs[-1]
				for p: String in prefer:
					for q: Button in bs:
						if q.text.contains(p): b = q
				game.dialogue._scroll.ensure_control_visible(b)
				await wait(3)
				await click(b.get_global_rect().get_center())
		elif game.mini.visible: await press("Làm nhanh", game.mini)
		elif not game.busy or (game.sheet.visible and not game.sheet.closable):
			return


func tap_spot(k: String) -> void:
	await click(game.spots.position + game.room.position + (game.room._plant_at() + Vector2(0, -20) if k == "plant" else game.room.anchor(k)))
	await wait(4)


func act(spot: String, label: String) -> void:
	await tap_spot(spot)
	if not game.sheet.visible: print("CHẠM KHÔNG MỞ ", spot)
	await press(label, game.sheet)
	await through([])


func cook(label: String) -> void:
	await tap_spot("kitchen")
	await press(label, game.sheet)
	await through([])


## Không làm gì mà ngủ thì game hỏi: nằm yên hay trốn.
func to_bed() -> void:
	if int(GameState.s.turns) < int(GameState.s.turns_max): await press("Tắt đèn", game.sheet)
	else: await press("Trốn vào chăn" if week == 3 else "Nằm yên", game.sheet)


func _play2() -> void:
	var want: Array = ["Trải khăn", "Ngồi đọc", "Giữ tạm", "góc chơi", "nấu dư", "Mướp", "bàn tay", "Nhận chăm", "cạnh nệm", "món quen", "Ở lại đây"] if with_plant \
		else ["Nhờ chú", "đếm xem", "thùng giấy", "kệ nhỏ", "nghỉ một chút", "tài lẻ", "Tài lẻ", "để nó ở", "góc ngồi", "qua loa", "Gặp một người"]
	for d in range(8, 16):
		await through(want, "d%d" % d)
		if not Settings.reduce_motion: await get_tree().create_timer(1.0).timeout  # đèn sáng dần 0,5 giây
		if not game.room.modulate.is_equal_approx(game.room.lit()):
			print("PHÒNG TỐI KHI CHƠI, tối ", d)
			fail()
			return
		if with_plant:
			await tap_spot("cat")
			if d in [8, 12, 15]: await shot("d%d_meo" % d)
			await press("Thay nước", game.sheet)
			await through([])
			await act("cat", "Ngồi gần")
		if d == 12 and with_plant: 
			await tap_spot("kitchen")
			await press("Chuẩn bị hộp", game.sheet)
			await through([])
		if d == 9:
			for it: String in (["Cần câu", "Đèn ngủ"] if with_plant else ["Rèm vải", "Đèn ngủ"]):
				await tap_spot("door")
				await press("Xem tờ rao", game.sheet)
				await press(it, game.sheet)
				await press("Lấy", game.sheet)
				await through([])
		if not with_plant:
			await act("bath", "Tắm")
			await act("bed", "Nằm")
		await shot("d%d_phong" % d)
		await press("Đi ngủ", game.bar)
		await to_bed()
		while GameState.s.day == d: await wait(1)
	await through(want)
	await shot("het_15")
	if not with_plant:  # bảng dài trên màn hình ngắn: phải vuốt mới tới nút
		Input.emulate_touch_from_mouse = true  # để ScrollContainer coi máy tính là màn hình cảm ứng
		await press("Đọc lại sổ tay", game.sheet)
		Input.emulate_touch_from_mouse = false
		await shot("so_tay_15")
		if game.sheet._title.text != "Sổ tay": print("CHƯA MỞ ĐƯỢC SỔ TAY")


## Bỏ mặc, không mở cửa: thua; quay lại lúc gõ cửa, mở ra, chơi tiếp được.
func _play3() -> void:
	var said := false
	while GameState.s.phase != "over":
		var d: int = GameState.s.day
		await through(["Nằm im", "Chưa cần", "Viết", "nghỉ một chút", "Tắt đèn, ngồi", "Nhờ chú"], "t%d" % d)
		if game.room.modulate != game.room.lit(): print("SAI ĐỘ SÁNG tối ", d); failed = true
		if game.sheet.visible: await press("Đóng", game.sheet)
		await shot("t%d_phong" % d)
		await press("Đi ngủ", game.bar)
		await to_bed()
		while GameState.s.day == d and GameState.s.phase != "over": await wait(1)
	while not game.sheet.visible or game.card.visible:
		if game.card.visible and game.card.modulate.a >= 1.0:
			if not said: await shot("thua_a")
			said = true
			await click(Vector2(360, 900))
		elif game.dialogue.visible:
			await get_tree().create_timer(0.16).timeout
			await click(Vector2(360, 300))
		await wait(2)
	await shot("thua")
	if not SaveManager.can_rewind() or not SaveManager.rewind(): print("KHÔNG QUAY LẠI ĐƯỢC"); failed = true
	game.queue_free()  # màn kiểm tra không phải cảnh chính nên tự dựng lại thay cho reload
	await wait(3)
	game = load("res://scenes/room.tscn").instantiate()
	add_child(game)
	await through(["Đứng dậy"], "mo_cua")
	await shot("sau_mo_cua")
	print("mở cửa: khép %d, phase %s, tối %d" % [GameState.s.shut, GameState.s.phase, GameState.s.day])


func _play() -> void:
	if week == 3:
		await _play3()
		return
	if week == 2:
		await _play2()
		return
	var want: Array = ["Con hơi mệt", "Mua chậu", "rước nó", "bậu cửa", "chiếc cốc", "Trên bàn", "đối soát", "Xem kỹ", "Chụp"] if with_plant \
		else ["Để đó", "Chào bà rồi về", "tấm ảnh", "tường", "Để sáng", "Chưa cần", "Viết", "rice", "nấu cơm"]
	for d in range(1, 8):
		await through(want, "d%d" % d)
		if not Settings.reduce_motion: await get_tree().create_timer(1.0).timeout  # đèn sáng dần 0,5 giây
		if not game.room.modulate.is_equal_approx(game.room.lit()):
			print("PHÒNG TỐI KHI CHƠI, tối ", d)
			fail()
			return
		if d == 1:
			await shot("d1_phong")
			await click((game.bar._grid.get_child(0) as Control).get_global_rect().get_center())
			await wait(4)
			if game.sheet._title.text != "Góc bếp" or not game.sheet.visible: print("Ô BẾP KHÔNG MỞ"); failed = true
			await press("Đóng", game.sheet)
			await tap_spot("kitchen")
			await shot("d1_bep")
			await press("Đóng", game.sheet)
			await cook("Nấu mì")
			await shot("d1_sau_an")
			await act("bath", "Tắm")
			await act("floor", "Dọn")
		elif d == 3:
			await tap_spot("kitchen")
			await press("Cơm rang", game.sheet)
			await shot("d3_nau")
			while game.sheet.visible:
				await wait(5)
				await click(game.sheet.body.find_children("*", "Button", true, false)[0].get_global_rect().get_center())
			await through([])
		elif d == 5:
			if with_plant:
				await tap_spot("plant")
				await shot("d5_gai")
				await press("Tưới", game.sheet)
				await through([])
			else: await act("window", "Lau bậu")
			await press("Điện thoại")
			await shot("d5_phone")
			await press("Đóng", game.sheet)
		elif d == 6 and with_plant:
			await shot("d6_shop")
			await press("Tấm thảm", game.sheet)
			await shot("d6_thu")
			await press("Lấy", game.sheet)
			await through([])
			await tap_spot("door")
			await press("Xem tờ rao", game.sheet)
			await press("Bức tranh", game.sheet)
			await press("Lấy", game.sheet)
			await through([])
		elif d == 7:
			await press("Điện thoại")
			await shot("d7_phone")
			await press("Đóng", game.sheet)
			await press("Sổ tay")
			await shot("d7_so")
			await press("Đóng", game.sheet)
			await press("Cài đặt")
			await shot("d7_caidat")
			await press("Đóng", game.sheet)
			await shot("d7_phong")
		await press("Đi ngủ", game.bar)
		await to_bed()
		if d == 1:
			await get_tree().create_timer(0.7).timeout
			await shot("d1_dem")
		while GameState.s.day == d: await wait(1)
	await through(want)
	await shot("sang_tuan_2")
