class_name Traces
## Dấu vết của tối hôm trước: việc An đã làm (hay đã lơ) còn để lại gì trong tối nay.
## Cờ: tr_pot nồi ngâm, tr_fruit bịch quýt ở cửa, tr_dent chỗ lõm trên nệm, tr_bed Mướp nằm trên nệm. Mỗi tối kể nhiều nhất một câu.

const FLAGS: Array[String] = ["tr_pot", "tr_fruit", "tr_dent", "tr_bed"]


## Gọi đúng một lần khi đã sang ngày mới, trước khi xóa danh sách việc của tối cũ.
static func night(s: Dictionary) -> void:
	var f: Dictionary = s.flags
	for k in FLAGS: f.erase(k)
	f.erase("tr_say")
	var say := ""
	if s.done.has("cook") and f.get("burnt", false):
		f["tr_pot"] = true
		say = "pot"
	if s.cat.where == "room":
		if int(s.cat.stage) >= 2:
			f["tr_bed"] = true
			if not f.has("tr_bed_told"): say = "bed"
			f["tr_bed_told"] = true
		elif int(s.cat.trust) >= 8 and int(s.cat.stage) == 1:
			f["tr_dent"] = true
			if not f.has("tr_dent_told"): say = "dent"
			f["tr_dent_told"] = true
	if int(s.day) == 8 and f.get("linh_gone", false) and f.get("linh_reply", "") == "later":
		GameState.apply([["msg", "linh", "File kho gửi rồi nha."]])
		say = "linh_file"
	if int(s.day) == 13 and f.get("ghosted", false):
		GameState.apply([["msg", "linh", "Trưa nay chị ăn trước nha."]])
		say = "linh_lunch"
	if int(s.day) == 9 and f.has("tro_day_08_eve_1"):
		f["tr_fruit"] = true
		say = "fruit_wet" if f["tro_day_08_eve_1"] == "bad" else "fruit"
	if say != "": f["tr_say"] = say


## Câu kể của tối nay {pose, text}; {} nếu không có hoặc đã kể. Lấy ra là coi như đã kể.
static func take() -> Dictionary:
	var f: Dictionary = GameState.s.flags
	if GameState.s.phase != "free" or not f.has("tr_say"): return {}
	var out: Dictionary = Notes.data().traces.get(f["tr_say"], {})
	f.erase("tr_say")
	return out


static func on(k: String) -> bool: return bool(GameState.s.flags.get(k, false))


## Nồi còn ngâm cho tới khi An nấu lại.
static func pot() -> bool: return on("tr_pot") and not GameState.s.done.has("cook")
