extends Control
## Campaign presentation. Rules and persistence live in CaseState, independently testable.

const INK := Color("0d191e")
const PANEL := Color("142329")
const PAPER := Color("e5dac3")
const DIM := Color("9eaca7")
const GOLD := Color("d0b17c")
const RED := Color("a85348")
const FONT = preload("res://assets/fonts/BeVietnamPro-Regular.ttf")
const BOLD = preload("res://assets/fonts/BeVietnamPro-SemiBold.ttf")
var state := CaseState.new()
var art: CaseArt
var screen: Control
var modal: Control
var sheet_body: VBoxContainer
var title_label: Label
var room_label: Label
var subtitle_label: Label
var status_label: Label
var inventory_row: HBoxContainer
var progress_label: Label
var mode := "menu"
var hint_level := 0
var hint_signature := ""
var active_puzzle := ""
var puzzle_input: Array[String] = []
var digit_input: LineEdit
var puzzle_feedback: Label
var puzzle_progress: Label
var fragment_buttons: Array[Button] = []
var fragment_selected := -1
var _modal_focus: Control
var _loaded := false
var _toast_label: Label
var _toast_time := 0.0
var _knock_time := 0.0
var sound: CaseAudio
var _overlay: ColorRect
var seen_endings: Array = []
var _transition: Tween
var _sheet_closable := true
var _sheet_actions := 0
var _quitting := false
var _last_back_msec := -1000
var interaction: CaseInteraction
var active_interaction := ""
var cancel_item: Button
var detail_caption: Label
var detail_object := ""
const META := "user://nguoi-o-lai-collection.json"
var collection_path := META

func _ready() -> void:
	get_tree().auto_accept_quit = false
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = _theme()
	Atmosphere.forced = "kinh_di"
	_loaded = state.load_game()
	if FileAccess.file_exists(collection_path):
		var parser := JSON.new()
		var parsed := parser.parse(FileAccess.get_file_as_string(collection_path))
		var meta: Variant = parser.data if parsed == OK else null
		if meta is Array:
			for id: Variant in meta:
				if id is String and CaseData.ENDINGS.has(id) and not seen_endings.has(id): seen_endings.append(id)
	if _loaded and state.ending != "": _remember_ending(state.ending)
	sound = CaseAudio.new()
	add_child(sound)
	state.changed.connect(_refresh)
	resized.connect(_resize)
	_menu()

func _theme() -> Theme:
	var result := Theme.new()
	result.default_font = FONT
	result.default_font_size = 24
	result.set_color("font_color", "Label", PAPER)
	result.set_constant("line_spacing", "Label", 7)
	for type: String in ["Button", "LineEdit"]:
		for q: Array in [["normal", PANEL], ["hover", Color("263b3f")], ["pressed", Color("39433d")], ["focus", Color("24383d")]]:
			result.set_stylebox(q[0], type, UiKit.outlined(q[1], GOLD.darkened(0.55), 3, 14))
		for key: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: result.set_color(key, type, PAPER)
	result.set_stylebox("panel", "PanelContainer", UiKit.outlined(PANEL, GOLD.darkened(0.6), 4, 22))
	result.set_stylebox("scroll", "VScrollBar", UiKit.box(INK, 2, 3))
	result.set_stylebox("grabber", "VScrollBar", UiKit.box(Color("64746d"), 2, 4))
	return result

func _label(value: String, px: int = 24, color: Color = PAPER) -> Label:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

func _button(value: String, callback: Callable, primary: bool = false) -> Button:
	var b := Button.new()
	b.text = value
	b.custom_minimum_size.y = 72
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.pressed.connect(callback)
	b.pressed.connect(func() -> void: if is_instance_valid(sound): sound.play("tap"))
	var icon_id: String = {"Địa điểm": "map", "Sổ tay": "journal", "Gợi ý": "hint", "◉  Điểm chạm": "eye", "Ⅱ": "pause", "×": "close"}.get(value, "")
	if icon_id != "":
		b.icon = CaseIcons.texture(icon_id)
		b.expand_icon = false
		b.add_theme_constant_override("h_separation", 9)
		if value in ["Ⅱ", "×"]: b.text = ""
		elif value == "◉  Điểm chạm": b.text = "Điểm chạm"
	if primary:
		b.add_theme_stylebox_override("normal", UiKit.outlined(Color("594138"), GOLD.darkened(0.3), 3, 14))
		b.add_theme_color_override("font_color", Color("f1d7ad"))
	return b

func _clear_screen() -> void:
	if _transition and _transition.is_valid(): _transition.kill()
	_close_sheet()
	if is_instance_valid(screen):
		remove_child(screen)
		screen.queue_free()
	screen = Control.new()
	screen.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(screen)
	var bg := ColorRect.new()
	bg.color = INK
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(bg)

func _menu() -> void:
	mode = "menu"
	_clear_screen()
	art = CaseArt.new()
	art.state = state
	art.scene_id = "roof"
	art.props_visible = false
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	art.modulate = Color(0.65, 0.75, 0.76)
	screen.add_child(art)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.035, 0.045, 0.62)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	screen.add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for edge: String in ["left", "right"]: margin.add_theme_constant_override("margin_" + edge, 48)
	margin.add_theme_constant_override("margin_top", 48)
	margin.add_theme_constant_override("margin_bottom", 30)
	screen.add_child(margin)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	margin.add_child(v)
	v.add_child(_label("MỘT BÍ ẨN TRONG MƯỜI MÉT VUÔNG", 17, GOLD))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer)
	v.add_child(_label("CĂN PHÒNG\n10 m²", 64, PAPER))
	var line := ColorRect.new()
	line.color = RED
	line.custom_minimum_size = Vector2(90, 3)
	line.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(line)
	v.add_child(_label("N G Ư Ờ I   Ở   L Ạ I", 25, GOLD))
	v.add_child(_label("Có người không cần được siêu thoát.\nChỉ cần được nhớ đúng tên.", 23, DIM))
	var spacer2 := Control.new()
	spacer2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer2)
	if _loaded:
		var chap: Array = CaseData.CHAPTERS[state.chapter - 1]
		v.add_child(_button("Tiếp tục  ·  Chương " + chap[0], _continue, true))
	v.add_child(_button("Bắt đầu câu chuyện", _new_game, not _loaded))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.add_child(_button("Cài đặt", _settings))
	row.add_child(_button("Hồ sơ · %d/3" % seen_endings.size(), _collection))
	v.add_child(row)
	v.add_child(_button("Về câu chuyện này", _credits))
	v.add_child(_label("TAI NGHE ĐƯỢC KHUYÊN DÙNG  ·  TỰ ĐỘNG LƯU", 16, DIM))
	if state.load_error != "" and not _loaded:
		_sheet("Không đọc được tiến độ", state.load_error + "\nBản dự phòng cũng không sử dụng được. Các tệp cũ được giữ nguyên; bạn có thể bắt đầu một hành trình mới.")
		_add_action("Đã hiểu", _close_sheet)

func _new_game() -> void:
	if _loaded:
		_sheet("Bắt đầu lại?", "Tiến độ Người ở lại hiện tại sẽ được thay bằng câu chuyện mới. Các kết cục đã tìm thấy vẫn được giữ trong hồ sơ.")
		_add_action("Bắt đầu lại", _start_fresh, true)
		_add_action("Giữ tiến độ hiện tại", _close_sheet)
	else: _start_fresh()

func _start_fresh() -> void:
	# Keep damaged files available for recovery before a deliberate new campaign.
	if state.load_error != "" and FileAccess.file_exists(state.save_path):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(state.save_path), ProjectSettings.globalize_path(state.save_path + ".damaged"))
	state.fresh()
	state.flags.controls_v2 = true
	state.commit()
	_loaded = true
	_build_game()
	_chapter_card(1, true)

func _continue() -> void:
	_build_game()
	if state.ending != "": _ending_screen(state.ending)
	elif state.recovered:
		_sheet("Đã khôi phục tiến độ", "Bản lưu chính bị gián đoạn. Game đã khôi phục bản dự phòng gần nhất.")
		_add_action("Tiếp tục", _close_sheet)
		state.recovered = false
	elif not state.has("controls_v2"):
		_controls_guide()

func _build_game() -> void:
	mode = "play"
	_clear_screen()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", int(UiKit.insets(get_viewport()).x) + 8)
	margin.add_theme_constant_override("margin_bottom", int(UiKit.insets(get_viewport()).y) + 8)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	screen.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var heading := VBoxContainer.new()
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	title_label = _label("", 17, GOLD)
	heading.add_child(title_label)
	room_label = _label("", 31)
	room_label.add_theme_font_override("font", BOLD)
	heading.add_child(room_label)
	var menu_button := _button("Ⅱ", _pause)
	menu_button.custom_minimum_size = Vector2(66, 66)
	menu_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	menu_button.tooltip_text = "Tạm dừng / Cài đặt"
	header.add_child(menu_button)
	subtitle_label = _label("", 19, DIM)
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	subtitle_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	column.add_child(subtitle_label)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.outlined(INK, Color("4d5547"), 3, 2))
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.custom_minimum_size.y = 320
	column.add_child(frame)
	var aspect := AspectRatioContainer.new()
	aspect.ratio = 1.0
	aspect.stretch_mode = AspectRatioContainer.STRETCH_FIT
	frame.add_child(aspect)
	art = CaseArt.new()
	art.state = state
	art.picked.connect(_inspect)
	art.keyboard_focus_changed.connect(func(title: String) -> void:
		if title == "": _refresh()
		else: status_label.text = title + " · Enter để xem gần")
	aspect.add_child(art)
	var use_row := HBoxContainer.new()
	use_row.add_theme_constant_override("separation", 10)
	column.add_child(use_row)
	status_label = _label("", 20, GOLD)
	status_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	status_label.custom_minimum_size.y = 52
	use_row.add_child(status_label)
	cancel_item = _button("Cất đồ", _put_away)
	cancel_item.custom_minimum_size = Vector2(104, 56)
	cancel_item.add_theme_font_size_override("font_size", 18)
	cancel_item.autowrap_mode = TextServer.AUTOWRAP_OFF
	cancel_item.size_flags_horizontal = Control.SIZE_SHRINK_END
	use_row.add_child(cancel_item)
	var inv_header := HBoxContainer.new()
	inv_header.add_child(_label("TÚI ĐỒ", 16, DIM))
	var lens := _button("Cách dùng đồ", _controls_guide)
	lens.custom_minimum_size.y = 46
	lens.add_theme_font_size_override("font_size", 18)
	inv_header.add_child(lens)
	column.add_child(inv_header)
	var inv_scroll := ScrollContainer.new()
	inv_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	inv_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inv_scroll.custom_minimum_size.y = 148
	column.add_child(inv_scroll)
	inventory_row = HBoxContainer.new()
	inventory_row.add_theme_constant_override("separation", 9)
	inv_scroll.add_child(inventory_row)
	var toolbar := HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 8)
	column.add_child(toolbar)
	for entry: Array in [["Địa điểm", _map], ["Sổ tay", _journal], ["Gợi ý", _hint]]:
		toolbar.add_child(_button(entry[0], entry[1]))
	progress_label = _label("", 15, DIM)
	progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(progress_label)
	_refresh()
	# Explicit routes in addition to scene picking support keyboard and screen magnification.
	art.focus_mode = Control.FOCUS_ALL
	art.grab_focus()

func _refresh() -> void:
	if mode != "play" or not is_instance_valid(room_label): return
	var room: Dictionary = CaseData.ROOMS[state.room]
	var ch: Array = CaseData.CHAPTERS[state.chapter - 1]
	title_label.text = "CHƯƠNG %s  /  %s" % [ch[0], ch[2]]
	room_label.text = room.name
	subtitle_label.text = room.subtitle
	art.scene_id = state.room
	art.queue_redraw()
	if state.selected != "": status_label.text = "%s\nChạm nơi muốn dùng trong cảnh." % CaseData.ITEMS[state.selected][0]
	else: status_label.text = "Quan sát tranh và chạm đồ vật để xem gần." if not state.has("drawer_open") else state.goal()
	cancel_item.visible = state.selected != ""
	progress_label.text = "BẰNG CHỨNG %d/3   ·   %s   ·   %d PHÚT" % [state.evidence.size(), "ĐÃ LƯU" if state.last_save_ok else "CHƯA LƯU ĐƯỢC", int(state.elapsed / 60)]
	for child: Node in inventory_row.get_children():
		inventory_row.remove_child(child)
		child.queue_free()
	if state.inventory.is_empty():
		var empty := _label("Chưa có vật phẩm. Hãy nhìn quanh căn phòng.", 21, DIM)
		empty.autowrap_mode = TextServer.AUTOWRAP_OFF
		empty.custom_minimum_size = Vector2(600, 80)
		empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		inventory_row.add_child(empty)
	for id: String in state.inventory:
		var item: Array = CaseData.ITEMS[id]
		var b := _button(str(item[0]), func() -> void: _select_item(id), state.selected == id)
		b.custom_minimum_size = Vector2(156, 132)
		for color_name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(color_name, Color.TRANSPARENT)
		b.tooltip_text = item[2]
		inventory_row.add_child(b)
		var inset := MarginContainer.new()
		inset.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		for side: String in ["left", "right", "top", "bottom"]: inset.add_theme_constant_override("margin_" + side, 8)
		inset.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(inset)
		var tile := VBoxContainer.new()
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inset.add_child(tile)
		var picture := TextureRect.new()
		picture.texture = CaseItems.texture(id)
		picture.modulate = Color(0.80, 0.84, 0.77)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size.y = 74
		picture.size_flags_vertical = SIZE_EXPAND_FILL
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(picture)
		var caption := _label(item[0], 18, PAPER)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tile.add_child(caption)

func _select_item(id: String) -> void:
	if not state.inventory.has(id): return
	_detail_layout(CaseData.ITEMS[id][0], CaseItems.DETAILS[id])
	interaction.target_texture = CaseItems.texture(id)
	_add_action(CaseItems.ACTIONS[id], func() -> void: _hold_item(id), true)
	_add_action("Quan sát kỹ · Gợi ý vật phẩm", func() -> void: _item_hint(id, 0))
	_add_action("Cất vào túi", _put_away)

func _item_picture(id: String, height: float = 190) -> void:
	var picture := TextureRect.new()
	picture.texture = CaseItems.texture(id)
	picture.modulate = Color(0.86, 0.88, 0.81)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size.y = height
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet_body.add_child(picture)
	sheet_body.move_child(picture, 0)

func _hold_item(id: String) -> void:
	state.selected = id
	_close_sheet()
	_refresh()

func _put_away() -> void:
	state.selected = ""
	_close_sheet()
	_refresh()

func _item_hint(id: String, level: int) -> void:
	_detail_layout("Quan sát · " + str(CaseData.ITEMS[id][0]), CaseItems.hint(id, state, level))
	interaction.target_texture = CaseItems.texture(id)
	if level < 2: _add_action("Gợi ý rõ hơn · %d/3" % (level + 2), func() -> void: _item_hint(id, level + 1))
	_add_action("Trở lại vật phẩm", func() -> void: _select_item(id), true)

func _controls_guide() -> void:
	_sheet("Quan sát và sử dụng", "Chạm đồ vật trong tranh để xem gần. Chọn một món trong túi rồi chạm nơi muốn dùng.\n\nNếu phù hợp, nhân vật tự thực hiện hành động qua hoạt cảnh. Bạn không cần kéo, xoay hay lau bằng tay. Mã khóa và thứ tự câu đố vẫn do bạn tìm và giải.", true, "paper")
	_add_action("Thử dùng chìa khóa", _practice, true)
	_add_action("Trở lại cảnh", func() -> void: state.flags.controls_v2 = true; state.commit(); _close_sheet())

func _practice() -> void:
	_launch_interaction("key", "key", "Thử dùng chìa khóa", func() -> void:
		_sheet("Khóa đã mở", "Chọn đúng vật phẩm và vị trí, hoạt cảnh sẽ tự chạy. Bài tập không thay đổi tiến độ.", true, "paper")
		_add_action("Trở lại cách chơi", _controls_guide, true))

func _inspect(id: String) -> void:
	if is_instance_valid(modal): return
	var obj := CaseData.object_by_id(state.room, id)
	if obj.is_empty(): return
	if state.selected != "":
		if obj.get("use", "") == state.selected and not state.has(str(obj.get("flag", ""))):
			_launch_interaction(state.selected, CaseInteraction.mode_for(state.selected), obj.name, func() -> void: _apply_inspection(id), id)
		else:
			_object_detail(obj, "Vật này chưa dùng được ở đây.")
		return
	if obj.has("take") and not state.has("taken_" + id):
		_launch_interaction(obj.take, "lift" if id == "pillow" else "collect", obj.name, func() -> void: _apply_inspection(id), id, false)
		return
	_apply_inspection(id)

func _detail_layout(title: String, caption: String = "") -> void:
	_close_sheet()
	_sheet_closable = true
	_sheet_actions = 0
	_modal_focus = get_viewport().gui_get_focus_owner()
	modal = Control.new()
	modal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	modal.z_index = 20
	add_child(modal)
	var shade := ColorRect.new()
	shade.color = Color("091315")
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	modal.add_child(shade)
	var margins := MarginContainer.new()
	margins.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side: String in ["left", "right"]: margins.add_theme_constant_override("margin_" + side, 24)
	margins.add_theme_constant_override("margin_top", int(UiKit.insets(get_viewport()).x) + 18)
	margins.add_theme_constant_override("margin_bottom", int(UiKit.insets(get_viewport()).y) + 18)
	modal.add_child(margins)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margins.add_child(column)
	var top := HBoxContainer.new()
	column.add_child(top)
	var back := _button("‹", _request_close)
	back.custom_minimum_size = Vector2(64, 64)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.tooltip_text = "Trở lại cảnh"
	top.add_child(back)
	var heading := _label(title, 28, GOLD)
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(heading)
	interaction = CaseInteraction.new()
	interaction.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(interaction)
	sheet_body = VBoxContainer.new()
	sheet_body.add_theme_constant_override("separation", 12)
	column.add_child(sheet_body)
	detail_caption = _label(caption, 23, PAPER)
	sheet_body.add_child(detail_caption)
	back.grab_focus()
	call_deferred("_trap_focus")

func _detail_inventory(obj: Dictionary) -> void:
	if state.inventory.is_empty(): return
	var scroll := ScrollContainer.new()
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = 116
	sheet_body.add_child(scroll)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	scroll.add_child(row)
	for id: String in state.inventory:
		var button := _button(str(CaseData.ITEMS[id][0]), func() -> void:
			state.selected = "" if state.selected == id else id
			detail_caption.text = "Chạm đồ vật để dùng " + str(CaseData.ITEMS[id][0]).to_lower() + "." if state.selected != "" else str(obj.get("text", ""))
			for node: Node in row.get_children(): node.modulate = Color.WHITE if node.get_meta("item") == state.selected else Color(0.7, 0.75, 0.70)
			_refresh(), state.selected == id)
		button.set_meta("item", id)
		button.custom_minimum_size = Vector2(106, 108)
		button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		button.add_theme_font_size_override("font_size", 15)
		button.icon = CaseItems.texture(id)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 48)
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.modulate = Color.WHITE if state.selected == id else Color(0.7, 0.75, 0.70)
		row.add_child(button)

func _object_detail(obj: Dictionary, caption: String) -> void:
	_detail_layout(obj.name, caption)
	detail_object = obj.id
	interaction.target_texture = art.object_texture(obj)
	interaction.contact_uv = art.contact_point(obj)
	interaction.revealed_text = "17 / 08" if obj.id == "mirror" and state.has("mirror_clean") else ""
	interaction.burning = (obj.id == "lamp" and state.has("lit")) or (obj.id == "fire_place" and state.has("offer_fire"))
	interaction.activated.connect(func() -> void:
		if state.selected == "": return
		if obj.get("use", "") == state.selected and not state.has(str(obj.get("flag", ""))):
			_launch_interaction(state.selected, CaseInteraction.mode_for(state.selected), obj.name, func() -> void: _apply_inspection(obj.id), obj.id)
		else:
			detail_caption.text = "Vật này chưa dùng được ở đây."
			sound.play("error"))
	_detail_inventory(obj)
	call_deferred("_trap_focus")

func _launch_interaction(item: String, animation_mode: String, title: String, finished: Callable, target_id: String = "", autoplay: bool = true) -> void:
	_detail_layout(title)
	active_interaction = item
	interaction.item_id = item
	interaction.mode = animation_mode
	interaction.flow_changed.connect(sound.water_flow)
	interaction.cue_requested.connect(sound.play)
	var matching := CaseData.object_by_id(state.room, target_id) if target_id != "" else {}
	if not matching.is_empty():
		interaction.target_texture = art.object_texture(matching, true)
		interaction.contact_uv = art.contact_point(matching)
	else:
		interaction.target_texture = CaseItems.texture("padlock")
		interaction.contact_uv = Vector2(0.51, 0.77)
	interaction.completed.connect(func() -> void:
		_close_sheet()
		finished.call())
	if autoplay:
		detail_caption.text = ""
		interaction.call_deferred("start")
	else:
		detail_caption.text = ""
		interaction.activated.connect(func() -> void:
			detail_caption.text = ""
			interaction.start())
		var pickup := _add_action("Nhấc gối" if animation_mode == "lift" else "Nhặt " + str(CaseData.ITEMS[item][0]), func() -> void:
			detail_caption.text = ""
			interaction.start(), true)
		interaction.activated.connect(func() -> void: pickup.hide())
		pickup.pressed.connect(pickup.hide)

func _apply_inspection(id: String) -> void:
	var result := state.inspect(id)
	var obj := CaseData.object_by_id(state.room, id)
	_refresh()
	if result.kind == "puzzle":
		_puzzle(result.puzzle)
		return
	if result.kind == "final":
		_final_choice()
		return
	sound.play("giay" if result.kind != "success" else "dat")
	_object_detail(obj, result.text)
	if id == "notice":
		interaction.hide()
		var clue_art := CaseClueArt.new()
		clue_art.size_flags_vertical = Control.SIZE_EXPAND_FILL
		interaction.get_parent().add_child(clue_art)
		interaction.get_parent().move_child(clue_art, 1)
	var acquired: String = str(obj.get("take", obj.get("reward", "")))
	if acquired != "" and state.inventory.has(acquired):
		_add_action("Xem " + str(CaseData.ITEMS[acquired][0]), func() -> void: _select_item(acquired))
	if result.get("new_chapter", false):
		_add_action("Bước tiếp · Chương " + str(CaseData.CHAPTERS[state.chapter - 1][0]), func() -> void:
			if result.has("destination"): state.travel(result.destination)
			_chapter_card(state.chapter), true)
	elif result.has("destination"):
		_add_action("Đi tới " + str(CaseData.ROOMS[result.destination].name), func() -> void: _travel(result.destination), true)

func _preview_object(obj: Dictionary, height: float = 220) -> void:
	var texture := art.object_texture(obj)
	if texture == null: return
	var image := TextureRect.new()
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size.y = height
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet_body.add_child(image)
	sheet_body.move_child(image, 0)

func _preview(kind: String, height: float = 220) -> void:
	var key: String = {"lantern": "lamp", "altar": "bowl"}.get(kind, kind)
	if not CaseArt.regions.has(key): return
	var texture := AtlasTexture.new()
	texture.atlas = art.props
	texture.region = CaseArt.regions[key]
	var image := TextureRect.new()
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size.y = height
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.modulate = Color(0.83, 0.87, 0.83)
	sheet_body.add_child(image)
	sheet_body.move_child(image, 0)

func _travel(destination: String) -> void:
	if not state.travel(destination): return
	_close_sheet()
	sound.play("buoc_0")
	_refresh()
	if not Settings.reduce_motion:
		if _transition and _transition.is_valid(): _transition.kill()
		art.modulate.a = 0.15
		_transition = create_tween()
		_transition.tween_property(art, "modulate:a", 1.0, 0.45)

func _chapter_card(number: int, first: bool = false) -> void:
	var ch: Array = CaseData.CHAPTERS[number - 1]
	_sheet("CHƯƠNG " + ch[0], "", true, "story")
	sheet_body.add_child(_label(ch[1], 35, GOLD))
	sheet_body.add_child(_label(ch[3], 27, PAPER))
	if first:
		sheet_body.add_child(_label("CÁCH CHƠI", 18, GOLD))
		sheet_body.add_child(_label("Quan sát tranh và chạm đồ vật để xem gần. Chọn vật phẩm trong túi rồi chạm nơi muốn dùng. Nhân vật tự thực hiện hành động qua hoạt cảnh. Mã khóa và thứ tự câu đố do bạn tự tìm và giải. Game tự lưu khi hành động hoàn tất.", 23, DIM))
	_add_action("Bước vào đêm", _close_sheet, true)

func _sheet(title: String, body: String, closable: bool = true, kind: String = "paper") -> void:
	_close_sheet()
	_sheet_closable = closable
	_sheet_actions = 0
	modal = Control.new()
	modal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	modal.z_index = 20
	add_child(modal)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.03, 0.78)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	modal.add_child(shade)
	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 30)
	outer.add_theme_constant_override("margin_right", 30)
	outer.add_theme_constant_override("margin_top", int(UiKit.insets(get_viewport()).x) + 26)
	outer.add_theme_constant_override("margin_bottom", int(UiKit.insets(get_viewport()).y) + 26)
	modal.add_child(outer)
	var panel := CaseSheetFrame.new()
	panel.kind = kind
	outer.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 20)
	panel.add_child(layout)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	layout.add_child(top)
	var cap := _label(title, 30, GOLD)
	cap.add_theme_font_override("font", preload("res://assets/fonts/PatrickHand-Regular.ttf"))
	cap.add_theme_font_size_override("font_size", 35)
	top.add_child(cap)
	var close := _button("×", _request_close)
	close.custom_minimum_size = Vector2(64, 64)
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	close.tooltip_text = "Đóng · Esc"
	top.add_child(close)
	close.visible = closable
	var rule := ColorRect.new()
	rule.color = GOLD.darkened(0.6)
	rule.custom_minimum_size.y = 1
	layout.add_child(rule)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)
	sheet_body = VBoxContainer.new()
	sheet_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sheet_body.add_theme_constant_override("separation", 20)
	scroll.add_child(sheet_body)
	if body != "": sheet_body.add_child(_label(body, Settings.font_size, PAPER))
	_modal_focus = get_viewport().gui_get_focus_owner()
	if closable: close.grab_focus()
	call_deferred("_trap_focus")

func _trap_focus() -> void:
	if not is_instance_valid(modal): return
	var controls: Array[Control] = []
	for node: Node in modal.find_children("*", "Control", true, false):
		var control := node as Control
		if not control.is_visible_in_tree() or control.focus_mode != Control.FOCUS_ALL: continue
		if control is BaseButton and control.disabled: continue
		controls.append(control)
	for i in controls.size():
		var previous := controls[(i - 1 + controls.size()) % controls.size()]
		var next := controls[(i + 1) % controls.size()]
		var control := controls[i]
		control.focus_previous = control.get_path_to(previous)
		control.focus_next = control.get_path_to(next)
		control.focus_neighbor_top = control.get_path_to(previous)
		control.focus_neighbor_bottom = control.get_path_to(next)
		control.focus_neighbor_left = control.get_path_to(previous)
		control.focus_neighbor_right = control.get_path_to(next)

func _add_action(value: String, callback: Callable, primary: bool = false) -> Button:
	var b := _button(value, callback, primary)
	sheet_body.add_child(b)
	if _sheet_actions == 0 and not _sheet_closable: b.grab_focus()
	_sheet_actions += 1
	return b

func _request_close() -> void:
	if _sheet_closable: _close_sheet()

func _close_sheet() -> void:
	if is_instance_valid(sound): sound.water_flow(false)
	active_puzzle = ""
	active_interaction = ""
	interaction = null
	if is_instance_valid(modal):
		remove_child(modal)
		modal.queue_free()
	modal = null
	if is_instance_valid(_modal_focus): _modal_focus.grab_focus()

func _map() -> void:
	_sheet("Địa điểm", "")
	sheet_body.add_child(_label("Chọn nơi muốn tới. Các địa điểm đã mở luôn có thể quay lại.", 23, DIM))
	for id: String in CaseData.ROOMS:
		var room: Dictionary = CaseData.ROOMS[id]
		if state.unlocked.has(id):
			_add_action(("●  " if state.room == id else "↗  ") + str(room.name), func() -> void: _travel(id), state.room == id)
		else:
			var locked := _add_action("—  " + str(room.name) + " · Chưa mở", func() -> void: pass)
			locked.disabled = true
	_add_action("Trở lại", _close_sheet)

func _journal() -> void:
	_sheet("Sổ tay của An", "BẰNG CHỨNG: %d / 3\nMỗi bằng chứng giúp đưa sự thật của Mai ra khỏi khu trọ." % state.evidence.size())
	for i in range(state.notes.size() - 1, -1, -1):
		var note: Array = CaseData.CLUES[state.notes[i]]
		sheet_body.add_child(_label(note[0], 25, GOLD))
		sheet_body.add_child(_label(note[1], Settings.font_size, PAPER))
	_add_action("Trở lại cảnh", _close_sheet)

func _hint() -> void:
	var steps := state.objective()
	if hint_signature != steps[0]:
		hint_signature = steps[0]
		hint_level = 0
	state.hints += 1
	state.save_game()
	_show_hint()

func _show_hint() -> void:
	var steps := state.objective()
	_sheet("Một lời nhắc · %d/3" % (hint_level + 1), steps[hint_level])
	if hint_level < 2: _add_action("Gợi ý rõ hơn", func() -> void: hint_level += 1; _show_hint())
	_add_action("Mở sổ tay", _journal)
	_add_action("Trở lại cảnh", _close_sheet, true)

func _puzzle(id: String) -> void:
	var p: Dictionary = CaseData.PUZZLES[id]
	_sheet(p.title, p.prompt, true, "puzzle")
	for obj: Dictionary in CaseData.ROOMS[state.room].objects:
		if obj.get("puzzle", "") == id: _preview_object(obj, 132); break
	active_puzzle = id
	puzzle_input = []
	fragment_selected = -1
	fragment_buttons.clear()
	puzzle_progress = _label("", 31, GOLD)
	puzzle_progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sheet_body.add_child(puzzle_progress)
	if p.type == "digits":
		digit_input = LineEdit.new()
		digit_input.max_length = 4
		digit_input.placeholder_text = "— — — —"
		digit_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
		digit_input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
		digit_input.add_theme_font_size_override("font_size", 42)
		digit_input.custom_minimum_size.y = 86
		sheet_body.add_child(digit_input)
		digit_input.text_submitted.connect(func(_text: String) -> void: _check_puzzle())
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 9)
		sheet_body.add_child(grid)
		for d: String in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Xóa", "0", "⌫"]:
			var b := _button(d, func() -> void:
				if d == "Xóa": digit_input.text = ""
				elif d == "⌫": digit_input.text = digit_input.text.left(-1)
				elif digit_input.text.length() < 4: digit_input.text += d)
			b.custom_minimum_size.y = 70
			grid.add_child(b)
	elif p.type == "fragments":
		for value: String in p.choices: puzzle_input.append(value)
		for i in puzzle_input.size():
			var b := _button("", func() -> void: _swap_fragment(i))
			b.custom_minimum_size.y = 97
			for state_name: String in ["normal", "hover", "pressed", "focus"]:
				var paper := UiKit.outlined(Color("cbbb96") if state_name == "normal" else Color("e0cea4"), Color("7e6343"), 1, 18)
				paper.shadow_color = Color(0, 0, 0, 0.22)
				paper.shadow_size = 3
				b.add_theme_stylebox_override(state_name, paper)
			for state_name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(state_name, Color("31392f"))
			b.add_theme_font_override("font", preload("res://assets/fonts/PatrickHand-Regular.ttf"))
			b.add_theme_font_size_override("font_size", 30)
			sheet_body.add_child(b)
			fragment_buttons.append(b)
		_update_fragments()
	else:
		var choices := GridContainer.new()
		choices.columns = 2
		choices.add_theme_constant_override("h_separation", 12)
		choices.add_theme_constant_override("v_separation", 12)
		sheet_body.add_child(choices)
		for value: String in p.choices:
			var b := _button(value, func() -> void:
				if puzzle_input.size() >= str(p.answer).split("|").size(): return
				if p.type == "order" and puzzle_input.has(value): return
				puzzle_input.append(value)
				puzzle_progress.text = " → ".join(puzzle_input)
				if id == "bells": sound.play("bell", 0.76 + int(value) * 0.13)
				else: sound.play("dat"))
			b.custom_minimum_size.y = 98
			var icon: String = {"Trăng": "moon", "Núi": "mountain", "Sông": "river", "Sao": "star", "Nước": "water", "Gạo": "rice", "Lửa": "fire", "Gọi tên": "name", "Gỡ chỉ": "thread", "Tắt đèn": "match"}.get(value, "bell" if id == "bells" else "")
			if icon != "": b.icon = CaseIcons.texture(icon)
			if id == "bells":
				b.add_theme_font_size_override("font_size", 35)
				b.add_theme_stylebox_override("normal", UiKit.outlined(Color("423c2d"), Color("a18853"), 36, 15))
				b.add_theme_stylebox_override("pressed", UiKit.outlined(Color("736044"), GOLD, 36, 15))
			choices.add_child(b)
	puzzle_feedback = _label("Bạn có thể thử lại. Không mất vật phẩm khi trả lời sai.", 22, DIM)
	sheet_body.add_child(puzzle_feedback)
	_add_action("Kiểm tra", _check_puzzle, true)
	_add_action("Làm lại thao tác", func() -> void: _puzzle(id))
	if p.get("clue", "") != "":
		_add_action("Xem manh mối đã ghi", func() -> void:
			var clue_id: String = p.clue
			_sheet("Manh mối", CaseData.CLUES[clue_id][1] if state.notes.has(clue_id) else "Bạn chưa ghi được manh mối này. Hãy khám xét kỹ đồ vật và đọc những mẩu giấy xung quanh.")
			_add_action("Quay lại câu đố", func() -> void: _puzzle(id), true))
	_add_action("Để sau", _close_sheet)

func _swap_fragment(index: int) -> void:
	if fragment_selected < 0:
		fragment_selected = index
	else:
		var temp := puzzle_input[fragment_selected]
		puzzle_input[fragment_selected] = puzzle_input[index]
		puzzle_input[index] = temp
		fragment_selected = -1
	_update_fragments()

func _update_fragments() -> void:
	for i in fragment_buttons.size():
		fragment_buttons[i].text = ("◆ " if i == fragment_selected else "%d  " % (i + 1)) + puzzle_input[i]
		fragment_buttons[i].modulate = GOLD if i == fragment_selected else Color.WHITE

func _check_puzzle() -> void:
	if active_puzzle == "": return
	var id := active_puzzle
	var p: Dictionary = CaseData.PUZZLES[id]
	var answer := digit_input.text.strip_edges() if p.type == "digits" else "|".join(puzzle_input)
	if state.solve(id, answer):
		sound.play("bell" if id in ["letter", "meal", "release"] else "unlock")
		var body: String = p.done
		if p.has("reward"): body += "\n\nĐã nhận: " + str(CaseData.ITEMS[p.reward][0])
		if p.has("evidence"): body += "\n\nĐã giữ bằng chứng (%d/3)." % state.evidence.size()
		_sheet("Một điều đã sáng tỏ", body)
		_add_action("Tiếp tục khám phá", _close_sheet, true)
	else:
		sound.play("error")
		puzzle_feedback.text = {"tin": "Khóa chưa bật. Dòng chữ trên gương nhắc một ngày, không phải giờ điện thoại.", "chest": "Các hình chưa nối được thành câu đồng dao. Hãy đọc lại thứ tự hình dưới đèn.", "bells": "Bốn tiếng chưa thành lời đáp. Hãy đếm chim từng tổ từ trái sang phải.", "meal": "Ngọn lửa vẫn nghiêng về cánh cửa cũ. Hãy nhớ lời Mai dặn trên mâm.", "cabinet": "Cạch. Khóa đang hỏi năm sinh của người giữ chìa.", "letter": "Các câu chưa liền mạch. Dấu ba chấm nối hai nửa của một lời dặn.", "release": "Sợi chỉ chưa rời. Hãy giữ đúng thứ tự trong lá thư."}.get(id, "Chưa khớp. Hãy đọc lại manh mối.")
		puzzle_feedback.add_theme_color_override("font_color", Color("e3ae94"))
		if p.type in ["order", "sequence"]:
			puzzle_input.clear()
			puzzle_progress.text = "—"

func _final_choice() -> void:
	_sheet("Em còn nhớ chị là ai?", "Mai đứng bên ranh giới bình minh. Bạn đang giữ %d/3 bằng chứng.\n\nBạn có thể quay lại tìm những điều còn thiếu trước khi trả lời. Lựa chọn này quyết định thứ được mang ra khỏi đêm nay." % state.evidence.size())
	_add_action("Gọi chị bằng tên · Mang sự thật ra ngoài", func() -> void: _finish("name"), true)
	if state.evidence.size() == 3:
		_add_action("Chỉ đón chị về · Giữ hồ sơ cho riêng mình", func() -> void: _finish("private"))
	_add_action("Đốt hồ sơ · Để chuyện này biến mất", func() -> void:
		_sheet("Một lần quên nữa?", "Đốt hồ sơ sẽ khiến câu chuyện của Mai không còn bằng chứng. Bạn vẫn muốn đưa ngọn lửa tới những trang giấy?")
		_add_action("Đốt hồ sơ", func() -> void: _finish("burn"))
		_add_action("Giữ lại · Quay về lựa chọn", _final_choice, true))
	_add_action("Chưa vội · Khám phá tiếp", _close_sheet)

func _finish(choice: String) -> void:
	var id := state.finish(choice)
	if id == "": return
	_remember_ending(id)
	_ending_screen(id)

func _remember_ending(id: String) -> void:
	if seen_endings.has(id): return
	seen_endings.append(id)
	var file := FileAccess.open(collection_path + ".tmp", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(seen_endings))
		file.close()
		DirAccess.rename_absolute(ProjectSettings.globalize_path(collection_path + ".tmp"), ProjectSettings.globalize_path(collection_path))

func _ending_screen(id: String) -> void:
	var info: Array = CaseData.ENDINGS[id]
	_sheet("KẾT CỤC · " + str(seen_endings.size()) + "/3", "", false)
	sheet_body.add_child(_label(info[0], 36, GOLD))
	sheet_body.add_child(_label(info[1], Settings.font_size, PAPER))
	sheet_body.add_child(_label("Bằng chứng %d/3  ·  Thời gian %d phút\nCảm ơn bạn đã ở lại tới bình minh." % [state.evidence.size(), int(state.elapsed / 60)], 22, DIM))
	_add_action("Trở lại trước lựa chọn cuối", func() -> void: state.ending = ""; state.commit(); _close_sheet(), true)
	_add_action("Về màn hình chính", _menu)

func _pause() -> void:
	_sheet("Đêm tạm dừng", "Tiến độ đã được lưu. Bạn có thể tiếp tục bất cứ lúc nào.")
	state.save_game()
	_add_action("Tiếp tục", _close_sheet, true)
	_add_action("Cài đặt", _settings)
	_add_action("Cách chơi", func() -> void:
		_sheet("Cách chơi", "Chạm vật thể để khám xét. Chọn một vật phẩm rồi chạm mục tiêu để dùng. Chạm lại vật đang chọn để đọc mô tả và cất đi.\n\nĐịa điểm: đi lại giữa các phòng đã mở. Khi cảnh được chọn bằng Tab, dùng mũi tên và Enter để khám xét bằng bàn phím.\n\nSổ tay: đọc lại manh mối và bằng chứng. Gợi ý: ba mức từ lời nhắc tới lời giải.\n\nTab: chuyển nút. Enter / Space: chọn. Esc / nút Quay lại: đóng bảng hoặc tạm dừng.\n\nThử sai không mất đồ. Bạn có thể tìm cả ba kết cục từ mốc lựa chọn cuối.")
		_add_action("Trở lại", _close_sheet))
	_add_action("Về màn hình chính", _menu)

func _settings() -> void:
	_sheet("Cài đặt", "Thay đổi được lưu ngay và áp dụng cho lần chơi sau.")
	for entry: Array in [["Nhạc nền", "music"], ["Tiếng động và mưa", "sound"]]:
		sheet_body.add_child(_label(entry[0], 24, GOLD))
		var slider := HSlider.new()
		slider.min_value = 0
		slider.max_value = 1
		slider.step = 0.05
		slider.value = Settings.get(entry[1])
		slider.custom_minimum_size.y = 60
		slider.value_changed.connect(func(value: float) -> void: Settings.set(entry[1], value); Settings.store())
		sheet_body.add_child(slider)
	var motion := CheckButton.new()
	motion.text = "Giảm chuyển động"
	motion.custom_minimum_size.y = 72
	motion.button_pressed = Settings.reduce_motion
	motion.toggled.connect(func(on: bool) -> void: Settings.reduce_motion = on; Settings.store())
	sheet_body.add_child(motion)
	var haptic := CheckButton.new()
	haptic.text = "Rung nhẹ khi mở khóa"
	haptic.custom_minimum_size.y = 72
	haptic.button_pressed = Settings.haptic
	haptic.toggled.connect(func(on: bool) -> void: Settings.haptic = on; Settings.store())
	sheet_body.add_child(haptic)
	sheet_body.add_child(_label("Cỡ chữ nội dung", 24, GOLD))
	var font_row := HBoxContainer.new()
	sheet_body.add_child(font_row)
	for size_px: int in [24, 28, 32]:
		font_row.add_child(_button(str(size_px) + (" ✓" if Settings.font_size == size_px else ""), func() -> void: Settings.font_size = size_px; Settings.store(); _settings()))
	_add_action("Xong", _close_sheet, true)

func _collection() -> void:
	_sheet("Những điều đã mang về", "Ba kết cục của cùng một đêm. Bạn có thể quay lại mốc cuối để khám phá các hướng còn lại.")
	for id: String in CaseData.ENDINGS:
		if seen_endings.has(id):
			_add_action(CaseData.ENDINGS[id][0], func() -> void:
				_sheet(CaseData.ENDINGS[id][0], CaseData.ENDINGS[id][1])
				_add_action("Trở lại hồ sơ", _collection))
		else: sheet_body.add_child(_label("— Một kết cục chưa được kể", 25, DIM))
	_add_action("Đóng hồ sơ", _close_sheet)

func _credits() -> void:
	_sheet("Người ở lại", "CĂN PHÒNG 10m²\nPhiên bản 1.2 · Một câu chuyện hoàn chỉnh\n\nPhiêu lưu kinh dị giải đố lấy bối cảnh một khu trọ Việt Nam. Nhân vật, địa danh, nghi thức và sự kiện trong game đều thuộc thế giới hư cấu của câu chuyện.\n\nThiết kế, lập trình và nội dung: bản làm lại cho dự án Căn phòng 10m².\nMinh họa cảnh và đạo cụ: tạo riêng bằng Imagegen. Nhạc nền và một phần hiệu ứng: tạo riêng bằng Sound. Tiếng động bổ sung và phông Be Vietnam Pro: thư viện sẵn có của dự án. Bộ biểu tượng và hiệu ứng tương tác được dựng trong Godot.\n\nGame có không khí kinh dị, nhắc tới mất tích và hỏa hoạn. Không có cảnh máu me hoặc ánh sáng nhấp nháy mạnh.\n\nChơi bằng chuột, cảm ứng hoặc bàn phím. Tiến độ được lưu riêng với phiên bản sinh hoạt cũ.")
	_add_action("Giấy phép thành phần", func() -> void:
		_sheet("Giấy phép", FileAccess.get_file_as_string("res://THIRD-PARTY-NOTICES.txt") + "\n\n" + FileAccess.get_file_as_string("res://assets/fonts/BeVietnamPro-OFL.txt"))
		_add_action("Trở lại", _credits))
	_add_action("Trở về", _close_sheet)

func _toast(value: String) -> void:
	if is_instance_valid(_toast_label): _toast_label.queue_free()
	_toast_label = _label(value, 21, GOLD)
	_toast_label.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_toast_label.offset_left = 28
	_toast_label.offset_right = -28
	_toast_label.offset_top = -310 - UiKit.insets(get_viewport()).y
	_toast_label.offset_bottom = -250 - UiKit.insets(get_viewport()).y
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.z_index = 50
	_toast_label.add_theme_stylebox_override("normal", UiKit.box(INK, 3, 8))
	add_child(_toast_label)
	_toast_time = 2.5

func _process(delta: float) -> void:
	if is_instance_valid(sound):
		sound.room = state.room
		sound.reading = is_instance_valid(modal)
		sound.menu = mode == "menu"
	if mode == "play" and not is_instance_valid(modal):
		state.elapsed += delta
		_knock_time += delta
		if _knock_time > 48:
			_knock_time = 0
			if state.chapter < 5: sound.play("knock")
	if _toast_time > 0:
		_toast_time -= delta
		if _toast_time <= 0 and is_instance_valid(_toast_label): _toast_label.queue_free()

func _resize() -> void:
	# Containers perform layout. The art scales in its own normalized coordinate system.
	if is_instance_valid(art): art.queue_redraw()

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel") and not e.is_echo():
		_handle_back()
		get_viewport().set_input_as_handled()

func _handle_back() -> void:
	# Android can emit both ui_cancel and WM_GO_BACK for one physical gesture.
	var now := Time.get_ticks_msec()
	if now - _last_back_msec < 220: return
	_last_back_msec = now
	if is_instance_valid(modal): _request_close()
	elif mode == "play": _pause()
	elif OS.has_feature("android"): _shutdown()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_handle_back()
	elif what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		if _loaded: state.save_game()
		if what == NOTIFICATION_WM_CLOSE_REQUEST: _shutdown()

func _shutdown() -> void:
	if _quitting: return
	_quitting = true
	if _loaded: state.save_game()
	if is_instance_valid(sound): sound.stop_all()
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()
