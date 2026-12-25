class_name CaseData
extends RefCounted
## Original campaign. All puzzle answers have an in-world, persistent clue.

const CHAPTERS := [
	["I", "CĂN PHÒNG KHÔNG NGỦ", "02:15", "Điện thoại reo lúc 02:15.\nGiọng chị Mai ở đầu dây bên kia:\n\n“An, đừng để họ xóa tên chị.”\n\nChị đã mất tích mười năm. Chìa khóa phòng chị vẫn nằm trong túi áo của bạn."],
	["II", "TIẾNG GÕ SAU TƯỜNG", "02:34", "Cánh cửa mở ra hành lang cũ.\nMỗi căn phòng đều có dép trước cửa.\nMỗi đôi dép đều quay mũi vào trong.\n\nRiêng phòng số 10 có hai đôi."],
	["III", "MÂM CƠM NGƯỜI VẮNG", "03:03", "Một mâm cơm được dọn cho người chưa về.\nKhói nhang không bay lên. Nó luồn qua khe cửa kho.\n\nTrên tường, ai đó đã cào đi chữ “dâu”.\nBên dưới là một cái tên."],
	["IV", "TÊN TRONG TRO BỤI", "03:27", "Trong kho, những tờ báo đều viết cùng một chuyện:\n“Một người bỏ trốn trước ngày cưới.”\n\nNhưng không tờ nào nhắc đến vụ cháy.\nCũng không tờ nào hỏi cánh cửa bị khóa từ phía nào."],
	["V", "TRƯỚC KHI TRỜI SÁNG", "04:44", "Tiếng gõ đã ngừng.\nLần đầu tiên trong đêm, bạn nghe thấy tiếng thở của chính mình.\n\nTrên sân thượng, một người đứng quay lưng.\nChờ được gọi bằng tên."],
]

const ITEMS := {
	"key": ["Chìa ngăn kéo", "key", "Chìa nhỏ bằng đồng. Trên cán khắc một nét trăng."],
	"cloth": ["Khăn tay", "cloth", "Khăn của chị Mai. Góc khăn thêu chữ M. Dùng để lau mặt kính."],
	"matches": ["Bao diêm", "match", "Vẫn còn vài que diêm khô. Có thể dùng nhiều lần."],
	"handle": ["Tay nắm cửa", "handle", "Tay nắm bằng đồng, vừa với lỗ cửa phòng số 10."],
	"kitchen_key": ["Khóa nhà bếp", "key", "Chìa khóa có buộc một mẩu vải màu xanh."],
	"scissors": ["Kéo cũ", "scissors", "Lưỡi kéo còn sắc. Có thể cắt sợi chỉ chằng trên cửa."],
	"shrine_key": ["Khóa gian thờ", "key", "Chiếc khóa rơi ra từ nút chỉ đỏ. Cán có hình bông sen."],
	"bowl": ["Bát sứ rỗng", "bowl", "Một chiếc bát sạch. Có thể hứng nước ở vòi bếp."],
	"water": ["Bát nước", "water", "Nước trong. Để vào chỗ trống bên trái mâm cơm."],
	"rice": ["Gói gạo", "rice", "Gạo trắng được gói trong giấy báo cũ."],
	"archive_key": ["Khóa nhà kho", "key", "Một chiếc khóa bị khói ám đen."],
	"driver": ["Tua vít", "driver", "Đầu dẹt, đủ nhỏ để mở nắp chiếc radio trong bếp."],
	"fuse": ["Cầu chì", "fuse", "Cầu chì còn nguyên dây. Hợp với hộp điện ở hành lang."],
	"locket": ["Mặt dây của Mai", "locket", "Mặt dây có ảnh hai chị em. Mặt sau khắc: “Dù ở đâu, em cũng tìm được chị.”"],
}

const CLUES := {
	"arrival": ["Cuộc gọi lúc 02:15", "Chị Mai gọi từ số điện thoại đã ngừng hoạt động mười năm. Chị chỉ nói: “Đừng để họ xóa tên chị.”"],
	"mirror": ["Ngày trở về", "Sau lớp bụi trên gương: “Ngày mười bảy, tháng tám. Hộp bánh vẫn để phần em.” Mã hộp thiếc gồm bốn số: ngày rồi đến tháng."],
	"lamp": ["Bốn hình dưới đèn", "Khi đèn cháy, bốn hình hiện trên tường, từ trái sang phải: TRĂNG → NÚI → SÔNG → SAO. Đây là thứ tự khóa rương."],
	"birds": ["Bầy chim trên bảng tin", "Bốn tổ chim, đọc từ trái sang phải, lần lượt có 3, 1, 4, 2 con. Chữ nhỏ: “Gõ chuông theo số chim; không phải theo vị trí tổ.”"],
	"meal": ["Bữa cơm để phần", "Mảnh giấy trên mâm: “Nước trước cho người đi xa. Gạo sau để nhớ đường về. Lửa cuối để biết còn người đợi.” Đặt đủ lễ vật rồi chạm theo thứ tự NƯỚC → GẠO → LỬA. Đây là lời dặn riêng của Mai."],
	"year": ["Năm sinh trên sổ", "Sổ người thuê ghi: Nguyễn Thị Mai — sinh năm 1986 — phòng 10. Khóa tủ mang dòng chữ “Năm người giữ chìa ra đời”."],
	"letter": ["Lá thư chưa gửi", "“An, nếu đêm ấy chị không về, đừng gọi chị là cô dâu. Chị đã từ chối đám cưới. Chị quay lại để mở cửa cho những người mắc kẹt. Gọi tên chị. Gỡ nút chỉ. Tắt đèn. Khi ấy chị mới biết đường về.”"],
	"power": ["Đường lên sân thượng", "Sơ đồ điện: đèn cầu thang và chốt từ cửa sân thượng chung một cầu chì. Trong radio ở bếp có một cầu chì dự phòng. Cần tua vít để mở nắp."],
	"photo": ["01 · Tấm ảnh bị cắt", "Mai mặc áo công nhân, đứng cạnh những người thuê trọ. Góc ảnh bị cắt, nhưng vẫn đọc được: “Đội cứu hộ khu trọ, 17/08”. Không có váy cưới. Không có chú rể."],
	"ledger": ["02 · Biên bản bị giấu", "Biên bản ghi cửa thoát hiểm bị chủ trọ khóa để giữ đồ. Mai quay lại cứu người. Dòng “bỏ trốn theo người yêu” được viết đè bằng nét bút khác. Bạn đã giữ lại bằng chứng này."],
	"testimony": ["03 · Lời của Mai", "Những mảnh thư ghép lại cho thấy Mai đã tự chọn quay vào đám cháy. Lời đồn về cô dâu khiến mọi người quên chị từng là ai. Bạn đã giữ lại lá thư."],
}

const PUZZLES := {
	"tin": {"title": "Hộp bánh thiếc", "type": "digits", "answer": "1708", "prompt": "Khóa bốn số. Nắp hộp có dòng: “Ngày em về”.", "clue": "mirror", "reward": "matches", "done": "Nắp hộp bật mở. Bên trong có một bao diêm được bọc giấy dầu. Chị đã giữ nó khô suốt từng ấy năm."},
	"chest": {"title": "Bốn dấu trên rương", "type": "order", "answer": "Trăng|Núi|Sông|Sao", "choices": ["Sông", "Sao", "Trăng", "Núi"], "prompt": "Chạm bốn hình theo thứ tự. Những vết khắc trên tường chỉ hiện khi đèn cháy.", "clue": "lamp", "requires": "lit", "reward": "handle", "done": "Trong rương là tay nắm cửa đã bị tháo ra. Không ai muốn người trong phòng bước ra ngoài."},
	"bells": {"title": "Chuông gọi người giữ cửa", "type": "sequence", "answer": "3|1|4|2", "choices": ["1", "2", "3", "4"], "prompt": "Bốn chuông đồng, đánh số từ 1 đến 4. Bảng tin ngoài hành lang ghi cách gọi.", "clue": "birds", "reward": "kitchen_key", "done": "Không ai trả lời. Một chìa khóa trượt ra từ khe dưới hộp chuông. Rồi có tiếng chân đi xa dần."},
	"meal": {"title": "Bữa cơm để phần", "type": "order", "answer": "Nước|Gạo|Lửa", "choices": ["Lửa", "Nước", "Gạo"], "prompt": "Ba phần đã đủ. Hãy chạm theo lời dặn trên mâm cơm.", "clue": "meal", "requires": "offerings", "reward": "archive_key", "done": "Ngọn lửa nghiêng về phía kho. Dưới bát sứ xuất hiện chiếc chìa khóa ám khói. Một giọng rất nhỏ: “Chị không bỏ đi.”"},
	"cabinet": {"title": "Tủ người giữ chìa", "type": "digits", "answer": "1986", "prompt": "“Năm người giữ chìa ra đời.” Bốn con số đã mòn theo năm tháng.", "clue": "year", "reward": "locket", "done": "Mặt dây của chị Mai nằm giữa những chìa khóa. Bên trong, ảnh hai chị em vẫn nguyên vẹn."},
	"letter": {"title": "Lá thư bị xé", "type": "fragments", "answer": "An, nếu đêm ấy chị không về…|…đừng gọi chị là cô dâu.|Gọi tên chị. Gỡ nút chỉ.|Tắt đèn. Chị sẽ biết đường về.", "choices": ["Gọi tên chị. Gỡ nút chỉ.", "An, nếu đêm ấy chị không về…", "Tắt đèn. Chị sẽ biết đường về.", "…đừng gọi chị là cô dâu."], "prompt": "Chọn hai mảnh để đổi chỗ. Ghép theo câu văn và các dấu xé. Nhấn kiểm tra khi lá thư đã liền mạch.", "clue": "", "done": "Những chữ cuối đã đọc được. Không phải một lời nguyền. Là lời dặn để người thân nhận ra nhau.", "evidence": "testimony", "note": "letter"},
	"release": {"title": "Đường về của người ở lại", "type": "order", "answer": "Gọi tên|Gỡ chỉ|Tắt đèn", "choices": ["Tắt đèn", "Gọi tên", "Gỡ chỉ"], "prompt": "Giữa những lời đồn, chỉ lời Mai viết cho em là thật. Chạm ba việc theo thứ tự trong lá thư.", "clue": "letter", "requires": "pendant", "done": "Sợi chỉ rơi xuống. Người đứng trước bạn quay lại. Đó là chị Mai, trong bộ áo công nhân cũ.\n\n“An… em còn nhớ chị là ai chứ?”"},
}

# x/y/w/h are normalized within the illustrated scene. They drive both art and hit targets.
const ROOMS := {
	"room": {"name": "Phòng số 10", "subtitle": "Một người thuê. Hai cái bóng.", "bg": "room", "objects": [
		{"id": "pillow", "name": "Chiếc gối", "rect": [0.07, 0.56, 0.22, 0.11], "art": "bed", "text": "Dưới gối là một chìa khóa nhỏ. Chị vẫn để đồ ở đúng chỗ cũ.", "take": "key"},
		{"id": "photo", "name": "Ảnh trên tường", "rect": [0.05, 0.25, 0.13, 0.16], "art": "photo", "text": "Bạn từng tin đây là ảnh cưới. Nhìn kỹ, chị Mai đang mặc áo công nhân. Phía sau chị là cả khu trọ.", "evidence": "photo"},
		{"id": "mirror", "name": "Gương phủ bụi", "rect": [0.25, 0.145, 0.18, 0.27], "art": "mirror", "text": "Lớp bụi che kín một hàng chữ. Có lẽ lau bằng khăn sẽ đọc được.", "use": "cloth", "flag": "mirror_clean", "note": "mirror", "success": "Bạn lau lớp bụi. Chữ hiện ra: “Ngày mười bảy, tháng tám. Hộp bánh vẫn để phần em.” Trong gương, một bàn tay vừa rời khỏi vai bạn."},
		{"id": "drawer", "name": "Ngăn kéo", "rect": [0.435, 0.51, 0.18, 0.065], "art": "drawer", "text": "Ngăn kéo khóa. Ổ nhỏ có khắc hình trăng.", "use": "key", "flag": "drawer_open", "reward": "cloth", "success": "Ngăn kéo mở ra. Chiếc khăn tay thêu chữ M vẫn còn mùi xà phòng cũ."},
		{"id": "tin", "name": "Hộp bánh", "rect": [0.35, 0.425, 0.12, 0.075], "art": "tin", "puzzle": "tin", "text": "Một hộp bánh khóa bằng bốn con số."},
		{"id": "lamp", "name": "Đèn dầu", "rect": [0.61, 0.3, 0.07, 0.195], "art": "lamp", "text": "Bấc đèn còn dầu. Cần lửa để nhìn rõ những hình khắc trên tường.", "use": "matches", "keep": true, "flag": "lit", "note": "lamp", "success": "Đèn sáng. Bóng trên tường ghép thành bốn hình: TRĂNG → NÚI → SÔNG → SAO. Tất cả bóng đều hướng về rương."},
		{"id": "chest", "name": "Rương gỗ", "rect": [0.315, 0.61, 0.29, 0.22], "art": "chest", "puzzle": "chest", "text": "Bốn ô khắc hình trên nắp rương. Ánh đèn có thể cho biết thứ tự."},
		{"id": "exit", "name": "Cửa mất tay nắm", "rect": [0.75, 0.115, 0.235, 0.61], "art": "door", "text": "Cửa không bị khóa. Chỉ bị tháo mất tay nắm từ phía trong.", "use": "handle", "flag": "hall_open", "success": "Tay nắm vừa khít. Cánh cửa mở. Bên ngoài, chuông đồng tự rung một tiếng.", "unlock": "hall", "chapter": 2},
	]},
	"hall": {"name": "Hành lang", "subtitle": "Đừng đếm những tiếng chân sau lưng.", "bg": "porch", "objects": [
		{"id": "notice", "name": "Bảng tin", "rect": [0.13, 0.36, 0.28, 0.22], "art": "notice", "note": "birds", "text": "Bốn tổ chim được vẽ thành một hàng trên giấy. Bên dưới là nét chữ: “Gõ chuông theo số chim; không phải theo vị trí tổ.” Hãy đếm từng tổ từ trái sang phải."},
		{"id": "bells", "name": "Bốn chuông đồng", "rect": [0.16, 0.65, 0.28, 0.16], "art": "bells", "puzzle": "bells", "text": "Mỗi chuông có một âm khác nhau. Bảng tin ghi cách gọi người giữ cửa."},
		{"id": "kitchen_door", "name": "Cửa nhà bếp", "rect": [0.80, 0.35, 0.18, 0.42], "art": "door", "text": "Ổ khóa có buộc vải xanh.", "use": "kitchen_key", "flag": "kitchen_open", "unlock": "kitchen", "success": "Khóa mở. Bếp lạnh nhưng nồi cơm vẫn còn hơi ấm."},
		{"id": "knot", "name": "Nút chỉ đỏ", "rect": [0.57, 0.39, 0.16, 0.14], "art": "thread", "text": "Sợi chỉ giấu một vật kim loại. Kéo tay chỉ làm nó thít chặt hơn.", "use": "scissors", "keep": true, "flag": "knot_cut", "reward": "shrine_key", "success": "Sợi chỉ đứt. Một chìa khóa hình sen rơi xuống lòng bàn tay. Tiếng khóc dừng lại."},
		{"id": "shrine_door", "name": "Cửa gian thờ", "rect": [0.66, 0.12, 0.13, 0.27], "art": "door", "text": "Ổ khóa hình sen. Có tiếng bát đũa chạm nhau bên kia.", "use": "shrine_key", "flag": "shrine_open", "unlock": "shrine", "chapter": 3, "success": "Cửa gian thờ mở ra. Có một chỗ trống dành cho người chưa về."},
		{"id": "panel", "name": "Hộp điện", "rect": [0.10, 0.12, 0.22, 0.19], "art": "panel", "text": "Chỗ cầu chì đang trống. Sơ đồ bên cạnh chỉ đường điện lên sân thượng.", "note": "power", "use": "fuse", "flag": "power_on", "unlock": "roof", "chapter": 5, "success": "Đèn cầu thang sáng lên từng tầng. Chốt cửa sân thượng vừa bật. Ở trên cao, ai đó đang đợi."},
	]},
	"kitchen": {"name": "Bếp chung", "subtitle": "Bữa cơm cuối cùng vẫn còn để phần.", "bg": "home", "objects": [
		{"id": "scissors", "name": "Kéo trên bàn", "rect": [0.06, 0.53, 0.15, 0.12], "art": "scissors", "take": "scissors", "text": "Chiếc kéo đặt cạnh cuộn chỉ. Trên bàn có vết cắt mới."},
		{"id": "bowl", "name": "Bát sứ", "rect": [0.40, 0.62, 0.22, 0.14], "art": "bowl", "take": "bowl", "text": "Một chiếc bát không sứt mẻ giữa đống chén vỡ."},
		{"id": "tap", "name": "Vòi nước", "rect": [0.84, 0.43, 0.15, 0.21], "art": "tap", "text": "Nước vẫn chảy trong. Có thể hứng bằng bát.", "use": "bowl", "flag": "water_taken", "reward": "water", "success": "Bạn hứng đầy một bát nước. Trong tiếng nước chảy, dường như có tiếng người gọi tên chị."},
		{"id": "rice", "name": "Gói gạo", "rect": [0.09, 0.75, 0.25, 0.19], "art": "jar", "take": "rice", "text": "Gói gạo trắng được để riêng trong góc bếp, cách xa phần đồ ăn đã mốc."},
		{"id": "radio", "name": "Radio cũ", "rect": [0.20, 0.45, 0.26, 0.17], "art": "radio", "text": "Nắp sau bị bắt vít. Trên vỏ ghi: “Cầu chì dự phòng ở trong”.", "use": "driver", "keep": true, "flag": "radio_open", "reward": "fuse", "success": "Dưới nắp radio có một cầu chì còn mới. Radio bỗng phát một câu ngắt quãng: “…khóa… từ bên ngoài…”"},
	]},
	"shrine": {"name": "Gian thờ", "subtitle": "Một cái tên đã bị thay bằng lời đồn.", "bg": "dinner", "objects": [
		{"id": "meal_note", "name": "Lời dặn trên mâm", "rect": [0.14, 0.20, 0.32, 0.22], "art": "notice", "note": "meal", "text": "“Nước trước cho người đi xa. Gạo sau để nhớ đường về. Lửa cuối để biết còn người đợi.” Nét chữ của chị Mai."},
		{"id": "water_place", "name": "Chỗ đặt nước", "rect": [0.22, 0.58, 0.17, 0.14], "art": "bowl", "text": "Vòng nước in trên mặt bàn. Ở đây thiếu một bát nước.", "use": "water", "flag": "offer_water", "success": "Bạn đặt bát nước xuống. Một gợn sóng lan ra dù không có gió."},
		{"id": "rice_place", "name": "Chỗ đặt gạo", "rect": [0.47, 0.58, 0.17, 0.14], "art": "bowl", "text": "Một chiếc đĩa trống. Bên dưới có chữ “Gạo”.", "use": "rice", "flag": "offer_rice", "success": "Gạo rơi thành một đường trắng, như ai đang vẽ lối về nhà."},
		{"id": "fire_place", "name": "Ngọn nến tắt", "rect": [0.73, 0.42, 0.10, 0.27], "art": "lamp", "text": "Nến đã tắt. Cần một que diêm.", "use": "matches", "keep": true, "flag": "offer_fire", "success": "Nến cháy lên. Bóng một người ngồi xuống chỗ trống."},
		{"id": "meal", "name": "Mâm cơm", "rect": [0.12, 0.52, 0.72, 0.30], "art": "altar", "puzzle": "meal", "text": "Ba chỗ trên mâm cần đủ nước, gạo và lửa."},
		{"id": "archive_door", "name": "Cửa nhà kho", "rect": [0.81, 0.08, 0.15, 0.37], "art": "door", "text": "Cánh cửa nồng mùi khói cũ.", "use": "archive_key", "flag": "archive_open", "unlock": "archive", "chapter": 4, "success": "Khói bụi rơi khỏi ổ khóa. Những câu trả lời đang nằm sau cánh cửa này."},
	]},
	"archive": {"name": "Kho ký ức", "subtitle": "Giấy không biết nói dối. Người viết thì có.", "bg": "dinner", "objects": [
		{"id": "year", "name": "Sổ người thuê", "rect": [0.08, 0.13, 0.31, 0.23], "art": "book", "note": "year", "text": "Nguyễn Thị Mai. Sinh năm 1986. Phòng số 10. Người giữ chìa khóa dự phòng của cả khu trọ."},
		{"id": "ledger", "name": "Biên bản vụ cháy", "rect": [0.60, 0.13, 0.28, 0.23], "art": "notice", "evidence": "ledger", "text": "Cửa thoát hiểm bị khóa từ ngoài. Mai đã quay vào cứu những người còn mắc kẹt. Người chủ trọ sửa biên bản thành một vụ bỏ trốn. Lời đồn về cô dâu bắt đầu từ đó."},
		{"id": "letter", "name": "Lá thư bị xé", "rect": [0.12, 0.47, 0.34, 0.19], "art": "letter", "puzzle": "letter", "text": "Bốn mảnh giấy cùng một nét chữ. Hãy ghép lại để đọc lời dặn cuối."},
		{"id": "driver", "name": "Tua vít", "rect": [0.58, 0.51, 0.26, 0.13], "art": "driver", "take": "driver", "text": "Dụng cụ sửa cửa của Mai. Chị từng sửa mọi thứ trong khu trọ này."},
		{"id": "cabinet", "name": "Tủ giữ chìa", "rect": [0.29, 0.72, 0.39, 0.22], "art": "chest", "puzzle": "cabinet", "text": "Trên khóa ghi: “Năm người giữ chìa ra đời”."},
	]},
	"roof": {"name": "Sân thượng", "subtitle": "Chỉ còn một đêm để nhớ đúng một người.", "bg": "roof", "objects": [
		{"id": "memorial", "name": "Người quay lưng", "rect": [0.35, 0.17, 0.30, 0.44], "art": "ghost", "text": "“Ai cũng gọi chị bằng một cái tên không phải của chị.” Có lẽ mặt dây sẽ giúp chị nhận ra bạn.", "use": "locket", "flag": "pendant", "success": "Bạn mở mặt dây. Hai chị em trong tấm ảnh cùng cười. Bàn tay lạnh ngắt của Mai khép lại trên tay bạn."},
		{"id": "release", "name": "Nút chỉ cuối cùng", "rect": [0.12, 0.70, 0.30, 0.19], "art": "thread", "puzzle": "release", "text": "Tên người. Sợi chỉ. Ánh đèn. Lá thư của Mai dặn phải làm theo thứ tự."},
		{"id": "dawn", "name": "Ranh giới bình minh", "rect": [0.58, 0.70, 0.30, 0.19], "art": "lantern", "text": "Khi sợi chỉ cuối được gỡ, bạn sẽ phải chọn điều mang ra khỏi đêm nay.", "final": true},
	]},
}

const ENDINGS := {
	"truth": ["MỘT CÁI TÊN TRỞ VỀ", "Bạn gọi: “Nguyễn Thị Mai. Chị của em.”\n\nBa bằng chứng được mang ra khỏi khu trọ: tấm ảnh, biên bản và lá thư. Câu chuyện về cô dâu bị nguyền được thay bằng tên một người đã quay lại cứu người khác.\n\nKhi bài báo đính chính được đăng, điện thoại bạn nhận một tin nhắn không có số gửi:\n\n“Lần này, chị về thật rồi.”\n\nTrong phòng mười mét vuông, lần đầu tiên nắng tới được cả bốn góc."],
	"release": ["NGƯỜI ĐƯỢC ĐỢI", "Bạn gọi: “Chị Mai. Em tới đón chị.”\n\nMai mỉm cười. Bàn tay chị ấm lên trong một khoảnh khắc, rồi chỉ còn lại mặt dây. Những căn phòng mở cửa. Đêm cuối cùng đã qua.\n\nNhưng ngoài khu trọ, người ta vẫn kể chuyện về một cô dâu. Câu chuyện thật của chị vẫn chưa được kể ra ngoài.\n\nTrên bàn có một phong bì trống. Có lẽ câu chuyện của chị vẫn có thể được viết lại."],
	"ashes": ["ĐÊM KHÔNG CÓ TÊN", "Bạn đưa ngọn lửa tới những trang giấy. Nếu không còn chuyện để kể, có lẽ lời đồn cũng sẽ chết.\n\nMai nhìn bạn, rồi cúi đầu. “Vậy là… em cũng muốn quên.”\n\nBạn tỉnh dậy trong phòng số 10. Điện thoại hiện 02:15. Bên ngoài, tiếng chuông đồng lại vang.\n\nTrên màn hình là một cuộc gọi nhỡ. Lần này, tên người gọi cũng đã biến mất."],
}

static func object_by_id(room_id: String, id: String) -> Dictionary:
	for obj: Dictionary in ROOMS[room_id].objects:
		if obj.id == id: return obj
	return {}
