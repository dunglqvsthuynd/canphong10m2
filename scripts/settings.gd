extends Node
## Tùy chọn của người chơi, lưu tách khỏi hành trình.

const PATH := "user://settings.json"

var text_speed: float = 45.0   ## ký tự/giây; 0 = hiện cả câu ngay
var font_size: int = 28
var reduce_motion: bool = false
var fullscreen: bool = false
var music: float = 0.7        ## 0 = tắt
var sound: float = 0.7        ## tiếng động và tiếng mưa; 0 = tắt
var harder: bool = true       ## trò chơi khó dần; tắt thì giữ mức dễ
var haptic: bool = true       ## rung nhẹ


func _ready() -> void:
	if FileAccess.file_exists(PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			text_speed = float(d.get("text_speed", text_speed))
			font_size = int(d.get("font_size", font_size))
			reduce_motion = bool(d.get("reduce_motion", reduce_motion))
			music = float(d.get("music", music))
			sound = float(d.get("sound", 0.0 if music <= 0.0 else sound))  # bản cũ chỉ có một nút tắt chung
			harder = bool(d.get("harder", harder))
			haptic = bool(d.get("haptic", haptic))
			fullscreen = bool(d.get("fullscreen", fullscreen))
	apply()


func apply() -> void:
	if DisplayServer.get_name() == "headless":
		return
	# Android follows the immersive export setting; the desktop window preference
	# must not bring the status/navigation bars back over the game.
	if OS.has_feature("android"):
		return
	var full: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if full != fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)


func store() -> void:
	apply()
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"text_speed": text_speed, "font_size": font_size,
			"reduce_motion": reduce_motion, "music": music, "sound": sound, "haptic": haptic, "harder": harder, "fullscreen": fullscreen}, "\t"))
