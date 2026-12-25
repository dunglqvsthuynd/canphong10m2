class_name Riddles
## Chuyện thứ hai: những ngăn còn lại trong cái tủ gầm cầu thang. flags.rid = số câu đố đã giải. Chỉ mở khi đã đủ năm tờ giấy của T.
## Điều kiện từng câu nằm ở data/activities.json (rid_1..rid_6), chữ ở data/notes.json ("riddles").

const LAST := 6


static func solved() -> int: return GameState.num("flags.rid")
static func open() -> bool: return Notes.found() >= Notes.LAST and int(GameState.s.day) >= 6


## Mỗi tối chỉ một câu.
static func rested() -> bool: return GameState.num("flags.rid_day") < int(GameState.s.day)
static func mark(a: Dictionary) -> void:
	if str(a.id).begins_with("rid_"): GameState.s.flags["rid_day"] = int(GameState.s.day)


static func goal() -> String:
	if not open() or solved() >= LAST: return ""
	var a := ActivityController.find("rid_%d" % (solved() + 1))
	return Notes.data().riddles[solved()].hunt if rested() and int(a.get("from", 1)) <= int(GameState.s.day) else "Câu đố sau phải đợi tối khác"


## Manh mối đã có, để đọc lại trong sổ tay.
static func known() -> Array:
	var out: Array = []
	for i in solved(): out.append(Notes.data().riddles[i].note)
	return out
