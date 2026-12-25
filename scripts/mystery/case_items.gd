class_name CaseItems
extends RefCounted
## Item-specific observation, controls and optional hints. No map markers are needed.

const ORDER := ["key", "cloth", "matches", "handle", "kitchen_key", "scissors", "shrine_key", "bowl", "water", "rice", "archive_key", "driver", "fuse", "locket", "padlock", "bag"]
const CROPS := [[105, 39, 135, 263], [339, 49, 276, 254], [643, 72, 279, 217], [955, 91, 286, 159], [41, 351, 189, 260], [330, 342, 274, 284], [697, 335, 174, 278], [951, 378, 275, 204], [27, 682, 273, 213], [342, 658, 266, 259], [703, 652, 156, 261], [950, 646, 276, 255], [36, 998, 259, 202], [327, 941, 288, 287], [674, 952, 266, 276], [940, 967, 295, 250]]
static var _atlas: Texture2D
static var _textures: Dictionary = {}
const ACTIONS := {
	"key": "Dùng chìa khóa", "cloth": "Lau bằng khăn", "matches": "Quẹt và châm diêm", "handle": "Lắp tay nắm",
	"kitchen_key": "Dùng chìa khóa", "scissors": "Cắt bằng kéo", "shrine_key": "Dùng chìa khóa", "bowl": "Hứng nước",
	"water": "Rót nước", "rice": "Đổ gạo", "archive_key": "Dùng chìa khóa", "driver": "Vặn tua vít", "fuse": "Lắp cầu chì", "locket": "Trao mặt dây",
}
const DETAILS := {
	"key": "Sờ vào cán chìa, An nhận ra một vết khắc hình trăng. Răng chìa rất nhỏ, hợp với một ngăn khóa hơn là cửa lớn.",
	"cloth": "Khăn mềm, vẫn còn một góc sạch. Nếp gấp sẫm bụi cho thấy chị từng dùng nó để lau một mặt phẳng.",
	"matches": "Các que diêm khô nhờ lớp giấy dầu. Cạnh bao có một dải nhám; chỉ cần miết đầu diêm dọc dải ấy.",
	"handle": "Mặt trong có một trục vuông. Nó phải được lắp vào đúng lỗ trên cửa rồi mới xoay được.",
	"kitchen_key": "Mẩu vải xanh trên chìa đã phai. Trên một ổ khóa trong hành lang cũng có vải cùng màu.",
	"scissors": "Hai lưỡi kéo vẫn khép khít. Trên mép thép mắc một sợi chỉ đỏ mảnh.",
	"shrine_key": "Cán chìa đúc thành một bông sen. Vết khói quanh cánh sen chưa che được hình dáng ấy.",
	"bowl": "Lòng bát sạch và không nứt. Một vệt nước cũ bám sát miệng bát.",
	"water": "Bát nước trong phản chiếu ánh đèn. Đáy bát để lại một vòng tròn ướt khi nhấc lên.",
	"rice": "Gói giấy giữ một phần gạo trắng được để riêng. Gấp mép giấy lại sẽ dễ rót gạo mà không đổ vãi.",
	"archive_key": "Muội đen dính vào tay. Mùi khói trên chìa giống mùi lọt qua một cánh cửa gần gian thờ.",
	"driver": "Đầu dẹt vừa với rãnh ốc nhỏ. Lớp sơn trên cán mòn theo động tác xoay tay của Mai.",
	"fuse": "Qua ống thủy tinh vẫn thấy sợi dây nguyên vẹn. Hai đầu kim loại phải chạm vào đúng hai ngàm của hộp điện.",
	"locket": "Nắp mặt dây có một khía nhỏ để mở. Bên trong là ảnh hai chị em, một điều lời đồn không thể thay thế.",
}
const HINTS := {
	"key": ["Hãy nhìn kỹ dấu trăng trên cán chìa.", "Một ngăn khóa nhỏ trong phòng mang cùng dấu ấy.", "Chọn chìa trong túi rồi chạm Ngăn kéo trong phòng số 10."],
	"cloth": ["Một góc khăn còn đủ sạch để lau.", "Bụi trên mặt kính đang che điều gì đó.", "Chọn khăn rồi chạm gương trong phòng số 10. An sẽ tự lau lớp bụi."],
	"matches": ["Cạnh bao có dải nhám, đầu diêm cần được miết qua đó.", "Đèn và nến đều cần lửa. Bao diêm dùng được nhiều lần.", "Chọn bao diêm rồi chạm Đèn dầu trong phòng hoặc Ngọn nến tắt ở gian thờ."],
	"handle": ["Trục phía sau tay nắm có tiết diện vuông.", "Một cánh cửa trong phòng đang thiếu đúng bộ phận này.", "Lắp vào Cửa mất tay nắm ở phòng số 10, rồi xoay tay nắm."],
	"kitchen_key": ["Mẩu vải xanh là dấu để nhận ra chiếc khóa.", "Tìm cánh cửa có vải cùng màu ở hành lang.", "Dùng Khóa nhà bếp trên Cửa nhà bếp, đưa chìa vào rồi xoay."],
	"scissors": ["Trên lưỡi kéo còn mắc chỉ đỏ.", "Kéo tay chỉ khiến một nút thắt càng siết chặt.", "Chọn kéo rồi chạm Nút chỉ đỏ ngoài hành lang. An sẽ cắt và lấy vật bên trong."],
	"shrine_key": ["Hình bông sen trên cán không phải đồ trang trí ngẫu nhiên.", "Một ổ khóa trên hành lang cũng mang hình sen.", "Dùng Khóa gian thờ trên Cửa gian thờ ở hành lang."],
	"bowl": ["Bát không bị nứt nên giữ được chất lỏng.", "Trong bếp có nguồn nước vẫn còn chảy.", "Chọn bát rồi chạm Vòi nước trong bếp. An tự mở vòi và hứng đầy bát."],
	"water": ["Đáy bát để lại một vòng nước.", "Trên mâm cơm có một vòng nước cũ cùng kích thước.", "Chọn bát nước rồi chạm Chỗ đặt nước ở gian thờ. An đặt nguyên bát xuống mâm."],
	"rice": ["Gạo được để phần riêng, không dùng để nấu bữa mới.", "Mâm cơm của người chưa về còn một đĩa trống.", "Chọn gói gạo rồi chạm Chỗ đặt gạo ở gian thờ. An sẽ đổ gạo ra đĩa."],
	"archive_key": ["Mùi khói trên chìa gợi nhớ một nơi vừa đi qua.", "Khói nhang đã luồn về phía cửa kho cạnh gian thờ.", "Dùng Khóa nhà kho lên Cửa nhà kho trong gian thờ."],
	"driver": ["Đầu tua vít hợp với ốc có một rãnh thẳng.", "Trong bếp có một nắp máy đang bị bắt vít.", "Chọn tua vít rồi chạm Radio cũ trong bếp. An tự tháo nắp và lấy cầu chì."],
	"fuse": ["Sợi dây trong ống chưa đứt, cầu chì còn dùng được.", "Hộp điện ngoài hành lang đang thiếu một bộ phận.", "Chọn cầu chì rồi chạm Hộp điện ngoài hành lang. An tự lắp và nối điện."],
	"locket": ["Nắp mặt dây mở ra được. Ảnh bên trong là dấu nhận người thân.", "Người đang đợi cần nhận ra An, không cần một món lễ nữa.", "Trao mặt dây cho Người quay lưng trên sân thượng rồi mở nắp để chị nhìn thấy ảnh."],
}

static func texture(id: String) -> Texture2D:
	if _textures.has(id): return _textures[id]
	if _atlas == null and ResourceLoader.exists("res://assets/environment/nguoi-o-lai-items.png"):
		_atlas = load("res://assets/environment/nguoi-o-lai-items.png")
	var index := ORDER.find(id)
	if _atlas != null and index >= 0:
		var result := AtlasTexture.new()
		result.atlas = _atlas
		var r: Array = CROPS[index]
		result.region = Rect2(r[0], r[1], r[2], r[3])
		_textures[id] = result
		return result
	return CaseIcons.texture(CaseData.ITEMS[id][1] if CaseData.ITEMS.has(id) else "key", 128)

static func hint(id: String, state: CaseState, level: int) -> String:
	var done_flag: String = {"scissors": "knot_cut", "driver": "radio_open"}.get(id, "")
	if done_flag != "" and state.has(done_flag): return "Vật này đã giúp bạn hoàn thành công việc: " + ("cắt nút chỉ đỏ." if id == "scissors" else "mở nắp radio.") + " Bạn có thể cất lại trong túi."
	return str(HINTS.get(id, ["Hãy quan sát kỹ vật này.", "Đọc lại những ghi chép của An.", "Tìm dấu tương ứng trong cảnh."])[clampi(level, 0, 2)])
