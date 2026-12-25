extends Control
## Render and validate all animation states from the same sheet used in gameplay.
var bad := 0
const ROWS := [["walk", [0.0, 0.1, 0.2, 0.3]], ["walk", [0.4, 0.5, 0.6, 0.7]], ["sit", [0.0, 4.2, 4.7, 5.1]], ["loaf", [0.0, 1.25, 2.5, 3.75]], ["eat", [0.0, 0.2, 0.4, 0.6]]]

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.enabled = false
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = false
	theme = UiKit.theme()
	var title := UiKit.label("Mướp · chuyển động trong game", 2, WorldArt.INK)
	title.position = Vector2(30, 12)
	title.size = Vector2(660, 60)
	add_child(title)
	for row in 5:
		var caption := UiKit.label(["Đi · 1–4", "Đi · 5–8", "Ngồi · đuôi và chớp mắt", "Nằm nghỉ · nhịp thở", "Cúi ăn"][row], -6, WorldArt.INK)
		caption.position = Vector2(30, 72 + row * 220)
		caption.size = Vector2(660, 48)
		add_child(caption)
	if not CatArt.ready(): fail("missing animation frames")
	var walk := {}
	for i in 8: walk[CatArt.frame_index("walk", i * 0.1 + 0.001)] = true
	if walk.size() != 8: fail("walk must cycle through eight distinct frames")
	for how in ["sit", "loaf", "eat"]:
		var seen := {}
		for i in 240: seen[CatArt.frame_index(how, i / 20.0)] = true
		if seen.size() != 4: fail(how + " must have four frames")
	Settings.reduce_motion = true
	if CatArt.frame_index("walk", 0) != CatArt.frame_index("walk", 9): fail("reduced motion must freeze animation")
	Settings.reduce_motion = false
	await get_tree().process_frame
	queue_redraw()
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	print("CAT ANIMATION: 20 frames, walk/idle/blink/loaf/eat, reduced motion; %d errors" % bad)
	get_tree().quit(1 if bad else 0)

func fail(message: String) -> void:
	bad += 1
	print("FAIL: " + message)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("efe4cd"))
	for row in 5:
		for column in 4:
			var at := Vector2(98 + column * 170, 270 + row * 220)
			CatArt.draw(self, at, 2.6, ROWS[row][0], ROWS[row][1][column])
