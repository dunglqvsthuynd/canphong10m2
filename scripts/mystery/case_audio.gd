class_name CaseAudio
extends Node
## Separate music, ambience, UI and room-effect buses with a common safety limiter.

var room := "room"
var reading := false
var menu := true
var _music: AudioStreamPlayer
var _rain: AudioStreamPlayer
var _flow: AudioStreamPlayer
var _voices: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}
var _last_ui := 0
const DIR := "res://assets/audio/mystery/"

func _ready() -> void:
	Music.hush = true
	Music.set_process(false)
	for child: Node in Music.get_children():
		if child is AudioStreamPlayer: child.stop()
	Foley.enabled = false
	Foley.set_process(false)
	Taps.set_process_input(false)
	Taps._pad.hide()
	_bus("CaseMaster", "Master")
	_bus("CaseMusic", "CaseMaster")
	_bus("CaseAir", "CaseMaster")
	_bus("CaseUI", "CaseMaster")
	_bus("CaseFoley", "CaseMaster")
	var master_index := AudioServer.get_bus_index("CaseMaster")
	if AudioServer.get_bus_effect_count(master_index) == 0:
		var limiter := AudioEffectLimiter.new()
		limiter.ceiling_db = -1.5
		AudioServer.add_bus_effect(master_index, limiter)
		var reverb := AudioEffectReverb.new()
		reverb.room_size = 0.55
		reverb.wet = 0.12
		reverb.dry = 1.0
		AudioServer.add_bus_effect(AudioServer.get_bus_index("CaseFoley"), reverb)
	_music = _player("CaseMusic")
	var music: AudioStreamOggVorbis = load(DIR + "night.ogg")
	music.loop = true
	_music.stream = music
	_music.volume_linear = 0
	_music.play()
	_rain = _player("CaseAir")
	var rain: AudioStreamWAV = load("res://assets/audio/mua.wav")
	rain.loop_mode = AudioStreamWAV.LOOP_FORWARD
	rain.loop_end = int(rain.get_length() * rain.mix_rate)
	_rain.stream = rain
	_rain.volume_linear = 0
	_rain.play()
	for i in 8: _voices.append(_player("CaseFoley"))
	_flow = _player("CaseFoley")

func water_flow(enabled: bool) -> void:
	if not is_instance_valid(_flow): return
	if not enabled or Settings.sound <= 0:
		_flow.stop()
		return
	if _flow.stream == null:
		var stream: AudioStreamWAV = load("res://assets/audio/td/rot.wav").duplicate()
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
		_flow.stream = stream
	_flow.volume_linear = Settings.sound * 0.28
	if not _flow.playing: _flow.play()

func _bus(bus_name: String, target: String) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0: return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, target)

func _player(bus_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus_name
	add_child(player)
	return player

func _process(delta: float) -> void:
	var music_goal: float = Settings.music * (0.66 if menu else (0.40 if reading else 0.60))
	_music.volume_linear = move_toward(_music.volume_linear, music_goal, delta * 0.28)
	var rain_goal: float = Settings.sound * {"room": 0.10, "hall": 0.21, "kitchen": 0.09, "shrine": 0.055, "archive": 0.045, "roof": 0.30}.get(room, 0.12)
	if reading: rain_goal *= 0.68
	_rain.volume_linear = move_toward(_rain.volume_linear, rain_goal, delta * 0.12)
	# Updating the bus gains also silences already-playing tails immediately.
	AudioServer.set_bus_mute(AudioServer.get_bus_index("CaseMusic"), Settings.music <= 0)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("CaseFoley"), Settings.sound <= 0)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("CaseUI"), Settings.sound <= 0)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("CaseAir"), Settings.sound <= 0)

func play(cue: String, pitch: float = 1.0) -> void:
	if Settings.sound <= 0: return
	var name: String = {"cua_ket": "unlock", "dat": "pickup", "giay": "page", "buoc_0": "travel", "thia_0": "bell", "thia_1": "bell", "thia_2": "bell"}.get(cue, cue)
	if name == "tap":
		if Time.get_ticks_msec() - _last_ui < 55: return
		_last_ui = Time.get_ticks_msec()
	if not _cache.has(name):
		var path := DIR + name + ".wav"
		if not ResourceLoader.exists(path): return
		_cache[name] = load(path)
	var voice := _voices[0]
	for player: AudioStreamPlayer in _voices:
		if not player.playing: voice = player; break
	voice.stream = _cache[name]
	voice.bus = "CaseUI" if name in ["tap", "page", "error"] else "CaseFoley"
	voice.pitch_scale = pitch
	voice.volume_linear = Settings.sound * (0.72 if name == "tap" else 0.9)
	voice.play()
	if name == "unlock" and Settings.haptic and OS.has_feature("android"): Input.vibrate_handheld(18, 0.3)

func stop_all() -> void:
	set_process(false)
	if is_instance_valid(_music): _music.stop(); _music.stream = null
	if is_instance_valid(_rain): _rain.stop(); _rain.stream = null
	if is_instance_valid(_flow): _flow.stop(); _flow.stream = null
	for player: AudioStreamPlayer in _voices:
		player.stop()
		player.stream = null

func _exit_tree() -> void:
	stop_all()
