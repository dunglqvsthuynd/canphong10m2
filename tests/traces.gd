extends Node
## Dấu vết tối hôm sau: đúng việc thì có, không làm thì không có, chỉ kể một lần. Có thư mục thì chụp ảnh. Kiểm luôn chỗ chạm khi không còn đốm.
var bad := 0


func ok(c: bool, t: String) -> void:
	if not c:
		bad += 1
		print("LỖI ", t)


## Qua một đêm từ ngày d với các cờ và việc đã làm.
func _night(d: int, flags: Dictionary, done: Array, cat: Dictionary = {}) -> Dictionary:
	GameState.new_game("nu")
	GameState.s.merge({"day": d, "phase": "free", "done": done}, true)
	GameState.s.flags.merge(flags, true)
	GameState.s.cat.merge(cat, true)
	DayDirector.sleep()
	GameState.s.phase = "free"
	return GameState.s.flags


func _linh() -> int: return GameState.s.messages.filter(func(m: Dictionary) -> bool: return m.thread == "linh").size()


func _ready() -> void:
	SaveManager.enabled = false
	Settings.sound = 0.0
	Settings.music = 0.0
	Settings.reduce_motion = true
	Settings.text_speed = 0.0
	var room_cat := {"where": "room", "day_in": 8, "trust": 12}
	ok(not _night(3, {"burnt": true}, []).has("tr_pot"), "không nấu mà có nồi ngâm")
	ok(not _night(3, {"burnt": false}, ["cook"]).has("tr_pot"), "nấu ngon mà có nồi ngâm")
	ok(not _night(8, {}, []).has("tr_fruit"), "không gom đồ mà có quýt")
	_night(12, {}, [])
	var base := _linh()
	_night(12, {"ghosted": true}, [])
	ok(_linh() == base + 1, "bơ chị Linh mà không có tin ngắn")
	_night(7, {"linh_reply": "later"}, [])
	base = _linh()
	_night(7, {"linh_reply": "later", "linh_gone": true}, [])
	ok(_linh() == base + 1, "xóa tin tuần đầu mà không có tin ngắn")
	_night(7, {"linh_reply": "thanks", "linh_gone": true}, [])
	ok(_linh() == base, "đã trả lời rồi mà chị vẫn nhắn ngắn")
	var cases := {
		"pot": [3, {"burnt": true}, ["cook"], {}], "fruit": [8, {"tro_day_08_eve_1": "good"}, [], {}], "fruit_wet": [8, {"tro_day_08_eve_1": "bad"}, [], {}],
		"dent": [11, {}, [], room_cat], "bed": [13, {}, [], room_cat], "linh_lunch": [12, {"ghosted": true}, [], {}], "linh_file": [7, {"linh_reply": "later", "linh_gone": true}, [], {}]}
	var out := OS.get_cmdline_user_args()
	for k: String in cases:
		var c: Array = cases[k]
		var f := _night(c[0], c[1], c[2], c[3])
		ok(f.get("tr_say", "") == k, "%s ra %s, trust %s stage %s" % [k, f.get("tr_say", ""), GameState.s.cat.trust, GameState.s.cat.stage])
		if not out.is_empty() and k != "fruit_wet":
			f["box_open"] = true
			var g: Node = load("res://scenes/room.tscn").instantiate()
			add_child(g)
			await get_tree().create_timer(0.5).timeout
			ok(g.dialogue.visible, k + " không kể")
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_ke.png" % [out[0], k])
			g.dialogue.tap()
			await get_tree().create_timer(0.2).timeout
			if g.dialogue.visible: g.dialogue.tap()
			await get_tree().create_timer(0.4).timeout
			ok(not g.busy, k + " kể xong chưa trả quyền chơi")
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out[0], k])
			g.spots.show_names = false
			var polys: Dictionary = g.room.spots()
			for s: String in polys:  # chạm vào vật nào cũng phải tới được vật đó
				var hits := 0
				for x in range(0, 720, 8):
					for y in range(0, 1100, 8):
						if g.spots.hit(Vector2(x, y)) == s: hits += 1
				ok(hits * 64 > 48 * 48, "%s: chỗ chạm của %s chỉ còn %d" % [k, s, hits * 64])
			g.queue_free()
			await get_tree().process_frame
		else: ok(not Traces.take().is_empty(), k + " thiếu câu kể")
		ok(Traces.take().is_empty(), k + " kể hai lần")
	# sang tối nữa thì dấu cũ hết
	_night(3, {"burnt": true}, ["cook"])
	GameState.s.done = []
	DayDirector.sleep()
	ok(not GameState.s.flags.has("tr_pot"), "nồi ngâm mãi")
	print("XONG dấu vết, lỗi ", bad)
	get_tree().quit(1 if bad else 0)
