class_name Withdrawal
## An thu mình lại: "cánh cửa" khép dần. s.shut 0..24; đủ 24 sau khi đã có người gõ cửa thì thua.
## Chỉ khép khi người chơi chọn trốn tránh (nói dối, lờ đi, trốn vào chăn). Nghỉ ngơi hay ở một mình không bị tính.
## Không có xác suất, và luôn có ít nhất một lần được cứu trước khi thua.

const STEPS: Array[int] = [6, 12, 18]
const KNOCK := 18
const LOSE := 24

const MOOD: Array[String] = ["", "An bắt đầu ngại mở cửa", "Điện thoại rung, An để yên", "An không muốn ai thấy mình"]
const THOUGHTS := [[],
	["Hôm nay không nói với ai câu nào. Cũng tiện.", "Để mai. Mai rồi tính.", "Chắc chẳng ai để ý đâu."],
	["Mùi trong phòng hơi lạ. An quen rồi.", "Có tiếng người cười ngoài ngõ. An kéo chăn lên.", "Tin nhắn chưa đọc: nhiều hơn hôm qua."],
	["Trần nhà có một vết ố hình quạt nan. An thuộc từng nan một.", "Đã lâu rồi An không nghe giọng của chính mình.", "Nếu không ai gõ cửa thì khỏi phải mở."],
]


static func level(s: Dictionary) -> int:
	var n := 0
	for t in STEPS:
		if int(s.shut) >= t: n += 1
	return n


## Sức mỗi tối giảm khi khép quá nửa, nhưng luôn còn hai việc để gỡ lại.
static func turns(s: Dictionary) -> int: return [3, 3, 2, 2][level(s)]


static func open_up(s: Dictionary, n: int) -> void:
	s.shut = maxi(0, int(s.shut) - n)
	s.met = s.day


static func close_off(s: Dictionary, n: int) -> void:
	s.shut = mini(LOSE, int(s.shut) + n)
	s.hid = int(s.hid) + 1


## Tính một lần lúc đi ngủ. how: "" ngủ thường, "rest" chủ động nằm yên, "hide" trốn vào chăn. Trả về mức thay đổi.
static func night(s: Dictionary, how: String = "") -> int:
	var before: int = s.shut
	var d := 0
	if how == "hide":
		d = 3 if int(s.stress) >= 60 else 2
		s.idle = int(s.idle) + 1
		s.hid = int(s.hid) + 1
	elif how == "rest": s["quiet"] = int(s.get("quiet", 0)) + 1
	elif int(s.turns) == 0: d = -1
	s.shut = clampi(before + d, 0, LOSE if s.knocked else LOSE - 1)
	return int(s.shut) - before


static func lost(s: Dictionary) -> bool: return s.knocked and int(s.shut) >= LOSE


static func thought(s: Dictionary) -> String:
	var list: Array = THOUGHTS[level(s)]
	return "" if list.is_empty() else list[int(s.day) % list.size()]


## Câu cần nhiều sức để nói: khép quá nửa thì vẫn nói được, nhưng tốn thêm một sức.
static func hard(s: Dictionary, choice: Dictionary) -> bool:
	if level(s) < 2: return false
	for e: Array in choice.get("effects", []):
		if e[0] == "open" and int(e[1]) >= 2: return true
	return false


## Những màn cuối khi thua, viết theo đúng những gì hành trình này có.
static func last_cards(s: Dictionary) -> Array[String]:
	var d: int = s.day
	var out: Array[String] = ["Buổi tối %d.\nBuổi tối %d.\nBuổi tối %d.\n\nAn thôi không đếm nữa." % [d, d + 1, d + 2]]
	var linh := "Chị Linh: “Em ổn không?”\n" if GameState.val("flags.linh_met") else ""
	out.append(linh + "Mẹ: “Sao không nghe máy con?”\nMẹ: “An ơi.”\n\nĐiện thoại hết pin. An không cắm sạc.")
	match s.cat.where:
		"room": out.append("Chú trông trọ mở cửa đón Mướp xuống tầng trệt.\nBa hôm liền nó quay lên, ngồi trước cửa phòng An.\n\nHôm thứ tư thì thôi.")
		"porch": out.append("Mướp ngồi ngoài cửa ba hôm.\nCái đĩa vẫn trống.\n\nHôm thứ tư, nó sang nhà khác.")
		"helper": out.append("Dưới tầng trệt, bà Sáu để dành một chỗ cạnh ghế mây.\n\nKhông ai xuống ngồi.")
	if s.plant.owned: out.append("Gai ngả về phía cửa sổ, tìm nắng.\n\nRèm không mở nữa.")
	else: out.append("Bậu cửa sổ phủ một lớp bụi mịn.\n\nChưa từng có gì đặt lên đó.")
	out.append("Ở công ty, có người mới ngồi vào bàn của An.\n\nNgười ta hỏi người cũ tên gì. Phải mất một lúc mới có ai nhớ ra.")
	out.append("Ngoài cửa có người gọi tên An. Giọng rất quen.\nChỉ cần trả lời một tiếng.\n\nAn nằm im, đợi tiếng bước chân đi xa.")
	return out


## Vì sao thua, từ dữ liệu thật.
static func reasons(s: Dictionary) -> String:
	var out: Array[String] = []
	if int(s.idle) > 0: out.append("%d tối An trốn vào chăn, không muốn ai thấy." % int(s.idle))
	if int(s.hid) > 0: out.append("%d lần An giấu đi, hoặc tránh mặt." % int(s.hid))
	out.append("Lần cuối An để ai đó lại gần: buổi tối %d." % int(s.met))
	out.append("Có người đã gõ cửa.")
	return "\n".join(out)
