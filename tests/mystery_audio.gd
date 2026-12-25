extends Node

func _ready() -> void:
	var old_music: float = Settings.music
	var old_sound: float = Settings.sound
	Settings.music = 0.7
	Settings.sound = 0.7
	var audio := CaseAudio.new()
	add_child(audio)
	var recorder := AudioEffectRecord.new()
	recorder.format = AudioStreamWAV.FORMAT_16_BITS
	var bus := AudioServer.get_bus_index("CaseMaster")
	AudioServer.add_bus_effect(bus, recorder)
	recorder.set_recording_active(true)
	for cue: String in ["tap", "page", "unlock", "bell", "error", "knock", "match"]:
		audio.play(cue)
		await get_tree().create_timer(0.6).timeout
	audio.water_flow(true)
	await get_tree().create_timer(0.4).timeout
	audio.water_flow(false)
	if audio._flow.playing:
		push_error("Water sound did not stop on release")
		get_tree().quit(1)
		return
	recorder.set_recording_active(false)
	var recording := recorder.get_recording()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://export/mystery-review"))
	recording.save_to_wav("res://export/mystery-review/audio-mix.wav")
	Settings.music = 0
	Settings.sound = 0
	await get_tree().create_timer(0.2).timeout
	recorder.set_recording_active(true)
	audio.play("unlock")
	await get_tree().create_timer(0.4).timeout
	recorder.set_recording_active(false)
	var muted := recorder.get_recording()
	muted.save_to_wav("res://export/mystery-review/audio-muted.wav")
	Settings.music = old_music
	Settings.sound = old_sound
	audio.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	AudioServer.remove_bus_effect(bus, 1)
	print("MYSTERY AUDIO: mixed output and mute capture saved")
	get_tree().quit()
