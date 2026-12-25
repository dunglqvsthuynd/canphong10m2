class_name UiKit
## Shared visual language: evening ink, lamplight, and a page of paper.

const CREAM := Color("f1e9d9")
const DIM := Color("a9bdbb")
const AMBER := Color("e6bf80")
const PANEL := Color("203941")
const INK := Color("293d40")
const PAPER := Color("f1e9d9")
const SAGE := Color("a5bcab")
const TOUCH := 80.0
const BOLD = preload("res://assets/fonts/BeVietnamPro-SemiBold.ttf")

static var _theme: Theme
static var _signature := ""

## Exactly three reading surfaces, selected by the story rather than a settings switch.
static func story_palette() -> Dictionary:
	match Atmosphere.tone():
		"vui": return {"panel": Color("30463f"), "edge": Color("62786a"), "accent": AMBER,
			"paper": PAPER, "ink": INK, "muted": Color("596a65"), "rule": Color("c9ccbe"),
			"choice": Color("e4e5d9"), "choice_hover": Color("d5dfd0"), "choice_down": Color("c6d5c3"), "choice_edge": Color("b7c3b5"), "disabled": Color("e6e3da"), "disabled_ink": Color("5b665c")}
		"kinh_di": return {"panel": Color("1a2b2e"), "edge": Color("637572"), "accent": Color("c9967e"),
			"paper": Color("192b30"), "ink": Color("e5e2d5"), "muted": Color("a9b9b1"), "rule": Color("526663"),
			"choice": Color("283d40"), "choice_hover": Color("3a5050"), "choice_down": Color("182d30"), "choice_edge": Color("657971"), "disabled": Color("253438"), "disabled_ink": Color("98a7a1")}
		_: return {"panel": Color("203540"), "edge": Color("546e80"), "accent": Color("aec8db"),
			"paper": Color("e1e7e7"), "ink": Color("30434f"), "muted": Color("506673"), "rule": Color("b6c5cd"),
			"choice": Color("d2dde0"), "choice_hover": Color("c3d3db"), "choice_down": Color("b6cbd4"), "choice_edge": Color("9aafb9"), "disabled": Color("d6dddf"), "disabled_ink": Color("4f626e")}

static func box(c: Color, radius: int = 12, pad: int = 20) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = c
	b.set_corner_radius_all(radius)
	b.set_content_margin_all(pad)
	b.corner_detail = 12
	return b

static func outlined(c: Color, border: Color, radius: int = 12, pad: int = 20) -> StyleBoxFlat:
	var b := box(c, radius, pad)
	b.border_color = border
	b.set_border_width_all(1)
	return b

static func theme() -> Theme:
	if _theme == null: _theme = Theme.new()
	var signature := Atmosphere.tone() + str(Settings.font_size)
	if signature == _signature: return _theme
	_signature = signature
	var palette := story_palette()
	var t := _theme
	t.default_font = load("res://assets/fonts/BeVietnamPro-Regular.ttf")
	t.default_font_size = Settings.font_size
	t.set_color("font_color", "Label", CREAM)
	t.set_constant("line_spacing", "Label", 8)
	var n := outlined((palette.panel as Color).lightened(0.045), palette.edge)
	var h := outlined((palette.panel as Color).lightened(0.13), palette.accent)
	var pr := outlined((palette.panel as Color).darkened(0.12), palette.accent)
	var d := outlined(palette.panel, (palette.edge as Color).darkened(0.25))
	var f := box(Color.TRANSPARENT, 12, 20)
	f.draw_center = false
	f.border_color = palette.accent
	f.set_border_width_all(3)
	for kind: Array in [["normal", n], ["hover", h], ["pressed", pr], ["disabled", d], ["focus", f]]:
		t.set_stylebox(kind[0], "Button", kind[1])
	for state: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(state, "Button", CREAM)
	t.set_color("font_disabled_color", "Button", Color("8ba09f"))
	t.set_stylebox("panel", "PanelContainer", panel_box())
	t.set_stylebox("scroll", "VScrollBar", box(Color("2b4248"), 3, 3))
	t.set_stylebox("grabber", "VScrollBar", box(Color("75958f"), 3, 3))
	t.set_stylebox("grabber_highlight", "VScrollBar", box(SAGE, 3, 3))
	t.set_stylebox("grabber_pressed", "VScrollBar", box(AMBER, 3, 3))
	return t

static func label(text: String, size: int = 0, color: Color = CREAM) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if size != 0: l.add_theme_font_size_override("font_size", maxi(18, Settings.font_size + size))
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func button(text: String, cb: Callable, enabled: bool = true) -> Button:
	var b := Button.new()
	b.text = text
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(0, TOUCH)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.disabled = not enabled
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.pressed.connect(cb)
	Motion.springy(b)
	return b

## Ngón tay xê dịch ít hơn mức này vẫn là bấm, không phải vuốt. (Mặc định 0 làm mất cú bấm.)
const DRAG_SLOP := 24

static func primary(b: Button) -> void:
	var accent: Color = story_palette().accent
	for q: Array in [["normal", accent], ["hover", accent.lightened(0.1)], ["pressed", accent.darkened(0.1)]]:
		b.add_theme_stylebox_override(q[0], box(q[1], 12, 18))
	for state: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, INK)
	b.add_theme_font_override("font", BOLD)

static func rule(color: Color = Color("486168")) -> HSeparator:
	var line := HSeparator.new()
	var style := StyleBoxLine.new()
	style.color = color
	style.thickness = 1
	line.add_theme_stylebox_override("separator", style)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line

static func panel_box() -> StyleBoxFlat:
	var palette := story_palette()
	var b := outlined(palette.panel, palette.edge, 24, 24)
	b.shadow_color = Color(0.02, 0.07, 0.09, 0.22)
	b.shadow_size = 12
	b.shadow_offset = Vector2(0, 5)
	return b

static func deck_height(vp: Viewport) -> float:
	return clampf(vp.get_visible_rect().size.y * 0.32, 444.0, 530.0)

static func insets(vp: Viewport) -> Vector2:
	if not OS.has_feature("mobile"): return Vector2(24, 20)
	var win := Vector2(DisplayServer.window_get_size())
	var safe := DisplayServer.get_display_safe_area()
	if win.y <= 0 or safe.size.y <= 0: return Vector2(24, 20)
	var k := vp.get_visible_rect().size.y / win.y
	return Vector2(maxf(24, safe.position.y * k + 12), maxf(20, (win.y - safe.end.y) * k + 12))
