class_name Sheet
extends Control
## Bảng trượt từ dưới lên, dùng cho mọi menu trong game.

signal closed

var closable: bool = true
var at_end: bool = false   ## mở ra ở cuối danh sách (tin nhắn mới nhất)
var _dim: ColorRect
var _panel: PanelContainer
var _scroll: ScrollContainer
var _title: Label
var _close: Button
var body: VBoxContainer
var _revision := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_dim = ColorRect.new()
	_dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_dim.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT and closable:
			close())
	add_child(_dim)
	_panel = PanelContainer.new()
	_panel.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 20)
	_panel.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	_title = UiKit.label("", 6, UiKit.CREAM)
	_title.add_theme_font_override("font", UiKit.BOLD)
	top.add_child(_title)
	_close = UiKit.button("Đóng", close)
	_close.size_flags_horizontal = Control.SIZE_SHRINK_END
	_close.autowrap_mode = TextServer.AUTOWRAP_OFF
	_close.custom_minimum_size = Vector2(120, 72)
	top.add_child(_close)
	v.add_child(UiKit.rule())
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.scroll_deadzone = UiKit.DRAG_SLOP
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	_scroll.add_child(body)
	resized.connect(func() -> void:
		if visible: _fit.call_deferred())
	hide()


func open(title: String, dim: float = 0.45, can_close: bool = true) -> void:
	_revision += 1
	_scroll.custom_minimum_size.y = 0
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	_title.text = title
	_title.add_theme_font_size_override("font_size", Settings.font_size + 6)
	_panel.add_theme_stylebox_override("panel", UiKit.panel_box())
	closable = can_close
	at_end = false
	_close.visible = can_close
	_dim.color = Color(0.025, 0.07, 0.09, dim)
	var b := UiKit.insets(get_viewport()).y
	_panel.offset_left = 24
	_panel.offset_right = -24
	_panel.offset_bottom = -b
	_panel.offset_top = -b
	_panel.custom_minimum_size.y = UiKit.deck_height(get_viewport())
	var fresh := not visible
	show()
	_fit.call_deferred(fresh)


## Gọi sau khi thêm nội dung: cao vừa nội dung, dài quá thì cuộn.
func _fit(fresh: bool = false) -> void:
	var revision := _revision
	if fresh and not Motion.off(): _panel.modulate.a = 0.0
	for i in 2:
		if not is_inside_tree(): return  # vừa đổi màn
		await get_tree().process_frame
		if not is_inside_tree(): return
		if not visible or revision != _revision:
			_panel.modulate.a = 1.0
			return
		_scroll.custom_minimum_size.y = minf(body.get_combined_minimum_size().y, size.y - UiKit.insets(get_viewport()).x - UiKit.insets(get_viewport()).y - 240.0)
	_panel.offset_top = _panel.offset_bottom - _panel.get_combined_minimum_size().y
	if fresh:
		_panel.modulate.a = 1.0
		Motion.rise(_panel)
	# Bảng đã có chuyển động mở; không nảy lại từng dòng khi đổi cài đặt/resize.
	focus_first()
	await get_tree().process_frame
	if not is_inside_tree(): return
	_scroll.scroll_vertical = 100000 if at_end else 0


func focus_first() -> void:
	for c in body.find_children("*", "Button", true, false):
		if not (c as Button).disabled:
			(c as Button).grab_focus(true)  # giữ cho phím dùng được, không vẽ viền như đã chọn sẵn
			return
	if _close.visible: _close.grab_focus(true)


func text(t: String, size_delta: int = 0, color: Color = UiKit.CREAM) -> Label:
	var l := UiKit.label(t, size_delta, color)
	body.add_child(l)
	return l


func option(t: String, cb: Callable, enabled: bool = true) -> Button:
	var b := UiKit.button(t, cb, enabled)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	body.add_child(b)
	return b


func close() -> void:
	if not visible: return
	hide()
	Motion.settle(_panel)
	closed.emit()
