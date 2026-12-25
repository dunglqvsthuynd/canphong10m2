extends Node
## Render geometry references at native room coordinates for the environment artist.
class ShellReference extends RoomPresenter:
	func _draw() -> void: _draw_shell()

func _ready() -> void:
	SaveManager.enabled = false
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = true
	GameState.new_game("nu")
	GameState.s.phase = "free"
	Atmosphere.forced = "vui"
	var vp := SubViewport.new()
	vp.size = Vector2i(702, 580)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var room := ShellReference.new()
	vp.add_child(room)
	room._glow.hide()
	room.modulate = Color.WHITE
	for i in 5: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
