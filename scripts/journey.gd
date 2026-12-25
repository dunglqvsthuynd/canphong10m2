class_name Journey
## Kể lại hướng đi của người chơi bằng lời, từ dữ liệu thật. Sẽ dùng tiếp cho đoạn kết.

const HABIT_TEXT := {
	"cook": "Tối nào có thể thì An nấu ăn.", "rest": "An học được cách nằm xuống trước khi kiệt sức.",
	"window": "An có một chỗ ngồi quen bên cửa sổ.", "tidy": "An hay sắp xếp lại đồ đạc, mỗi lần một góc.",
	"care": "An dành nhiều buổi tối để chăm một sinh vật khác.",
}


static func summary() -> String:
	var s := GameState.s
	var out: Array[String] = []
	if s.plant.owned: out.append("Gai về với An từ tối %d." % int(s.plant.day))
	else: out.append("Bậu cửa sổ của An không có cây, và vẫn là chỗ sáng nhất phòng.")
	match s.cat.where:
		"room": out.append("Mướp ở cùng An từ tối %d." % int(s.cat.day_in))
		"porch": out.append("Mướp ở ngoài hiên, cách An một cánh cửa.")
		"helper": out.append("Mướp ở tầng trệt với bà Sáu, An ghé lúc nào cũng được.")
	match GameState.val("flags.lunch_plan"):
		"together", "bring", "share": out.append("An đã có bữa trưa đầu tiên với chị Linh.")
		"later": out.append("Chị Linh vẫn để dành cho An một bữa trưa.")
	if GameState.num("flags.honest") > 0: out.append("Đôi lần, An đã nói đúng điều mình nghĩ.")
	if GameState.s.memories.has("knock"): out.append("Có một tối An suýt không mở cửa.")
	if Withdrawal.level(s) >= 2: out.append("Cánh cửa phòng vẫn đang khép dần.")
	var h := GameState.top_habit()
	if h != "": out.append(HABIT_TEXT[h])
	return "\n".join(out)
