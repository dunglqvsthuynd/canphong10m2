extends Node
## Nhạc nền theo sắc thái (Atmosphere.tone), chuyển bằng cách mờ chồng. Âm thanh do tools/make_music.py tạo.

const FADE := 2.5

var playing: String = ""
var hush: bool = false   ## im hẳn, chỉ còn tiếng động
var _beds: Dictionary = {}
var _rain: AudioStreamPlayer
var _sfx: AudioStreamPlayer


func _ready() -> void:
	for t in Atmosphere.TONES: _beds[t] = _bed({"vui": "yen", "buon": "buon", "kinh_di": "u_uat"}[t])
	_rain = _bed("mua")
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)


func _bed(file: String) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new()
	var w: AudioStreamWAV = load("res://assets/audio/%s.wav" % file)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = int(w.get_length() * w.mix_rate)
	a.stream = w
	a.volume_linear = 0.0
	add_child(a)
	return a


func _process(delta: float) -> void:
	playing = Atmosphere.tone()
	for t: String in _beds: _toward(_beds[t], Settings.music if t == playing and not hush else 0.0, delta)
	var s := GameState.s
	var wet: bool = Atmosphere.forced == "" and Content.has_day(s.day) and DayDirector.info().weather == "rain"
	_toward(_rain, Settings.sound * 0.8 if wet and not hush else 0.0, delta)


func _toward(a: AudioStreamPlayer, goal: float, delta: float) -> void:
	a.volume_linear = move_toward(a.volume_linear, goal, delta / FADE)
	if a.volume_linear > 0.0 and not a.playing: a.play()
	elif a.volume_linear <= 0.0 and a.playing: a.stop()


## Ra khỏi game thì im, quay lại thì tiếp.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED: AudioServer.set_bus_mute(0, true)
	elif what == NOTIFICATION_APPLICATION_RESUMED: AudioServer.set_bus_mute(0, false)


func sfx(file: String) -> void:
	if Settings.sound <= 0.0: return
	_sfx.stream = load("res://assets/audio/%s.wav" % file)
	_sfx.volume_linear = minf(1.0, Settings.sound * 1.4)
	_sfx.play()
