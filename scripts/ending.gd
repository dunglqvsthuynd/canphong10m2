class_name Ending
## Chọn cái kết từ dữ liệu thật của hành trình và điều An muốn ở tối cuối.
## Mỗi kết có tên, sắc thái, cảnh riêng; phần "Ở lại sau cùng" ghép từ từng lựa chọn nên gần như không ai giống ai.

const SEEN_FILE := "ket.json"


static func all() -> Array: return Content.endings().endings


static func find(id: String) -> Dictionary:
	for e: Dictionary in all():
		if e.id == id: return e
	return {}


static func wish_node() -> Dictionary:
	var w: Dictionary = Content.endings().wish
	var out := {"speaker": "", "text": w.ask, "choices": []}
	for i in (w.choices as Array).size():
		out.choices.append({"index": i, "text": w.choices[i].text, "enabled": true, "note": ""})
	return out


## Các dữ kiện tính sẵn cho điều kiện "end.*".
static func facts() -> void:
	var s := GameState.s
	s["end"] = {
		"items": (s.items as Dictionary).values().filter(func(v: String) -> bool: return v != "stored").size(),
		"plant_ok": bool(s.plant.owned) and s.plant.health != "attention",
		"habit": GameState.top_habit(),
		"linh": GameState.val("flags.lunch_plan") in ["together", "bring", "share"],
	}


## Lần chọn cuối khi cửa còn khép: bước tiếp hay quay lại. {} nếu điều muốn này không bị cánh cửa cản.
static func step(wish: String) -> Dictionary:
	facts()
	for e: Dictionary in all():
		if e.wish != wish or not e.has("if") or e["if"][-1][0] != "step": continue
		if GameState.check(e["if"].slice(0, -1)):
			for w: Dictionary in Content.endings().wish.choices:
				if w.id == wish: return w.step
	return {}


static func resolve(wish: String) -> String:
	facts()
	for e: Dictionary in all():
		if e.wish == wish and GameState.check(e.get("if")): return e.id
	return ""


## Chốt kết, ghi vào bộ sưu tập (tách khỏi bản lưu nên chơi mới vẫn còn).
static func finish(wish: String) -> Dictionary:
	GameState.s.wish = wish
	GameState.s.ended = resolve(wish)
	SaveManager.save()
	var seen := seen_ids()
	if not GameState.s.ended in seen:
		seen.append(GameState.s.ended)
		if SaveManager.enabled:
			var f := FileAccess.open(_file(), FileAccess.WRITE)
			if f: f.store_string(JSON.stringify(seen))
	return find(GameState.s.ended)


static func _file() -> String: return SaveManager.path.get_basename() + "_" + SEEN_FILE


static func seen_ids() -> Array:
	if not FileAccess.file_exists(_file()): return []
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(_file()))
	return v if v is Array else []


## Những dòng riêng của hành trình này, sáng hay tối tùy cánh cửa.
static func traces() -> Array[String]:
	facts()
	var s := GameState.s
	var dark := int(s.shut) >= 6
	var out: Array[String] = []
	if s.plant.owned:
		if not s.end.plant_ok: out.append("Gai nhăn đi một chút. Nó vẫn đợi.")
		elif dark: out.append("Gai vẫn nghiêng về phía cửa sổ, dù rèm đã kéo.")
		elif int(s.plant.day) <= 3: out.append("Gai ở bậu cửa từ những tối đầu tiên." if s.plant.pos == "sill" else "Gai ở góc bàn từ những tối đầu tiên, sát bên tay An.")
		else: out.append("Gai đến muộn, nhưng đến đúng lúc.")
	else: out.append("Bậu cửa sổ trống, chỉ có bụi và nắng." if dark else "Bậu cửa sổ trống, và chỗ trống ấy là do An chọn.")
	match str(s.cat.where):
		"room": out.append({"bed": "Ổ của Mướp ở cạnh nệm, cách tay An một gang.", "window": "Ổ của Mướp ở dưới cửa sổ, chỗ có nắng sớm."}.get(s.cat.bed, "Mướp vẫn thích gầm bàn nhất."))
		"porch": out.append("Mướp giữ cái ngưỡng cửa, không vào hẳn, không đi hẳn.")
		"helper": out.append("Mướp ngủ ở tầng trệt. Có hôm nó ngước lên nghe tiếng dép." if GameState.num("counts.visit_cat") > 0 else "Mướp ngủ ở tầng trệt. An vẫn định bữa nào xuống thăm.")
	var talk := {"room": "Chị Linh vẫn hỏi cái đèn phòng An đã chịu sáng chưa.", "food": "Chị Linh vẫn húp hết tô canh dở, vì phép lịch sự.",
		"quiet": "Chị Linh biết An ít nói, nên có hôm hai người chỉ ngồi im.", "cat": "Chị Linh vẫn gọi Mướp là cái chổi.",
		"plant": "Chị Linh hứa sẽ không tưới cà phê cho Gai.", "nap": "Chị Linh kể với cả phòng về tài ngủ của An.", "listen": "Chị Linh bảo kể chuyện cho An nghe là sướng nhất."}
	if talk.has(GameState.val("flags.linh_talk")): out.append(talk[GameState.val("flags.linh_talk")])
	match GameState.val("flags.mom_15"):
		"fine": out.append("Trong máy mẹ, An lúc nào cũng ăn đều." if dark else "Mẹ vẫn hỏi An có gầy đi không.")
		"honest": out.append("Mẹ gửi lên một thùng cháo gói. Hai mươi bốn gói.")
		"dish": out.append("Mẹ chờ An về nấu thử món tủ.")
		"alone": out.append("Mẹ không hỏi An có buồn không nữa. Mẹ biết rồi.")
	match GameState.val("flags.friend"):
		"sent": out.append("Đứa bạn cũ vẫn gửi ảnh con chó, không giải thích gì.")
		"kept": out.append("Tấm thiệp vẫn đứng cạnh hộp bút. Lời nhắn đó không có hạn.")
		"buried": out.append("Dưới đáy thùng có một tấm thiệp chưa ai trả lời.")
	if int(s.get("quiet", 0)) >= 3: out.append("Có %d tối An chỉ nằm yên, và không thấy tiếc." % int(s.quiet))
	var pick := {"mug": "Chiếc cốc mang từ nhà cũ có một vết mẻ mới.", "photo": "Tấm ảnh cũ đã có một chỗ để đứng.", "book": "Quyển sổ còn trống hơn một nửa."}
	if pick.has(GameState.val("flags.box_pick")): out.append(pick[GameState.val("flags.box_pick")])
	var lay := {"high": "Cái kệ An tự đóng vẫn nghiêng hai độ.", "box": "Cái hộp giấy vẫn chưa ai nỡ vứt.", "drawer": "Một ngăn tủ đóng lại, nghe rất gọn."}
	if lay.has(GameState.val("flags.layout")): out.append(lay[GameState.val("flags.layout")])
	var best := ""
	for d: String in s.dishes:
		if best == "" or int(s.dishes[d]) > int(s.dishes[best]): best = d
	if best != "" and int(s.dishes[best]) >= 2:
		for a: Dictionary in Content.activities():
			if a.get("dish", "") == best:
				out.append("Hễ nghĩ tới căn phòng này là nhớ mùi %s." % a.dish_name)
				break
	var h := GameState.top_habit()
	if h != "": out.append(Journey.HABIT_TEXT[h])
	if (s.memories as Dictionary).has("knock"): out.append("Có một tối An suýt không mở cửa.")
	return out
