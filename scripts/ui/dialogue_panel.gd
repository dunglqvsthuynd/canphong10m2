class_name DialoguePanel
extends Control
## A quiet reading surface. Long passages scroll without pushing choices offscreen.

signal answered(index: int)

var _panel: PanelContainer
var _who: Label
var _context: Label
var _text: Label
var _choices: VBoxContainer
var _hint: Label
var _scroll: ScrollContainer
var _body: VBoxContainer
var _rule: HSeparator
var _typing: Tween
var _ready_at: int = 0
var _submitted := false
var _revision := 0
var _dragged := false
var _pressed_at := Vector2.ZERO
var _portrait: CharacterPortrait
var _overflow := false

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	focus_mode = Control.FOCUS_ALL
	_panel = PanelContainer.new()
	_panel.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var paper := UiKit.outlined(UiKit.PAPER, Color("c9c4b4"), 22, 30)
	paper.border_width_top = 4
	paper.shadow_color = Color(0.02, 0.06, 0.08, 0.3)
	paper.shadow_size = 18
	_panel.add_theme_stylebox_override("panel", paper)
	_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	v.mouse_filter = Control.MOUSE_FILTER_PASS
	_panel.add_child(v)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	v.add_child(header)
	_portrait = CharacterPortrait.new()
	header.add_child(_portrait)
	_who = UiKit.label("", -2, UiKit.INK)
	_who.add_theme_font_override("font", UiKit.BOLD)
	_context = UiKit.label("", -8, Color("62736e"))
	_context.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_context.autowrap_mode = TextServer.AUTOWRAP_OFF
	_context.size_flags_horizontal = Control.SIZE_SHRINK_END
	header.add_child(_who)
	header.add_child(_context)
	_rule = UiKit.rule(Color("c9ccbe"))
	v.add_child(_rule)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.scroll_deadzone = UiKit.DRAG_SLOP
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.gui_input.connect(_gui_input)
	_scroll.scroll_started.connect(func() -> void: _dragged = true)
	_scroll.scroll_ended.connect(func() -> void:
		_ready_at = Time.get_ticks_msec() + 160)
	v.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 24)
	_body.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroll.add_child(_body)
	_text = UiKit.label("", 2, UiKit.INK)
	_text.add_theme_constant_override("line_spacing", 12)
	_text.custom_minimum_size.y = 116
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_body.add_child(_text)
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 10)
	_choices.mouse_filter = Control.MOUSE_FILTER_PASS
	_body.add_child(_choices)
	_hint = UiKit.label("", -8, Color("62736e"))
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(_hint)
	resized.connect(func() -> void: _fit(_revision))
	hide()

func show_node(node: Dictionary) -> int:
	_revision += 1
	_dragged = false
	_scroll.custom_minimum_size.y = 0
	_panel.custom_minimum_size.y = 0
	_submitted = false
	for c in _choices.get_children():
		_choices.remove_child(c)
		c.queue_free()
	var speaker: String = node.get("speaker", "")
	_who.text = speaker if speaker != "" else "Lời kể"
	_portrait.identity = CharacterArt.speaker_id(speaker)
	_portrait.visible = _portrait.identity != ""
	_portrait.speaking = true
	_skin(speaker)
	_context.text = "Buổi tối %d" % int(GameState.s.day) if speaker == "" else ("Tin nhắn" if node.get("pose", "") == "phone" else "Đang trò chuyện")
	_text.text = node.text
	_text.add_theme_font_size_override("font_size", Settings.font_size + 2)
	_who.add_theme_font_size_override("font_size", Settings.font_size - 2)
	for c: Dictionary in node.choices:
		_choices.add_child(_choice(c))
	var has_choices: bool = not node.choices.is_empty()
	_hint.text = "Chọn lời của An" if has_choices else "Chạm để đọc tiếp  ›"
	_choices.visible = has_choices
	_choices.modulate.a = 0.0
	_set_choices_live(false)
	var fresh := not visible
	show()
	grab_focus()
	_scroll.scroll_vertical = 0
	_ready_at = Time.get_ticks_msec() + 160
	_text.visible_ratio = 0.0
	if _typing: _typing.kill()
	_hint.text = "Chạm để hiện cả câu"
	if Settings.text_speed <= 0:
		_finish()
	else:
		_typing = create_tween()
		_typing.tween_property(_text, "visible_ratio", 1.0, node.text.length() / (Settings.text_speed * (0.75 if Atmosphere.tone() == "kinh_di" else 1.0)))
		_typing.finished.connect(_finish)
	_fit(_revision, fresh)
	return await answered

func _skin(speaker: String) -> void:
	UiKit.theme()
	var p := UiKit.story_palette()
	var paper := UiKit.outlined(p.paper, p.rule, 22, 30)
	paper.border_width_top = 3
	paper.border_color = p.accent if Atmosphere.tone() == "kinh_di" else p.rule
	paper.shadow_color = Color(0.02, 0.06, 0.08, 0.35)
	paper.shadow_size = 18
	_panel.add_theme_stylebox_override("panel", paper)
	_text.add_theme_color_override("font_color", p.ink)
	_context.add_theme_color_override("font_color", p.muted)
	_hint.add_theme_color_override("font_color", p.muted)
	var colors := {"Mẹ": Color("7b573c"), "Chị Linh": Color("426856"), "An": Color("416575")}
	_who.add_theme_color_override("font_color", colors.get(speaker, p.ink) if Atmosphere.tone() == "vui" else p.ink)
	var line := StyleBoxLine.new()
	line.color = p.rule
	line.thickness = 1
	_rule.add_theme_stylebox_override("separator", line)

func _choice(c: Dictionary) -> Button:
	var p := UiKit.story_palette()
	var b := UiKit.button(c.text, _answer.bind(int(c.index)), c.enabled)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", Settings.font_size - 2)
	var note: String = c.get("note", "")
	var focus := UiKit.box(Color.TRANSPARENT, 12, 20)
	focus.draw_center = false
	focus.set_border_width_all(3)
	focus.border_color = p.ink
	b.add_theme_stylebox_override("focus", focus)
	for q: Array in [["normal", p.choice, p.choice_edge], ["hover", p.choice_hover, p.muted], ["pressed", p.choice_down, p.muted], ["disabled", p.disabled, p.rule]]:
		var style := UiKit.outlined(q[1], q[2], 12, 20)
		if note != "": style.content_margin_bottom = 48
		b.add_theme_stylebox_override(q[0], style)
	for state: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, p.ink)
	b.add_theme_color_override("font_disabled_color", p.disabled_ink)
	if note != "":
		var l := UiKit.label(note, -9, p.muted)
		l.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
		l.offset_left = 20
		l.offset_right = -20
		l.offset_top = -38
		l.offset_bottom = -12
		b.add_child(l)
		b.custom_minimum_size.y = 110
	return b

func _fit(revision: int, fresh: bool = false) -> void:
	if not is_node_ready(): return
	for i in 2:
		if not is_inside_tree(): return
		await get_tree().process_frame
	if not is_inside_tree() or revision != _revision or not visible: return
	var ins := UiKit.insets(get_viewport())
	_panel.offset_left = 24
	_panel.offset_right = -24
	_panel.offset_bottom = -ins.y
	var max_h := minf(size.y - ins.x - ins.y - 110.0, size.y * 0.62)
	# Reserve stable space for the header/footer; only the story body scrolls.
	var chrome := _panel.get_combined_minimum_size().y - _scroll.custom_minimum_size.y
	_scroll.custom_minimum_size.y = minf(_body.get_combined_minimum_size().y, maxf(100.0, max_h - chrome))
	_overflow = _body.get_combined_minimum_size().y > _scroll.custom_minimum_size.y + 2.0
	if _text.visible_ratio >= 1.0: _reading_hint()
	var base := UiKit.deck_height(get_viewport()) if _choices.visible else 300.0
	_panel.custom_minimum_size.y = minf(base, max_h)
	_panel.size.y = 0
	_panel.offset_top = -ins.y - maxf(_panel.get_combined_minimum_size().y, _panel.custom_minimum_size.y)
	if fresh: Motion.rise(_panel)
	# Chữ xuống dòng xong mới biết cao thật; đo lại tới khi yên, kẻo cụt dòng cuối dù màn còn chỗ.
	for i in 3:
		await get_tree().process_frame
		if not is_inside_tree() or revision != _revision or not visible: return
		var need := minf(_body.get_combined_minimum_size().y, maxf(100.0, max_h - chrome))
		if absf(need - _scroll.custom_minimum_size.y) < 1.0: continue
		_scroll.custom_minimum_size.y = need
		_overflow = _body.get_combined_minimum_size().y > need + 2.0
		if _text.visible_ratio >= 1.0: _reading_hint()
		_panel.offset_top = -ins.y - maxf(_panel.get_combined_minimum_size().y, _panel.custom_minimum_size.y)

func _set_choices_live(on: bool) -> void:
	for b: Button in _choices.get_children():
		b.mouse_filter = Control.MOUSE_FILTER_PASS if on else Control.MOUSE_FILTER_IGNORE
		b.focus_mode = Control.FOCUS_ALL if on and not b.disabled else Control.FOCUS_NONE

func _finish() -> void:
	if _typing: _typing.kill()
	_text.visible_ratio = 1.0
	_portrait.speaking = false
	_reading_hint()
	_choices.modulate.a = 1.0
	_set_choices_live(true)
	# Keep reading at the start; Tab / arrows can move focus to the choices.

func _reading_hint() -> void:
	_hint.text = ("Vuốt để xem thêm lựa chọn" if _overflow else "Chọn lời của An") if _choices.visible else ("Vuốt để đọc hết câu" if _overflow else "Chạm để đọc tiếp  ›")

func _answer(i: int) -> void:
	if _submitted or not visible or _text.visible_ratio < 1.0 or Time.get_ticks_msec() < _ready_at: return
	_submitted = true
	_set_choices_live(false)
	answered.emit(i)

## Chạm vào khung. by_key: phím/tay cầm thì mới đưa tiêu điểm vào ô đầu; chạm tay mà làm vậy sẽ
## hủy cú bấm đang diễn ra trên ô khác và làm ô đầu trông như bị chọn sẵn.
func tap(by_key: bool = false) -> void:
	if _submitted or not visible or Time.get_ticks_msec() < _ready_at: return
	if _text.visible_ratio < 1.0:
		_finish()
		_ready_at = Time.get_ticks_msec() + 160
	elif not _choices.visible:
		_submitted = true
		answered.emit(-1)
	elif by_key and _choices.get_child_count() > 0:
		for b: Button in _choices.get_children():
			if not b.disabled:
				b.grab_focus()
				break

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		_dragged = false
		_pressed_at = e.global_position
	# Ngón tay luôn xê dịch vài điểm; chỉ coi là vuốt khi đã đi xa hơn ngưỡng cuộn.
	if e is InputEventMouseMotion and e.button_mask != 0 and e.global_position.distance_to(_pressed_at) > UiKit.DRAG_SLOP: _dragged = true
	if (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed) or (e.is_action_pressed("ui_accept") and not e.is_echo()):
		accept_event()
		if not _dragged or not e is InputEventMouseButton: tap(not e is InputEventMouseButton)
