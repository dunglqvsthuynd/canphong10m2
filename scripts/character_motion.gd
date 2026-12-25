class_name CharacterMotion
## Authored body poses, in room pixels. Smooth velocity across keys, with held beats.
## Channels: phase, pelvis x/y, spine x/y, shoulder roll, head angle, spine curve.
const IDLE := [[0, 0, 0, 0, 0, 0, 0, 0], [.16, 1.8, .3, -1.1, .2, -.7, -.025, -.4], [.43, 1.7, -.4, -.8, -.5, -.4, .015, -.2], [.65, -.8, .5, 1.6, .8, .7, .025, .8], [.83, -1.4, .1, 1.0, .2, .4, -.015, .3], [1, 0, 0, 0, 0, 0, 0, 0]]
const PET := [[0, -.7, 0, -1.0, -1, -.4, -.02, -.5], [.12, -1, .8, 1, 1, .5, .035, .4], [.29, .9, 1.3, 6, 5, 2, .11, 2.8], [.48, 1.2, 1.6, 7, 5.5, 1.7, .14, 3.1], [.68, .8, 1.5, 6, 4.5, 1, .10, 2.6], [.87, 0, .5, 2.5, 2, .4, .055, 1.2], [1, -.7, 0, -1, -1, -.4, -.02, -.5]]
const READ := [[0, 0, .2, 2, 2, .2, .055, 1.2], [.32, .5, .7, 3, 3, .6, .085, 1.8], [.48, -.3, 0, 1, 1, -.5, .035, .5], [.59, -.5, -.4, .5, .4, -.9, .015, .1], [.76, .2, .6, 2.7, 2.7, .6, .075, 1.6], [1, 0, .2, 2, 2, .2, .055, 1.2]]
const COOK := [[0, -.5, 0, -1, 0, -.7, -.025, -.5], [.18, .7, .7, 2.6, 1.8, 1.4, .035, 1.1], [.4, 1.1, 1, 3.2, 2.2, 1.8, .05, 1.5], [.62, -.3, .4, .5, .7, .1, .005, .3], [.8, -1, -.2, -1.8, -.4, -.9, -.035, -.7], [1, -.5, 0, -1, 0, -.7, -.025, -.5]]
const PHONE := [[0, 0, 0, .5, .8, .2, .035, .4], [.28, .5, .4, 1.3, 1.6, .7, .075, 1], [.57, -.4, -.2, -.4, .2, -.4, -.005, -.2], [.8, -.6, .3, .4, 1.0, .2, .045, .5], [1, 0, 0, .5, .8, .2, .035, .4]]
const REACH := [[0, 0, 0, -.8, -.4, -.4, -.02, -.3], [.16, -.5, .4, -1.3, -.5, -.7, -.035, -.5], [.39, .9, 1.1, 4, 3, 1.2, .075, 1.9], [.65, 1.1, 1.3, 4.7, 3.5, 1.5, .095, 2.3], [.85, .2, .5, 1.4, .9, .3, .025, .5], [1, 0, 0, -.8, -.4, -.4, -.02, -.3]]
const SIP := [[0, 0], [.1, 0], [.28, 1], [.52, 1], [.62, .96], [.88, 0], [1, 0]]

static func curve(keys: Array, phase: float) -> PackedFloat32Array:
	phase = fposmod(phase, 1.0)
	var i := 0
	while i < keys.size() - 2 and phase > float(keys[i + 1][0]): i += 1
	var pre: Array = keys[i - 1] if i > 0 else keys[-2]
	var a: Array = keys[i]
	var b: Array = keys[i + 1]
	var post: Array = keys[i + 2] if i + 2 < keys.size() else keys[1]
	var pre_time := float(pre[0]) - (1.0 if i == 0 else 0.0)
	var post_time := float(post[0]) + (1.0 if i + 2 >= keys.size() else 0.0)
	var duration := float(b[0]) - float(a[0])
	var u := (phase - float(a[0])) / duration
	var u2 := u * u
	var u3 := u2 * u
	var value := PackedFloat32Array()
	for channel in range(1, a.size()):
		var m0 := (float(b[channel]) - float(pre[channel])) / (float(b[0]) - pre_time) * duration
		var m1 := (float(post[channel]) - float(a[channel])) / (post_time - float(a[0])) * duration
		value.append((2 * u3 - 3 * u2 + 1) * float(a[channel]) + (u3 - 2 * u2 + u) * m0 + (-2 * u3 + 3 * u2) * float(b[channel]) + (u3 - u2) * m1)
	return value

static func sip(t: float) -> float:
	return clampf(curve(SIP, t / 4.2)[0], 0.0, 1.0)

static func page(t: float) -> float:
	var phase := fposmod(t / 5.4, 1.0)
	return sin((phase - .48) / .18 * PI) if phase >= .48 and phase < .66 else 0.0

static func pose(kind: String, act: String, t: float) -> Dictionary:
	var keys := IDLE
	var duration := 6.8
	match act:
		"pet":
			keys = PET
			duration = 3.1
		"read":
			keys = READ
			duration = 5.4
		"cook":
			keys = COOK
			duration = 2.7
		"water", "feed", "tidy", "wipe", "play":
			keys = REACH
			duration = 3.8
	if kind == "phone":
		keys = PHONE
		duration = 4.8
	var p := curve(keys, (0.0 if Settings.reduce_motion else t) / duration)
	var result := {"hip": Vector2(p[0], p[1]), "spine": Vector2(p[2], p[3]), "roll": p[4], "tilt": p[5], "bend": p[6], "breath": 0.0 if Settings.reduce_motion else sin(t * TAU / 3.4)}
	if act in ["eat", "drink"]:
		var q := sip(0.0 if Settings.reduce_motion else t)
		result.spine += Vector2(q * 1.8, q * -.7)
		result.tilt -= q * .085
		result.roll += q * .8
	return result

## Critically damped retargeting preserves velocity when an action is interrupted.
static func advance(current: Dictionary, velocity: Dictionary, goal: Dictionary, delta: float) -> void:
	var omega := 2.0 / 0.20
	var decay := exp(-omega * delta)
	for channel: String in goal:
		if not current.has(channel): current[channel] = goal[channel]
		if not velocity.has(channel): velocity[channel] = Vector2.ZERO if goal[channel] is Vector2 else 0.0
		var offset: Variant = current[channel] - goal[channel]
		var impulse: Variant = velocity[channel] + offset * omega
		current[channel] = goal[channel] + (offset + impulse * delta) * decay
		velocity[channel] = (velocity[channel] - impulse * omega * delta) * decay
