class_name RoomPresenter
extends Node2D
## Vẽ căn phòng từ GameState. TOÀN BỘ hình ở đây là tài sản tạm vẽ bằng code:
## muốn thay tranh thật thì thay từng hàm _draw_* bằng draw_texture.
## Tọa độ phòng: x chạy theo tường phải, y theo tường trái, z là chiều cao.

const SIZE := Vector2(702, 580)
const ORIGIN := Vector2(315, 236)
const UX := 44.0
const UY := 22.0
const W := 8.5
const D := 7.0
const H := 226.0

const INK := Color("584032")
const WOOD := Color("b48658")
const CLOTH := Color("7c9380")

const NAMES := {"door": "Cửa ra vào", "kitchen": "Góc bếp", "bath": "Nhà tắm", "bed": "Tấm nệm",
	"table": "Bàn", "window": "Cửa sổ", "floor": "Sàn nhà", "boxes": "Thùng giấy", "plant": "Gai", "cat": "Mướp"}

## Chỗ An đứng/ngồi cho từng tư thế: [x, y, dáng]
const POSES := {
	"": [5.7, 2.0, "stand"], "phone": [5.7, 2.0, "phone"], "cook": [2.75, 1.65, "back"],
	"eat": [3.55, 3.7, "sit"], "sit": [3.55, 3.7, "sit"], "window": [0.95, 1.5, "sit"],
	"lie": [1.2, 4.7, "lie"], "tidy": [4.0, 6.0, "sit"], "plant": [1.15, 0.75, "back"], "bath": [5.0, 0.6, "hidden"], "cat": [3.0, 5.9, "sit"], "corner": [1.35, 1.6, "sit"], "away": [5.7, 2.0, "hidden"],
	"read_bed": [2.75, 4.7, "sit"], "feed": [3.9, 2.3, "sit"], "boxes": [6.3, 5.4, "sit"], "door": [7.4, 0.8, "back"], "out": [7.4, 0.35, "hidden"],
}

## Động tác của từng việc: việc -> [dáng, động tác]. Không có ở đây thì An chỉ đứng yên nghe kể.
const ACTS := {
	"cook_noodle": ["cook", "cook"], "cook_bread": ["cook", "cook"], "cook_rice": ["cook", "cook"], "cook_veg": ["cook", "cook"],
	"cook_soup": ["cook", "cook"], "reheat": ["cook", "cook"], "lunch_prep": ["cook", "cook"], "look_kitchen": ["cook", ""],
	"shower": ["bath", ""], "wash_face": ["bath", "wash"], "rest": ["lie", "rest"], "read": ["read_bed", "read"], "read_corner": ["corner", "read"],
	"drink": ["sit", "drink"], "look_mug": ["sit", "drink"], "look_photo": ["sit", ""], "window_sit": ["window", ""], "look_window": ["window", ""],
	"sill_clean": ["plant", "wipe"], "plant_look": ["plant", ""], "plant_water": ["plant", "water"], "tidy": ["tidy", "tidy"], "sit_rug": ["sit", ""],
	"look_boxes": ["boxes", ""], "look_door": ["door", ""], "porch_food": ["door", "porch"], "visit_cat": ["out", "leave"], "decor": ["tidy", "tidy"],
	"cat_look": ["cat", ""], "cat_care": ["feed", "feed"], "cat_sit": ["cat", "pet"], "cat_call": ["cat", "call"], "cat_play": ["cat", "play"],
}

signal arrived

## Cảnh Mướp ở lại một mình (kết ẩn): "" | bowl | door | phone | still | gone
const VIGIL := {"bowl": Vector2(5.2, 1.45), "door": Vector2(6.7, 1.5), "phone": Vector2(6.7, 1.5), "still": Vector2(3.3, 3.9), "gone": Vector2(3.3, 3.9)}
var vigil: String = ""

const SOLID: Array[Rect2] = [Rect2(4.1, 2.85, 2.2, 1.7), Rect2(0, 2.6, 2.4, 4.4), Rect2(1.5, 0, 2.6, 1.2), Rect2(6.8, 4.3, 1.6, 2.6)]

static var _nav: AStarGrid2D

var act: String = ""              ## động tác đang làm
var _act_t: float = 0.0
var _token: int = 0
var _path: PackedVector2Array = []
var _speed: float = 90.0  ## projected screen pixels / second
var _settle: float = 1.0          ## 0 = vừa tới nơi còn đứng, 1 = đã ngồi hẳn
var _face: float = 0.0            ## hướng nhìn khi đi, -1 trái .. 1 phải
var _step_dir := Vector2.RIGHT
var _gait := 0.0
var _walk_blend := 0.0
var _body_pose: Dictionary = {}
var _body_velocity: Dictionary = {}
var _cat_pos := Vector2.INF
var _cat_gait := 0.0
var _cat_goal := Vector2.INF      ## chỗ Mướp ghé tạm (ra đón, ăn, vồ đồ chơi)
var _cat_until: float = 0.0
var _door_open: float = 0.0
var _door_goal: float = 0.0
var _bits: Array[Dictionary] = [] ## hạt nhỏ: hơi nước, giọt nước, giấy, đốm ấm
var _drop_id: String = ""         ## món vừa mang về, đang rơi xuống chỗ
var _drop: float = 0.0

var preview: Dictionary = {}     ## đồ đang xem trước trong tờ rao: {id: pos}
var pose: String = ""
var _an := Vector2(5.7, 2.0)
var _walking: bool = false
var _t: float = 0.0
var _glow: Sprite2D
var _light: Tween
var _lamp_on := true
var _light_tone := ""


func _ready() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(1, 0.82, 0.52, 1))
	g.set_color(1, Color(1, 0.7, 0.4, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256
	_glow = Sprite2D.new()
	_glow.texture = tex
	_glow.scale = Vector2(3.0, 2.6)
	_glow.position = p(3.6, 2.2, 60)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = m
	add_child(_glow)


func _process(delta: float) -> void:
	if _lamp_on and _light_tone != Atmosphere.tone(): light(true)
	if not Settings.reduce_motion:
		_t += delta
		_act_t += delta
	var before := p(_an.x, _an.y)
	_step(delta)
	_gait += before.distance_to(p(_an.x, _an.y)) / WalkingArt.STRIDE
	_walk_blend = move_toward(_walk_blend, 1.0 if _walking else 0.0, delta * 6.0)
	_update_body_pose(delta)
	var cat_before := _cat_pos
	_cat_step(delta)
	if cat_before.is_finite() and _cat_pos.is_finite(): _cat_gait += cat_before.distance_to(_cat_pos) / 48.0
	_bits_step(delta)
	_glow.modulate.a = (0.04 if Atmosphere.tone() == "kinh_di" else 0.13) + 0.012 * mini(traces(), 6)
	queue_redraw()


## Số dấu vết đã có trong phòng, làm ánh đèn ấm dần.
func traces() -> int:
	var s := GameState.s
	var n := 0
	for id: String in s.items:
		if s.items[id] != "stored": n += 1
	if s.plant.owned: n += 1
	if GameState.num("counts.tidy") > 0: n += 1
	if s.cat.where == "room": n += 1
	if GameState.val("flags.layout"): n += 1
	return n


## Đi tới chỗ của một dáng, vòng qua đồ đạc. Lệnh sau luôn thay lệnh trước.
func go(new_pose: String, instant: bool = false) -> void:
	var target: Array = POSES.get(new_pose, POSES[""])
	var to := Vector2(target[0], target[1])
	_token += 1
	var me := _token
	arrived.emit()  # thả người đang đợi lệnh cũ
	act = ""
	if instant or Settings.reduce_motion or _an.distance_to(to) <= 0.1:
		_walking = false
		if pose != new_pose: _settle = 1.0 if instant or Settings.reduce_motion else 0.0
		_an = to
		pose = new_pose
		return
	_path = route(_an, to)
	var far := 0.0
	for i in _path.size():
		var previous := _an if i == 0 else _path[i - 1]
		far += p(_path[i].x, _path[i].y).distance_to(p(previous.x, previous.y))
	_speed = clampf(far / 2.8, 65.0, 105.0)
	if not _walking: _gait = 0.25  # passing pose eases out of standing, no wide contact snap
	_walking = true
	await arrived
	if me != _token: return
	_walking = false
	_settle = 0.0
	_an = to
	pose = new_pose


static func _blocked(q: Vector2) -> bool:
	for r in SOLID:
		if r.has_point(q): return true
	return false


## Đường đi trên lưới ô 0,25, rút gọn thành vài đoạn thẳng.
static func route(from: Vector2, to: Vector2) -> PackedVector2Array:
	if _nav == null:
		_nav = AStarGrid2D.new()
		_nav.region = Rect2i(0, 0, 35, 29)
		_nav.cell_size = Vector2(0.25, 0.25)
		_nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		_nav.update()
		for x in 35:
			for y in 29: _nav.set_point_solid(Vector2i(x, y), _blocked(Vector2(x, y) * 0.25))
	var pts := _nav.get_point_path(_free(from), _free(to))
	var out := PackedVector2Array()
	var cur := from
	for i in pts.size():
		if i + 1 < pts.size() and _clear(cur, pts[i + 1]): continue
		out.append(pts[i])
		cur = pts[i]
	out.append(to)
	return out


static func _free(q: Vector2) -> Vector2i:
	var best := Vector2i(20, 8)
	var near := INF
	for x in 35:
		for y in 29:
			var d := (Vector2(x, y) * 0.25).distance_squared_to(q)
			if d < near and not _nav.is_point_solid(Vector2i(x, y)):
				near = d
				best = Vector2i(x, y)
	return best


static func _clear(a: Vector2, b: Vector2) -> bool:
	for i in 21:
		if _blocked(a.lerp(b, i / 20.0)): return false
	return true


func _step(delta: float) -> void:
	_door_open = move_toward(_door_open, _door_goal, delta * 3.2) if not Settings.reduce_motion else _door_goal
	if _door_goal > 0.0 and act == "" and not (pose in ["out", "door"] and not _walking) and _an.distance_to(Vector2(7.4, 0.35)) > 1.5: _door_goal = 0.0  # đi khỏi thì cửa tự khép
	_settle = minf(1.0, _settle + delta * 2.4)
	if _drop > 0.0: _drop = maxf(0.0, _drop - delta * 1.7)
	if not _walking: return
	var arrival := clampf(_an.distance_to(_path[-1]) / 0.55, 0.3, 1.0) if not _path.is_empty() else 1.0
	var left := _speed * delta * maxf(0.2, _walk_blend) * arrival
	while left > 0.0 and not _path.is_empty():
		var d := _path[0] - _an
		var screen_distance := p(_path[0].x, _path[0].y).distance_to(p(_an.x, _an.y))
		if screen_distance <= left:
			left -= screen_distance
			_an = _path[0]
			_path.remove_at(0)
		else:
			_an += d * (left / screen_distance)
			_step_dir = Vector2((d.x - d.y) * UX, (d.x + d.y) * UY).normalized()
			_face = lerpf(_face, signf(d.x - d.y), minf(1.0, delta * 10.0))
			left = 0.0
	if _path.is_empty(): arrived.emit()


## Làm một việc: đi tới, rồi cử động. Trả về khi đã tới nơi và làm được một nhịp.
func do_act(id: String) -> void:
	if not ACTS.has(id): return
	var q: Array = ACTS[id]
	var where: String = q[0]
	if where == "plant" and GameState.s.plant.pos == "table" and id != "sill_clean": where = "sit"
	if where == "out":
		await go("door")
		_door_goal = 1.0
		await _beat(0.45)
	await go(where)
	act = q[1]
	_act_t = 0.0
	match act:
		"leave": _door_goal = 0.0
		"porch": _door_goal = 1.0
		"feed":
			if int(GameState.s.cat.stage) >= 1: _cat_visit(Vector2(4.75, 1.6), 6.0)
		"pet":
			if int(GameState.s.cat.stage) >= 2: _cat_visit(Vector2(3.5, 5.6), 999.0)
		"call":
			if int(GameState.s.cat.stage) >= 2: _cat_visit(Vector2(3.5, 5.6), 5.0)
			burst("note", p(_an.x, _an.y, 90))
	await _beat({"cook": 1.5, "tidy": 1.6, "water": 1.6, "feed": 1.4, "play": 1.7, "wash": 1.2, "wipe": 1.4, "read": 1.2, "drink": 1.1, "leave": 0.8, "porch": 1.0, "pet": 1.2, "rest": 1.0}.get(act, 0.5))


func end_act() -> void:
	if act == "pet": _cat_goal = Vector2.INF
	if act == "porch": _door_goal = 0.0
	elif act == "leave": _door_goal = 1.0  # An về lại, cửa khép khi đã vào phòng
	act = ""


func _beat(t: float) -> void: await get_tree().create_timer(0.05 if Settings.reduce_motion else t).timeout


## An về tới nơi: cửa mở, bước vào, cửa khép lại. Mướp đã quen thì chạy ra.
func come_home() -> void:
	if Settings.reduce_motion: return
	go("out", true)
	_door_goal = 1.0
	if int(GameState.s.cat.stage) >= 2: _cat_visit(Vector2(6.6, 1.5), 4.5)
	await _beat(0.45)
	if pose != "out" or _walking: return
	pose = "door"
	await go("")
	_door_goal = 0.0


## Món mới rơi nhẹ xuống chỗ của nó, bụi bay lên.
func drop_in(id: String) -> void:
	if Settings.reduce_motion: return
	_drop_id = id
	_drop = 1.0
	await _beat(0.5)
	burst("puff", _item_at(id))


func _item_at(id: String) -> Vector2:
	match id + ":" + _pos(id):
		"rug:center": return p(4.9, 4.6)
		"rug:bed": return p(3.3, 5.2)
		"painting:bed": return p(0, 4.5, 110)
		"painting:door": return p(6.2, 0, 140)
		"cushion:window": return p(0.9, 1.6, 8)
		"lamp:bed": return p(2.6, 3.05)
		"lamp:table": return p(5.3, 3.15, 32)
		"curtain:window": return p(0, 1.45, 120)
		"cat_toy:floor": return p(3.6, 5.3)
	return p(5.2, 3.7, 34)


# ---------- hạt nhỏ ----------

func burst(kind: String, at: Vector2, n: int = 0) -> void:
	if Settings.reduce_motion: return
	var count: int = n if n > 0 else {"glow": 14, "puff": 12, "note": 3, "heart": 3, "water": 2, "food": 2, "paper": 1, "z": 1}[kind]
	for i in count:
		var b := {"k": kind, "p": at, "t": -i * 0.05, "life": 1.0, "v": Vector2.ZERO, "g": 0.0, "s": randf_range(0.7, 1.3)}
		match kind:
			"glow":
				b.v = Vector2(randf_range(-26, 26), randf_range(-70, -30))
				b.p += Vector2(randf_range(-18, 18), randf_range(-30, 10))
				b.life = 1.5
			"puff": b.v = Vector2.from_angle(randf_range(PI, TAU)) * randf_range(20, 55)
			"note", "heart":
				b.v = Vector2(randf_range(-14, 14), -38)
				b.t = -i * 0.25
				b.life = 1.4
			"water":
				b.v = Vector2(randf_range(-10, 2), 10)
				b.g = 260.0
				b.life = 0.4
			"food":
				b.v = Vector2(randf_range(-10, 10), 0)
				b.g = 220.0
				b.life = 0.35
			"paper":
				b.v = Vector2(randf_range(60, 110), randf_range(-150, -110))
				b.g = 260.0
				b.life = 1.0
			"z":
				b.v = Vector2(9, -22)
				b.life = 2.4
		_bits.append(b)


func _bits_step(delta: float) -> void:
	if Settings.reduce_motion:
		_bits.clear()
		return
	var tick := func(every: float) -> bool: return fmod(_act_t, every) < delta
	match act:
		"water": if tick.call(0.09) and _act_t > 0.35: burst("water", _spout())
		"feed": if tick.call(0.12) and _act_t < 1.6: burst("food", p(_an.x, _an.y) + Vector2(46, -36))
		"tidy": if tick.call(0.34) and _act_t < 2.4: burst("paper", p(_an.x, _an.y) + Vector2(randf_range(-10, 20), -8))
		"pet": if tick.call(1.5) and _petting(): burst("heart", _cat_pos + Vector2(0, -34), 1)
	if pose == "lie" and not _walking and fmod(_t, 1.5) < delta: burst("z", p(1.2, 3.4, 58))
	for b in _bits:
		b.t += delta
		if b.t > 0.0:
			b.v.y += b.g * delta
			b.p += b.v * delta
	_bits = _bits.filter(func(b: Dictionary) -> bool: return b.t < b.life)


func _draw_bits() -> void:
	var font := ThemeDB.fallback_font
	for b in _bits:
		if b.t <= 0.0: continue
		var a: float = 1.0 - b.t / b.life
		var at: Vector2 = b.p
		match b.k:
			"glow":
				draw_circle(at, 7.0 * b.s, Color(1, 0.82, 0.45, 0.16 * a), true, -1.0, true)
				draw_circle(at, 2.8 * b.s, Color(1, 0.88, 0.58, a), true, -1.0, true)
			"puff": draw_circle(at, (4.0 + 8.0 * (1.0 - a)) * b.s, Color(0.9, 0.84, 0.76, 0.4 * a), true, -1.0, true)
			"water": draw_line(at, at + Vector2(0, 5), Color(0.62, 0.85, 1, 0.9), 2.4, true)
			"food": draw_circle(at, 2.0, Color("b9824a"), true, -1.0, true)
			"paper": draw_set_transform(at, b.t * 7.0); draw_rect(Rect2(-5, -4, 10, 8), Color(0.95, 0.92, 0.86, minf(1.0, a * 2.0))); draw_set_transform(Vector2.ZERO)
			"note":
				draw_circle(at, 3.2, Color(1, 0.9, 0.65, a), true, -1.0, true)
				draw_line(at + Vector2(3, 0), at + Vector2(3, -13), Color(1, 0.9, 0.65, a), 1.8, true)
			"heart":
				for sx: float in [-2.8, 2.8]: draw_circle(at + Vector2(sx, 0), 3.4, Color(0.95, 0.5, 0.48, a), true, -1.0, true)
				_poly([at + Vector2(-6, 1), at + Vector2(6, 1), at + Vector2(0, 8)], Color(0.95, 0.5, 0.48, a))
			"z": draw_string(font, at + Vector2(sin(b.t * 2.0) * 5.0, 0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(12 + b.t * 6.0), Color(0.85, 0.88, 1, 0.75 * minf(a * 2.0, 1.0)))


# ---------- Mướp đi lại ----------

func _cat_visit(at: Vector2, seconds: float) -> void:
	_cat_goal = at
	_cat_until = _t + seconds


func _cat_step(delta: float) -> void:
	if GameState.s.cat.where != "room":
		_cat_pos = Vector2.INF
		return
	if vigil != "":
		var v: Vector2 = p(VIGIL[vigil].x, VIGIL[vigil].y)
		_cat_pos = v if _cat_pos == Vector2.INF or Settings.reduce_motion or vigil in ["still", "gone"] else _cat_pos.move_toward(v, delta * 150.0)
		_cat_walk = _cat_pos.distance_to(v) > 3.0
		if _cat_walk: _cat_left = v.x < _cat_pos.x
		return
	var home := cat_at()
	if _cat_pos == Vector2.INF or Settings.reduce_motion or int(GameState.s.cat.stage) == 0:
		_cat_pos = home
		return
	if _cat_goal != Vector2.INF and _t > _cat_until: _cat_goal = Vector2.INF
	var to := home if _cat_goal == Vector2.INF else p(_cat_goal.x, _cat_goal.y)
	if act == "play": to = _wand() + Vector2(0, 4)
	_cat_pos = _cat_pos.move_toward(to, delta * (190.0 if act == "play" else 120.0))
	_cat_walk = _cat_pos.distance_to(to) > 3.0
	if _cat_walk: _cat_left = to.x < _cat_pos.x


var _cat_walk: bool = false
var _cat_left: bool = true


## Đầu sợi len khi An lắc cần câu.
func _wand() -> Vector2: return p(_an.x, _an.y) + Vector2(50 + sin(_act_t * 3.1) * 34.0, 2 + cos(_act_t * 2.3) * 9.0)


## Đèn sáng nhất có thể: An càng thu mình thì phòng càng tối và lạnh.
func lit() -> Color: return Atmosphere.room_light()


func light(on: bool, instant: bool = false) -> void:
	_lamp_on = on
	_light_tone = Atmosphere.tone()
	var c := lit() if on else Color(0.3, 0.32, 0.5)
	if _light: _light.kill()  # lệnh đèn sau luôn thắng lệnh trước
	if instant or Settings.reduce_motion:
		modulate = c
	else:
		_light = create_tween()
		_light.tween_property(self, "modulate", c, 0.5)


## Đèn tuýp chớp hai lần: đổi sáng chậm, không nháy gắt.
func flicker(times: int) -> void:
	light(false, true)
	if Settings.reduce_motion:
		light(true)
		await get_tree().create_timer(0.5).timeout
		return
	for i in times:
		var tw := create_tween()
		tw.tween_property(self, "modulate", Color(0.62, 0.62, 0.72), 0.16)
		tw.tween_property(self, "modulate", Color(0.34, 0.36, 0.54), 0.24)
		tw.tween_interval(0.3)
		await tw.finished
	light(true)
	await get_tree().create_timer(0.5).timeout


# ---------- điểm tương tác ----------

func spots() -> Dictionary:
	var out := {
		"kitchen": PackedVector2Array([p(1.6, 0, 165), p(4.0, 0, 165), p(4.0, 1.1, 0), p(1.6, 1.1, 0)]),
		"bath": PackedVector2Array([p(4.4, 0, 160), p(5.7, 0, 160), p(5.7, 0, 0), p(4.4, 0, 0)]),
		"door": PackedVector2Array([p(6.7, 0, 168), p(8.1, 0, 168), p(8.1, 0, 0), p(6.7, 0, 0)]),
		"window": PackedVector2Array([p(0, 2.4, 185), p(0, 0.5, 185), p(0, 0.5, 20), p(1.3, 1.0, 0), p(1.3, 2.2, 0), p(0, 2.4, 20)]),
		"bed": PackedVector2Array([p(0, 2.7, 40), p(2.3, 2.7, 20), p(2.3, 6.8, 0), p(0.1, 6.8, 0), p(0.1, 6.8, 30)]),
		"floor": PackedVector2Array([p(2.6, 5.0), p(6.6, 5.0), p(6.6, 6.9), p(2.6, 6.9)]),
		"boxes": PackedVector2Array([p(6.8, 4.3, 60), p(8.3, 4.3, 60), p(8.3, 6.7, 0), p(6.8, 6.8, 0), p(6.8, 6.7, 55)]),
		"table": PackedVector2Array([p(4.2, 2.9, 60), p(6.2, 2.9, 60), p(6.2, 4.5, 0), p(4.2, 4.5, 0)]),
	}
	if GameState.s.cat.where == "room":
		var q := cat_at() if _cat_pos == Vector2.INF else _cat_pos
		out["cat"] = PackedVector2Array([q + Vector2(-38, -42), q + Vector2(38, -42), q + Vector2(38, 22), q + Vector2(-38, 22)])
	if GameState.s.plant.owned:
		var c := _plant_at() + Vector2(0, -20)
		out["plant"] = PackedVector2Array([c + Vector2(-36, -40), c + Vector2(36, -40), c + Vector2(36, 34), c + Vector2(-36, 34)])
	return out


func anchor(spot: String) -> Vector2:
	match spot:
		"kitchen": return p(2.8, 0.6, 92)
		"bath": return p(5.05, 0, 100)
		"door": return p(7.4, 0, 100)
		"window": return p(0, 2.0, 146)
		"bed": return p(1.2, 5.2, 34)
		"floor": return p(4.4, 6.0)
		"boxes": return p(7.5, 5.6, 58)
		"plant": return _plant_at() + Vector2(0, -58)
		"cat": return (cat_at() if _cat_pos == Vector2.INF else _cat_pos) + (Vector2(-4, 20) if int(GameState.s.cat.stage) == 0 else Vector2(6, 16))
	return p(5.3, 3.7, 44)


## Mướp ở đâu là do lòng tin: gầm bàn -> mép bàn -> gần chỗ An ngồi -> ổ của nó.
func cat_at() -> Vector2:
	if Traces.on("tr_bed") and vigil == "" and pose not in ["cat", "feed"] and act == "": return p(1.15, 6.1, 21)  # tự lên nệm nằm
	match int(GameState.s.cat.stage):
		0: return p(4.75, 4.1, 0)
		1: return p(5.3, 5.3, 0)
		2: return p(2.95, 4.35, 0)
	return cat_bed_at()


func cat_bed_at() -> Vector2:
	return p(2.95, 2.9, 0) if GameState.s.cat.bed == "bed" else p(1.0, 2.35, 0)


# ---------- vẽ ----------

static func p(x: float, y: float, z: float = 0.0) -> Vector2:
	return ORIGIN + Vector2((x - y) * UX, (x + y) * UY - z)


func _poly(pts: Array, c: Color) -> void:
	WorldArt.polygon(self, PackedVector2Array(pts), c)


func _box(x0: float, y0: float, x1: float, y1: float, z0: float, z1: float, c: Color) -> void:
	_poly([p(x0, y1, z1), p(x1, y1, z1), p(x1, y1, z0), p(x0, y1, z0)], c.darkened(0.14))
	_poly([p(x1, y1, z1), p(x1, y0, z1), p(x1, y0, z0), p(x1, y1, z0)], c.darkened(0.28))
	_poly([p(x0, y0, z1), p(x1, y0, z1), p(x1, y1, z1), p(x0, y1, z1)], c.lightened(0.08))
	WorldArt.grain(self, PackedVector2Array([p(x0, y0, z1), p(x1, y0, z1), p(x1, y1, z1), p(x0, y1, z1)]), c)
	WorldArt.grain(self, PackedVector2Array([p(x0, y1, z1), p(x1, y1, z1), p(x1, y1, z0), p(x0, y1, z0)]), c)


func _wl(y0: float, y1: float, z0: float, z1: float, c: Color) -> void:
	_poly([p(0, y0, z1), p(0, y1, z1), p(0, y1, z0), p(0, y0, z0)], c)


func _wr(x0: float, x1: float, z0: float, z1: float, c: Color) -> void:
	_poly([p(x0, 0, z1), p(x1, 0, z1), p(x1, 0, z0), p(x0, 0, z0)], c)


func _limb(a: Vector2, b: Vector2, r: float, c: Color) -> void:
	draw_line(a, b, c, r * 2.0, true)
	draw_circle(a, r, c, true, -1.0, true)
	draw_circle(b, r, c, true, -1.0, true)

## Two-bone joint: keep the elbow/knee at a believable distance from both ends.
func _joint(a: Vector2, b: Vector2, upper: float, lower: float, bend: float) -> Vector2:
	var axis := b - a
	var distance := clampf(axis.length(), 0.01, upper + lower - 0.01)
	var direction := axis.normalized() if axis.length() > 0.01 else Vector2.DOWN
	var along := (upper * upper - lower * lower + distance * distance) / (2.0 * distance)
	var height := sqrt(maxf(0.0, upper * upper - along * along))
	return a + direction * along + Vector2(-direction.y, direction.x) * height * bend

func _arm(shoulder: Vector2, hand: Vector2, side: float, cloth: Color, skin: Color) -> void:
	var holding := act in ["read", "eat", "drink"] or pose == "phone"
	# Forearms pointing toward the camera are foreshortened in this projection.
	var bend := -side if act in ["eat", "drink"] and hand.y < shoulder.y + 4.0 else side
	var elbow := _joint(shoulder, hand, 21.0, 21.0 if holding else 20.0, bend)
	_tapered_limb(shoulder, elbow, 4.2, 3.7, cloth.darkened(0.07), 4)
	_tapered_limb(elbow, hand, 3.7, 2.7, cloth, 5)
	var direction := (hand - elbow).normalized()
	if not BodyArt.ready(): draw_line(hand - direction * 5.5 + Vector2(-direction.y, direction.x) * 3.4, hand - direction * 5.5 - Vector2(-direction.y, direction.x) * 3.4, cloth.lightened(0.18), 1.4, true)
	if not BodyArt.limb(self, hand - direction * 1.2, hand + direction * 4.0, 2.5, CharacterArt.an_id(), 6):
		_limb(hand - direction * 1.0, hand + direction * 2.0, 2.7, skin)
		draw_circle(hand + Vector2(side * 2, -1), 1.8, skin.darkened(0.04), true, -1.0, true)


func _tapered_limb(a: Vector2, b: Vector2, ra: float, rb: float, color: Color, part: int = -1) -> void:
	if part >= 0 and BodyArt.limb(self, a, b, ra, CharacterArt.an_id(), part): return
	var axis := (b - a).normalized()
	var normal := Vector2(-axis.y, axis.x)
	draw_colored_polygon(PackedVector2Array([a + normal * ra, b + normal * rb, b - normal * rb, a - normal * ra]), color)
	draw_circle(a, ra, color, true, -1.0, true)
	draw_circle(b, rb, color, true, -1.0, true)
	draw_line(a + normal * ra * 0.65, b + normal * rb * 0.65, color.lightened(0.10), 0.7, true)


func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		pts.append(c + Vector2(cos(i * TAU / 24.0) * rx, sin(i * TAU / 24.0) * ry))
	WorldArt.polygon(self, pts, col, 0.95)


func _pos(id: String) -> String:
	if preview.has(id): return preview[id]
	return str(GameState.s.items.get(id, "stored"))


func _draw() -> void:
	_draw_shell()
	_draw_window()
	var shut := Withdrawal.level(GameState.s)
	if shut >= 2: _draw_blinds()
	_draw_right_wall()
	_draw_wall_items()
	_draw_rug()
	# Xếp theo chiều sâu rồi vẽ từ xa đến gần.
	var list: Array = [
		[2.2, _draw_kitchen], [2.1, _draw_cushion], [5.9, _draw_bed], [8.9, _draw_table], [13.0, _draw_boxes],
	]
	var cat: Dictionary = GameState.s.cat
	if cat.where == "room":
		list.append([5.3, _draw_bowls])
		var deep := (_cat_pos.y - ORIGIN.y) / UY if _cat_pos != Vector2.INF else 0.0  # x + y của phòng
		list.append([8.7 if int(cat.stage) == 0 and vigil == "" else deep + 0.06, _draw_cat])
	if cat.bed != "" and cat.where == "room":
		list.append([5.8 if cat.bed == "bed" else 3.3, _draw_cat_bed])
	if GameState.val("flags.layout") == "drawer": list.append([6.0, _draw_drawer])
	if GameState.val("flags.layout") == "box" or GameState.val("flags.cat_gift") == "box": list.append([9.4, _draw_play_box])
	if GameState.val("flags.corner") == "read": list.append([3.35, _draw_corner])
	if _pos("lamp") == "bed": list.append([5.75, _draw_floor_lamp])
	if _pos("cat_toy") == "floor": list.append([8.75, _draw_toy])
	if GameState.num("counts.tidy") == 0:
		list.append([8.8, _draw_scraps])
	if shut >= 1: list.append([10.6, _draw_mess_1])
	if shut >= 2: list.append([11.2, _draw_mess_2])
	if shut >= 3: list.append([8.0, _draw_mess_3])
	var info: Array = POSES.get(pose, POSES[""])
	if not (info[2] == "hidden" and not _walking):
		list.append([5.95 if (info[2] == "lie" and not _walking) else _an.x + _an.y + 0.2, _draw_an])
	list.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for item: Array in list:
		(item[1] as Callable).call()
	if vigil == "phone": draw_circle(p(5.3, 3.7, 36), 46, Color(0.65, 0.8, 1, 0.14 + 0.06 * sin(_t * 6.0)), true, -1.0, true)
	if shut >= 2: _draw_flies()
	_draw_bits()


func _draw_shell() -> void:
	if WorldArt.room_shell(self, Rect2(Vector2.ZERO, SIZE)): return
	var warm := clampf(traces() * 0.05, 0.0, 0.3)
	var left := Color("7f8494").lerp(Color("a08a86"), warm + 0.25)
	var right := Color("9296a3").lerp(Color("b59c90"), warm + 0.25)
	# bóng dưới nền và độ dày tường
	_poly([p(-0.15, D + 0.15, -14), p(-0.15, D + 0.15, 0), p(W + 0.15, D + 0.15, 0), p(W + 0.15, D + 0.15, -14)], Color("4a3b45"))
	_poly([p(W + 0.15, D + 0.15, -14), p(W + 0.15, D + 0.15, 0), p(W + 0.15, -0.15, 0), p(W + 0.15, -0.15, -14)], Color("3d313c"))
	_poly([p(-0.18, -0.18, H + 6), p(W + 0.15, -0.18, H + 6), p(W + 0.15, 0, H), p(0, 0, H), p(0, D + 0.15, H), p(-0.18, D + 0.15, H + 6)], Color("574a5c"))
	_wl(0, D, 0, H, left)
	_wr(0, W, 0, H, right)
	_wl(0, D, 0, 9, left.darkened(0.25))
	_wr(0, W, 0, 9, right.darkened(0.25))
	# vết ố hình quạt nan phía trên nệm
	_poly([p(0, 5.6, 205), p(0, 6.1, 214), p(0, 6.5, 206), p(0, 6.1, 190)], Color(left.darkened(0.12), 0.6))
	# sàn gạch
	_poly([p(0, 0), p(W, 0), p(W, D), p(0, D)], Color("9d7a68"))
	for i in range(0, 9):
		for j in range(0, 7):
			if (i + j) % 2 == 0:
				var x1 := minf(i + 1.0, W)
				_poly([p(i, j), p(x1, j), p(x1, j + 1), p(i, j + 1)], Color("a88572"))
	# vệt sáng cửa sổ trên sàn
	var sky := _sky()
	_poly([p(0.1, 0.8), p(0.1, 2.2), p(3.0, 3.2), p(3.0, 1.8)], Color(sky.lightened(0.4), 0.13))


func _sky() -> Color:
	var late := clampf((int(GameState.s.minutes) - 1060) / 110.0, 0.0, 1.0)
	var weather: String = DayDirector.info().get("weather", "clear") if Content.has_day(GameState.s.day) else "clear"
	var c := Color("e39a72")
	match weather:
		"cloudy": c = Color("8d8fa8")
		"rain": c = Color("6c7894")
		"sunset": c = Color("f5b060")
	return c.lerp(Color("2f3358"), late)


func _draw_window() -> void:
	var sky := _sky()
	_wl(0.5, 2.4, 78, 184, Color("e6d5bd"))
	_wl(0.62, 2.28, 86, 176, sky)
	# mảng tường đối diện chiếm gần hết khung
	_wl(0.62, 1.72, 86, 160, Color("5d5266"))
	for k in 5:
		draw_line(p(0, 0.62, 98 + k * 13), p(0, 1.72, 98 + k * 13), Color("514759"), 1.0, true)
	var lit := int(GameState.s.minutes) > 1080
	_wl(0.95, 1.3, 112, 140, Color("f3cf82") if lit else Color("453c50"))
	if lit:  # có người đi qua đi lại bên kia
		var who := 1.125 + sin(_t * 0.35) * 0.1
		draw_line(p(0, who, 113), p(0, who, 124), Color("7d5f58"), 5, true)
		draw_circle(p(0, who, 129), 3, Color("7d5f58"), true, -1.0, true)
	var weather: String = DayDirector.info().get("weather", "") if Content.has_day(GameState.s.day) else ""
	var fly := fmod(_t, 13.0) / 3.0
	if fly < 1.0 and weather != "rain":
		var bq := p(0, 0.7 + fly * 1.45, 166 + sin(fly * 9.0) * 3.0)
		var flap := sin(_t * 18.0) * 3.0
		draw_polyline(PackedVector2Array([bq + Vector2(-5, -flap), bq, bq + Vector2(5, -flap)]), Color("3d3550"), 1.8, true)
	if weather == "rain":
		for k in 14:
			var yy := 0.66 + fmod(k * 0.37, 1.58)
			var zz := 170.0 - fmod(_t * 90.0 + k * 37.0, 76.0)
			draw_line(p(0, yy, zz), p(0, yy + 0.02, zz - 8), Color(0.85, 0.9, 1, 0.55), 1.4, true)
	draw_line(p(0, 1.45, 86), p(0, 1.45, 176), Color("e6d5bd"), 4.0, true)
	_box(0, 0.42, 0.28, 2.48, 74, 80, Color("d9bf9f"))
	if _pos("curtain") == "window":
		for q: Array in [[0.4, 0.78, 1.0], [2.1, 2.5, -1.0]]:
			var air := (0.06 + 0.05 * sin(_t * 1.3 + q[0])) * (2.2 if pose == "window" else 1.0)
			_poly([p(0, q[0], 188), p(0, q[1], 188), p(air, q[1] + air * q[2], 78), p(air, q[0] + air * q[2], 78)], Color("6f93a6"))
			draw_line(p(0, (q[0] + q[1]) / 2.0, 188), p(air, (q[0] + q[1]) / 2.0 + air * q[2], 80), Color("5f8295"), 3, true)
		draw_line(p(0, 0.32, 189), p(0, 2.58, 189), INK, 4, true)
	if _pos("mug") == "sill": _mug(p(0.15, 2.2, 80))
	if GameState.s.plant.owned and GameState.s.plant.pos == "sill": _draw_plant(_plant_at())


func _draw_right_wall() -> void:
	# nhà tắm
	_wr(4.3, 5.8, 0, 166, Color("d8d3cf"))
	var bathing := pose == "bath" and not _walking
	_wr(4.42, 5.68, 0, 160, Color("f6e3b0") if bathing else Color("7da0a0"))
	_wr(4.6, 5.5, 92, 146, Color("fff3cf") if bathing else Color("a7c4c2"))
	draw_circle(p(5.52, 0, 74), 3.5, Color("e8dcc6"))
	if bathing:
		var sway := sin(_t * 2.2) * 0.06
		_limb(p(5.05 + sway, 0, 104), p(5.05 + sway * 0.5, 0, 96), 11, Color(0.45, 0.36, 0.4, 0.4))
		draw_circle(p(5.05 + sway, 0, 128), 9, Color(0.45, 0.36, 0.4, 0.4), true, -1.0, true)
		if act == "wash":  # hai tay vốc nước lên mặt
			var up := absf(sin(_act_t * 3.4)) * 22.0
			for x: float in [4.85, 5.25]: draw_circle(p(x + sway, 0, 104 + up), 4.5, Color(0.45, 0.36, 0.4, 0.5), true, -1.0, true)
		for k in 7:
			var q := fmod(_t * 0.25 + k * 0.143, 1.0)
			draw_circle(p(4.6 + k * 0.14, 0.1, 150 + q * 60), 6 + q * 9, Color(1, 1, 1, 0.22 * (1.0 - q)), true, -1.0, true)
	if GameState.num("counts.shower") > 0:  # khăn đã dùng, treo gọn cạnh cửa
		_wr(5.92, 6.3, 88, 126, Color("d98f78"))
		draw_line(p(5.88, 0, 126), p(6.34, 0, 126), Color("5b4c56"), 3.0, true)
	# cửa ra vào
	_wr(6.6, 8.2, 0, 172, Color("6b4f48"))
	_wr(6.72, 8.08, 0, 166, Color("ffdf9c"))  # đèn hành lang phía sau
	if _door_open > 0.02: _poly([p(6.72, 0.05), p(8.08, 0.05), p(8.08 + _door_open * 0.3, 1.9), p(6.2, 1.9)], Color(1, 0.85, 0.5, 0.2 * _door_open))
	var ax := lerpf(6.72, 7.62, _door_open)  # cánh cửa xoay quanh bản lề phải
	var ay := 1.15 * _door_open
	var leaf := func(u0: float, u1: float, z0: float, z1: float, c: Color) -> void:
		var q0 := Vector2(lerpf(ax, 8.08, u0), lerpf(ay, 0.0, u0))
		var q1 := Vector2(lerpf(ax, 8.08, u1), lerpf(ay, 0.0, u1))
		_poly([p(q0.x, q0.y, z1), p(q1.x, q1.y, z1), p(q1.x, q1.y, z0), p(q0.x, q0.y, z0)], c.darkened(0.18 * _door_open))
	leaf.call(0.0, 1.0, 0.0, 166.0, Color("9c6b53"))
	leaf.call(0.17, 0.83, 90.0, 148.0, Color("8a5c48"))
	leaf.call(0.17, 0.83, 18.0, 76.0, Color("8a5c48"))
	draw_circle(p(lerpf(ax, 8.08, 0.13), lerpf(ay, 0.0, 0.13), 80), 4.0, Color("e9c46a"))
	if Traces.on("tr_fruit"):  # bịch quýt treo ở tay nắm
		var k := p(lerpf(ax, 8.08, 0.13), lerpf(ay, 0.0, 0.13), 80)
		draw_line(k, k + Vector2(0, 12), Color("c9d6d2"), 2.0, true)
		for q: Vector2 in [Vector2(-5, 26), Vector2(5, 26), Vector2(0, 19), Vector2(-1, 32)]: draw_circle(k + q, 6.0, Color("e8923a"), true, -1.0, true)
		_ellipse(k + Vector2(0, 25), 13, 14, Color(0.85, 0.93, 0.92, 0.3))
		draw_rect(Rect2(k + Vector2(4, 8), Vector2(11, 9)), Color("f4e7c5"))
	_poly([p(6.7, 0.15), p(8.1, 0.15), p(8.1, 0.9), p(6.7, 0.9)], Color("6e7f7a"))
	if GameState.val("flags.flyer"):
		_wr(8.2, 8.44, 96, 122, Color("f4e7c5"))
	# đèn tuýp
	_wr(3.0, 5.2, 196, 204, Color("5b4c56"))
	_wr(3.1, 5.1, 190, 197, Color("fff6dc"))


func _draw_wall_items() -> void:
	match _pos("painting"):
		"bed":
			_wl(3.7, 5.3, 92, 158, Color("7a5644"))
			_wl(3.8, 5.2, 98, 152, Color("b9cfae"))
			_wl(3.8, 5.2, 98, 116, Color("7d9a6b"))
			_poly([p(0, 4.35, 98), p(0, 4.7, 98), p(0, 4.52, 118)], Color("e4cfa0"))
			for yy: float in [4.0, 4.95]:
				draw_circle(p(0, yy, 126), 9, Color("5d7d58"), true, -1.0, true)
		"door":
			_wr(5.9, 6.5, 134, 172, Color("7a5644"))
			_wr(5.96, 6.44, 138, 168, Color("b9cfae"))
			_wr(5.96, 6.44, 138, 149, Color("7d9a6b"))
	if GameState.val("flags.layout") == "high":  # kệ An tự đóng, nghiêng hai độ
		_poly([p(0, 2.7, 158), p(0, 3.6, 154), p(0.3, 3.6, 154), p(0.3, 2.7, 158)], WOOD.lightened(0.1))
		_poly([p(0.3, 2.7, 158), p(0.3, 3.6, 154), p(0.3, 3.6, 150), p(0.3, 2.7, 154)], WOOD.darkened(0.2))
		_box(0.05, 2.85, 0.25, 3.15, 157, 172, Color("5f83a0"))
		_box(0.05, 3.2, 0.25, 3.4, 156, 166, Color("d8a24f"))
	if _pos("photo") == "wall":
		_wl(2.6, 3.05, 112, 146, Color("f3ead8"))
		_wl(2.66, 2.99, 120, 142, Color("d9a679"))


func _draw_rug() -> void:
	var r := Rect2()
	var open := 1.0 - _drop if _drop_id == "rug" else 1.0  # thảm trải ra dần
	match _pos("rug"):
		"center": r = Rect2(3.0, 2.3, 3.8, 3.1)
		"bed": r = Rect2(2.5, 3.0, 1.6, 3.2)
		_: return
	r.size.y = maxf(0.8, r.size.y * open)
	var e := r.end
	_poly([p(r.position.x, r.position.y), p(e.x, r.position.y), p(e.x, e.y), p(r.position.x, e.y)], Color("a8564f"))
	var i := r.grow(-0.22)
	_poly([p(i.position.x, i.position.y), p(i.end.x, i.position.y), p(i.end.x, i.end.y), p(i.position.x, i.end.y)], Color("d9a26a"))
	i = r.grow(-0.38)
	_poly([p(i.position.x, i.position.y), p(i.end.x, i.position.y), p(i.end.x, i.end.y), p(i.position.x, i.end.y)], Color("b9655a"))


func _draw_kitchen() -> void:
	_box(1.6, 0, 4.0, 1.05, 0, 64, Color("8fa39b"))
	_box(1.55, 0, 4.05, 1.1, 64, 69, Color("dccbb0"))
	for x: float in [1.75, 2.9]:
		draw_line(p(x, 1.05, 56), p(x + 1.0, 1.05, 56), Color("6c7f78"), 2.0, true)
	# bếp điện + nồi
	_box(1.9, 0.25, 2.8, 0.85, 69, 73, Color("40394a"))
	var c := p(2.35, 0.55, 74)
	var soak := Traces.pot() and act != "cook"
	_ellipse(c, 17, 8, Color("e07a4a") if pose == "cook" and not _walking and not soak else Color("5a5163"))
	if soak:  # nồi cháy tối qua còn ngâm trong thau
		c = p(3.45, 0.55, 72)
		_ellipse(c + Vector2(0, 2), 27, 12, Color("5f8f9c"))
		_ellipse(c + Vector2(0, -2), 25, 10, Color("6b6a5c"))
	draw_rect(Rect2(c + Vector2(-15, -16), Vector2(30, 15)), Color("4b4347") if soak else Color("b9bfc6"))
	_ellipse(c + Vector2(0, -1), 15, 6, Color("3d363b") if soak else Color("a5abb3"))
	var boil := absf(sin(_t * 9.0)) * 2.5 if act == "cook" else 0.0
	_ellipse(c + Vector2(0, -16), 15, 6, Color("2a2428") if soak else Color("8a5f45") if act == "cook" else Color("d5d9de"))
	if act == "cook":
		for k in 4: draw_circle(c + Vector2(-8 + k * 5, -16 - absf(sin(_t * 7.0 + k * 1.7)) * 3.0), 1.8, Color("f3d9a0"), true, -1.0, true)
		_ellipse(c + Vector2(19, -4 - boil * 0.3), 13, 5, Color("d5d9de"))
	if pose == "cook" and not _walking and not soak:
		for k in 5 if act == "cook" else 2:
			var q := fmod(_t * 0.4 + k * 0.21, 1.0)
			draw_circle(c + Vector2(sin(_t + k * 2.0) * 5.0, -24 - q * 40), 4 + q * 7, Color(1, 1, 1, 0.28 * (1.0 - q)), true, -1.0, true)
	# kệ
	_box(1.8, 0, 3.8, 0.4, 118, 122, WOOD)
	for k in 2:  # hai cái bát
		_ellipse(p(2.1, 0.2, 124 + k * 5), 9, 4, Color("e9e4da"))
	var cooked := 0
	for d: String in GameState.s.dishes: cooked += int(GameState.s.dishes[d])
	if cooked >= 3:  # hay nấu thì có lọ gia vị
		for k in 3:
			var q := p(2.45 + k * 0.22, 0.2, 122)
			draw_rect(Rect2(q + Vector2(-4, -15), Vector2(8, 14)), [Color("c9573f"), Color("d8b24c"), Color("6d8a57")][k])
			draw_rect(Rect2(q + Vector2(-4, -18), Vector2(8, 4)), INK)
	if _pos("mug") == "shelf": _mug(p(3.55, 0.2, 122))
	if _pos("photo") == "shelf": _photo(p(3.2, 0.2, 122))


func _draw_cushion() -> void:
	if _pos("cushion") == "window":
		_lift("cushion")
		_box(0.3, 0.9, 1.5, 2.2, 0, 11, Color("d8a24f"))
		draw_set_transform(Vector2.ZERO)


func _draw_bed() -> void:
	_box(0.12, 2.75, 2.3, 6.8, 0, 17, Color("d8cfc4"))
	CharacterArt.shape(self, [p(0.35, 2.9, 22), p(2.05, 2.9, 22), p(2.05, 3.65, 22), p(0.35, 3.65, 22)], Color("f1e9dc"))
	draw_polyline(PackedVector2Array([p(0.43, 3.0, 23), p(1.2, 3.02, 25), p(1.94, 3.0, 23)]), Color("b9a98f"), 1, true)
	if not (pose == "lie" and not _walking):
		_box(0.1, 4.5, 2.34, 6.82, 9, 21, CLOTH)
		draw_line(p(0.1, 4.75, 21), p(2.34, 4.75, 21), CLOTH.lightened(0.3), 3.0, true)
		for yy: float in [5.1, 5.75, 6.35]:
			draw_polyline(PackedVector2Array([p(0.2, yy, 22), p(1.1, yy + 0.05, 23.5), p(2.2, yy - 0.03, 22)]), Color(CLOTH.darkened(0.23), 0.52), 1.1, true)
	if Traces.on("tr_dent") and not (pose == "lie" and not _walking):  # chỗ Mướp vừa nằm
		_ellipse(p(1.15, 5.95, 21), 27, 11, CLOTH.darkened(0.07))
		_ellipse(p(1.18, 6.0, 20), 20, 7, CLOTH.darkened(0.13))
	if GameState.val("flags.box_open"):  # quyển sổ bìa xanh cạnh gối
		_box(1.75, 3.8, 2.1, 4.2, 17, 20, Color("3f6f8c"))


func _draw_table() -> void:
	for q: Array in [[4.35, 3.05], [6.05, 3.05], [4.35, 4.35], [6.05, 4.35]]:
		_limb(p(q[0], q[1], 26), p(q[0], q[1], 0), 2.5, WOOD.darkened(0.35))
	_box(4.2, 2.95, 6.2, 4.45, 26, 32, WOOD)
	if _pos("photo") == "table": _photo(p(5.75, 3.2, 32))
	if GameState.s.plant.owned and GameState.s.plant.pos == "table": _draw_plant(_plant_at())
	if _pos("mug") == "table" and act != "drink": _mug(p(5.85, 3.95, 32))
	if _pos("lamp") == "table": _lamp(p(5.3, 3.15, 32), 26)
	if (GameState.s.done as Array).has("cook") and act != "eat":
		_bowl(p(4.85, 3.95, 32))
		if pose == "eat": _steam(p(4.85, 3.95, 46))
	if pose != "phone":
		_poly([p(5.2, 3.5, 33), p(5.42, 3.5, 33), p(5.42, 3.95, 33), p(5.2, 3.95, 33)], Color("2c2836"))


func _steam(c: Vector2) -> void:
	for k in 3:
		var q := fmod(_t * 0.45 + k * 0.33, 1.0)
		draw_circle(c + Vector2(sin(_t * 1.4 + k * 2.0) * 4.0, -q * 26), 2.5 + q * 4, Color(1, 1, 1, 0.25 * (1.0 - q)), true, -1.0, true)


## Ruồi quanh túi rác khi phòng bị bỏ mặc.
func _draw_flies() -> void:
	for k in 3:
		var c := p(7.2, 4.1, 58) + Vector2(cos(_t * (2.1 + k * 0.6) + k * 2.0) * (18 + k * 5), sin(_t * (3.0 + k * 0.4) + k) * 9)
		draw_circle(c, 1.5, Color("17161f"), true, -1.0, true)


func _bowl(c: Vector2) -> void:
	var fill := Color("e8b45a")
	match GameState.s.last_dish:
		"soup": fill = Color("e2694a")
		"veg": fill = Color("7fa65a")
		"rice": fill = Color("f0d58a")
		"bread": fill = Color("c98d52")
		"reheat": fill = Color("9a5a3c")
	if GameState.s.last_dish == "bread":
		_ellipse(c, 21, 9, Color("ece6da"))
		_ellipse(c + Vector2(-2, -5), 14, 6, fill)
		return
	_poly([c + Vector2(-18, -10), c + Vector2(18, -10), c + Vector2(9, 3), c + Vector2(-9, 3)], Color("d5dee0"))
	_ellipse(c + Vector2(0, -10), 18, 7, Color("eef2f1"))
	_ellipse(c + Vector2(0, -10), 14, 5, fill)
	if GameState.s.last_dish in ["noodle", "rice"]:
		_ellipse(c + Vector2(3, -11), 5, 2.5, Color("fff7e6"))
		_ellipse(c + Vector2(3, -11), 2.4, 1.4, Color("f09a34"))


func _mug(c: Vector2) -> void:
	draw_arc(c + Vector2(9, -8), 5, -1.4, 1.4, 10, Color("3f7f97"), 3.0, true)
	draw_rect(Rect2(c + Vector2(-8, -16), Vector2(16, 16)), Color("4c93ac"))
	_ellipse(c, 8, 3, Color("4c93ac"))
	_ellipse(c + Vector2(0, -16), 8, 3, Color("e9f1f0"))


func _photo(c: Vector2) -> void:
	_poly([c + Vector2(-11, -26), c + Vector2(11, -20), c + Vector2(11, 3), c + Vector2(-11, -3)], Color("f3ead8"))
	_poly([c + Vector2(-8, -21), c + Vector2(8, -17), c + Vector2(8, -2), c + Vector2(-8, -6)], Color("d9a679"))


func _plant_at() -> Vector2:
	return p(0.15, 0.88, 80) if GameState.s.plant.pos == "sill" else p(4.55, 3.2, 32)


func _draw_plant(c: Vector2) -> void:
	var pl: Dictionary = GameState.s.plant
	var lean := sin(_t * 1.1) * 1.2 + (sin(_t * 9.0) * 1.5 if act == "water" else 0.0)
	var green := Color("5f9a5c")
	var w := 11.0
	var h := 25.0
	if pl.health == "attention":
		green = Color("a3a763")
		w = 9.0
		h = 21.0
	elif pl.health == "recovering":
		green = Color("7ba35e")
		w = 10.0
	_limb(c + Vector2(0, -15), c + Vector2(lean, -h - 4), w, green)
	for k: float in [-0.5, 0.0, 0.5]:
		draw_line(c + Vector2(w * k, -16), c + Vector2(w * k * 0.9, -h - 9), green.darkened(0.2), 1.2, true)
		for z: float in [18.0, 25.0, 32.0]:
			if z < h + 8: draw_line(c + Vector2(w * k, -z), c + Vector2(w * k + (3.0 if k >= 0 else -3.0), -z - 3), Color("f3ecd0"), 1.0, true)
	var soil := Color("7d5f49") if int(pl.moisture) < CompanionController.DRY else Color("4a3328")
	_poly([c + Vector2(-13, -16), c + Vector2(13, -16), c + Vector2(9, 1), c + Vector2(-9, 1)], Color("c4694a"))
	_ellipse(c + Vector2(0, -16), 13, 4.5, Color("d47c5b"))
	_ellipse(c + Vector2(0, -16), 10.5, 3.2, soil)
	# thân mọc ra từ đất
	_limb(c + Vector2(0, -21), c + Vector2(0, -h - 2), w * 0.8, green)


## Rèm kín, chỉ còn một khe.
func _draw_blinds() -> void:
	_wl(0.35, 1.42, 76, 190, Color("4d4a5e"))
	_wl(1.46, 2.55, 76, 190, Color("4d4a5e"))
	for k in 7: draw_line(p(0, 0.5 + k * 0.31, 78), p(0, 0.5 + k * 0.31, 189), Color("403d50"), 3, true)


func _draw_mess_1() -> void:
	for q: Array in [[4.9, 5.75, Color("b5614c")], [5.35, 5.95, Color("d8a24f")]]:  # ly mì ăn dở
		var c := p(q[0], q[1], 0)
		_poly([c + Vector2(-10, -20), c + Vector2(10, -20), c + Vector2(7, 0), c + Vector2(-7, 0)], q[2])
		_ellipse(c + Vector2(0, -20), 10, 4, Color("efe6d6"))
		draw_line(c + Vector2(2, -20), c + Vector2(13, -33), Color("7a5644"), 2.5, true)


func _draw_mess_2() -> void:
	for q: Array in [[7.0, 3.9, 30.0], [7.45, 4.35, 24.0]]:  # túi rác chưa mang ra
		var c := p(q[0], q[1], 0)
		_ellipse(c + Vector2(0, -q[2] * 0.55), q[2] * 0.8, q[2] * 0.62, Color("37384a"))
		_ellipse(c + Vector2(-5, -q[2] * 0.75), q[2] * 0.3, q[2] * 0.2, Color("4b4d63"))
		_poly([c + Vector2(-7, -q[2] * 1.45), c + Vector2(7, -q[2] * 1.45), c + Vector2(3, -q[2]), c + Vector2(-3, -q[2])], Color("37384a"))


func _draw_mess_3() -> void:
	for q: Array in [[3.2, 3.6, Color("56657e")], [3.7, 3.95, Color("7d5c5c")], [2.95, 4.2, Color("5d6f62")]]:  # quần áo vứt trên sàn
		var c := p(q[0], q[1], 0)
		_poly([c + Vector2(-26, 0), c + Vector2(-12, -13), c + Vector2(8, -9), c + Vector2(27, -3), c + Vector2(14, 8), c + Vector2(-8, 9)], q[2])
		draw_line(c + Vector2(-12, -6), c + Vector2(12, 2), (q[2] as Color).darkened(0.25), 2.5, true)


## Sau kết ẩn, căn phòng không còn ai.
func _empty() -> bool: return vigil == "gone" or (vigil == "" and GameState.s.ended == "bat_can")


func _draw_cat() -> void:
	if _empty(): return
	if vigil != "":
		_ellipse(_cat_pos, 24, 8, Color(0, 0, 0, 0.16))
		var lying := vigil == "still" and not _cat_walk
		SceneArt.cat(self, _cat_pos, 1.0, "walk" if _cat_walk else ("loaf" if lying else "sit"), _cat_gait * 0.8 if _cat_walk else (1.0 if lying else _t), _cat_walk and not _cat_left)
		return
	var c := cat_at() if _cat_pos == Vector2.INF else _cat_pos
	if int(GameState.s.cat.stage) == 0:  # dưới gầm bàn: chỉ thấy bóng và hai đốm mắt
		_ellipse(c + Vector2(0, -8), 20, 11, Color("4a3a40"))
		if fmod(_t, 5.0) < 4.8:
			for sx: float in [-6.0, 6.0]: draw_circle(c + Vector2(sx - 3, -10), 3.0, Color("f2dc6e"), true, -1.0, true)
		return
	_ellipse(c, 24, 8, Color(0, 0, 0, 0.16))
	var how := "sit" if int(GameState.s.cat.stage) == 1 else "loaf"
	if _petting(): how = "loaf"
	elif act == "play": how = "pounce" if fmod(_act_t, 1.3) > 0.85 else "sit"
	elif _cat_walk: how = "walk"
	elif _cat_goal != Vector2.INF: how = "eat" if act == "feed" or _cat_goal.y < 1.9 and _cat_goal.x < 5.0 else "sit"
	elif fmod(_t, 17.0) > 12.5: how = "lick"
	SceneArt.cat(self, c, 1.0, how, _cat_gait * 0.8 if how == "walk" else _act_t if act == "play" else _t, not _cat_left and how in ["walk", "pounce"])


func _draw_cat_bed() -> void:
	var c := cat_bed_at()
	_ellipse(c, 33, 15, Color("8a5a62"))
	_ellipse(c + Vector2(0, -4), 29, 12, Color("b97f7f"))
	_ellipse(c + Vector2(0, -3), 21, 8, Color("e6cdb8"))


func _draw_bowls() -> void:
	for q: Array in [[4.1, 1.35, Color("c98d52")], [4.45, 1.35, Color("8fc3da")]]:
		var c := p(q[0], q[1], 0)
		_poly([c + Vector2(-10, -5), c + Vector2(10, -5), c + Vector2(7, 2), c + Vector2(-7, 2)], Color("d5dee0"))
		_ellipse(c + Vector2(0, -5), 10, 4, Color("eef2f1"))
		if vigil == "" and not _empty(): _ellipse(c + Vector2(0, -5), 7, 2.6, q[2])  # bát cạn trong kết ẩn


func _draw_drawer() -> void:
	_box(5.85, 0, 6.5, 0.7, 0, 56, Color("b98a5e"))
	for z: float in [10.0, 32.0]:
		_poly([p(5.92, 0.7, z + 17), p(6.43, 0.7, z + 17), p(6.43, 0.7, z), p(5.92, 0.7, z)], Color("cfa273"))
		draw_circle(p(6.17, 0.7, z + 9), 2.2, INK, true, -1.0, true)


func _draw_play_box() -> void:
	_carton(2.7, 6.1, 3.5, 6.8, 0, 26, Color("c39a6b"), true)


func _draw_corner() -> void:
	_box(0.15, 1.0, 0.5, 2.1, 0, 34, Color("c98a6a"))
	_box(0.5, 1.0, 1.7, 2.1, 0, 8, Color("d9a58a"))
	for k in 3: _box(1.95, 1.1, 2.3, 1.6, k * 5.0, k * 5.0 + 4.5, [Color("5f83a0"), Color("c4694a"), Color("6d8a57")][k])


func _lift(id: String) -> void:
	if _drop_id == id: draw_set_transform(Vector2(0, -90.0 * _drop * _drop))


func _draw_floor_lamp() -> void:
	_lift("lamp")
	_lamp(p(2.6, 3.05, 0), 46)
	draw_set_transform(Vector2.ZERO)


func _lamp(c: Vector2, h: float) -> void:
	_ellipse(c, 9, 4, INK)
	draw_line(c, c + Vector2(0, -h), INK, 3, true)
	for r: float in [44.0, 28.0]: draw_circle(c + Vector2(0, -h), r, Color(1, 0.8, 0.4, 0.10), true, -1.0, true)
	_poly([c + Vector2(-8, -h - 16), c + Vector2(8, -h - 16), c + Vector2(15, -h + 6), c + Vector2(-15, -h + 6)], Color("ffd98a"))


func _draw_toy() -> void:
	draw_line(p(3.1, 5.4, 1), p(3.9, 5.1, 3), Color("a97a4a"), 3, true)
	draw_line(p(3.9, 5.1, 3), p(4.1, 5.45, 1), Color("d8cfc4"), 1.4, true)
	draw_circle(p(4.1, 5.45, 4), 5, Color("e07a6a"), true, -1.0, true)


func _draw_boxes() -> void:
	var c := Color("c39a6b")
	if GameState.num("counts.tidy") > 0:
		_carton(7.0, 4.9, 8.2, 6.2, 0, 42, c)
		_carton(7.05, 4.95, 8.15, 6.1, 42, 78, c.lightened(0.05))
	else:
		_carton(7.1, 4.3, 8.2, 5.3, 0, 42, c)
		_carton(6.8, 5.6, 8.0, 6.7, 0, 38, c.lightened(0.05))
		if not GameState.val("flags.box_open"):
			_carton(7.15, 4.4, 8.1, 5.25, 42, 74, c.lightened(0.08))
	if GameState.val("flags.box_open") and GameState.num("counts.tidy") == 0:
		_carton(5.9, 5.9, 6.7, 6.7, 0, 30, c, true)


func _carton(x0: float, y0: float, x1: float, y1: float, z0: float, z1: float, c: Color, open: bool = false) -> void:
	_box(x0, y0, x1, y1, z0, z1, c)
	if open:
		_poly([p(x0 + 0.1, y0 + 0.1, z1), p(x1 - 0.1, y0 + 0.1, z1), p(x1 - 0.1, y1 - 0.1, z1), p(x0 + 0.1, y1 - 0.1, z1)], c.darkened(0.5))
	else:
		var m := (y0 + y1) / 2.0
		_poly([p(x0, m - 0.09, z1), p(x1, m - 0.09, z1), p(x1, m + 0.09, z1), p(x0, m + 0.09, z1)], Color("e5cfa4"))


func _draw_scraps() -> void:
	for q: Array in [[3.0, 5.7], [3.7, 6.3], [4.9, 5.6]]:
		_poly([p(q[0], q[1], 1), p(q[0] + 0.4, q[1] + 0.05, 3), p(q[0] + 0.35, q[1] + 0.4, 1), p(q[0] + 0.05, q[1] + 0.3, 4)], Color("e8e2d3"))


# ---------- An ----------

func _body_goal() -> Dictionary:
	var kind: String = "stand" if _walking else POSES.get(pose, POSES[""])[2]
	var goal := CharacterMotion.pose(kind, act, _act_t if act != "" else _t)
	if act == "pet" and _cat_pos.is_finite():
		var direction := signf(_cat_pos.x - p(_an.x, _an.y).x)
		goal.hip.x *= direction
		goal.spine.x *= direction
		goal.roll *= direction
		goal.tilt *= direction
		goal.bend *= direction
	return goal

func _update_body_pose(delta: float) -> void:
	var goal := _body_goal()
	if _body_pose.is_empty() or Settings.reduce_motion:
		_body_pose = goal.duplicate()
		_body_velocity.clear()
	else: CharacterMotion.advance(_body_pose, _body_velocity, goal, delta)

func _draw_an() -> void:
	if vigil != "" or _empty(): return
	var kind: String = "stand" if _walking else POSES.get(pose, POSES[""])[2]
	var f := p(_an.x, _an.y)
	var identity := CharacterArt.an_id()
	var profile := CharacterArt.profile(identity)
	var skin: Color = profile.skin
	var shirt: Color = profile.shirt
	var pants: Color = profile.pants
	if kind == "lie":
		var hd := p(1.2, 3.4, 34)
		if not BodyArt.head(self, hd + Vector2(0, 12), identity, -0.15, "sleep", _t): CharacterArt.face(self, hd, identity, 0.35, _t, false, "sleep")
		var up := sin(_t * 1.6) * 1.2
		_box(0.1, 4.0, 2.34, 6.82, 9, lerpf(20.0, 32.0, _settle) + up, CLOTH)
		draw_line(p(0.1, 4.25, 32 + up), p(2.34, 4.25, 32 + up), CLOTH.lightened(0.3), 3.0, true)
		return
	_ellipse(f, 24, 10, Color(0, 0, 0, 0.18))
	var painted_walk := smoothstep(0.0, 1.0, _walk_blend) if not Settings.reduce_motion and WalkingArt.ready() else 0.0
	BodyArt.opacity = 1.0 - painted_walk
	var motion := _body_pose if not _body_pose.is_empty() else _body_goal()
	var phase := fposmod(_gait, 1.0)
	var gait := phase * TAU
	var walk := _walk_blend if not Settings.reduce_motion else 0.0
	var breath: float = motion.breath
	var weight := 0.0
	var bob := -cos(gait * 2.0) * 0.8 * walk + breath * 0.3 * (1.0 - walk)
	var hip := f + Vector2(sin(gait) * 1.1 * walk + weight * 1.2, -61 - bob)
	hip += (motion.hip as Vector2) * (1.0 - walk)
	var sitting := smoothstep(0.0, 1.0, _settle) if kind == "sit" else 0.0
	if kind == "sit":
		if pose == "window" and _pos("cushion") == "window": f.y -= 10
		hip = f + Vector2(weight * 0.5, lerpf(-61.0, -18.0, sitting))
		hip += motion.hip as Vector2
		var knee_l := f + Vector2(-7, -31).lerp(Vector2(-23, -9), sitting)
		var knee_r := f + Vector2(7, -31).lerp(Vector2(22, -7), sitting)
		var foot_l := f + Vector2(-6, -2).lerp(Vector2(7, 1), sitting)
		var foot_r := f + Vector2(6, -1).lerp(Vector2(-9, 3), sitting)
		_tapered_limb(hip + Vector2(-5, 1), knee_l, 5.3, 4.5, pants.darkened(0.04), 7)
		_tapered_limb(hip + Vector2(5, 1), knee_r, 5.3, 4.5, pants, 7)
		_tapered_limb(knee_l, foot_l, 4.5, 3.0, pants.lightened(0.06), 8)
		_tapered_limb(knee_r, foot_r, 4.5, 3.0, pants.lightened(0.03), 8)
		_ellipse(foot_l + Vector2(1, 0), 5, 2.5, Color("a98b72"))
		_ellipse(foot_r + Vector2(-1, 0), 5, 2.5, Color("a98b72"))
	else:
		for side: float in [-1, 1]:
			var foot := f + Vector2(side * 6.5, -2 + side * 0.7)
			if walk > 0.0:
				var step := fposmod(phase + (0.5 if side > 0 else 0.0), 1.0)
				var stride := (lerpf(14, -14, step / 0.62) if step < 0.62 else lerpf(-14, 14, smoothstep(0, 1, (step - 0.62) / 0.38))) * walk
				var lift := (0.0 if step < 0.62 else sin((step - 0.62) / 0.38 * PI) * 5.0) * walk
				foot += _step_dir * stride - Vector2(0, lift)
			var socket := hip + Vector2(side * 5, 0)
			var knee := _joint(socket, foot, 31, 31, -side * 0.35)
			_tapered_limb(socket, knee, 5.0, 4.0, pants.darkened(0.06 if side < 0 else 0.0), 7)
			_tapered_limb(knee, foot, 4.0, 2.8, pants, 8)
			if not BodyArt.shoe(self, foot, identity, _face): _limb(foot + Vector2(-2, 0), foot + Vector2(4, 1), 2.8, Color("424748"))
	var mood := Atmosphere.tone()
	var slouch := 2.0 if mood == "buon" else 3.0 if mood == "kinh_di" else 0.0
	var lean := Vector2(_step_dir.x * walk * 2.0 - weight * 0.8, 0)
	lean += (motion.spine as Vector2) * (1.0 - walk)
	var neck := hip + Vector2(0, -38 + slouch + breath * 0.35) + lean
	var head := neck + Vector2(_face * walk * 1.5, -12)
	var shoulder_roll: float = sin(gait + 0.35) * walk * 0.9 + motion.roll * (1.0 - walk)
	var shoulder_l := neck + Vector2(-13.0, 7 + shoulder_roll)
	var shoulder_r := neck + Vector2(13.0, 7 - shoulder_roll)
	var back := kind == "back"
	var hand_l := hip + Vector2(-15, 14)
	var hand_r := hip + Vector2(15, 13)
	if kind == "phone":
		hand_l = hip + Vector2(-3, -18)
		hand_r = hip + Vector2(5 + sin(_t * 2.2) * 0.3, -18)
	elif back:
		hand_l = neck + Vector2(-18, 22)
		hand_r = neck + Vector2(18, 23)
	elif kind == "sit":
		hand_l = hip + Vector2(-15, lerpf(14.0, 6.0, sitting))
		hand_r = hip + Vector2(14, lerpf(13.0, 8.0, sitting))
	# The opposite arm follows the planted leg, using distance-based gait too.
	var swing := sin(gait - 0.45) * walk
	hand_l += Vector2(swing * 6.0, -swing * 2.0)
	hand_r += Vector2(-swing * 6.0, swing * 2.0)
	var hold := _hands(neck, head, hip, hand_l, hand_r)
	var reach := 41.5 if act in ["read", "eat", "drink"] or kind == "phone" else 40.5
	hand_l = shoulder_l + (hold[0] - shoulder_l).limit_length(reach)
	hand_r = shoulder_r + (hold[1] - shoulder_r).limit_length(reach)
	# Rear arm is occluded at the shoulder instead of pasted across the chest.
	_arm(shoulder_l, hand_l, 1.0, shirt.darkened(0.03), skin)
	var neck_color := skin.darkened(0.025)
	neck_color.a = BodyArt.opacity
	CharacterArt.shape(self, [neck + Vector2(-3.8, -7), neck + Vector2(3.8, -7), neck + Vector2(4.5, 9), neck + Vector2(-4.5, 9)], neck_color, false)
	if not BodyArt.torso(self, neck, hip, identity, shoulder_roll, back, motion.bend, breath): CharacterArt.shirt(self, neck, hip, identity, shoulder_roll, back)
	_arm(shoulder_r, hand_r, -1.0, shirt, skin)
	if painted_walk < 0.5: _draw_tool(hand_l, hand_r, head)
	if kind == "phone" and painted_walk < 0.5:
		var phone := (hand_l + hand_r) * 0.5
		draw_style_box(UiKit.box(Color("2c2836"), 1.5, 0), Rect2(phone + Vector2(-4, -8), Vector2(8, 13)))
	var head_tilt: float = motion.tilt - lean.x * 0.006
	if Settings.reduce_motion: head_tilt = 0.0
	var view := "back" if back else "down" if kind == "phone" or act == "read" else "front"
	var neck_base := neck + Vector2(_face * walk * 1.5, 2.5)
	if not BodyArt.head(self, neck_base, identity, head_tilt, view, _t, _face):
		if back:
			CharacterArt.face(self, head, identity, 0.29, _t, false, "back")
		else:
			draw_set_transform(head, head_tilt)
			CharacterArt.face(self, Vector2.ZERO, identity, 0.38, _t, false, view)
			draw_set_transform(Vector2.ZERO)
	BodyArt.opacity = 1.0
	if painted_walk > 0.0: WalkingArt.draw(self, f, identity, _gait, _face, painted_walk)


## Hai bàn tay theo động tác đang làm. Tay đưa mượt vì mọi quỹ đạo đều là hàm liên tục theo thời gian.
func _hands(neck: Vector2, head: Vector2, hip: Vector2, l: Vector2, r: Vector2) -> Array[Vector2]:
	var t := _act_t
	if _walking: return [l, r]
	var into := smoothstep(0.0, 0.45, t)
	var a := l
	var b := r
	match act:
		"cook":
			a = neck + Vector2(-20, 16)
			b = neck + Vector2(24 + cos(t * 3.2) * 3.0, -18 + sin(t * 3.2) * 2.0)
		"wipe": a = neck + Vector2(-35 + sin(t * 4.2) * 11.0, -13 - sin(t * 4.2) * 5.0)
		"water":
			var side := signf(_plant_at().x - neck.x)
			var at := _spout() + Vector2(-side * 22, 9 + sin(t * 2.0))
			at = neck + (at - neck).limit_length(50.0)
			if side < 0.0: a = at
			else: b = at
		"eat", "drink":
			var q := CharacterMotion.sip(t)
			a = hip + Vector2(-8, -12) if act == "eat" else l
			b = (hip + Vector2(8, -14)).lerp(head + Vector2(18, 18), q) + Vector2(5, -3) * sin(q * PI)
		"read":
			a = hip + Vector2(-10, -4)
			b = hip + Vector2(10, -4) + Vector2(-10, -3) * _flip()
		"tidy":
			a = hip + Vector2(-20 + sin(t * 4.0) * 5.0, 4 + absf(sin(t * 4.0)) * -9.0)
			b = hip + Vector2(20 + sin(t * 4.0 + 1.5) * 5.0, 4 + absf(sin(t * 4.0 + 1.5)) * -12.0)
		"feed": b = hip + Vector2(34, -20 + sin(t * 13.0) * 2.0)
		"pet": if _petting(): b = _cat_pos + Vector2(2 + sin(t * 2.2) * 7.0, -20 + cos(t * 2.2) * 1.5)
		"call": b = head + Vector2(15, 12)
		"play": b = neck + Vector2(24 + sin(t * 3.1) * 5.0, 6 + cos(t * 2.3) * 5.0)
	return [l.lerp(a, into), r.lerp(b, into)]


## Mướp đã tới bên cạnh và chịu cho vuốt.
func _petting() -> bool: return act == "pet" and not _cat_walk and _cat_goal != Vector2.INF


## Đầu vòi bình tưới, ngay trên mép chậu, về phía An đứng.
func _spout() -> Vector2:
	var c := _plant_at()
	return c + Vector2(8.0 * signf(p(_an.x, _an.y).x - c.x), -37)


## Lật trang: 0 phần lớn thời gian, vút lên 1 rồi về mỗi 3,2 giây.
func _flip() -> float: return CharacterMotion.page(_act_t)


func _draw_tool(l: Vector2, r: Vector2, head: Vector2) -> void:
	if _walking: return
	match act:
		"cook": draw_line(r, p(2.35, 0.55, 91) + Vector2(cos(_act_t * 5.0) * 7.0, sin(_act_t * 5.0) * 2.0), Color("7a5644"), 3.0, true)
		"wipe": _poly([l + Vector2(-9, -6), l + Vector2(9, -7), l + Vector2(11, 5), l + Vector2(-8, 6)], Color("e6c9a0"))
		"water":
			var tip := _spout()
			var h := l if l.distance_to(tip) < r.distance_to(tip) else r
			_poly([h + Vector2(-8, -9), h + Vector2(8, -9), h + Vector2(8, 7), h + Vector2(-8, 7)], Color("6f93a6"))
			if _act_t > 0.35: draw_line(h, tip, Color("6f93a6"), 4.0, true)
		"eat":
			_poly([l + Vector2(-6, -7), l + Vector2(20, -7), l + Vector2(14, 5), l + Vector2(0, 5)], Color("eef2f1"))
			_ellipse(l + Vector2(7, -7), 13, 4, Color("e8b45a"))
			_steam(l + Vector2(7, -12))
			for k: float in [0.0, 3.0]: draw_line(r + Vector2(k, 2), r + Vector2(-10 + k, -9), Color("7a5644"), 1.8, true)
		"drink":
			draw_rect(Rect2(r + Vector2(-7, -8), Vector2(9, 10)), Color("4c93ac"))
			_ellipse(r + Vector2(-2.5, -8), 4.5, 1.7, Color("e9f1f0"))
			draw_arc(r + Vector2(2, -3), 3, -PI / 2, PI / 2, 10, Color("4c93ac"), 1.5, true)
		"read":
			var c := l + Vector2(13, -6)
			_poly([c + Vector2(-19, -6), c + Vector2(0, -2), c + Vector2(0, 13), c + Vector2(-19, 9)], Color("f3ead8"))
			_poly([c + Vector2(19, -6), c + Vector2(0, -2), c + Vector2(0, 13), c + Vector2(19, 9)], Color("e6dac3"))
			for k in 3: draw_line(c + Vector2(-16, -1 + k * 3.5), c + Vector2(-4, 1.5 + k * 3.5), Color("b9a98f"), 1.0, true)
			var q := _flip()
			if q > 0.0: _poly([c + Vector2(0, -2), c + Vector2(19 - 34 * q, -8 - 12 * sin(q * PI)), c + Vector2(19 - 34 * q, 7 - 12 * sin(q * PI)), c + Vector2(0, 13)], Color("fffaf0"))
		"feed": _poly([r + Vector2(-5, -12), r + Vector2(9, -9), r + Vector2(7, 6), r + Vector2(-6, 4)], Color("c98d52"))
		"play":
			var tip := r + Vector2(26, -22)
			draw_line(r, tip, Color("a97a4a"), 3.0, true)
			var end := _wand()
			draw_polyline(PackedVector2Array([tip, tip.lerp(end, 0.5) + Vector2(4, 8), end]), Color("d8cfc4"), 1.4, true)
			draw_circle(end, 5, Color("e07a6a"), true, -1.0, true)

