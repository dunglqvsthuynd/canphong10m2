extends Control

var sheet: Sheet
var room: RoomPresenter
var _list: VBoxContainer
var _first: Button
var _heading: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UiKit.theme()
	var st := SaveManager.status()
	if st == SaveManager.Status.OK: SaveManager.load_game()
	Atmosphere.forced = ""
	add_child(Atmosphere.new())
	room = RoomPresenter.new()
	add_child(room)
	room.go("window", true)
	room.light(true, true)
	add_child(Atmosphere.new(true))
	_heading = VBoxContainer.new()
	_heading.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_heading.offset_left = 48
	_heading.offset_right = -48
	_heading.offset_top = UiKit.insets(get_viewport()).x + 30
	_heading.add_theme_constant_override("separation", 4)
	add_child(_heading)
	var title := UiKit.label("Căn phòng", 12)
	title.add_theme_font_override("font", UiKit.BOLD)
	_heading.add_child(title)
	var name_big := UiKit.label("10 mét vuông", 34, UiKit.AMBER)
	name_big.add_theme_font_override("font", UiKit.BOLD)
	_heading.add_child(name_big)
	var subtitle := UiKit.label("Một căn phòng nhỏ. Những ngày tập sống một mình.", -7, UiKit.DIM)
	_heading.add_child(subtitle)
	_list = VBoxContainer.new()
	_list.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_list.grow_vertical = GROW_DIRECTION_BEGIN
	_list.offset_left = 48
	_list.offset_right = -48
	_list.offset_bottom = -UiKit.insets(get_viewport()).y - 24
	_list.offset_top = _list.offset_bottom
	_list.add_theme_constant_override("separation", 12)
	add_child(_list)
	if st == SaveManager.Status.OK:
		var d := int(GameState.s.day)
		if GameState.s.phase == "over": _list.add_child(UiKit.button("An không mở cửa nữa", _play))
		else: _list.add_child(UiKit.button("Tiếp tục · buổi tối %d" % d if Content.has_day(d) else "Tiếp tục · nhìn lại %d tối" % (d - 1), _play))
	_list.add_child(UiKit.button("Chơi mới", _new))
	sheet = Sheet.new()
	add_child(sheet)
	_list.add_child(UiKit.button("Cài đặt", func() -> void: SettingsSheet.fill(sheet)))
	if not Ending.seen_ids().is_empty(): _list.add_child(UiKit.button(EndingSheet.title(), func() -> void: EndingSheet.fill(sheet)))
	var note := UiKit.label("15 buổi tối, từng chút một.", -7, UiKit.DIM)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_list.add_child(note)
	_first = _list.get_child(0)
	UiKit.primary(_first)
	_first.custom_minimum_size.y = 92
	Motion.cascade([_heading] + _list.get_children(), 0.06, 0.99)
	_first.grab_focus()
	sheet.closed.connect(func() -> void: _first.grab_focus())
	resized.connect(_layout)
	_layout()
	if st == SaveManager.Status.BROKEN: _broken()


func _layout() -> void:
	var top := UiKit.insets(get_viewport()).x + 232.0
	var bottom := size.y - _list.get_combined_minimum_size().y - UiKit.insets(get_viewport()).y - 32.0
	room.position = Vector2((size.x - RoomPresenter.SIZE.x) / 2.0, top + maxf(0.0, (bottom - top - RoomPresenter.SIZE.y) * 0.5))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if sheet and sheet.visible and sheet.closable: sheet.close()
		else: get_tree().quit()


func _play() -> void:
	get_tree().change_scene_to_file("res://scenes/room.tscn")


func _new() -> void:
	if SaveManager.status() == SaveManager.Status.OK:
		sheet.open("Bắt đầu lại?")
		sheet.text("Hành trình đang có (buổi tối %d) sẽ bị thay bằng hành trình mới." % int(GameState.s.day), -2)
		sheet.option("Bắt đầu hành trình mới", _pick_style)
		sheet.option("Giữ hành trình cũ", sheet.close)
	else:
		_pick_style()


func _pick_style() -> void:
	sheet.open("Câu chuyện của An")
	sheet.text("Bạn muốn An xuất hiện như thế nào?", -2)
	sheet.text("Lựa chọn này chỉ thay đổi ngoại hình của An.", -6, UiKit.DIM)
	for q: Array in [["Nữ", "nu"], ["Nam", "nam"]]:
		sheet.option(q[0], func() -> void:
			SaveManager.keep_broken()
			GameState.new_game(q[1])
			SaveManager.save()
			_play())


func _broken() -> void:
	sheet.open("Không đọc được bản lưu", 0.45, false)
	sheet.text("Tệp lưu bị hỏng hoặc bị thiếu. Game không xóa gì cả; tệp hỏng được giữ lại bên cạnh.", -2)
	if SaveManager.has_backup():
		sheet.option("Dùng bản dự phòng gần nhất", func() -> void:
			if SaveManager.restore_backup(): _play())
	sheet.option("Bắt đầu hành trình mới", _pick_style)
