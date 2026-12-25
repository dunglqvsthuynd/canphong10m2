# Thiết kế lại nhân vật

## Tích hợp màn chơi chính · 0.7.5

Màn `scenes/room.tscn` dùng trực tiếp `RoomPresenter` → `WalkingArt` / `CharacterMotion` / `BodyArt`. Các hoạt động đi qua controller và nút thật của game, dùng cùng animation đã duyệt trong clip. Bộ ảnh và JSON nằm trong APK; scene test không đóng gói.

Đã kiểm tra bằng `tests/animation_in_game.tscn`: mở bảng hoạt động, bấm nút uống nước/đọc sách/vuốt Mướp, xác nhận đi tới nơi, làm động tác, hiện lời kể và trả quyền điều khiển; 0 lỗi. Clip **trong game** (34 giây): `export/integrated-motion/gameplay.mp4`; ảnh từng động tác và log trong cùng thư mục.

APK `export/can-phong-10m2-0.7.5.apk` đã xác minh đủ code/ảnh animation, cài cập nhật và mở trên **TECNO**, version 0.7.5/code 14, log không có lỗi runtime. Không cài lên Samsung.

## Animation hiện tại · 0.7.4

Áp dụng skill `animate` cho mục đích thể hiện hành động và nối trạng thái: nhịp lấy đà, tư thế chịu lực, độ trễ, hồi về liên tục và giảm chuyển động. Chu kỳ nhân vật dùng thời gian theo hành động; giới hạn thời gian của hiệu ứng UI không áp vào bước đi.

- **Đi bộ:** `assets/characters/an-walk-cycle-2d.png`, 1024×1536, 12 tư thế toàn thân vẽ riêng cho An nữ và 12 cho An nam. Giữ các thay đổi hình dáng đầu gối, cổ chân, hông, vai, tóc và vạt áo của tranh toàn thân. `WalkingArt` điều khiển pha theo quãng đường thực tế, một chu kỳ 78 px. Đầu và thân liền trong mỗi khung đi.
- **Tốc độ:** tính theo khoảng cách đã chiếu lên màn hình, 65–105 px/s; không tăng vô hạn với đường đi xa và không đi nhanh hơn chỉ vì hướng chéo isometric.
- **Ngồi và làm việc:** `CharacterMotion` chứa các tư thế có nhịp riêng cho nghỉ, vuốt mèo, đọc, nấu, cầm điện thoại và với tay. Thân áo dùng lưới 45 điểm để cong theo lưng và nhịp thở. Điểm nối cổ của 0.7.3 tiếp tục giữ cố định trên cổ áo.
- **Chuyển động nối nhau:** bộ lọc tắt dần tới hạn giữ vận tốc khi đổi/hủy động tác, thay cho đổi tức thì. Nâng cốc có đoạn lấy đà, đưa lên theo cung, giữ và hạ; đầu và thân theo động tác. Lật trang và nhìn xuống dùng chung nhịp.
- **Giảm chuyển động:** đi tới ngay và giữ tư thế tĩnh, giữ nguyên cách điều khiển.

Atlas bước đi tạo bằng imagegen tích hợp từ tạo hình đã duyệt, sau đó dùng imagegen tách nền alpha. PNG giữ nguyên đầu ra; JSON chỉ lưu vùng ảnh và điểm chân. Prompt đầy đủ: [WALK-CYCLE-PROMPT.txt](WALK-CYCLE-PROMPT.txt). Các động tác tương tác vẫn dùng các mảnh vẽ của bộ cutout, được uốn và phối hợp bằng pose; chưa phải toàn bộ động tác đều vẽ riêng từng khung.

Clip xem chuyển động lớn, hai giới, vào/ra bước và đọc → uống: `export/fluid-motion/showcase.mp4`. Đã xem khung video bằng Video Understanding và kiểm tra dải động tác trong game. `tests/character_motion.tscn` kiểm tra nối vòng, ngắt động tác, tốc độ màn hình, nhịp chân theo quãng đường và giảm chuyển động; 0 lỗi. `tests/neck_attachment.tscn`: 36 trường hợp, 0 lỗi. Bộ động tác thực tế: 8 động tác An nữ và 8 động tác An nam gồm chăm/chơi Mướp, 0 lỗi.

Luồng chơi bật animation đã đi hết tối 1 tới tối 8, 28 ảnh, không kẹt. APK `export/can-phong-10m2-0.7.4.apk` xác minh có ảnh/JSON 24 khung bước và kiểm tra ZIP thành công. **Chỉ cài lên TECNO**, xác nhận version 0.7.4/code 13 và log tiến trình không có lỗi runtime. Ảnh/log máy: `export/fluid-motion/tecno.*`. Không thao tác cài đặt Samsung trong lượt 0.7.4.

## Bản hiện tại: nhân vật 2D vẽ tay

Tệp dùng trong game là `assets/characters/cast-2d-v2.png`: atlas tranh 2D 4 cột × 2 hàng, nét viền nâu, mắt tỉnh táo, các mảng màu phẳng và bóng gọn. Tạo bằng công cụ imagegen tích hợp; prompt đầy đủ ở [CHARACTER-2D-PROMPT.txt](CHARACTER-2D-PROMPT.txt). Bản thử nghiệm gần ảnh thật đã được bỏ khỏi cấu hình dựng nhân vật và loại khỏi APK.

Tạo hình được dùng trong cảnh truyện và chân dung hội thoại. Trong phòng, An dùng bộ mảnh vẽ riêng `assets/characters/an-body-parts-2d.png` (1024×1536, 24 mảnh cho hai giới) và JSON vùng ảnh đi kèm. Bộ này được tạo bằng imagegen tích hợp từ tạo hình đã duyệt; prompt: [CHARACTER-BODY-PROMPT.txt](CHARACTER-BODY-PROMPT.txt).

Không kéo tranh bán thân thành áo cho nhân vật toàn thân nữa. Áo trước/sau, bắp tay, cẳng tay, bàn tay, đùi, cẳng chân, giày và đầu là các phần riêng có nét viền, nếp vải và bóng cùng phong cách. Đây là animation cutout theo khớp; chân dung hội thoại vẫn dùng tranh gốc.

## Chỉnh tỉ lệ và chuyển động · 0.7.2

- Cân lại đầu–vai–eo, làm gọn thân áo và nối cổ rõ ràng; đầu gối không chụm chéo khi đứng nghỉ. Tay nghỉ buông bên hông, tay và chân thuôn thay vì các ống dày đều.
- Hông, vai và hai tay dùng cùng nhịp bước theo quãng đường di chuyển, có chuyển trọng lượng và nhịp thở nhỏ; đầu có độ trễ và hướng nhìn theo phía đi.
- Lúc bắt đầu đi có tăng tốc ngắn, tới đích giảm tốc. Ngồi xuống nội suy hông, gối, bàn chân và tay thay vì đổi ngay sang chân gập.
- Đầu trước/sau, cúi nhìn, nhắm mắt dùng mảnh vẽ tương ứng; đọc sách, uống, vuốt mèo và nấu giữ đạo cụ và vị trí tương tác.
- Tranh bán thân trong cảnh truyện dùng lưới nhỏ, giữ eo cố định và cho ngực/vai/đầu cử động lệch nhịp rất nhẹ. Không dịch chuyển cả tấm tranh lên xuống như trước.
- Giảm chuyển động giữ hình tĩnh và không chớp mắt hoặc xoay đầu.

### Điểm nối cổ · 0.7.3

Đầu dùng điểm gắn tại chân cổ riêng cho từng mảnh ảnh và từng nhân vật, lưu trong JSON `anchors`. Khi xoay đầu, điểm gắn này đứng yên trên cổ áo; mép cổ chồng vào thân áo. Nối bằng một mảng cổ phía sau thay cho đoạn nối mảnh. Cả mảnh nhìn thẳng, quay lưng, cúi và nhắm mắt đều dùng cùng quy tắc. Đồng thời đặt lại khuỷu tay và vị trí cốc/đũa để cẳng tay không che ngang cổ khi ăn uống.

`tests/neck_attachment.tscn` dựng người trên nền trong suốt và kiểm tra đầu/thân thuộc cùng vùng pixel liên thông: 36 trường hợp An nam/nữ, đứng, đi trái/phải, quay lưng, cúi và chớp mắt; 0 lỗi. Ảnh phóng lớn: `export/body-polish/neck-fixed.png`. Clip `body-demo.mp4` đã cập nhật theo điểm nối mới (183 khung khác nhau).

Đã xuất `export/can-phong-10m2-0.7.3.apk`, kiểm tra đủ 24 điểm gắn trong JSON đóng gói, cài cập nhật và mở trên cả TECNO LH7n lẫn Samsung SM-A057F qua Wi-Fi. Cả hai xác nhận version 0.7.3/code 12, log tiến trình không có lỗi runtime. Ảnh và log máy thật: `export/body-polish/tecno-0.7.3.*`, `samsung-0.7.3.*`.

**Yêu cầu thiết bị mới nhất:** chỉ cài/cập nhật lên TECNO. Không tiếp tục cài lên Samsung. Bản cài Samsung 0.7.3 kể trên đã diễn ra trước yêu cầu dừng này.

Ảnh chín tư thế: `export/body-polish/final-nu.png`, `final-nam.png`. Video rig chạy trực tiếp bằng Godot: `export/body-polish/body-demo.mp4`. Bộ ảnh động tác thực tế và log ở `export/body-polish/`.

Kiểm tra bản 0.7.2:

- 16 động tác An nữ và 8 động tác An nam: 0 lỗi; xem dải khung hình của nấu, đọc, uống, chăm/chơi với Mướp, nằm và về nhà.
- Cả bảy nhân vật bán thân được dựng bằng lưới động ở ba sắc thái, không có lỗi renderer.
- Luồng chơi bật chuyển động đi từ tối 1 sang tối 8, 28 ảnh, không kẹt; bộ kiểm tra hội thoại/cuộn/chạm đúp: 0 lỗi. Đã rà log script thay vì chỉ dựa vào mã thoát của bộ test.
- Clip Godot 6,1 giây, 183/183 khung khác nhau, MP4 không có track âm thanh.
- APK `export/can-phong-10m2-0.7.2.apk`: xác minh có texture và JSON 24 vùng cùng script `BodyArt`; kiểm tra ZIP thành công.
- Cài cập nhật bằng `install -r` lên TECNO LH7n và Samsung SM-A057F qua Wi-Fi. Cả hai xác nhận version 0.7.2/code 11, mở menu và đọc được hành trình cũ; log tiến trình không có lỗi runtime. Ảnh máy thật: `export/body-polish/tecno.png`, `samsung.png`.

## Hướng tạo hình

Minh họa đời thường, hình khối mềm, khuôn mặt và vai cổ có tỉ lệ trưởng thành hơn. Màu quần áo tiết chế để hợp căn phòng và ba sắc thái của truyện. Dùng chung `CharacterArt` trong phòng, cảnh truyện và chân dung hội thoại, tránh mỗi màn hình vẽ một diện mạo khác.

- An nữ: tóc bob lệch ngôi, kẹp tóc nhỏ, áo khoác nâu vàng và áo trong màu ngà.
- An nam: tóc ngắn rẽ ngôi, áo xanh đá và áo trong màu ngà.
- Chị Linh: tóc búi cao, kính tròn, sơ mi xanh lá với tay áo xắn.
- Mẹ: tóc búi thấp điểm bạc, áo hồng trầm thêu hoa nhỏ, bông tai nhỏ.
- Chú trông trọ: tóc điểm bạc, ria ngắn, sơ mi kaki có túi và bút.
- Bà bán cây: tóc bạc, áo tím hoa nhỏ, nón lá và chậu cây trong cảnh đầu ngõ.
- Bà Sáu: tóc xám, áo xanh sọc nhẹ và tạp dề; diện mạo tách riêng bà bán cây.
- Mướp: lông nâu vằn, mõm và yếm sáng, tai hồng nhạt, râu và sọc má; giữ các dáng đi, rình, ăn, ngồi, liếm và nằm.

Sắc thái ánh sáng và bảng đọc chuyển theo truyện. Nhân vật khác giữ cá tính khi cảnh tối. Các chuyển động đều tôn trọng lựa chọn giảm chuyển động.

## Kiểm tra

- Godot import thành công, không có lỗi script hoặc lỗi vẽ đa giác.
- Toàn bộ dàn người ở ba sắc thái đã được dựng ảnh và xem lại.
- Điện thoại 540×960 và tablet 768×1024: mỗi cỡ 151 câu, 32 hoạt động, 16 bảng, 35 kết; 0 lỗi.
- 16 động tác của An nữ và 8 động tác của An nam: kiểm tra chuyển động và ảnh theo khung hình.
- Kiểm tra hộp thoại: đoạn dài, cuộn, focus lựa chọn, hiện hết câu, chặn chạm đúp; 0 lỗi.
- Kiểm tra các cảnh truyện và chuyển sắc thái: 0 lỗi.
- Đã xuất APK, cài cập nhật lên TECNO LH7n và mở game thành công. Ảnh trên máy thật xác nhận tạo hình mới và bản lưu buổi tối 15 còn nguyên; logcat của tiến trình game không có lỗi runtime.

Ảnh và log: `export/characters/`. Tạo hình và biểu cảm không thay đổi luật chơi, vị trí tương tác hoặc dữ liệu lưu.
