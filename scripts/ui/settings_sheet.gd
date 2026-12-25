class_name SettingsSheet
## Đổ nội dung cài đặt vào một Sheet.

static func fill(sheet: Sheet, on_menu: Callable = Callable()) -> void:
	sheet.open("Cài đặt")
	_row(sheet, "Tốc độ chữ", [["Chậm", 25.0], ["Vừa", 45.0], ["Hiện ngay", 0.0]], "text_speed", on_menu)
	_row(sheet, "Cỡ chữ", [["Nhỏ", 24], ["Vừa", 28], ["Lớn", 33]], "font_size", on_menu)
	_row(sheet, "Chuyển động", [["Bình thường", false], ["Giảm bớt", true]], "reduce_motion", on_menu)
	_row(sheet, "Nhạc nền", [["Tắt", 0.0], ["Nhỏ", 0.35], ["Vừa", 0.7]], "music", on_menu)
	_row(sheet, "Tiếng động", [["Tắt", 0.0], ["Nhỏ", 0.35], ["Vừa", 0.7]], "sound", on_menu)
	_row(sheet, "Trò chơi nhỏ", [["Nhẹ tay", false], ["Khó dần", true]], "harder", on_menu)
	_row(sheet, "Rung", [["Tắt", false], ["Bật", true]], "haptic", on_menu)
	if on_menu.is_valid():
		sheet.option("Về màn hình chính", on_menu)
		sheet.text("Game tự lưu sau mỗi lựa chọn.", -6, UiKit.DIM)


static func _row(sheet: Sheet, title: String, opts: Array, key: String, on_menu: Callable) -> void:
	sheet.text(title, -4, UiKit.DIM)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	sheet.body.add_child(h)
	for o: Array in opts:
		var on: bool = Settings.get(key) == o[1]
		var b := UiKit.button(("✓ " if on else "") + str(o[0]), func() -> void:
			Settings.set(key, o[1])
			Settings.store()
			UiKit.theme()
			fill(sheet, on_menu))
		b.add_theme_font_size_override("font_size", 24)
		if on:
			UiKit.primary(b)
		h.add_child(b)
