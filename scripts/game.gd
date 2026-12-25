extends Control
## Màn chơi: nối dữ liệu/luật với căn phòng và giao diện.


var room: RoomPresenter
var alley: SceneArt
var spots: HotspotLayer
var dialogue: DialoguePanel
var sheet: Sheet
var mini: MiniGame
var goal: Button            ## nhiệm vụ đang có, chạm để mở sổ
var hud: Control
var bar: Deck
var card: ColorRect
var card_text: Label
var card_sub: Label
var _day_label: Label
var _when_label: Label
var _dots: TurnDots
var _door: DoorGauge
var air: Atmosphere
var art: CardArt
var veil: ColorRect           ## mờ chuyển giữa phòng và các cảnh ngoài phòng
var _pending: Array[String] = []
var busy: bool = false      ## đang chạy cảnh; chỉ khi false người chơi mới chọn việc
signal card_tapped


func _photo_path() -> String: return SaveManager.path.get_basename() + "_photo.png"


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UiKit.theme()
	_build()
	resized.connect(_layout)
	GameState.changed.connect(_refresh)
	GameState.ui_effect.connect(func(k: String) -> void: _pending.append(k))
	_layout()
	_refresh()
	_run()


func _process(_delta: float) -> void:
	UiKit.theme()
	if alley and dialogue and dialogue.visible:
		alley.reading_top = dialogue._panel.position.y


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()


## Chạm lúc An đang đi giữa một việc: An rảo bước, khỏi phải đợi. Không nuốt cú chạm của ai.
func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and busy and room._walking \
			and not (sheet.visible or mini.visible or dialogue.visible or card.visible or alley.visible):
		room._speed = maxf(room._speed, 340.0)


func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"):
		_back()


func _back() -> void:
	if sheet.visible:
		if sheet.closable: sheet.close()
	elif mini.visible: mini.leave()
	elif not busy:
		_open_settings()


# ---------- dựng màn hình ----------

func _build() -> void:
	Atmosphere.forced = ""
	add_child(Atmosphere.new())
	room = RoomPresenter.new()
	add_child(room)
	spots = HotspotLayer.new()
	spots.room = room
	spots.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	spots.picked.connect(_open_spot)
	add_child(spots)
	alley = SceneArt.new()
	alley.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	alley.hide()
	add_child(alley)
	air = Atmosphere.new(true)
	add_child(air)
	veil = ColorRect.new()
	veil.color = Color("172c35")
	veil.modulate.a = 0.0
	veil.mouse_filter = MOUSE_FILTER_IGNORE
	veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(veil)

	hud = HBoxContainer.new()
	hud.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	hud.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(hud)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = SIZE_EXPAND_FILL
	left.mouse_filter = MOUSE_FILTER_IGNORE
	left.add_theme_constant_override("separation", 2)
	hud.add_child(left)
	_day_label = UiKit.label("", 8, UiKit.CREAM)
	_day_label.add_theme_font_override("font", load("res://assets/fonts/BeVietnamPro-SemiBold.ttf"))
	_when_label = UiKit.label("", -7, UiKit.DIM)
	left.add_child(_day_label)
	left.add_child(_when_label)
	var right := VBoxContainer.new()
	right.mouse_filter = MOUSE_FILTER_IGNORE
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	hud.add_child(right)
	var cap := UiKit.label("Sức tối nay", -7, Color(UiKit.CREAM, 0.75))
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.autowrap_mode = TextServer.AUTOWRAP_OFF
	right.add_child(cap)
	_dots = TurnDots.new()
	right.add_child(_dots)
	_door = DoorGauge.new()
	hud.add_theme_constant_override("separation", 18)
	hud.add_child(_door)

	bar = Deck.new(room, [["Điện thoại", _open_phone], ["Sổ tay", _open_journal], ["Cài đặt", _open_settings], ["Đi ngủ", _ask_sleep]])
	bar.spot.connect(_open_spot)
	add_child(bar)

	goal = UiKit.button("", _open_journal)
	goal.set_anchors_and_offsets_preset(PRESET_TOP_LEFT)
	goal.autowrap_mode = TextServer.AUTOWRAP_OFF
	goal.custom_minimum_size = Vector2(0, 56)
	goal.add_theme_font_size_override("font_size", 21)
	goal.add_theme_color_override("font_color", UiKit.AMBER)
	goal.add_theme_stylebox_override("normal", UiKit.outlined(Color(0.09, 0.17, 0.2, 0.8), Color(UiKit.AMBER, 0.45), 28, 18))
	goal.hide()
	add_child(goal)

	dialogue = DialoguePanel.new()
	add_child(dialogue)
	mini = MiniGame.new()
	add_child(mini)
	sheet = Sheet.new()
	add_child(sheet)
	sheet.closed.connect(func() -> void:
		room.preview = {}
		if not busy: spots.grab_focus())

	card = ColorRect.new()
	card.color = Color("172c35")
	card.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	card.focus_mode = FOCUS_ALL
	card.gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventMouseButton and not e.pressed) or (e.is_action_pressed("ui_accept") and not e.is_echo()):
			card_tapped.emit())
	add_child(card)
	art = CardArt.new()
	card.add_child(art)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	v.offset_left = 60
	v.offset_right = -60
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 26)
	v.mouse_filter = MOUSE_FILTER_IGNORE
	card.add_child(v)
	card_text = UiKit.label("", 10)
	card_text.add_theme_font_override("font", UiKit.BOLD)
	card_sub = UiKit.label("", -4, UiKit.DIM)
	card_sub.add_theme_constant_override("line_spacing", 12)
	for l: Label in [card_text, card_sub]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = MOUSE_FILTER_IGNORE
		v.add_child(l)


func _layout() -> void:
	var ins := UiKit.insets(get_viewport())
	hud.offset_left = 32
	hud.offset_right = -28
	hud.offset_top = ins.x
	goal.position = Vector2(28, ins.x + 88)
	bar.offset_left = 24
	bar.offset_right = -24
	bar.offset_bottom = -ins.y
	bar.custom_minimum_size.y = UiKit.deck_height(get_viewport())
	bar.offset_top = -ins.y - bar.custom_minimum_size.y
	# Phòng cân giữa phần trên; phần dưới luôn là bệ điều khiển, khung thoại hoặc bảng menu.
	var top := ins.x + 92.0
	var bottom := size.y - ins.y - bar.custom_minimum_size.y
	room.position = Vector2((size.x - RoomPresenter.SIZE.x) / 2.0, maxf(top, top + (bottom - top - RoomPresenter.SIZE.y) * 0.5)).round()


func _refresh() -> void:
	var s := GameState.s
	var wd: String = DayDirector.info().get("weekday", "") if Content.has_day(s.day) else ""
	_day_label.text = "Buổi tối %02d" % s.day
	_when_label.text = "%s · %s" % [wd, GameState.clock()]
	if bar.visible: bar.refresh()
	goal.text = Notes.goal()
	goal.size = Vector2.ZERO
	_dots.queue_redraw()
	_door.queue_redraw()
	room.queue_redraw()


func _set_play(on: bool) -> void:
	busy = not on
	spots.visible = on
	var back := on and not bar.visible
	bar.visible = on
	goal.visible = on and Notes.goal() != ""
	if on:
		bar.refresh()
		goal.text = Notes.goal()
		goal.size = Vector2.ZERO
	if back: bar.appear()
	if on:
		room.light(true)  # mức sáng có thể vừa đổi vì An mở ra hoặc khép lại
		spots.show_names = int(GameState.s.day) == 1
		spots.grab_focus()


# ---------- luồng ngày ----------

func _run() -> void:
	_set_play(false)
	if GameState.s.phase == "over":
		await _lose()
		return
	if not Content.has_day(GameState.s.day):
		await _week_end()
		return
	if GameState.s.phase == "intro":
		var info := DayDirector.info()
		room.go("", true)
		room.light(not info.get("start_in_dark", false), true)
		await _show_card("Buổi tối %d\n%s" % [GameState.s.day, info.title],
			"%s, 17:40, %s" % [info.weekday, info.weather_text], 2.4)
		if DayDirector.knock():
			room.light(false, true)
			Music.sfx("go_cua")
			_fade_card()
			await _play_dialogue()
			_set_play(false)
			room.light(true)
		DayDirector.begin_scene()
		_fade_card()
		if info.get("flicker", false):
			await room.flicker(2)
		else: await room.come_home()
	else:
		room.light(true, true)
		card.hide()
	await _play_dialogue()


## Chạy hội thoại đang mở (nếu có) rồi trả quyền cho người chơi.
func _play_dialogue() -> void:
	_set_play(false)
	while DialogueRunner.active():
		var node := DialogueRunner.current()
		_stage(node)
		hud.visible = not alley.visible
		var game: Dictionary = node.get("mini", {})
		if not game.is_empty() and not game.get("after", false):
			var line := await _story_mini(game)
			if line != "" and node.speaker == "": node.text = line + "\n\n" + str(node.text)
			elif line != "": await _say(line)
		var i := await dialogue.show_node(node)
		if game.get("after", false):
			var line := await _story_mini(game)
			if line != "": await _say(line)
		if i < 0: DialogueRunner.advance()
		else: DialogueRunner.choose(i)
		if _pending.has("photo"):
			_pending.erase("photo")
			await _take_photo()
	dialogue.hide()
	alley.hide()
	Atmosphere.forced = ""
	hud.show()
	var trace := Traces.take()
	if not trace.is_empty():
		room.go(trace.pose)
		await _say(trace.text)
		SaveManager.save()
	room.go("")
	_set_play(true)
	if _pending.has("shop"):
		_pending.erase("shop")
		_open_shop()


## Trò chơi nằm giữa câu chuyện. Trả về câu kể kết quả; đã chơi rồi (tải lại giữa chừng) hay bỏ qua thì "".
## Kết quả nhớ trong flags để tải lại không phải chơi lại và không cộng hai lần.
func _story_mini(g: Dictionary) -> String:
	var key := "tro_%s_%s" % [GameState.s.dialogue.ref, GameState.s.dialogue.node]
	if GameState.s.flags.has(key): return ""
	dialogue.hide()
	var how := await mini.play(g.kind, {"label": g.title, "guide": g.get("guide", MiniLate.GUIDE.get(g.kind, MiniGame.GUIDE.get(g.kind, ""))), "look": g.get("look", ""), "story": true})
	GameState.s.flags[key] = how
	if how == "good" and g.kind in ["coax", "pet"]: GameState.apply([["add", "cat.trust", 1]])
	SaveManager.save()
	return Notes.line(g.get("line", g.kind), how)


## Dựng cảnh cho một câu: hình nền, dáng An, sắc thái riêng nếu có.
func _stage(node: Dictionary) -> void:
	var bg: String = node.get("bg", "")
	Atmosphere.forced = node.get("tone", "")
	if node.get("light") != null: room.light(bool(node.light))
	if (bg != "") != alley.visible or (bg != "" and bg != alley.kind): _blink()
	alley.visible = bg != ""
	alley.speaker = node.get("speaker", "")
	if bg != "": alley.kind = bg
	else: room.go(node.get("pose", ""))


func _blink() -> void:
	if Motion.off(): return
	create_tween().tween_property(veil, "modulate:a", 0.0, 0.55).from(1.0)


## Lời thoại rời (phản hồi hoạt động), không cần lưu vị trí vì hiệu ứng đã áp dụng xong.
func _say(text: String, who: String = "") -> void:
	await dialogue.show_node({"speaker": who, "text": text, "choices": []})
	dialogue.hide()


func _show_card(text: String, sub: String, seconds: float = 0.0, look: String = "day") -> void:
	art.kind = look
	card_text.text = text
	card_sub.text = sub
	card.modulate.a = 0.0 if card.visible == false else 1.0
	card.show()
	card.grab_focus()
	Motion.cascade([card_text, card_sub], 0.35, 0.94)
	if card.modulate.a < 1.0:
		var tw := create_tween()
		tw.tween_property(card, "modulate:a", 1.0, 0.1 if Settings.reduce_motion else 0.6)
		await tw.finished
	if seconds > 0:
		get_tree().create_timer(seconds).timeout.connect(func() -> void: card_tapped.emit(), CONNECT_ONE_SHOT)
	await card_tapped


func _fade_card() -> void:
	var tw := create_tween()
	tw.tween_property(card, "modulate:a", 0.0, 0.1 if Settings.reduce_motion else 0.6)
	tw.tween_callback(card.hide)


func _ask_sleep() -> void:
	if busy: return
	sheet.open("Đi ngủ nhé?")
	if int(GameState.s.turns) == int(GameState.s.turns_max):
		sheet.text("Tối nay An chưa làm gì cả. Không sao. Chỉ là An đang nằm xuống vì điều gì?", -2)
		sheet.option("Nằm yên, tối nay vậy là đủ", _sleep.bind("rest"))
		sheet.option("Trốn vào chăn, không muốn ai thấy mình", _sleep.bind("hide"))
		sheet.option("Thức thêm chút nữa", sheet.close)
		return
	elif int(GameState.s.turns) > 0:
		sheet.text("Tối nay vẫn còn sức, nhưng ngủ sớm cũng là một cách dùng buổi tối.", -2, UiKit.DIM)
	sheet.option("Tắt đèn, đi ngủ", _sleep)
	sheet.option("Thức thêm chút nữa", sheet.close)


func _sleep(how: String = "") -> void:
	if busy: return
	busy = true
	sheet.close()
	_set_play(false)
	var last_day := int(GameState.s.day)
	await room.go("lie")
	room.light(false)
	await _pause(0.9)
	var out := DayDirector.sleep(how)
	if out.is_empty():
		room.light(true)
		_set_play(true)
		return
	if GameState.s.phase != "over":
		var door := "" if out.door == 0 else ("\n\nCánh cửa khép thêm một chút." if out.door > 0 else "\n\nCánh cửa hé ra một chút.")
		var night: String = out.night if out.thought == "" else out.night + "\n\n" + out.thought
		if out.tease != "": night += "\n\n" + str(out.tease)
		await _show_card(night, ("Sổ tay, tối %d:  %s" % [last_day, out.journal]) + door + "\n\nchạm để tiếp", 0.0, "night")
	_run()


## Thua: An không mở cửa nữa. Không ai chết; An vẫn ở trong đó, và đó là điều tệ nhất.
func _lose() -> void:
	hud.hide()
	Atmosphere.forced = "buon"
	room.go("lie", true)
	room.light(false, true)
	if GameState.s.ended == "":
		Music.sfx("dong_cua")
		var heavy: bool = Ending.find(Ending.resolve("lose")).get("heavy", false)
		if heavy: heavy = await _warn()
		if not heavy: for t in Withdrawal.last_cards(GameState.s): await _show_card(t, "chạm để tiếp", 0.0, "lose")
		if card.visible: _fade_card()
		await _play_ending(Ending.finish("lose"))
		room.light(false, true)
		room.go("lie", true)
	else: card.hide()
	_ending_sheet()


## Báo trước nội dung nặng. Không xem thì hành trình rẽ sang cái kết thua khác.
func _warn() -> bool:
	card.hide()
	var i := await dialogue.show_node({"speaker": "Trước khi đi tiếp", "text": "Đoạn kết này nói về tự tử và cái chết của một con vật. Không có hình ảnh cụ thể.\n\nBạn có thể bỏ qua, truyện sẽ kể theo cách khác.", "choices": [
		{"index": 0, "text": "Bỏ qua đoạn này", "enabled": true, "note": ""},
		{"index": 1, "text": "Xem tiếp", "enabled": true, "note": ""}]})
	dialogue.hide()
	if i == 0: GameState.put("flags.knock", "skip")
	return i == 1


func _rewind() -> void:
	if not SaveManager.rewind(): return
	sheet.close()
	get_tree().reload_current_scene()


func _pause(t: float) -> void:
	await get_tree().create_timer(0.1 if Settings.reduce_motion else t).timeout


## Tối cuối: An chọn điều mình muốn, rồi cái kết chạy theo cả hành trình.
func _week_end() -> void:
	hud.hide()
	if GameState.s.ended == "":
		room.go("lie", true)
		room.light(false, true)
		await _show_card("Tối cuối", "chạm để tiếp", 0.0, "night")
		_fade_card()
		var i := await dialogue.show_node(Ending.wish_node())
		dialogue.hide()
		var wish: String = Content.endings().wish.choices[i].id
		GameState.s["step"] = ""
		var step := Ending.step(wish)
		if not step.is_empty():  # cửa còn khép: người chơi quyết, quá khứ không quyết thay
			var k := await dialogue.show_node({"speaker": "", "text": step.text, "choices": [
				{"index": 0, "text": step.go, "enabled": true, "note": ""}, {"index": 1, "text": step.back, "enabled": true, "note": ""}]})
			if k == 0:
				GameState.s["step"] = "go"
				room.light(true)
				await dialogue.show_node({"speaker": "", "text": step.scene, "choices": []})
			dialogue.hide()
		await _play_ending(Ending.finish(wish))
	else:
		card.hide()
		Atmosphere.forced = Ending.find(GameState.s.ended).tone
		room.go("sit", true)
		room.light(true, true)
	_ending_sheet()


func _play_ending(e: Dictionary) -> void:
	var heavy: bool = e.get("heavy", false)
	Music.hush = heavy
	if heavy:
		room.go("away", true)
		room._bits.clear()
	for n: Dictionary in e.scenes:
		if n.get("cat", "") in ["still", "gone"]: _blink()  # vài hôm trôi qua
		room.vigil = n.get("cat", "")
		if n.has("sfx"): Music.sfx(n.sfx)
		var node := {"speaker": n.get("speaker", ""), "text": n.text, "choices": [], "bg": n.get("bg", ""), "pose": n.get("pose", ""), "tone": e.tone}
		_stage(node)
		room.light(true)
		await dialogue.show_node(node)
	dialogue.hide()
	await _show_card(e.title, e.last + "\n\nchạm để tiếp", 0.0, "end")
	alley.hide()
	_fade_card()


func _ending_sheet() -> void:
	var e := Ending.find(GameState.s.ended)
	Music.hush = false
	room.vigil = ""
	sheet.open(e.title, 0.0, false)
	sheet.text(e.last, 0)
	if e.get("heavy", false):
		sheet.text("Nếu bạn đang nghĩ tới chuyện không muốn sống nữa, hãy gọi cho ai đó ngay bây giờ.\n\nNgày Mai: 096 306 1414\n(13:00 đến 20:30, thứ Tư đến Chủ nhật)\nCấp cứu: 115", -2, UiKit.AMBER)
	elif e.tone in ["buon", "kinh_di"]:
		sheet.text("An là nhân vật. Nếu bạn thấy mình trong căn phòng này, hãy nhắn cho một người. Một chữ cũng được.", -6, Color(UiKit.CREAM, 0.7))
	if not e.get("heavy", false): sheet.text("Ở lại sau cùng", -4, UiKit.AMBER)
	for t in [] if e.get("heavy", false) else Ending.traces(): sheet.text("• " + t, -2)
	if e.wish == "lose":
		sheet.text("Cánh cửa khép lại vì", -4, UiKit.AMBER)
		sheet.text(Withdrawal.reasons(GameState.s), -2)
		if SaveManager.can_rewind(): sheet.option("Quay lại lúc có tiếng gõ cửa", _rewind)
	else:
		sheet.option("Quay lại tối cuối, muốn một điều khác", _another_wish)
		sheet.option("Đọc lại sổ tay", _open_journal.bind(true))
	sheet.option(EndingSheet.title(), EndingSheet.fill.bind(sheet, _ending_sheet))
	sheet.option("Về màn hình chính", _to_menu)


func _another_wish() -> void:
	sheet.close()
	Atmosphere.forced = ""
	GameState.s.ended = ""
	GameState.s["step"] = ""
	SaveManager.save()
	_week_end()


func _to_menu() -> void:
	SaveManager.save()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


# ---------- hoạt động ----------

func _open_spot(spot: String) -> void:
	if busy or sheet.visible: return
	sheet.open(RoomPresenter.NAMES[spot])
	for a: Dictionary in ActivityController.at_spot(spot):
		if a.get("action", "") == "decor" and _movable().is_empty(): continue
		if a.get("action", "") == "shop" and Shop.for_sale().is_empty(): continue
		var why := ActivityController.blocked(a)
		var t: String = a.label
		if why != "": t += "   (%s)" % why
		elif ActivityController.cost(a) > 0: t += "   ● 1 việc"
		sheet.option(t, _do.bind(a), why == "")


func _do(a: Dictionary) -> void:
	if busy: return
	if a.has("mini"):
		_play_mini(a)
		return
	match a.get("action", ""):
		"phone": _open_phone(); return
		"sleep": _ask_sleep(); return
		"quiet": _sleep("rest"); return
		"shop": _open_shop(); return
		"decor": _open_decor(); return
		"dialogue":
			sheet.close()
			ActivityController.perform(a.id)
			DialogueRunner.start(a.ref)
			await _play_dialogue()
			return
	sheet.close()
	_set_play(false)
	var before := int(GameState.s.stress)
	var text := CompanionController.describe(GameState.s) if a.get("special", "") == "plant" else ActivityController.perform(a.id)
	if text != "":
		await room.do_act(a.id)
		if int(GameState.s.stress) < before: room.burst("glow", room.p(room._an.x, room._an.y, 60))
		await _say(text)
		room.end_act()
		room.go("")
	_set_play(true)


## Việc có trò chơi nhỏ. Bỏ giữa chừng thì không mất sức; làm hỏng chỉ đổi câu kể.
func _play_mini(a: Dictionary) -> void:
	sheet.close()
	_set_play(false)
	var kind := MiniGame.kind_of(a)
	if kind == "knock":
		await room.go("read_bed")  # ngồi dậy bên tường mà gõ, không gõ trong lúc ngủ
		await room.flicker(3)
	else: _to_place(a, kind)
	var how := await mini.play(kind, a)
	if how == "quit":
		room.go("")
		_set_play(true)
		return
	var before := int(GameState.s.stress)
	var text := ActivityController.perform(a.id, how)
	if a.get("action", "") == "dialogue":
		DialogueRunner.start(a.ref)
		await _play_dialogue()
		return
	if text != "":
		var line := Notes.line(kind, how)
		if line != "" and not (kind == "stove" and how == "bad"): text = line + "\n\n" + text
		if a.has("dish"):
			await room.go("eat")
			room.act = "eat"
			room._act_t = 0.0
			await _pause(1.1)
		else: await room.do_act(a.id)
		if int(GameState.s.stress) < before: room.burst("glow", room.p(room._an.x, room._an.y, 60))
		await _say(text)
		room.end_act()
	room.go("")
	_set_play(true)


## An đứng vào chỗ trong lúc người chơi đang chơi.
func _to_place(a: Dictionary, kind: String) -> void:
	await room.go(a.get("pose", ""))
	if mini.visible and kind in ["stove", "slice"] and room.pose == "cook": room.act = "cook"


# ---------- đồ đạc ----------

func _movable() -> Dictionary:
	var out := {}
	var items := Content.items()
	for id: String in GameState.s.items:
		if items.has(id): out[id] = items[id]
	if GameState.s.plant.owned:
		out["plant"] = {"name": "Gai", "places": {"sill": "Bậu cửa sổ", "table": "Góc bàn phía cửa sổ"}}
	return out


func _open_decor() -> void:
	sheet.open("Đổi chỗ món nào?")
	var list := _movable()
	for id: String in list:
		sheet.option(list[id].name, _open_places.bind(id, list[id]))


func _open_places(id: String, it: Dictionary) -> void:
	sheet.open(it.name, 0.0)
	var now: String = GameState.s.plant.pos if id == "plant" else GameState.s.items[id]
	var places: Dictionary = it.places.duplicate()
	if id != "plant": places["stored"] = "Cất đi"
	for pos: String in places:
		sheet.option(str(places[pos]) + ("   (đang ở đây)" if pos == now else "   ● 1 việc"), _move.bind(id, pos), pos != now)


func _move(id: String, pos: String) -> void:
	if busy: return
	sheet.close()
	var text := ActivityController.perform("decor")
	if text == "": return
	GameState.apply([["put", "plant.pos", pos] if id == "plant" else ["item", id, pos]])
	SaveManager.save()
	_set_play(false)
	await room.do_act("decor")
	room.end_act()
	if pos != "stored": await room.drop_in(id)
	await _say(text)
	room.go("")
	_set_play(true)


func _open_shop() -> void:
	room.preview = {}
	sheet.open("Tờ rao đồ cũ")
	sheet.text("An có %d xu để dành cho căn phòng. Không lấy gì cũng được." % int(GameState.s.coins), -4, UiKit.DIM)
	for id: String in Shop.for_sale():
		var it: Dictionary = Content.items()[id]
		sheet.option("%s   (%d xu)" % [it.name, it.price], _open_item.bind(id, str(it.places.keys()[0])))


func _open_item(id: String, pos: String) -> void:
	var it: Dictionary = Content.items()[id]
	room.preview = {id: pos}
	sheet.open("Xem thử: " + str(it.name), 0.0)
	sheet.text(it.note, -4, UiKit.DIM)
	if it.places.size() > 1:
		for q: String in it.places:
			if q != pos: sheet.option("Thử đặt: " + str(it.places[q]).to_lower(), _open_item.bind(id, q))
	var enough: bool = int(GameState.s.coins) >= int(it.price)
	sheet.option("Lấy món này (%d xu)" % it.price if enough else "Chưa đủ xu (%d xu)" % it.price, _buy.bind(id, pos), enough)
	sheet.option("Xem món khác", _open_shop)


func _buy(id: String, pos: String) -> void:
	if busy or not Shop.buy(id, pos): return
	sheet.close()
	_set_play(false)
	var it: Dictionary = Content.items()[id]
	await room.drop_in(id)
	await _say("An khiêng %s về, đặt xuống, lùi ra cửa nhìn. Có thêm một thứ để nhìn." % str(it.name).to_lower())
	_set_play(true)


# ---------- điện thoại, sổ, cài đặt ----------

func _open_phone() -> void:
	if busy: return
	sheet.open("Điện thoại")
	sheet.at_end = true
	if (GameState.s.messages as Array).is_empty():
		sheet.text("Chưa có tin nhắn. An cất điện thoại, ở lại với buổi tối một lát.", -2, UiKit.DIM)
	var names := {"mom": "Mẹ", "linh": "Chị Linh", "tu": "Chú trông trọ"}
	for thread: String in names:
		var msgs: Array = (GameState.s.messages as Array).filter(func(m: Dictionary) -> bool: return m.thread == thread)
		if msgs.is_empty(): continue
		sheet.text(names[thread], -2, UiKit.AMBER)
		for m: Dictionary in msgs.slice(-8): _bubble(m)
		for ph: Dictionary in DayDirector.info().get("phone", []) if Content.has_day(GameState.s.day) else []:
			if ph.thread == thread and GameState.check(ph.get("if")):
				sheet.option(ph.label, func() -> void:
					sheet.close()
					DialogueRunner.start(ph.ref)
					_play_dialogue())


func _bubble(m: Dictionary) -> void:
	var mine: bool = m.who == "an"
	var row := MarginContainer.new()
	row.add_theme_constant_override("margin_left", 72 if mine else 0)
	row.add_theme_constant_override("margin_right", 0 if mine else 72)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UiKit.box(Color("3c5c58") if mine else Color("2b464f"), 16, 20))
	row.add_child(pc)
	if m.get("photo", false):
		var tr := TextureRect.new()
		var img := Image.load_from_file(_photo_path()) if FileAccess.file_exists(_photo_path()) else null
		if img:
			tr.texture = ImageTexture.create_from_image(img)
			tr.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(0, 300)
			pc.add_child(tr)
		else:
			pc.add_child(UiKit.label("[ảnh góc phòng]", -4))
	else:
		var bubble := VBoxContainer.new()
		bubble.add_theme_constant_override("separation", 6)
		pc.add_child(bubble)
		bubble.add_child(UiKit.label("An" if mine else {"mom": "Mẹ", "linh": "Chị Linh", "tu": "Chú trông trọ"}.get(m.who, m.who), -9, UiKit.SAGE))
		bubble.add_child(UiKit.label(m.text, -2))
		var stamp := UiKit.label("Buổi tối %d" % int(m.get("day", 1)), -10, UiKit.DIM)
		stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		bubble.add_child(stamp)
	sheet.body.add_child(row)


func _open_journal(from_end: bool = false) -> void:
	if busy and not from_end: return
	sheet.open("Sổ tay" if GameState.val("flags.box_open") else "Mặt sau tờ biên nhận", 0.45, not from_end)
	var hand: Font = load("res://assets/fonts/PatrickHand-Regular.ttf")
	if from_end: sheet.option("Gấp sổ lại", _ending_sheet)  # sổ dài, đừng bắt cuộn hết mới thoát được
	if Notes.found() > 0:
		var note := PanelContainer.new()
		note.add_theme_stylebox_override("panel", UiKit.box(Color("e4d3ae"), 12, 24))
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 12)
		note.add_child(list)
		list.add_child(UiKit.label("Những tờ giấy của T. (%d/%d)" % [Notes.found(), Notes.LAST], -8, Color("6a5234")))
		for i in range(1, Notes.found() + 1):
			var l := UiKit.label("%d.  %s" % [i, Notes.data().steps[i].note], 4, UiKit.INK)
			l.add_theme_font_override("font", hand)
			list.add_child(l)
		if Riddles.solved() > 0 or Riddles.open():
			list.add_child(UiKit.label("Cái tủ gầm cầu thang (%d/%d)" % [Riddles.solved(), Riddles.LAST], -8, Color("6a5234")))
		for line: String in Riddles.known():
			var l := UiKit.label("–  " + line, 4, UiKit.INK)
			l.add_theme_font_override("font", hand)
			list.add_child(l)
		if Notes.goal() != "": list.add_child(UiKit.label("Việc tiếp theo: " + Notes.goal(), -4, Color("8a4b2a")))
		sheet.body.add_child(note)
	var j: Dictionary = GameState.s.journal
	if j.is_empty():
		sheet.text("Chưa có dòng nào.", 0, UiKit.DIM)
	for d in range(1, int(GameState.s.day) + 1):
		if j.has(str(d)):
			var page := PanelContainer.new()
			page.add_theme_stylebox_override("panel", UiKit.box(UiKit.PAPER, 12, 24))
			var lines := VBoxContainer.new()
			lines.add_theme_constant_override("separation", 14)
			page.add_child(lines)
			lines.add_child(UiKit.label("Buổi tối %02d" % d, -8, Color("53675c")))
			lines.add_child(UiKit.rule(Color("ccd0be")))
			var entry := UiKit.label(j[str(d)], 8, UiKit.INK)
			entry.add_theme_font_override("font", hand)
			entry.add_theme_constant_override("line_spacing", 12)
			lines.add_child(entry)
			sheet.body.add_child(page)
	if from_end:
		sheet.option("Gấp sổ lại", _ending_sheet)


func _open_settings() -> void:
	if busy: return
	SettingsSheet.fill(sheet, _to_menu)


## Chụp đúng căn phòng đang có trên màn hình để gửi mẹ.
func _take_photo() -> void:
	if DisplayServer.get_name() == "headless": return
	dialogue.hide()
	hud.hide()
	room.go("away", true)  # An cầm máy nên không có trong ảnh
	room.modulate = Color.WHITE
	await RenderingServer.frame_post_draw
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var k := img.get_width() / size.x
	var r := Rect2i(Rect2(room.position * k, RoomPresenter.SIZE * k)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	img.get_region(r).save_png(_photo_path())
	room.light(true, true)
	room.go("phone", true)
	hud.show()
