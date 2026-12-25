class_name EndingSheet
## Trang sưu tập các cái kết đã gặp.

const GROUPS := [["home", "Ở lại"], ["meet", "Gặp một người"], ["mom", "Về với mẹ"], ["leave", "Rời đi"], ["none", "Không mong gì"], ["help", "Cần ai đó ở cạnh"], ["lose", "Thua cuộc"]]
const COLORS := {"vui": Color("e6bf80"), "buon": Color("a9c1d5"), "kinh_di": Color("c9967e")}


static func title() -> String: return "Những cái kết (%d/%d)" % [Ending.seen_ids().size(), Ending.all().size()]


static func fill(sheet: Sheet, back: Callable = Callable()) -> void:
	sheet.open(title(), 0.45, not back.is_valid())
	if back.is_valid(): sheet.option("Quay lại", back)  # danh sách dài, nút thoát phải thấy ngay
	var seen := Ending.seen_ids()
	for g: Array in GROUPS:
		sheet.text(g[1], -4, UiKit.DIM)
		for e: Dictionary in Ending.all():
			if e.wish != g[0]: continue
			if e.id in seen: sheet.text("● " + str(e.title), 0, COLORS[e.tone])
			elif e.get("secret", false): sheet.text("○ ???", -4, Color("5a5368"))  # kết bí ẩn: không gợi ý
			else: sheet.text("○ ???   %s" % e.hint, -4, Color("776d85"))
	if back.is_valid(): sheet.option("Quay lại", back)
