class_name ActivityController
## Kiểm tra lượt, điều kiện và áp dụng hoạt động đúng một lần mỗi tối.


static func find(id: String) -> Dictionary:
	for a: Dictionary in Content.activities():
		if a.id == id:
			return a
	return {}


static func at_spot(spot: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for a: Dictionary in Content.activities():
		if (a.spot == spot or spot in a.get("also", [])) and int(a.get("from", 1)) <= int(GameState.s.day) and GameState.check(a.get("if")) and (Riddles.rested() or not str(a.id).begins_with("rid_")):
			out.append(a)
	return out


static func cost(a: Dictionary) -> int: return int(a.get("cost", 0))
static func group(a: Dictionary) -> String: return a.get("group", a.id)
static func is_done(a: Dictionary) -> bool: return GameState.s.done.has(group(a))


## "" nếu làm được, ngược lại là lý do hiện cho người chơi.
static func blocked(a: Dictionary) -> String:
	if a.get("once", cost(a) > 0) and is_done(a):
		return "tối nay làm rồi"
	if cost(a) > int(GameState.s.turns):
		return "tối nay đã đủ việc"
	return ""


## Trả về lời phản hồi; "" nếu không thực hiện (khi đó không đổi trạng thái).
## how: kết quả trò chơi nhỏ ("good", "ok", "bad", "skip").
static func perform(id: String, how: String = "ok") -> String:
	var a := find(id)
	if a.is_empty() or GameState.s.phase != "free" or blocked(a) != "" \
			or int(a.get("from", 1)) > int(GameState.s.day) or not GameState.check(a.get("if")):
		return ""
	var s := GameState.s
	var burnt: bool = how == "bad" and a.get("mini", "") == "stove"
	var text := Notes.line("stove", "bad") if burnt else _response(a)   # chọn trước khi trạng thái đổi; cháy thì không kể "vừa chín tới"
	s.counts[a.id] = int(s.counts.get(a.id, 0)) + 1
	if a.get("once", cost(a) > 0):
		s.done.append(group(a))
	if cost(a) > 0:
		s.turns = int(s.turns) - cost(a)
		s.minutes = int(s.minutes) + int(a.get("minutes", 30))
	if a.has("dish"):
		s.dishes[a.dish] = int(s.dishes.get(a.dish, 0)) + 1
		s.last_dish = a.dish
		if int(s.dishes[a.dish]) == 3:
			text += "\n\nLần thứ ba nấu món này rồi. Chắc nó thành món quen."
			GameState.apply([["mem", "dish_" + str(a.dish), "Món quen đầu tiên trong phòng: %s." % a.dish_name]])
	Notes.mark(a, how)
	Riddles.mark(a)
	GameState.update_habits()
	GameState.apply(a.get("effects"))
	SaveManager.save()
	return text


## Ưu tiên câu chưa nghe; hết câu mới thì luân phiên.
static func _response(a: Dictionary) -> String:
	var ok: Array[int] = []
	var list: Array = a.get("responses", [])
	for i in list.size():
		if GameState.check(list[i].get("if")):
			ok.append(i)
	if ok.is_empty():
		return "…"
	for i in ok:
		var key := "%s#%d" % [a.id, i]
		if not GameState.s.seen.has(key):
			GameState.s.seen.append(key)
			return list[i].text
	return list[ok[int(GameState.s.counts.get(a.id, 0)) % ok.size()]].text
