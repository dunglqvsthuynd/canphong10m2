extends Node
## Tiếng động và rung. Tự nhìn trạng thái căn phòng rồi phát tiếng (An bước, bếp bật, cửa mở...), nên phần hình không cần biết tới nó.
## Tiếng do tools/make_foley.py tạo. Tắt bằng Settings.sound / Settings.haptic.

const DIR := "res://assets/audio/td/"
const LOOPS: Array[String] = ["xeo", "soi", "rot", "voi", "tam", "gu", "roc_giay", "re", "bai_hat", "phong", "de", "quan", "ngo"]
## Việc của An -> [tiếng lúc bắt đầu, vòng lặp, tiếng nhắc lại, số giây giữa hai lần nhắc]
const ACTS := {
	"cook": ["dat", "xeo", "thia", 0.7], "eat": ["dat", "", "thia", 1.0], "drink": ["uong", "", "", 0.0], "read": ["giay", "", "giay", 3.2],
	"tidy": ["thung", "", "thung", 1.5], "wipe": ["lau", "", "lau", 1.3], "water": ["", "rot", "", 0.0], "wash": ["", "voi", "", 0.0],
	"feed": ["hat", "", "", 0.0], "pet": ["", "gu", "", 0.0], "call": ["", "", "meo", 1.2], "play": ["meo_1", "", "", 0.0]}

var last := ""             ## tiếng vừa phát, cho bài kiểm tra
var enabled := true
var count := {}            ## tên -> số lần đã phát
var _cache := {}
var _voices: Array[AudioStreamPlayer] = []
var _loops := {}
var _held := {}            ## tên -> [độ to, khung hình cuối]
var _scene: Node
var _act := ""
var _again := 0.0
var _step := 0
var _step_at := 0.0
var _door := false
var _open := false
var _lit := true
var _bright := 1.0
var _page := -1
var _coins := 0
var _t := 0.0
var _far_at := 7.0         ## lúc có tiếng vọng từ ngoài vào
var _cat_at := 14.0


func _ready() -> void:
	for i in 10:
		var a := AudioStreamPlayer.new()
		add_child(a)
		_voices.append(a)
	for n in LOOPS:
		var a := AudioStreamPlayer.new()
		var w := _load(n)
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * w.mix_rate)
		a.stream = w
		a.volume_linear = 0.0
		add_child(a)
		_loops[n] = a
	get_tree().node_added.connect(func(n: Node) -> void:
		if n is BaseButton: (n as BaseButton).pressed.connect(func() -> void:
			play("cham")
			buzz(8, 0.35)))


func _load(n: String) -> AudioStreamWAV:
	if not _cache.has(n): _cache[n] = load(DIR + n + ".wav")
	return _cache[n]


## Phát một tiếng. Tên "thia", "buoc", "meo" tự chọn một kiểu trong nhóm.
func play(n: String, loud: float = 1.0) -> void:
	if not enabled: return
	last = n
	count[n] = int(count.get(n, 0)) + 1
	if Settings.sound <= 0.0: return
	var file := n
	if n in ["thia", "meo"]: file = "%s_%d" % [n, randi() % 3]
	elif n == "buoc": file = "buoc_%d" % (randi() % 4)
	var free := _voices[0]
	for a in _voices:
		if not a.playing:
			free = a
			break
	free.stream = _load(file)
	free.pitch_scale = randf_range(0.94, 1.06)
	free.volume_linear = loud * Settings.sound * 1.4
	free.play()


func buzz(ms: int, strength: float = 0.6) -> void:
	if enabled and Settings.haptic: Input.vibrate_handheld(ms, strength)


func hit(n: String, loud: float, ms: int) -> void:
	play(n, loud)
	buzz(ms)


## Giữ một vòng tiếng trong khung hình này; thôi gọi thì tiếng tự nhỏ dần.
func hold(n: String, loud: float) -> void: _held[n] = [loud, Engine.get_process_frames()]


func _process(delta: float) -> void:
	_t += delta
	var want := {}
	var g := get_tree().current_scene
	if g != _scene:
		_scene = g
		_act = ""
		_page = -1
		_coins = int(GameState.s.coins)
		if g and g.get("room") is RoomPresenter: _lit = g.room._lamp_on
	if g and g.get("room") is RoomPresenter and not Music.hush: _listen(g, g.room, want, delta)
	for n: String in _held:
		if Engine.get_process_frames() - int(_held[n][1]) <= 2: want[n] = maxf(want.get(n, 0.0), _held[n][0])
	for n: String in _loops:
		var a: AudioStreamPlayer = _loops[n]
		a.volume_linear = move_toward(a.volume_linear, float(want.get(n, 0.0)) * Settings.sound * 1.4, delta * (0.8 if n in ["phong", "de", "ngo", "quan"] else 4.0))
		if a.volume_linear > 0.0 and not a.playing: a.play()
		elif a.volume_linear <= 0.0 and a.playing: a.stop()


func _listen(g: Node, r: RoomPresenter, want: Dictionary, delta: float) -> void:
	var away: String = g.alley.kind if g.get("alley") and g.alley.visible else ""
	if away == "lunch": want["quan"] = 1.0
	elif away in ["alley", "porch"]: want["ngo"] = 1.0
	else:
		want["phong"] = 1.0
		if Content.has_day(GameState.s.day) and DayDirector.info().get("weather", "") != "rain": want["de"] = 1.0
	if r._lamp_on != _lit:
		_lit = r._lamp_on
		if away == "": play("cong_tac")
	if not r._lamp_on and r.modulate.r > 0.5 and _bright <= 0.5: play("den_chop")
	_bright = r.modulate.r
	if g.get("dialogue") == null: return   # màn hình chính: chỉ có tiếng nền
	# bước chân
	if r._walking and away == "":
		var k := int(floorf(r._gait * 2.0))
		if k != _step and _t - _step_at > 0.13:
			_step_at = _t
			play("buoc", 0.6)
		_step = k
	# cửa
	if (r._door_goal > 0.0) != _door:
		_door = r._door_goal > 0.0
		if _door: play("cua_ket")
	if _open and r._door_open <= 0.02: play("cua_dong", 0.8)
	_open = r._door_open > 0.02
	# việc đang làm
	if r.act != _act:
		_act = r.act
		var q: Array = ACTS.get(_act, ["", "", "", 0.0])
		if q[0] != "": play(q[0], 0.8)
		_again = float(q[3])
	if ACTS.has(_act):
		var q: Array = ACTS[_act]
		if q[1] != "" and not (g.mini.visible and q[1] == "xeo"): want[q[1]] = 0.8
		_again -= delta
		if q[2] != "" and _again <= 0.0 and not g.mini.visible:
			_again = float(q[3]) * randf_range(0.8, 1.5)
			play(q[2], 0.55)
	if r.pose == "bath" and not r._walking and _act == "": want["tam"] = 0.8
	# thoại: tin nhắn tới thì máy rung, còn lại là tiếng lật trang rất nhỏ
	var d: DialoguePanel = g.dialogue
	if d.visible and d._revision != _page:
		if d._context.text == "Tin nhắn" and d._who.text not in ["An", "Lời kể"]: hit("dien_thoai", 0.6, 90)
		else: play("giay", 0.25)
	_page = d._revision if d.visible else -1
	if int(GameState.s.coins) < _coins: play("xu")
	_coins = int(GameState.s.coins)
	_outside(delta, away)


## Tiếng đời sống xung quanh: thưa, nhỏ, không đoán trước được.
func _outside(delta: float, away: String) -> void:
	_far_at -= delta
	if _far_at <= 0.0:
		_far_at = randf_range(11.0, 26.0) * (2.0 if Atmosphere.tone() == "kinh_di" else 1.0)
		if away not in ["lunch", "office"]: play(["xe", "xe", "cho", "tivi", "tivi", "chim"][randi() % (6 if int(GameState.s.minutes) < 1110 else 5)], 0.9)
	if GameState.s.cat.where != "room" or away != "": return
	_cat_at -= delta
	if _cat_at <= 0.0:
		_cat_at = randf_range(25.0, 60.0)
		play("meo", 0.35 + 0.1 * int(GameState.s.cat.stage))
