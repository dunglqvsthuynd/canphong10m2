extends Node
## Regression: fast taps, cancelled drags, hidden buttons and reduced motion.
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
	var b := Button.new()
	b.size = Vector2(240, 80)
	add_child(b)
	Motion.springy(b)
	Motion.springy(b)
	check(b.button_down.get_connections().size() == 1, "press handlers must not duplicate")
	for i in 10:
		b.button_down.emit()
		b.button_up.emit()
	await get_tree().create_timer(0.22).timeout
	check(b.scale.is_equal_approx(Vector2.ONE), "same-frame taps must not leave a shrinking tween")
	b.button_down.emit()
	await get_tree().create_timer(0.04).timeout
	var interrupted: Tween = b.get_meta(&"ui_motion")
	var current := b.scale
	b.button_up.emit()
	check(not interrupted.is_valid(), "release must kill previous press tween")
	check(b.scale == current, "release must continue from visible scale")
	await get_tree().create_timer(0.20).timeout
	check(b.scale.is_equal_approx(Vector2.ONE), "release must restore size")
	Input.action_press("ui_accept")
	b.button_down.emit()
	check(not b.has_meta(&"ui_motion") and b.scale.is_equal_approx(Vector2.ONE), "keyboard activation must stay immediate")
	Input.action_release("ui_accept")
	b.button_up.emit()
	b.button_down.emit()
	await get_tree().create_timer(0.04).timeout
	b.mouse_exited.emit()
	await get_tree().create_timer(0.20).timeout
	check(b.scale.is_equal_approx(Vector2.ONE), "drag out must restore size")
	Motion.cascade([b])
	b.button_down.emit()
	b.hide()
	check(b.scale.is_equal_approx(Vector2.ONE) and b.modulate.a == 1.0, "hidden control must settle")
	b.show()
	b.button_down.emit()
	await get_tree().create_timer(0.04).timeout
	Settings.reduce_motion = true
	b.button_up.emit()
	check(b.scale.is_equal_approx(Vector2.ONE), "reduced motion must cancel a running press")
	b.scale = Vector2.ONE * 0.9
	b.modulate.a = 0.0
	Motion.rise(b)
	check(b.scale.is_equal_approx(Vector2.ONE) and b.modulate.a == 1.0, "reduced motion entrance must restore both properties")
	Settings.reduce_motion = false
	Motion.pop(b, 1.18)
	await get_tree().create_timer(0.12).timeout
	check(b.scale.x <= 1.041, "status feedback must stay subtle")
	await get_tree().create_timer(0.18).timeout
	check(b.scale.is_equal_approx(Vector2.ONE), "status feedback must settle")
	print("MOTION: rapid taps, retarget, drag cancel, visibility, reduced motion; %d errors" % bad)
	get_tree().quit(1 if bad else 0)
