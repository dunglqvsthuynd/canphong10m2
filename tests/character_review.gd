extends Control
## Render the complete cast at reading scale and in each story atmosphere.
const CAST := [["an_f", "An · nữ"], ["an_m", "An · nam"], ["linh", "Chị Linh"], ["mom", "Mẹ"], ["uncle", "Chú trông trọ"], ["granny", "Bà bán cây"], ["sau", "Bà Sáu"]]
var _out := ""
var _t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.enabled = false
	Settings.music = 0.0
	Settings.sound = 0.0
	var args := OS.get_cmdline_user_args()
	Settings.reduce_motion = args.size() < 2 or args[1] != "motion"
	_out = OS.get_cmdline_user_args()[0]
	for tone in Atmosphere.TONES:
		Atmosphere.forced = tone
		queue_redraw()
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(_out + "/cast-" + tone + ".png")
	print("CHARACTERS: all seven identities rendered in three story atmospheres")
	get_tree().quit()

func _process(delta: float) -> void:
	if Settings.reduce_motion: return
	_t += delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("203a3e"))
	var font := load("res://assets/fonts/BeVietnamPro-SemiBold.ttf") as Font
	draw_string(font, Vector2(32, 50), "Những người trong câu chuyện", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, UiKit.CREAM)
	for i in CAST.size():
		var x := 24 + (i % 2) * 340
		var y := 78 + (i / 2) * 285
		var rect := Rect2(x, y, 320, 265)
		draw_style_box(UiKit.box(Color("eee7d7"), 18, 0), rect)
		CharacterArt.person(self, Vector2(x + 160, y + 222), CAST[i][0], _t, i == 0)
		draw_rect(Rect2(x + 1, y + 226, 318, 38), Color("eee7d7"))
		draw_string(font, Vector2(x, y + 251), CAST[i][1], HORIZONTAL_ALIGNMENT_CENTER, 320, 22, UiKit.INK)
