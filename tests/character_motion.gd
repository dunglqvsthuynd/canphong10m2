extends Node
var bad := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		bad += 1
		push_error(message)

func _ready() -> void:
	SaveManager.enabled = false
	Settings.music = 0.0
	Settings.sound = 0.0
	Settings.reduce_motion = false
	GameState.new_game("nu")
	GameState.s.phase = "free"
	check(WalkingArt.ready(), "painted cycle and metadata must load")
	var seen := {}
	for i in 12: seen[WalkingArt.frame_index(i / 12.0 + .001)] = true
	check(seen.size() == 12, "walk must use twelve distinct poses")
	for keys: Array in [CharacterMotion.IDLE, CharacterMotion.PET, CharacterMotion.READ, CharacterMotion.COOK, CharacterMotion.PHONE, CharacterMotion.REACH]:
		var before := CharacterMotion.curve(keys, .99999)
		var after := CharacterMotion.curve(keys, .00001)
		for i in before.size(): check(absf(before[i] - after[i]) < .01, "body pose loop must not snap")
	var current := CharacterMotion.pose("stand", "", 0)
	var velocity := {}
	var goal := CharacterMotion.pose("sit", "pet", 1.4)
	CharacterMotion.advance(current, velocity, goal, 1.0 / 60.0)
	var visible: Vector2 = current.spine
	goal = CharacterMotion.pose("stand", "", 0)
	check(current.spine == visible, "interruption cannot teleport body")
	for i in 100: CharacterMotion.advance(current, velocity, goal, 1.0 / 60.0)
	check((current.spine as Vector2).distance_to(goal.spine) < .01, "interrupted pose must settle")
	var room := RoomPresenter.new()
	add_child(room)
	room.set_process(false)
	room.go("cat")
	var start_phase := room._gait
	var distance := 0.0
	var peak := 0.0
	for i in 600:
		var before := room.p(room._an.x, room._an.y)
		room._process(1.0 / 60.0)
		var step := before.distance_to(room.p(room._an.x, room._an.y))
		distance += step
		peak = maxf(peak, step * 60)
		if not room._walking: break
	check(not room._walking, "grounded walk must reach its destination")
	check(peak <= 105.1, "projected walk speed must stay human rather than accelerating with room distance")
	check(absf(room._gait - start_phase - distance / WalkingArt.STRIDE) < .001, "foot cadence must follow actual ground travel")
	Settings.reduce_motion = true
	room.go("cook")
	check(not room._walking, "reduced motion must move immediately")
	var still := CharacterMotion.pose("sit", "read", 1)
	var later := CharacterMotion.pose("sit", "read", 5)
	check(still == later, "reduced motion must keep body pose stable")
	print("CHARACTER MOTION: painted gait, continuous body poses, interrupted recovery, screen speed %.1f px/s, grounded stride, reduced motion; %d errors" % [peak, bad])
	get_tree().quit(1 if bad else 0)
