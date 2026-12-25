class_name Notes
## Những tờ giấy của T.: mỗi tờ giao một nhiệm vụ, làm xong nhiệm vụ mới tìm được tờ sau. Đủ năm tờ thì mở hai kết riêng.
## flags.note = số tờ đã tìm. Điều kiện từng tờ nằm ở data/activities.json (note_1..note_5).

const LAST := 5
const MARKS := {"cook": "did_cook", "tidy": "did_tidy", "window_sit": "did_window", "sill_clean": "did_window"}


static func data() -> Dictionary: return Content.load_json("res://data/notes.json")
static func found() -> int: return GameState.num("flags.note")


## Việc vừa làm có tính là xong nhiệm vụ không. Nấu cháy thì chưa tính.
static func mark(a: Dictionary, how: String) -> void:
	var g := ActivityController.group(a)
	if g == "cook":
		GameState.s.flags["burnt"] = how == "bad"
		if how == "bad": return
	if MARKS.has(g): GameState.s.flags[MARKS[g]] = true


## Tờ kế tiếp đã tìm được chưa. day: xem trước cho tối nào.
static func ready(day: int) -> bool:
	if found() >= LAST: return false
	var a := ActivityController.find("note_%d" % (found() + 1))
	return int(a.get("from", 1)) <= day and GameState.check(a.get("if"))


## Dòng nhắc trên màn hình: đi tìm, đang có nhiệm vụ, hoặc phải đợi.
static func goal() -> String:
	if found() >= LAST: return Riddles.goal()
	var q: Dictionary = data().steps[found()]
	if ready(int(GameState.s.day)): return q.hunt
	var a := ActivityController.find("note_%d" % (found() + 1))
	return q.task if not GameState.check(a.get("if")) else "Tờ sau phải đợi tối khác"


## Câu gợi trước khi ngủ, mỗi tờ chỉ gợi một lần. Gọi trước khi sang ngày mới.
static func tease() -> String:
	if not ready(int(GameState.s.day) + 1) or GameState.num("flags.teased") >= found(): return ""
	GameState.s.flags["teased"] = found()
	return data().steps[found()].tease


## Câu kể kết quả trò chơi nhỏ.
static func line(kind: String, how: String) -> String:
	var list: Array = data().lines.get(kind, {}).get(how, [])
	return "" if list.is_empty() else list[int(GameState.s.done.size() + GameState.s.day) % list.size()]
