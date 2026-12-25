extends Node
## Lưu/tải một hành trình. Ghi ra tệp tạm rồi mới thay, giữ một bản dự phòng.

enum Status { NONE, OK, BROKEN }

var path: String = "user://save.json"
var enabled: bool = true
var last_error: String = ""


func _bak() -> String: return path + ".bak"


func save() -> bool:
	if not enabled:
		return true
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		last_error = "Không ghi được tệp lưu (%s)." % error_string(FileAccess.get_open_error())
		push_warning(last_error)
		return false
	f.store_string(JSON.stringify(GameState.s, "\t"))
	f.close()
	# Chỉ bản đọc được mới được làm dự phòng, tránh đè bản tốt bằng bản hỏng.
	if not _read(path).is_empty():
		DirAccess.copy_absolute(_abs(path), _abs(_bak()))
	var err := DirAccess.rename_absolute(_abs(tmp), _abs(path))
	if err != OK:
		last_error = "Không thay được tệp lưu (%s)." % error_string(err)
		push_warning(last_error)
		return false
	last_error = ""
	return true


func _knock() -> String: return path + ".gocua"


## Giữ lại đúng lúc có tiếng gõ cửa, để thua rồi vẫn quay về đó được.
func mark_knock() -> void:
	if enabled and save(): DirAccess.copy_absolute(_abs(path), _abs(_knock()))


func can_rewind() -> bool: return not _read(_knock()).is_empty()


func rewind() -> bool: return _load_from(_knock()) and save()


func status() -> Status:
	if not FileAccess.file_exists(path):
		return Status.BROKEN if FileAccess.file_exists(_bak()) else Status.NONE
	return Status.BROKEN if _read(path).is_empty() else Status.OK


func has_backup() -> bool:
	return not _read(_bak()).is_empty()


func load_game() -> bool:
	return _load_from(path)


## Khôi phục bản dự phòng; tệp hỏng được giữ lại với đuôi .hong
func restore_backup() -> bool:
	if not has_backup():
		return false
	keep_broken()
	DirAccess.copy_absolute(_abs(_bak()), _abs(path))
	return load_game()


func keep_broken() -> void:
	if FileAccess.file_exists(path) and _read(path).is_empty():
		DirAccess.rename_absolute(_abs(path), _abs(path + ".hong"))


func _load_from(p: String) -> bool:
	var d := _read(p)
	if d.is_empty():
		return false
	# Bù các trường thêm ở bản mới bằng giá trị mặc định.
	GameState.new_game(d.get("style", "nu"))
	GameState.s.merge(d, true)
	GameState.s.version = GameState.VERSION
	if not d.has("met"): GameState.s.met = GameState.s.day  # bản lưu cũ bắt đầu với cửa mở
	GameState.update_habits()
	GameState.changed.emit()
	return true


func _read(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(p)) != OK or not (json.data is Dictionary):
		return {}
	var d: Dictionary = _ints(json.data)
	for key: String in ["version", "day", "phase", "plant", "items", "flags", "turns", "stress"]:
		if not d.has(key):
			return {}
	if int(d.version) > GameState.VERSION:
		return {}
	return d


## JSON trả mọi số về float; đưa số nguyên về int để so sánh cho đúng.
func _ints(v: Variant) -> Variant:
	if v is float and v == floorf(v):
		return int(v)
	if v is Array:
		return (v as Array).map(_ints)
	if v is Dictionary:
		var out := {}
		for k: Variant in v:
			out[k] = _ints(v[k])
		return out
	return v


func _abs(p: String) -> String: return ProjectSettings.globalize_path(p)
