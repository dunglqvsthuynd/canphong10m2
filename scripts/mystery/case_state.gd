class_name CaseState
extends RefCounted

signal changed
const SAVE := "user://nguoi-o-lai-v1.json"
var flags: Dictionary = {}
var inventory: Array = []
var notes: Array = []
var evidence: Array = []
var solved: Array = []
var visited: Array = []
var unlocked: Array = ["room"]
var room := "room"
var chapter := 1
var ending := ""
var hints := 0
var elapsed := 0.0
var selected := ""
var save_path := SAVE
var recovered := false
var load_error := ""
var last_save_ok := true

func fresh() -> void:
	flags = {}
	inventory = []
	notes = ["arrival"]
	evidence = []
	solved = []
	visited = ["room"]
	unlocked = ["room"]
	room = "room"
	chapter = 1
	ending = ""
	hints = 0
	elapsed = 0
	selected = ""

func has(flag: String) -> bool:
	if flag == "offerings": return has("offer_water") and has("offer_rice") and has("offer_fire")
	return bool(flags.get(flag, false))

func add_item(id: String) -> void:
	if id != "" and not inventory.has(id): inventory.append(id)

func add_note(id: String) -> void:
	if id != "" and not notes.has(id): notes.append(id)

func inspect(id: String) -> Dictionary:
	var obj := CaseData.object_by_id(room, id)
	if obj.is_empty(): return {"text": "Không tìm thấy vật này."}
	var result := {"title": obj.name, "text": obj.get("text", ""), "kind": "inspect"}
	if obj.has("note") and (not id in ["mirror", "lamp"] or has(str(obj.get("flag", "")))): add_note(obj.note)
	if obj.has("evidence"):
		if not evidence.has(obj.evidence): evidence.append(obj.evidence)
		add_note(obj.evidence)
		result.text += "\n\nĐã ghi bằng chứng vào sổ tay (%d/3)." % evidence.size()
	if obj.has("take"):
		if not has("taken_" + id):
			add_item(obj.take)
			flags["taken_" + id] = true
			result.text += "\n\nĐã nhận: " + CaseData.ITEMS[obj.take][0]
		else: result.text = "Bạn đã cất vật này vào túi. " + str(CaseData.ITEMS[obj.take][2])
	if obj.has("flag") and has(obj.flag):
		result.text = obj.get("success", "Bạn đã kiểm tra nơi này.")
		if obj.has("unlock"):
			result.kind = "travel"
			result.destination = obj.unlock
	elif selected != "":
		if obj.get("use", "") == selected:
			return use_item(obj)
		result.text = "Chưa hợp lý. %s không dùng được ở đây.\n\n%s" % [CaseData.ITEMS[selected][0], obj.get("text", "")]
	elif obj.has("puzzle"):
		var puzzle: Dictionary = CaseData.PUZZLES[obj.puzzle]
		if solved.has(obj.puzzle):
			result.text = puzzle.done
		else:
			var requirement: String = puzzle.get("requires", "")
			if requirement == "" or has(requirement):
				result.kind = "puzzle"
				result.puzzle = obj.puzzle
			else:
				result.text += "\n\n" + {"lit": "Cần thắp đèn dầu trong phòng trước.", "offerings": "Cần đặt đủ bát nước, gạo và thắp nến trước.", "pendant": "Cần trao mặt dây cho người quay lưng trước."}.get(requirement, "Còn thiếu một điều.")
	if obj.get("final", false) and selected == "":
		if solved.has("release"): result.kind = "final"
		else: result.text += "\n\nHãy hoàn thành lời dặn ở nút chỉ cuối cùng trước."
	commit()
	return result

func use_item(obj: Dictionary) -> Dictionary:
	if not inventory.has(selected):
		selected = ""
		return {"kind": "inspect", "title": "Túi đồ", "text": "Vật phẩm này đã được dùng."}
	var used := selected
	if not obj.get("keep", false): inventory.erase(used)
	selected = ""
	flags[obj.flag] = true
	if obj.has("reward"): add_item(obj.reward)
	if obj.has("note"): add_note(obj.note)
	if obj.has("unlock") and not unlocked.has(obj.unlock): unlocked.append(obj.unlock)
	var before := chapter
	chapter = maxi(chapter, int(obj.get("chapter", 1)))
	var result := {"kind": "success", "title": obj.name, "text": obj.success, "new_chapter": chapter > before}
	if obj.has("reward"): result.text += "\n\nĐã nhận: " + CaseData.ITEMS[obj.reward][0]
	if obj.has("unlock"): result.destination = obj.unlock
	commit()
	return result

func solve(id: String, answer: String) -> bool:
	if not CaseData.PUZZLES.has(id) or solved.has(id): return false
	var p: Dictionary = CaseData.PUZZLES[id]
	var req: String = p.get("requires", "")
	if req != "" and not has(req): return false
	if answer != p.answer: return false
	solved.append(id)
	if p.has("reward"): add_item(p.reward)
	if p.has("note"): add_note(p.note)
	if p.has("evidence"):
		if not evidence.has(p.evidence): evidence.append(p.evidence)
		add_note(p.evidence)
	commit()
	return true

func travel(destination: String) -> bool:
	if not unlocked.has(destination) or not CaseData.ROOMS.has(destination): return false
	room = destination
	selected = ""
	if not visited.has(room): visited.append(room)
	commit()
	return true

func finish(choice: String) -> String:
	if not solved.has("release") or not choice in ["name", "burn", "private"]: return ""
	ending = "ashes" if choice == "burn" else ("truth" if evidence.size() == 3 and choice == "name" else "release")
	commit()
	return ending

func objective() -> Array:
	if not has("drawer_open"): return ["Chị vẫn giấu chìa ở nơi quen thuộc.", "Tìm chìa dưới gối, rồi mở ngăn kéo bằng chìa đó.", "Chạm chiếc gối ở góc trái dưới cảnh. Chọn chìa trong túi rồi chạm ngăn kéo."]
	if not has("mirror_clean"): return ["Tấm gương đang che một ngày hẹn.", "Lau gương bằng khăn lấy từ ngăn kéo.", "Chọn Khăn tay trong túi, rồi chạm Gương phủ bụi."]
	if not solved.has("tin"): return ["Một ngày hẹn mở được hộp bánh.", "Đọc lại Ngày trở về trong sổ tay: ngày rồi tháng.", "Mã hộp bánh là 1708."]
	if not has("lit"): return ["Bóng tối đang giấu một thứ tự.", "Dùng diêm thắp đèn dầu trong phòng.", "Chọn Bao diêm rồi chạm Đèn dầu."]
	if not solved.has("chest"): return ["Nhìn bốn hình dưới ánh đèn.", "Mở rương theo thứ tự hình trong sổ tay.", "Trăng → Núi → Sông → Sao."]
	if not has("hall_open"): return ["Cánh cửa chỉ thiếu một bộ phận.", "Dùng tay nắm lấy trong rương lên cửa phòng.", "Chọn Tay nắm cửa, rồi chạm Cửa mất tay nắm."]
	if not solved.has("bells"): return ["Những con chim chỉ cách gọi cửa.", "Đọc bảng tin hành lang rồi chạm bốn chuông.", "Gõ chuông 3 → 1 → 4 → 2."]
	if not has("kitchen_open"): return ["Chiếc chìa mới có vải xanh.", "Nó mở cửa nhà bếp ở hành lang.", "Chọn Khóa nhà bếp, chạm Cửa nhà bếp."]
	if not has("knot_cut"): return ["Một chiếc khóa nằm trong nút chỉ.", "Lấy kéo trong bếp, dùng lên nút chỉ đỏ ngoài hành lang.", "Bếp chung → Kéo trên bàn. Hành lang → chọn kéo → Nút chỉ đỏ."]
	if not has("shrine_open"): return ["Chiếc chìa hình sen thuộc về một gian phòng.", "Mở cửa gian thờ ở cuối hành lang.", "Chọn Khóa gian thờ rồi chạm Cửa gian thờ."]
	if not has("offerings"): return ["Bữa cơm còn thiếu nước, gạo và lửa.", "Bếp có bát, vòi nước và hũ gạo. Diêm vẫn ở trong túi.", "Lấy bát → dùng lên vòi nước. Đặt bát nước, gói gạo và dùng diêm trên ba chỗ tương ứng ở gian thờ."]
	if not solved.has("meal"): return ["Lễ vật đã đủ. Lời dặn ghi thứ tự.", "Chạm Mâm cơm, rồi làm theo ghi chú trên mâm.", "Nước → Gạo → Lửa."]
	if not has("archive_open"): return ["Ngọn nến đã chỉ về một cánh cửa.", "Dùng khóa ám khói lên cửa nhà kho trong gian thờ.", "Chọn Khóa nhà kho rồi chạm Cửa nhà kho."]
	if not solved.has("letter"): return ["Lá thư bị xé vẫn có thể đọc lại.", "Ghép thư trong kho theo câu văn. Chọn hai mảnh để đổi chỗ.", "An, nếu… → …đừng gọi… → Gọi tên… → Tắt đèn…"]
	if not solved.has("cabinet"): return ["Tủ giữ chìa hỏi năm sinh một người.", "Sổ người thuê trong kho có năm sinh của Mai.", "Mã tủ là 1986. Bên trong có mặt dây."]
	if not has("radio_open"): return ["Cần khôi phục điện lên sân thượng.", "Lấy tua vít trong kho. Mở radio ở bếp để lấy cầu chì.", "Kho ký ức → Tua vít. Bếp chung → chọn tua vít → Radio cũ."]
	if not has("power_on"): return ["Cầu chì còn tốt. Hộp điện đang trống.", "Lắp cầu chì vào hộp điện ngoài hành lang.", "Hành lang → chọn Cầu chì → Hộp điện."]
	if not has("pendant"): return ["Có thứ giúp Mai nhận ra bạn.", "Mang mặt dây đến người quay lưng trên sân thượng.", "Sân thượng → chọn Mặt dây của Mai → Người quay lưng."]
	if not solved.has("release"): return ["Làm theo lời chị trong lá thư.", "Chạm nút chỉ cuối cùng, nhớ thứ tự ba việc.", "Gọi tên → Gỡ chỉ → Tắt đèn."]
	return ["Bình minh đang tới. Sự thật có đủ chưa?", "Có ba bằng chứng: ảnh trong phòng, biên bản trong kho, lá thư đã ghép.", "Chạm Ranh giới bình minh trên sân thượng. Bạn vẫn có thể quay lại tìm đủ 3 bằng chứng trước khi chọn."]

func goal() -> String:
	return ["Khám xét phòng số 10. Tìm cách mở cửa.", "Mở nhà bếp và tìm đường vào gian thờ.", "Hoàn thành bữa cơm để phần. Mở nhà kho.", "Tìm sự thật và khôi phục điện cầu thang.", "Trao mặt dây. Làm theo lá thư của Mai."][chapter - 1]

func to_dict() -> Dictionary:
	return {"version": 1, "flags": flags, "inventory": inventory, "notes": notes, "evidence": evidence, "solved": solved, "visited": visited, "unlocked": unlocked, "room": room, "chapter": chapter, "ending": ending, "hints": hints, "elapsed": elapsed}

func commit() -> void:
	last_save_ok = save_game()
	changed.emit()

func save_game() -> bool:
	var temp := save_path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null: return false
	file.store_string(JSON.stringify(to_dict()))
	file.close()
	if FileAccess.file_exists(save_path):
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(save_path)) == OK and valid_save(parser.data):
			DirAccess.copy_absolute(ProjectSettings.globalize_path(save_path), ProjectSettings.globalize_path(save_path + ".bak"))
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(save_path)) == OK

func load_game() -> bool:
	recovered = false
	load_error = ""
	for path: String in [save_path, save_path + ".bak"]:
		if not FileAccess.file_exists(path): continue
		var parser := JSON.new()
		var parse_result := parser.parse(FileAccess.get_file_as_string(path))
		var data: Variant = parser.data if parse_result == OK else null
		if not valid_save(data):
			load_error = "Bản lưu chính không đọc được."
			continue
		flags = data.flags.duplicate(true)
		inventory = data.inventory.duplicate()
		notes = data.notes.duplicate()
		evidence = data.evidence.duplicate()
		solved = data.solved.duplicate()
		unlocked = data.unlocked.duplicate()
		visited = data.get("visited", ["room"]).duplicate()
		room = data.room
		chapter = int(data.chapter)
		ending = data.get("ending", "")
		hints = int(data.get("hints", 0))
		elapsed = maxf(0, float(data.get("elapsed", 0)))
		selected = ""
		recovered = path.ends_with(".bak")
		return true
	return false

static func valid_save(d: Variant) -> bool:
	if not d is Dictionary: return false
	if d.get("version") != 1 or not d.get("flags") is Dictionary: return false
	for counter: String in ["hints", "elapsed"]:
		var value: Variant = d.get(counter, 0)
		if not (value is int or value is float): return false
		if not is_finite(float(value)) or float(value) < 0: return false
		if counter == "hints" and float(value) != floorf(float(value)): return false
	for value: Variant in d.flags.values():
		if not value is bool: return false
	for key: String in ["inventory", "notes", "evidence", "solved", "unlocked", "visited"]:
		if not d.get(key) is Array: return false
		var seen: Array = []
		for value: Variant in d[key]:
			if seen.has(value): return false
			seen.append(value)
	for id: Variant in d.inventory:
		if not id is String or not CaseData.ITEMS.has(id): return false
	for id: Variant in d.notes:
		if not id is String or not CaseData.CLUES.has(id): return false
	for id: Variant in d.solved:
		if not id is String or not CaseData.PUZZLES.has(id): return false
	for id: Variant in d.unlocked:
		if not id is String or not CaseData.ROOMS.has(id): return false
	for id: Variant in d.visited:
		if not id is String or not d.unlocked.has(id): return false
	for id: Variant in d.evidence:
		if not ["photo", "ledger", "testimony"].has(id): return false
	if not d.get("room") is String or not d.unlocked.has(d.room): return false
	if not (d.get("chapter") is float or d.get("chapter") is int): return false
	if int(d.chapter) < 1 or int(d.chapter) > 5: return false
	if not ["", "truth", "release", "ashes"].has(d.get("ending", "")): return false
	return true
