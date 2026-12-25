extends Node
## Mỗi kết một con đường: chơi đủ 15 tối bằng đúng luật thật, chỉ bằng lựa chọn, không sửa trạng thái.
## In ra tổ hợp dẫn tới từng kết. godot --headless --path . res://tests/roads.tscn

const HIDE_ALL := {"day_01/msg": 0, "day_01/eve": 1, "day_03/eve": 2, "day_05/msg": 3, "day_05/eve": 2, "day_06/eve": 2, "day_09/eve": 1, "day_10/eve": 2, "day_11/eve": 2, "day_12/ask": 4}
const NO_LINH := {"day_12/ask": 2}
const LINH := {"day_12/ask": 0}
const IN := {"day_08/see": 0, "day_10/room": 0, "day_15/room": 0}
const PORCH := {"day_08/see": 1, "day_09/porch": 0, "day_10/porch": 1, "day_14/porch": 1}
const OUT := {"day_08/see": 3, "day_15/helper": 0}
const PLANT := {"day_02/offer": 0}
const NO_PLANT := {"day_02/offer": 2, "day_07/choose": 3}
const NOTES := ["note_1", "note_2", "note_3", "note_4", "note_5", "cook_noodle", "tidy", "window_sit"]
const RIDS := ["rid_1", "rid_2", "rid_3", "rid_4", "rid_5", "rid_6"]
const EMPTY := {"day_15/corner": 1}

## kết: [điều muốn, [các tổ hợp], việc mỗi tối, cách ngủ, số tối trốn đầu tiên (âm: bắt đầu trốn sau ngần ấy tối), bước cuối]
var roads := {
	"chu_t": ["home", [IN, PLANT], NOTES + RIDS, "", 0, ""],
	"cay_but": ["leave", [OUT, NO_PLANT], NOTES + RIDS, "", 0, ""],
	"go_tuong": ["home", [IN, PLANT], NOTES, "", 0, ""],
	"to_giay": ["leave", [OUT, NO_PLANT], NOTES, "", 0, ""],
	"quen_roi": ["home", [HIDE_ALL], [], "hide", 8, ""],
	"phong_dep": ["home", [HIDE_ALL, {"shop": 1}], ["shower"], "", 0, ""],
	"de_den": ["home", [HIDE_ALL], ["shower"], "", 0, ""],
	"nha": ["home", [IN, PLANT], ["plant_water", "cat_care"], "", 0, ""],
	"hai_bong": ["home", [IN, NO_PLANT], ["cat_care"], "", 0, ""],
	"nu_dau": ["home", [OUT, PLANT], ["plant_water"], "", 0, ""],
	"chau_kho": ["home", [OUT, PLANT], ["shower"], "", 0, ""],
	"du_mot_nguoi": ["home", [OUT, NO_PLANT, EMPTY], [], "rest", 0, ""],
	"mot_nguoi_hai_mon": ["home", [OUT, NO_PLANT, EMPTY], ["cook_noodle"], "", 0, ""],
	"goc_minh": ["home", [OUT, NO_PLANT, {"day_15/corner": 0}], ["shower"], "", 0, ""],
	"mot_minh": ["home", [OUT, NO_PLANT, EMPTY], ["shower"], "", 0, ""],
	"nua_cau_thang": ["meet", [HIDE_ALL], [], "hide", 8, ""],
	"em_ban": ["meet", [HIDE_ALL], ["shower"], "", 0, ""],
	"them_dua": ["meet", [LINH], ["cook_noodle"], "", 0, ""],
	"cua_so_mo": ["meet", [LINH], ["shower"], "", 0, ""],
	"bac_them": ["meet", [NO_LINH, OUT], ["shower"], "", 0, ""],
	"cua_thu_ba": ["meet", [NO_LINH, IN], ["window_sit"], "", 0, ""],
	"ban_ben": ["meet", [NO_LINH, IN], ["shower"], "", 0, ""],
	"chuyen_xe_cuoi": ["mom", [HIDE_ALL], [], "hide", 8, ""],
	"vui_lam": ["mom", [HIDE_ALL, {"day_07/choose": 2, "day_13/talk_o": 0}], ["shower"], "", 0, ""],
	"de_con_nau": ["mom", [LINH], ["cook_noodle"], "", 0, ""],
	"anh_tu_lanh": ["mom", [{"day_01/msg": 1, "day_07/choose": 1}], ["shower"], "", 0, ""],
	"ve_toi": ["mom", [{"day_01/msg": 1, "day_07/choose": 2}], ["shower"], "", 0, ""],
	"phong_khac": ["leave", [HIDE_ALL], [], "hide", 8, ""],
	"thung_giay": ["leave", [HIDE_ALL], ["shower"], "", 0, ""],
	"ba_dua": ["leave", [IN, PLANT], ["shower"], "", 0, ""],
	"chia_khoa": ["leave", [OUT, NO_PLANT], ["shower"], "", 0, ""],
	"lai_thu_hai": ["none", [HIDE_ALL], [], "hide", 8, ""],
	"troi": ["none", [HIDE_ALL], ["shower"], "", 0, ""],
	"ngay_khong_ai": ["none", [OUT], [], "rest", 0, ""],
	"toi_binh_thuong": ["none", [OUT], ["shower"], "", 0, ""],
	"so_goi_khuya": ["help", [LINH], ["shower"], "", 0, ""],
	"cham_thoi": ["help", [NO_LINH], ["shower"], "", 0, ""],
	"con_on": ["lose", [HIDE_ALL, OUT, {"knock/still": 1}], [], "hide", 15, ""],
	"dia_trong": ["lose", [HIDE_ALL, PORCH, {"knock/still": 2}], [], "hide", -6, ""],
	"khong_ai_dem": ["lose", [HIDE_ALL, OUT, {"knock/still": 2}], [], "hide", 15, ""],
	"bat_can": ["lose", [HIDE_ALL, IN, {"knock/still": 2}], [], "hide", -6, ""],
}


func _ready() -> void:
	SaveManager.enabled = false
	var bad := 0
	for e: Dictionary in Ending.all():
		if not roads.has(e.id):
			bad += 1
			print("CHƯA CÓ ĐƯỜNG tới ", e.id)
			continue
		var got := _walk(roads[e.id])
		if got != e.id:
			bad += 1
			print("LẠC: %s ra %s (cửa %d, tối %d, thua %s, giấu %d, thói quen %s, gai %s %s, mướp %s)" % [e.id, got, GameState.s.shut, GameState.s.day, GameState.s.phase == "over", GameState.s.hid, GameState.top_habit(), GameState.s.plant.owned, GameState.s.plant.health, GameState.s.cat.where])
		# mọi hành trình còn cửa khép đều có lối "bước tiếp" ra kết sáng
		if got == e.id and GameState.s.phase != "over" and not Ending.step(e.wish).is_empty():
			GameState.s.step = "go"
			if Ending.find(Ending.resolve(e.wish)).tone != "vui":
				bad += 1
				print("KẸT TỐI: ", e.id)
	print("XONG %d con đường, %d lỗi" % [roads.size(), bad])
	get_tree().quit(1 if bad else 0)


func _walk(r: Array) -> String:
	var want := {}
	for w: Dictionary in r[1]: want.merge(w, true)
	GameState.new_game("nu")
	for d in 15:
		if DayDirector.knock(): _talk(want)
		DayDirector.begin_scene()
		_talk(want)
		if want.has("shop"):
			while not Shop.for_sale().is_empty():
				var id: String = Shop.for_sale()[0]
				if not Shop.buy(id, Content.items()[id].places.keys()[0]): break
		for id: String in r[2]:
			if id == "plant_water" and int(GameState.s.plant.moisture) >= CompanionController.DRY: continue
			var a := ActivityController.find(id)
			if ActivityController.perform(id) != "" and a.get("action", "") == "dialogue":
				DialogueRunner.start(a.ref)
				_talk(want)
		var how: String = r[3]
		if how == "hide" and (d >= int(r[4]) if int(r[4]) > 0 else d < -int(r[4])): how = ""
		DayDirector.sleep(how)
		if GameState.s.phase == "over": return Ending.resolve("lose")
	return Ending.resolve(r[0]) if r[0] != "lose" else "chưa thua"


func _talk(want: Dictionary) -> void:
	while DialogueRunner.active():
		var n := DialogueRunner.current()
		if n.choices.is_empty():
			DialogueRunner.advance()
			continue
		var key: String = GameState.s.dialogue.ref + "/" + GameState.s.dialogue.node
		if not DialogueRunner.choose(int(want.get(key, n.choices[0].index))): DialogueRunner.choose(n.choices[0].index)
