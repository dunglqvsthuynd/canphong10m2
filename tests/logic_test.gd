extends Node
## godot --headless --path . res://tests/logic_test.tscn

const LAST := 15

var fails := 0
var met_endings := {}   # id -> số lần, qua các hành trình ngẫu nhiên
var full_texts := {}    # tên kết + phần "ở lại sau cùng"
var checks := 0
var used_nodes := {}


func ok(cond: bool, what: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("  LỖI: ", what)


func _ready() -> void:
	SaveManager.path = "user://test_logic.json"
	_clean()
	SaveManager.enabled = false
	_content()
	_random_weeks(400)
	_minimal()
	_notes()
	_rules()
	_plant()
	_balance()
	_cat()
	_shut()
	_endings()
	SaveManager.enabled = true
	_saves()
	_clean()
	print("%d kiểm tra, %d lỗi" % [checks, fails])
	get_tree().quit(1 if fails else 0)


func _clean() -> void:
	for e: String in ["", ".bak", ".tmp", ".hong", ".gocua"]:
		if FileAccess.file_exists(SaveManager.path + e):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.path + e))


# ---- dữ liệu ----
func _cond(list: Variant, at: String) -> void:
	if list == null: return
	for c: Variant in list:
		ok(c is Array and c.size() == 3 and c[1] in GameState.OPS, "điều kiện sai ở %s: %s" % [at, c])


func _eff(list: Variant, at: String) -> void:
	if list == null: return
	for e: Variant in list:
		ok(e is Array and e[0] in GameState.EFFECTS, "hiệu ứng sai ở %s: %s" % [at, e])
		if e[0] == "item": ok(Content.items()[e[1]].places.has(e[2]), "vị trí đồ sai ở %s" % at)


func _targets(from: Dictionary) -> Array:
	var n: Variant = from.get("next", "")
	return n.map(func(q: Dictionary) -> String: return q.to) if n is Array else [n]


func _content() -> void:
	var refs: Array[String] = ["granny", "mom_late", "linh_late", "cat_invite", "knock", "note_1", "note_2", "note_3", "note_4", "note_5", "rid_1", "rid_2", "rid_3", "rid_4", "rid_5", "rid_6"]
	for d in range(1, LAST + 1):
		ok(Content.has_day(d), "thiếu ngày %d" % d)
		refs.append("day_%02d" % d)
		var data := Content.day(d)
		for k: String in ["title", "weekday", "weather", "weather_text", "nodes", "night", "journal"]:
			ok(data.has(k), "ngày %d thiếu %s" % [d, k])
		for k: String in ["night", "journal"]:
			ok(not data[k][-1].has("if"), "ngày %d: %s thiếu câu dự phòng" % [d, k])
			for q: Dictionary in data[k]: _cond(q.get("if"), "ngày %d" % d)
		_eff(data.get("effects"), "ngày %d" % d)
	for ref in refs:
		var nodes: Dictionary = Content.dialogue(ref).nodes
		ok(nodes.has("start"), ref + " thiếu start")
		for id: String in nodes:
			var n: Dictionary = nodes[id]
			var at := ref + "/" + id
			ok(str(n.get("text", "")) != "", at + " thiếu text")
			ok(n.get("bg", "alley") in SceneArt.KINDS and RoomPresenter.POSES.has(n.get("pose", "")), at + " cảnh/dáng lạ")
			for v: Dictionary in n.get("variants", []): _cond(v.get("if"), at)
			_eff(n.get("effects"), at)
			var free_choice: bool = not n.has("choices")
			for c: Dictionary in [n] + n.get("choices", []):
				for t: String in _targets(c): ok(t == "" or nodes.has(t), "%s trỏ tới %s không tồn tại" % [at, t])
			for c: Dictionary in n.get("choices", []):
				_cond(c.get("if"), at)
				_eff(c.get("effects"), at)
				if not c.has("price"): free_choice = true
			ok(free_choice, at + " chỉ có lựa chọn tốn xu")
	var ids := {}
	for a: Dictionary in Content.activities():
		ok(not ids.has(a.id), "trùng hoạt động " + a.id)
		ids[a.id] = true
		ok(RoomPresenter.NAMES.has(a.spot), "chỗ lạ " + a.spot)
		ok(RoomPresenter.POSES.has(a.get("pose", "")), "dáng lạ ở " + a.id)
		_cond(a.get("if"), a.id)
		_eff(a.get("effects"), a.id)
		ok(a.has("responses") or a.has("action") or a.has("special"), a.id + " không có phản hồi")
		for r: Dictionary in a.get("responses", []): _cond(r.get("if"), a.id)
		if a.has("responses"): ok(not a.responses[-1].has("if"), a.id + " thiếu câu dự phòng")


# ---- chơi ----
var real_choices := 0   # số lần chọn thật (từ 2 đáp án bấm được) trong lần nói chuyện vừa rồi


func _talk(rng: RandomNumberGenerator, want: Dictionary = {}) -> void:
	real_choices = 0
	var guard := 0
	while DialogueRunner.active():
		guard += 1
		if guard > 60:
			ok(false, "hội thoại không kết thúc")
			return
		used_nodes[GameState.s.dialogue.ref + "/" + GameState.s.dialogue.node] = true
		var n := DialogueRunner.current()
		ok(n.text != "…" and n.text != "", "câu trống")
		if n.choices.is_empty():
			DialogueRunner.advance()
			continue
		var can: Array = n.choices.filter(func(c: Dictionary) -> bool: return c.enabled)
		ok(not can.is_empty(), "không còn lựa chọn nào bấm được")
		if can.size() >= 2: real_choices += 1
		ok(n.choices.all(func(c: Dictionary) -> bool: return c.enabled or "chưa đủ" in c.note), "lựa chọn bị khóa ở " + str(GameState.s.dialogue))
		var pick: int = can[rng.randi() % can.size()].index
		var key: String = GameState.s.dialogue.ref + "/" + GameState.s.dialogue.node
		if want.has(key): pick = want[key]
		ok(DialogueRunner.choose(pick), "không chọn được")


func _spots() -> Array: return RoomPresenter.NAMES.keys().filter(func(k: String) -> bool:
	return (k != "plant" or GameState.s.plant.owned) and (k != "cat" or GameState.s.cat.where == "room"))


func _random_weeks(n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var owners := 0
	var cats := {}
	var ends := {}
	var lost := {}
	var favs: Array = GameState.HABITS.keys() + [""]
	for i in n:
		GameState.new_game("nu" if i % 2 else "nam")
		for d in range(1, LAST + 1):
			ok(GameState.s.day == d and GameState.s.phase == "intro", "sai ngày")
			if DayDirector.knock(): _talk(rng)
			DayDirector.begin_scene()
			_talk(rng)
			ok(real_choices >= 2, "tối %d chỉ có %d lần chọn thật" % [d, real_choices])
			ok(GameState.s.phase == "free", "cảnh xong chưa được tự do")
			var idle := i % 4 == 0  # một phần tư người chơi bỏ mặc buổi tối
			if not idle and favs[i % favs.size()] != "":  # người chơi có thói quen rõ rệt
				for id: String in GameState.HABITS[favs[i % favs.size()]]:
					if ActivityController.perform(id) != "": break
			for q in 0 if idle else rng.randi() % 9:
				var spot: String = _spots()[rng.randi() % _spots().size()]
				var acts := ActivityController.at_spot(spot)
				ok(not acts.is_empty(), "chỗ %s không có gì để làm, ngày %d" % [spot, d])
				var a: Dictionary = acts[rng.randi() % acts.size()]
				if a.get("action", "") == "dialogue":
					if ActivityController.blocked(a) == "":
						ActivityController.perform(a.id)
						DialogueRunner.start(a.ref)
						_talk(rng)
				elif a.has("responses"): ActivityController.perform(a.id, ["good", "ok", "bad", "skip"][rng.randi() % 4])
				elif a.get("action", "") == "shop" and not Shop.for_sale().is_empty():
					var id: String = Shop.for_sale()[0]
					Shop.buy(id, Content.items()[id].places.keys()[0])
				ok(GameState.s.turns >= 0 and GameState.s.coins >= 0, "lượt/xu âm")
			for ph: Dictionary in DayDirector.info().get("phone", []):
				if GameState.check(ph.get("if")):
					DialogueRunner.start(ph.ref)
					_talk(rng)
			var out := DayDirector.sleep("hide" if idle and rng.randi() % 4 > 0 else ("rest" if i % 7 == 1 else ""))
			if GameState.s.phase == "over": break
			ok(out.night != "" and out.journal != "", "đêm %d trống" % d)
		if GameState.s.phase == "over":
			ok(GameState.s.knocked and GameState.s.day > 5, "thua phải sau khi có người gõ cửa, không quá sớm")
			_note_ending("lose")
			lost[GameState.s.day] = int(lost.get(GameState.s.day, 0)) + 1
			continue
		ok(GameState.s.day == LAST + 1 and GameState.s.journal.size() == LAST, "không tới được cuối")
		ok(GameState.s.cat.decided in ["keep", "rehome"], "sau tối 15 phải chốt chuyện Mướp")
		ok((GameState.s.cat.where == "room") == (GameState.s.cat.decided == "keep"), "Mướp ở đâu phải khớp quyết định")
		ok(GameState.s.cat.stage <= 2, "tối 16 Mướp chưa thể quá thân")
		ok(GameState.s.budget_days == [8, 15], "ngân sách đúng hai lần")
		cats[GameState.s.cat.decided] = int(cats.get(GameState.s.cat.decided, 0)) + 1
		ends[Journey.summary()] = true
		for w: Dictionary in Content.endings().wish.choices: _note_ending(w.id)
		if GameState.s.plant.owned:
			owners += 1
			ok(GameState.s.memories.has("plant"), "có Gai mà không có ký ức")
		else:
			ok(not GameState.s.memories.has("plant"), "không có Gai mà có ký ức")
	ok(owners > 0 and owners < n, "phải có cả hai nhánh cây")
	for k in range(1, 7):  # câu đố: ngẫu nhiên hiếm khi tới, nên đi riêng cho đủ nhánh
		for i in 12:
			_free_day(5 + k)
			DialogueRunner.start("rid_%d" % k)
			_talk(rng)
	var all := 0
	for ref: String in ["day_01", "day_02", "day_03", "day_04", "day_05", "day_06", "day_07", "day_08", "day_09", "day_10", "day_11", "day_12", "day_13", "day_14", "day_15", "granny", "mom_late", "linh_late", "cat_invite", "knock", "note_1", "note_2", "note_3", "note_4", "note_5", "rid_1", "rid_2", "rid_3", "rid_4", "rid_5", "rid_6"]:
		for id: String in Content.dialogue(ref).nodes:
			all += 1
			ok(used_nodes.has(ref + "/" + id), "không bao giờ tới được %s/%s" % [ref, id])
	print("  %d hành trình ngẫu nhiên, %d có Gai, Mướp %s, thua ở tối %s, đi qua %d/%d câu, %d bản tóm tắt khác nhau" % [n, owners, cats, lost, used_nodes.size(), all, ends.size()])


## Giấy của T.: chưa làm nhiệm vụ thì chưa có tờ sau; mỗi tối một tờ; đủ năm tờ mới mở hai kết.
func _notes() -> void:
	var rng := RandomNumberGenerator.new()
	var take := func(k: int) -> bool:
		var a := ActivityController.find("note_%d" % k)
		if not ActivityController.at_spot(a.spot).has(a): return false
		ActivityController.perform(a.id)
		DialogueRunner.start(a.ref)
		_talk(rng)
		return true
	_free_day(1)
	ok(Notes.goal() != "" and take.call(1) and Notes.found() == 1, "tối 1 nhặt được tờ đầu")
	ok(not take.call(1) and Notes.tease() == "", "không nhặt hai lần, chưa làm nhiệm vụ thì không gợi")
	ActivityController.perform("cook_noodle", "bad")
	ok(GameState.val("flags.burnt") == true and Notes.goal() == Notes.data().steps[1].task, "nấu cháy thì chưa xong nhiệm vụ")
	GameState.s.done = []
	ActivityController.perform("cook_noodle", "good")
	ok(not take.call(2) and Notes.tease() != "" and Notes.tease() == "", "xong nhiệm vụ: tờ hai đợi tối sau, gợi đúng một lần")
	GameState.s.day = 5
	ok(take.call(2) and not take.call(3), "chưa dọn thì chưa thấy viên gạch")
	GameState.s.done = []
	GameState.s.turns = 3
	ActivityController.perform("tidy", "bad")
	ok(take.call(3) and not take.call(4), "chưa nhìn cửa sổ thì chưa thấy chữ")
	ActivityController.perform("window_sit", "ok")
	ok(take.call(4) and Ending.resolve("home") != "go_tuong", "bốn tờ thì chưa mở kết")
	ok(take.call(5) and Notes.found() == 5 and Notes.goal() == "", "đủ năm tờ")
	GameState.s.shut = 0
	ok(Ending.resolve("home") == "go_tuong" and Ending.resolve("leave") == "to_giay", "đủ năm tờ thì mở hai kết riêng")
	for k in range(1, 7):
		var a := ActivityController.find("rid_%d" % k)
		ok(not ActivityController.at_spot(a.spot).has(a), "câu đố %d hiện sớm" % k)
		GameState.s.day = 5 + k
		ok(ActivityController.at_spot(a.spot).has(a) and Riddles.goal() == Notes.data().riddles[k - 1].hunt, "câu đố %d không hiện" % k)
		ActivityController.perform(a.id)
		DialogueRunner.start(a.ref)
		_talk(rng)
		ok(Riddles.solved() == k and Riddles.known().size() == k, "giải xong câu %d mà không ghi" % k)
	ok(Notes.goal() == "" and Ending.resolve("home") == "chu_t" and Ending.resolve("leave") == "cay_but", "giải đủ sáu câu thì mở hai kết")
	ok(MiniGame.groups([0.0, 0.25, 1.0, 1.8, 2.05]) == [2, 1, 2] and MiniGame.groups([0.0, 0.5, 1.5, 2.6, 3.1]) == [2, 1, 2] and MiniGame.groups([0.0, 0.3, 0.6, 0.9, 1.2]) == [5], "nghe đúng nhịp gõ")


func _minimal() -> void:
	var rng := RandomNumberGenerator.new()
	GameState.new_game("nu")
	for d in 7:
		DayDirector.begin_scene()
		_talk(rng, {"day_02/offer": 2, "day_07/granny": 1})
		DayDirector.sleep()
	ok(GameState.s.day == 8, "ngủ sớm cả tuần vẫn phải tới tối 8")
	ok(GameState.s.coins == 180 and GameState.s.budget_days == [8], "ngân sách ngày 8 cộng đúng một lần")


func _free_day(d: int = 1) -> void:
	GameState.new_game("nu")
	GameState.s.day = d
	GameState.s.phase = "free"


func _rules() -> void:
	_free_day(3)
	ok(ActivityController.perform("cook_rice") != "", "nấu được")
	var st: int = GameState.s.stress
	ok(ActivityController.perform("cook_rice") == "" and ActivityController.perform("cook_veg") == "", "không nấu hai bữa một tối")
	ok(GameState.s.stress == st and GameState.s.turns == 2, "lần hai không đổi gì")
	ActivityController.perform("shower")
	ActivityController.perform("rest")
	ok(GameState.s.turns == 0 and ActivityController.perform("tidy") == "", "hết lượt thì thôi")
	ok(ActivityController.perform("look_window") != "" and ActivityController.perform("drink") != "", "hết lượt vẫn quan sát được")
	ok(not DayDirector.sleep().is_empty() and DayDirector.sleep().is_empty() and GameState.s.day == 4, "ngủ đúp không qua hai ngày")
	_free_day(7)
	DayDirector.sleep(); DayDirector.sleep()
	ok(GameState.s.coins == 180, "ngân sách không nhận đôi")
	_free_day(6)
	GameState.s.coins = 39
	ok(not Shop.buy("rug", "center") and GameState.s.coins == 39 and not GameState.s.items.has("rug"), "thiếu xu không mua được, không trừ")
	GameState.s.coins = 40
	ok(Shop.buy("rug", "center") and GameState.s.coins == 0 and not Shop.buy("rug", "center"), "mua đúng một lần")
	ok(GameState.s.turns == 3, "mua đồ không mất lượt")
	_free_day(1)
	ok(ActivityController.perform("cook_rice") == "", "ngày 1 chưa có món ngày 3")
	GameState.s.stress = 2
	ActivityController.perform("shower")
	ok(GameState.s.stress in [0, 1, 2], "stress không âm")


func _cat() -> void:
	_free_day(8)
	GameState.apply([["cat_in"]])
	for i in 3:
		ok(GameState.s.cat.stage == 0, "ba tối đầu Mướp nấp dưới gầm bàn")
		ActivityController.perform("cat_care")
		ok(ActivityController.perform("cat_care") == "", "chăm mèo một lần mỗi tối")
		DayDirector.sleep()
		GameState.s.phase = "free"
	ok(GameState.s.cat.stage == 1 and GameState.s.cat.trust == 9, "chăm đều ba tối thì quen chỗ")
	var trust: int = GameState.s.cat.trust
	DayDirector.sleep()
	ok(GameState.s.cat.trust >= trust and GameState.s.cat.skipped == 1, "bỏ một tối không mất lòng tin")
	GameState.s.phase = "free"
	ok(not Shop.for_sale().has("rug") or GameState.s.day >= 8, "tờ rao")
	ok("cat_toy" in Shop.for_sale(), "có Mướp thì có đồ chơi")
	GameState.s.cat.where = "helper"
	ok(not "cat_toy" in Shop.for_sale() and ActivityController.perform("cat_care") == "", "không nuôi thì không bán đồ mèo, không chăm được")
	# thói quen chỉ mở thêm lựa chọn
	_free_day(12)
	GameState.s.phase = "intro"
	DayDirector.begin_scene()
	DialogueRunner.advance()
	ok(DialogueRunner.current().choices.size() == 4, "chưa có thói quen: bốn lựa chọn")
	GameState.s.counts["cook_rice"] = 4
	GameState.update_habits()
	ok(DialogueRunner.current().choices.size() == 5, "hay nấu ăn: thêm lựa chọn thứ năm")


## Trốn mỗi tối, chỉ nằm yên mỗi tối, ngủ sớm không làm gì, trốn nhưng mở cửa khi có người gõ.
func _shut() -> void:
	for kind in 4:
		var trail: Array = []
		GameState.new_game("nu")
		for d in LAST:
			if DayDirector.knock(): _talk(RandomNumberGenerator.new(), {"knock/still": 0 if kind == 3 else 2})
			DayDirector.begin_scene()
			_talk(RandomNumberGenerator.new(), {"day_01/msg": 2, "day_01/eve": 2, "day_03/eve": 1, "day_05/msg": 2, "day_05/eve": 0, "day_06/eve": 1, "day_09/eve": 2, "day_10/eve": 1, "day_11/eve": 1, "day_12/ask": 2, "day_15/mom2": 3})
			DayDirector.sleep(["hide", "rest", "", "hide"][kind])
			trail.append(GameState.s.shut)
			if GameState.s.phase == "over": break
		print("  cánh cửa, %s: %s%s" % [["trốn mỗi tối", "nằm yên mỗi tối", "ngủ sớm, không làm gì", "trốn nhưng mở cửa"][kind], trail, "  THUA tối %d" % GameState.s.day if GameState.s.phase == "over" else ""])
		if kind == 0: ok(GameState.s.phase == "over" and GameState.s.day >= 7, "trốn mãi thì phải thua, nhưng không trước tối 7")
		if kind in [1, 2]: ok(GameState.s.phase != "over" and int(GameState.s.shut) == 0, "nghỉ hay ở một mình thì cửa không khép")
		if kind == 1: ok(Ending.resolve("home") in (["du_mot_nguoi", "nha", "hai_bong", "nu_dau"] + (["chau_kho"] if GameState.s.plant.owned else [])), "nghỉ mỗi tối phải có kết đẹp")
	# khép tới đâu cũng gỡ lại được bằng việc còn làm nổi
	_free_day(9)
	GameState.s.shut = 19
	GameState.s.met = 9
	GameState.s.stress = 40
	GameState.s.turns_max = 2
	GameState.s.turns = 2
	ActivityController.perform("shower")
	ActivityController.perform("rest")
	DayDirector.sleep()
	ok(GameState.s.shut == 18, "dùng hết sức thì cửa hé ra")
	GameState.s.shut = 14
	GameState.s.day = 12
	DayDirector.begin_scene()
	DialogueRunner.advance()
	var left: int = GameState.s.turns
	ok("tốn 1 sức" in DialogueRunner.current().choices[0].note, "câu khó phải báo trước là tốn sức")
	ok(DialogueRunner.choose(0) and GameState.s.turns == left - 1 and GameState.s.shut == 12, "khép quá nửa: vẫn nhận lời được, tốn thêm một sức")
	ok("mới gửi được" in DialogueRunner.current().text, "câu khó thì An ngập ngừng")
	# điều muốn ở tối cuối: người chơi quyết, không phải cánh cửa
	for w: Dictionary in Content.endings().wish.choices:
		for shut in [0, 7, 14, 20]:
			_free_day(16)
			GameState.s.shut = shut
			var step := Ending.step(w.id)
			ok(step.is_empty() == (shut < 6 or w.id == "help" or (w.id == "mom" and shut < 12)), "lần chọn cuối của %s ở mức %d" % [w.id, shut])
			if step.is_empty(): continue
			ok(Ending.find(Ending.resolve(w.id)).tone != "vui", "quay lại thì ra kết tối: " + w.id)
			GameState.s.step = "go"
			ok(Ending.find(Ending.resolve(w.id)).tone == "vui", "bước tiếp mà vẫn ra kết tối: " + w.id)


func _note_ending(wish: String) -> void:
	if GameState.s.phase != "over" and GameState.s.step == "" and not Ending.step(wish).is_empty():
		GameState.s.step = "go"
		_note_ending(wish)
		GameState.s.step = ""
	var id := Ending.resolve(wish)
	ok(id != "", "điều muốn '%s' không có kết" % wish)
	met_endings[id] = int(met_endings.get(id, 0)) + 1
	var tr := Ending.traces()
	ok(not tr.is_empty(), "kết không có dòng riêng")
	full_texts[id + "|" + "|".join(tr)] = true


func _endings() -> void:
	var ids := {}
	var fallback := {}
	for e: Dictionary in Ending.all():
		ok(not ids.has(e.id), "trùng kết " + e.id)
		ids[e.id] = true
		ok(e.tone in Atmosphere.TONES and e.title != "" and e.last != "" and (e.hint != "" or e.get("secret", false)), e.id + " thiếu trường")
		_cond(e.get("if"), e.id)
		ok(not fallback.has(e.wish), e.id + " nằm sau kết không điều kiện")
		if not e.has("if"): fallback[e.wish] = true
		for n: Dictionary in e.scenes:
			ok(str(n.text) != "" and n.get("bg", "alley") in SceneArt.KINDS and RoomPresenter.POSES.has(n.get("pose", "")), e.id + " cảnh lỗi")
	for g: Array in EndingSheet.GROUPS: ok(fallback.has(g[0]), "nhóm %s thiếu kết dự phòng" % g[0])
	ok(met_endings.size() >= ids.size() - 4, "chơi ngẫu nhiên gặp quá ít kết (đường tới từng kết: tests/roads.tscn)")
	print("  %d kết có tên, gặp được %d; %d bản kết khác nhau. %s" % [ids.size(), met_endings.size(), full_texts.size(), met_endings])
	# sắc thái theo trạng thái
	for q: Array in [[14, 20, 0, "vui"], [14, 45, 0, "vui"], [14, 60, 0, "buon"], [8, 20, 0, "vui"], [14, 20, 7, "buon"], [14, 20, 13, "buon"]]:
		_free_day(q[0])
		GameState.s.stress = q[1]
		GameState.s.shut = q[2]
		if Atmosphere.tone() != q[3]: ok(false, "sắc thái %s ra %s" % [q, Atmosphere.tone()])


func _balance() -> void:
	var log_: Array = []
	for busy: bool in [false, true]:
		GameState.new_game("nu")
		for d in 7:
			DayDirector.begin_scene()
			_talk(RandomNumberGenerator.new())
			if busy:
				for id: String in ["cook_noodle", "shower", "rest"]: ActivityController.perform(id)
			DayDirector.sleep()
		log_.append(GameState.s.stress_log)
		ok(int(GameState.s.stress_log.max()) <= 65, "tuần đầu không được đẩy An vào quá sức")
		ok(int(GameState.s.stress_log.min()) >= 8, "tuần đầu không về 0")
	print("  stress cuối ngày: ngủ sớm %s, làm đủ 3 việc %s" % log_)


func _plant() -> void:
	_free_day(2)
	GameState.apply([["buy_plant"]])
	for i in 3: CompanionController.night(GameState.s)
	ok(GameState.s.plant.moisture < CompanionController.DRY, "mua tối 2 thì tối 5 đất khô")
	_free_day(2)
	GameState.apply([["buy_plant"], ["water"]])
	ok(GameState.s.plant.health == "ok", "tưới nhầm một lần không sao")
	GameState.apply([["water"]])
	ok(GameState.s.plant.health == "attention", "tưới nhầm hai lần thì báo")
	for i in 5: CompanionController.night(GameState.s)
	ok(GameState.s.plant.health == "ok", "để yên thì cây tự đỡ")
	for i in 12: CompanionController.night(GameState.s)
	ok(GameState.s.plant.health == "attention" and GameState.s.plant.owned, "bỏ khô lâu thì báo, không chết")
	GameState.apply([["water"]])
	CompanionController.night(GameState.s)
	ok(GameState.s.plant.health == "ok", "tưới lại thì hồi")


func _saves() -> void:
	GameState.new_game("nam")
	DayDirector.begin_scene()
	while DialogueRunner.current().choices.is_empty(): DialogueRunner.advance()
	DialogueRunner.choose(1)
	var before := JSON.stringify(GameState.s, "", true)
	GameState.new_game("nu")
	ok(SaveManager.load_game(), "tải được")
	ok(JSON.stringify(GameState.s, "", true) == before, "tải giữa hội thoại giống hệt lúc lưu")
	ok(GameState.s.dialogue.node == "tired" and GameState.s.stress == 52 and GameState.s.stress is int, "đúng câu, hiệu ứng một lần, số nguyên")
	var f := FileAccess.open(SaveManager.path, FileAccess.WRITE)
	f.store_string("{hỏng")
	f.close()
	ok(SaveManager.status() == SaveManager.Status.BROKEN and not SaveManager.load_game(), "nhận ra tệp hỏng")
	ok(SaveManager.has_backup() and SaveManager.restore_backup(), "khôi phục dự phòng")
	ok(FileAccess.file_exists(SaveManager.path + ".hong"), "giữ lại tệp hỏng")
	ok(SaveManager.status() == SaveManager.Status.OK, "sau khôi phục chơi tiếp được")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.path))
	ok(SaveManager.status() == SaveManager.Status.BROKEN, "mất tệp chính nhưng còn dự phòng thì báo")
	# bản lưu của phiên bản trước (chưa có Mướp, thói quen) vẫn chơi tiếp được
	GameState.new_game("nu")
	GameState.s.day = 8
	GameState.s.counts = {"cook_noodle": 3}
	GameState.s.erase("cat")
	GameState.s.erase("habits")
	SaveManager.save()
	ok(SaveManager.load_game() and GameState.s.cat.where == "" and GameState.s.habits.cook == 3, "bản lưu cũ dùng tiếp được")
	GameState.new_game("nu")
	GameState.s.shut = 19
	ok(DayDirector.knock() and SaveManager.can_rewind(), "gõ cửa thì đánh dấu chỗ quay lại")
	DialogueRunner.advance(); DialogueRunner.advance(); DialogueRunner.choose(2)
	GameState.s.phase = "over"
	SaveManager.save()
	ok(SaveManager.rewind() and GameState.s.phase == "intro" and GameState.s.dialogue.ref == "knock" and GameState.s.shut == 19, "thua rồi quay lại đúng lúc gõ cửa")
	_clean()
	ok(SaveManager.status() == SaveManager.Status.NONE, "không có gì thì là chơi mới")
