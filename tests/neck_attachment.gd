extends Node
## Pixel-level regression: head and chest remain one opaque silhouette across poses.
class Figure extends RoomPresenter:
	func _ready() -> void: pass
	func _process(_delta: float) -> void: pass
	func _draw() -> void: _draw_an()

var bad := 0
var checks := 0

func _ready() -> void:
	SaveManager.enabled = false
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = false
	Atmosphere.forced = "vui"
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(320, 360)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var figure := Figure.new()
	figure.scale = Vector2.ONE * 2.0
	figure.position = Vector2(160, 310) - figure.p(figure._an.x, figure._an.y) * 2.0
	viewport.add_child(figure)
	for identity in ["nu", "nam"]:
		GameState.new_game(identity)
		GameState.s.phase = "free"
		for pose: String in ["", "cook", "read_bed", "phone", "walk_left", "walk_right"]:
			figure._walking = pose.begins_with("walk_")
			figure._walk_blend = 1.0 if figure._walking else 0.0
			figure._face = -1.0 if pose == "walk_left" else 1.0
			figure._step_dir = Vector2(figure._face, 0.4).normalized()
			figure.pose = "" if figure._walking else pose
			figure.act = "read" if pose == "read_bed" else ""
			for time: float in [0.3, 4.3, 4.99]:
				figure._t = time
				figure._act_t = time
				figure._gait = time * 0.25
				figure.queue_redraw()
				await get_tree().process_frame
				await RenderingServer.frame_post_draw
				var image := viewport.get_texture().get_image()
				var sitting := pose == "read_bed"
				var face := opaque_near(image, Vector2i(160, 176 if sitting else 90))
				var chest := opaque_near(image, Vector2i(160, 232 if sitting else 146))
				checks += 1
				if face == Vector2i(-1, -1) or chest == Vector2i(-1, -1) or not connected(image, chest, face):
					bad += 1
					push_error("Detached head: %s %s %.2f" % [identity, pose, time])
	print("NECK ATTACHMENT: %d silhouettes, front/back/down/blink, %d errors" % [checks, bad])
	get_tree().quit(1 if bad else 0)

func opaque_near(image: Image, at: Vector2i) -> Vector2i:
	for radius in 8:
		for y in range(at.y - radius, at.y + radius + 1):
			for x in range(at.x - radius, at.x + radius + 1):
				if image.get_pixel(x, y).a >= 0.7: return Vector2i(x, y)
	return Vector2i(-1, -1)

func connected(image: Image, from: Vector2i, to: Vector2i) -> bool:
	var width := image.get_width()
	var height := image.get_height()
	var visited := PackedByteArray()
	visited.resize(width * height)
	var queue: Array[Vector2i] = [from]
	visited[from.y * width + from.x] = 1
	var cursor := 0
	while cursor < queue.size():
		var at := queue[cursor]
		cursor += 1
		if at == to: return true
		for direction: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := at + direction
			if next.x < 0 or next.y < 0 or next.x >= width or next.y >= height: continue
			var i := next.y * width + next.x
			if visited[i] != 0: continue
			visited[i] = 1
			if image.get_pixelv(next).a >= 0.5: queue.append(next)
	return false
