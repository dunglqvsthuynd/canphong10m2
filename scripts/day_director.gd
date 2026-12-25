class_name DayDirector
## Mở ngày, chạy sự kiện chính, kết ngày. phase: intro -> scene -> free -> (ngủ) intro...


const BUDGET_DAYS: Array[int] = [8, 15, 22]
const BUDGET := 60


static func info() -> Dictionary: return Content.day(GameState.s.day)


static func begin_scene() -> void:
	if GameState.s.phase != "intro":
		return
	GameState.s.phase = "scene"
	GameState.apply(info().get("effects"))
	DialogueRunner.start("day_%02d" % int(GameState.s.day))


## Có người gõ cửa trước cảnh của tối nay? Mỗi lần khép tới ngưỡng chỉ gõ một lần.
static func knock() -> bool:
	var s := GameState.s
	if s.phase != "intro": return false
	if DialogueRunner.active(): return true  # tải lại giữa lúc gõ cửa
	if s.knocked or int(s.shut) < Withdrawal.KNOCK: return false
	s.knocked = true
	DialogueRunner.start("knock")
	SaveManager.mark_knock()
	return true


## Kết ngày. Trả về {} nếu không ở lúc được ngủ (bấm lần hai, đang trong cảnh...).
static func sleep(how: String = "") -> Dictionary:
	var s := GameState.s
	if s.phase != "free" or DialogueRunner.active():
		return {}
	var data := info()
	var out := {"day": s.day, "night": GameState.pick(data.get("night"), "text"),
		"journal": GameState.pick(data.get("journal"), "text")}
	out["tease"] = Notes.tease()
	out["door"] = Withdrawal.night(s, how)
	if how == "rest": GameState.ease_stress(-4)
	out["thought"] = Withdrawal.thought(s)
	if Withdrawal.lost(s):
		s.phase = "over"
		SaveManager.save()
		GameState.changed.emit()
		return out
	if out.journal != "":
		s.journal[str(s.day)] = out.journal
	GameState.ease_stress(-5)
	s.stress_log.append(s.stress)
	CompanionController.night(s)
	s.day = int(s.day) + 1
	CompanionController.cat_morning(s, s.done.has("cat_care"))
	Traces.night(s)
	s.phase = "intro"
	s.turns_max = Withdrawal.turns(s)
	s.turns = s.turns_max
	s.minutes = GameState.START_MINUTE
	s.done = []
	if int(s.day) in BUDGET_DAYS and not s.budget_days.has(s.day):
		s.budget_days.append(s.day)
		s.coins = int(s.coins) + BUDGET
	SaveManager.save()
	GameState.changed.emit()
	return out
