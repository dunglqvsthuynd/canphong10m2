extends Node
## Trạng thái hành trình + ngôn ngữ nhỏ cho điều kiện/hiệu ứng dùng trong data/.
##
## Điều kiện: [["plant.owned", "==", true], ["stress", ">", 50]]  (tất cả phải đúng)
## Hiệu ứng:  [["put", "flags.x", 1], ["stress", -5], ["item", "mug", "table"], ...]

signal changed
signal ui_effect(kind: String)  ## "photo", "shop": việc mà màn chơi phải làm

const VERSION := 1
const TURNS := 3
const START_MINUTE := 17 * 60 + 40
const OPS: Array[String] = ["==", "!=", ">", "<", ">=", "<=", "has", "!has"]
const EFFECTS: Array[String] = ["put", "add", "stress", "coins", "buy_plant", "water", "cat_in",
	"item", "open", "close", "msg", "reply", "mem", "photo", "shop"]

var s: Dictionary = {}


func _ready() -> void:
	new_game("nu")


func new_game(style: String) -> void:
	s = {
		"version": VERSION, "style": style,
		"day": 1, "phase": "intro", "turns": TURNS, "turns_max": TURNS, "minutes": START_MINUTE,
		"dialogue": {}, "events": [],
		"stress": 55, "stress_log": [],
		"shut": 0, "met": 1, "knocked": false, "idle": 0, "hid": 0, "quiet": 0, "wish": "", "step": "", "ended": "",
		"coins": 120, "budget_days": [],
		"done": [], "counts": {}, "seen": [], "dishes": {}, "last_dish": "",
		"flags": {},
		"plant": {"owned": false, "day": 0, "moisture": 0, "over": 0, "dry_days": 0,
			"health": "none", "pos": "sill", "last_water": 0},
		"cat": {"where": "", "trust": 0, "stage": 0, "day_in": 0, "skipped": 0, "checked": false, "decided": "", "bed": ""},
		"habits": {"cook": 0, "rest": 0, "window": 0, "tidy": 0, "care": 0},
		"items": {},
		"messages": [], "journal": {}, "memories": {},
	}
	changed.emit()


## Đọc theo đường dẫn "a.b.c". Không có thì trả về null.
func val(path: String) -> Variant:
	var cur: Variant = s
	for key: String in path.split("."):
		if not (cur is Dictionary) or not (cur as Dictionary).has(key):
			return null
		cur = cur[key]
	return cur


func num(path: String) -> int:
	var v: Variant = val(path)
	return int(v) if (v is int or v is float) else 0


func put(path: String, value: Variant) -> void:
	var keys := path.split(".")
	var cur: Dictionary = s
	for i in keys.size() - 1:
		if not cur.has(keys[i]):
			cur[keys[i]] = {}
		cur = cur[keys[i]]
	cur[keys[-1]] = value


func check(conds: Variant) -> bool:
	if conds == null:
		return true
	for c: Array in conds:
		if not _check_one(c):
			return false
	return true


func _check_one(c: Array) -> bool:
	var a: Variant = val(c[0])
	var b: Variant = c[2]
	if b is float and b == floorf(b):
		b = int(b)
	match c[1]:
		"has": return (a is Array or a is Dictionary) and a.has(b)
		"!has": return not ((a is Array or a is Dictionary) and a.has(b))
	if a == null:
		# Chưa ghi nhận = giá trị rỗng cùng kiểu, để dữ liệu không phải khai báo trước mọi cờ.
		if b is bool: a = false
		elif b is int or b is float: a = 0
		else: a = ""
	if typeof(a) != typeof(b) and not ((a is int or a is float) and (b is int or b is float)):
		return c[1] == "!="
	match c[1]:
		"==": return a == b
		"!=": return a != b
		">": return a > b
		"<": return a < b
		">=": return a >= b
		"<=": return a <= b
	push_error("Toán tử lạ: %s" % [c])
	return false


func apply(effects: Variant) -> void:
	if effects == null:
		return
	for e: Array in effects:
		match e[0]:
			"put":
				var v: Variant = e[2]
				if v is float and v == floorf(v): v = int(v)
				put(e[1], v)
			"add": put(e[1], num(e[1]) + int(e[2]))
			"stress": ease_stress(int(e[1]))
			"coins": s.coins = maxi(0, int(s.coins) + int(e[1]))
			"buy_plant": CompanionController.receive_plant(s)
			"water": CompanionController.water(s)
			"cat_in": CompanionController.cat_in(s)
			"open": Withdrawal.open_up(s, int(e[1]))
			"close": Withdrawal.close_off(s, int(e[1]))
			"item": s.items[e[1]] = e[2]
			"msg": s.messages.append({"thread": e[1], "who": e[1], "text": e[2], "day": s.day})
			"reply": s.messages.append({"thread": e[1], "who": "an", "text": e[2], "day": s.day})
			"mem": s.memories[e[1]] = {"day": s.day, "text": e[2]}
			"photo":
				s.messages.append({"thread": "mom", "who": "an", "text": "", "photo": true, "day": s.day})
				ui_effect.emit("photo")
			"shop": ui_effect.emit("shop")
			_: push_error("Hiệu ứng lạ: %s" % [e])
	changed.emit()


## Đã nhẹ lòng thì mỗi việc chỉ đỡ thêm một ít, để không ai phải "cày" về 0.
func ease_stress(n: int) -> void:
	if n < 0 and int(s.stress) < 50:
		n = ceili(n * int(s.stress) / 50.0)
	s.stress = clampi(int(s.stress) + n, 0, 100)


## Chọn mục đầu tiên thỏa điều kiện trong [{"if":..., key:...}, ...]
func pick(list: Variant, key: String, fallback: Variant = "") -> Variant:
	if list is Array:
		for item: Dictionary in list:
			if check(item.get("if")):
				return item.get(key, fallback)
	return fallback


## Việc An hay làm, dùng để mở thêm lựa chọn riêng. Chỉ mở thêm, không khóa gì.
const HABITS := {
	"cook": ["cook_noodle", "cook_bread", "cook_rice", "cook_veg", "cook_soup", "reheat"],
	"rest": ["rest", "read", "read_corner"], "window": ["window_sit", "sill_clean"],
	"tidy": ["tidy", "decor"], "care": ["plant_water", "cat_care", "cat_sit", "cat_play", "porch_food", "visit_cat"],
}


func update_habits() -> void:
	for h: String in HABITS:
		var n := 0
		for id: String in HABITS[h]: n += int(s.counts.get(id, 0))
		s.habits[h] = n


## Thói quen rõ nhất, "" nếu chưa có gì nổi bật.
func top_habit() -> String:
	var best := ""
	var n := 2
	for h: String in HABITS:
		if int(s.habits[h]) > n:
			n = s.habits[h]
			best = h
	return best


func mood() -> String:
	if Withdrawal.level(s) > 0: return Withdrawal.MOOD[Withdrawal.level(s)]
	var v: int = s.stress
	if v <= 25: return "Tối nay khá yên"
	if v <= 50: return "Đã nhẹ lòng hơn một chút"
	if v <= 75: return "Vẫn còn nhiều điều trong đầu"
	return "Hôm nay hơi quá sức"


func clock() -> String:
	@warning_ignore("integer_division")
	return "%02d:%02d" % [int(s.minutes) / 60 % 24, int(s.minutes) % 60]
