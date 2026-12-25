class_name CompanionController
## Nhịp riêng của Gai và Mướp. Không có xác suất, không chết, không ốm bất ngờ.

const DRY_PER_DAY := 14
const WET := 60     ## trên mức này: đất còn ướt
const DRY := 30     ## dưới mức này: đất khô, tưới được


static func receive_plant(s: Dictionary) -> void:
	s.plant.owned = true
	s.plant.day = s.day
	s.plant.moisture = 70
	s.plant.over = 0
	s.plant.dry_days = 0
	s.plant.health = "ok"


static func water(s: Dictionary) -> void:
	var p: Dictionary = s.plant
	if int(p.moisture) >= DRY:
		p.over = int(p.over) + 1
	elif p.health == "attention":
		p.health = "recovering"
	p.moisture = mini(100, int(p.moisture) + 55)
	p.last_water = s.day
	p.dry_days = 0
	if int(p.over) >= 2:
		p.health = "attention"


const TRUST_STEPS: Array[int] = [4, 10, 18, 28]  ## mốc lòng tin để sang giai đoạn 1..4


static func cat_in(s: Dictionary) -> void:
	s.cat.where = "room"
	s.cat.day_in = s.day


## Giai đoạn 0..4. Lòng tin cần cả chăm sóc lẫn thời gian: ba tối mới lên được một bậc.
static func cat_stage(s: Dictionary) -> int:
	if s.cat.where != "room": return 0
	var st := 0
	for t in TRUST_STEPS:
		if int(s.cat.trust) >= t: st += 1
	@warning_ignore("integer_division")
	return mini(st, (int(s.day) - int(s.cat.day_in)) / 3)


## Gọi khi đã sang ngày mới. Bỏ một tối không làm mất lòng tin; đồ ăn cơ bản luôn có sẵn.
static func cat_morning(s: Dictionary, cared: bool) -> void:
	if s.cat.where == "room":
		s.cat.trust = int(s.cat.trust) + 1
		s.cat.skipped = 0 if cared else int(s.cat.skipped) + 1
	s.cat.stage = cat_stage(s)


## Gọi đúng một lần khi qua đêm.
static func night(s: Dictionary) -> void:
	var p: Dictionary = s.plant
	if not p.owned:
		return
	p.moisture = maxi(0, int(p.moisture) - DRY_PER_DAY)
	if p.health == "recovering":
		p.health = "ok"
	if int(p.over) >= 2 and int(p.moisture) < WET:
		p.over = 0
		p.health = "recovering"
	if int(p.moisture) == 0:
		p.dry_days = int(p.dry_days) + 1
		if int(p.dry_days) >= 3:
			p.health = "attention"


static func describe(s: Dictionary) -> String:
	var p: Dictionary = s.plant
	var soil: String
	if int(p.moisture) > WET: soil = "Đất còn ướt, chạm vào thấy mát tay. Chưa cần tưới."
	elif int(p.moisture) >= DRY: soil = "Mặt đất se lại, bên dưới còn hơi ẩm. Để thêm vài hôm cũng được."
	else: soil = "Đất khô, tơi ra dưới đầu ngón tay. Tưới được rồi."
	match p.health:
		"attention":
			if int(p.over) >= 2:
				return "Thân cây hơi mềm, màu nhạt đi. Đất ướt quá. Để yên cho đất khô bớt là được."
			return "Thân cây hơi nhăn. Đất khô đã mấy hôm. Tưới một lần là nó đỡ."
		"recovering": return "Gai đang căng lại từng chút. " + soil
	return "Gai vẫn đứng thẳng, bé bằng nắm tay. " + soil
