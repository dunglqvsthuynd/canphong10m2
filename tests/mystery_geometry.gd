extends Node
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func _ready() -> void:
	Music.hush = true
	for player: AudioStreamPlayer in Music._beds.values(): player.stop()
	call_deferred("run")
func click(ctrl: CaseInteraction, point: Vector2) -> void:
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = point
		ctrl._gui_input(e)
func run() -> void:
	Settings.reduce_motion = false
	var art := CaseArt.new()
	art.size = Vector2(720, 720)
	art.state = CaseState.new()
	add_child(art)
	var pillow := CaseData.object_by_id("room", "pillow")
	art.state.flags.taken_pillow = true
	check(art._pick(art.object_rect(pillow).get_center()) != "pillow", "Taken object retains an invisible target")
	art.scene_id = "archive"
	var driver := CaseData.object_by_id("archive", "driver")
	check(art._pick(art.object_rect(driver).position + Vector2(3, 3)) != "driver", "Empty sprite margin steals taps")
	for room: String in CaseData.ROOMS:
		art.scene_id = room
		for obj: Dictionary in CaseData.ROOMS[room].objects:
			check(art.object_rect(obj).grow(0.01).encloses(art.visible_rect(obj)), "Visual bounds extend beyond placement: " + obj.id)
	var ctrl := CaseInteraction.new()
	ctrl.size = Vector2(610, 450)
	ctrl.target_texture = CaseItems.texture("padlock")
	ctrl.mode = "key"
	ctrl.contact_uv = Vector2(0.5, 0.77)
	add_child(ctrl)
	var activated := [0]
	var completed := [0]
	ctrl.activated.connect(func() -> void: activated[0] += 1)
	ctrl.completed.connect(func() -> void: completed[0] += 1)
	click(ctrl, Vector2(4, 4))
	check(activated[0] == 0, "Scenery starts a close-up action")
	click(ctrl, ctrl.activation_rect().get_center())
	check(activated[0] == 1 and not ctrl.playing, "One tap should request a contextual action")
	ctrl.start()
	ctrl._process(ctrl.duration() * 0.5)
	check(ctrl.playing and completed[0] == 0, "Animation commits before its last frame")
	var p := ctrl.progress
	click(ctrl, ctrl.activation_rect().get_center())
	check(ctrl.progress == p and activated[0] == 1, "Repeated tap skips/restarts animation")
	var move := InputEventMouseMotion.new()
	move.position = Vector2(400, 50)
	ctrl._gui_input(move)
	check(ctrl.progress == p, "Manual dragging still controls animation")
	ctrl._process(ctrl.duration() * 0.6)
	check(completed[0] == 1 and ctrl.finished, "Animation does not complete automatically")
	ctrl.start()
	ctrl._process(10)
	check(completed[0] == 1, "Completion emitted twice")
	for dimensions: Vector2 in [Vector2(610, 320), Vector2(610, 800)]:
		ctrl.size = dimensions
		check(ctrl.target_picture_rect().has_point(ctrl.target_position()), "Contact lies outside displayed art")
	var water := CaseInteraction.new()
	water.mode = "fill"
	add_child(water)
	var flow := [false]
	water.flow_changed.connect(func(value: bool) -> void: flow[0] = value)
	water.start()
	water._process(water.duration() * 0.5)
	check(flow[0], "Faucet does not start water during automatic filling")
	water._process(water.duration() * 0.5)
	check(not flow[0], "Water continues after completion")
	art.queue_free()
	ctrl.queue_free()
	water.queue_free()
	await get_tree().process_frame
	print("GEOMETRY: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures else 0)
