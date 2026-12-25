class_name Content
## Đọc và giữ dữ liệu truyện trong res://data.

static var _cache: Dictionary = {}


static func load_json(path: String) -> Variant:
	if not _cache.has(path):
		var json := JSON.new()
		var err := json.parse(FileAccess.get_file_as_string(path))
		if err != OK:
			push_error("%s dòng %d: %s" % [path, json.get_error_line(), json.get_error_message()])
			return null
		_cache[path] = json.data
	return _cache[path]


static func day_path(day: int) -> String: return "res://data/days/day_%02d.json" % day
static func has_day(day: int) -> bool: return FileAccess.file_exists(day_path(day))
static func day(n: int) -> Dictionary: return load_json(day_path(n))
static func activities() -> Array: return load_json("res://data/activities.json")
static func endings() -> Dictionary: return load_json("res://data/endings.json")
static func items() -> Dictionary: return load_json("res://data/items.json")


## ref "day_02" -> tệp ngày; "granny" -> data/dialogues/granny.json
static func dialogue(ref: String) -> Dictionary:
	var dir := "days" if ref.begins_with("day_") else "dialogues"
	return load_json("res://data/%s/%s.json" % [dir, ref])
