# Đồ họa 2D đồng bộ — 0.7.0

Giữ bộ nhân vật `cast-2d-v2.png` đã được chốt. Đồ họa thế giới dùng cùng nét viền nâu, màu đất/giấy/ô liu, các mảng bóng gọn và chất liệu vẽ tay.

## Trong game

- Căn phòng: tường trát, sàn gạch và nẹp gỗ vẽ tay. Các mặt ảnh được gắn vào đúng hình học phòng để không đổi chỗ đồ vật hoặc điểm tương tác.
- Đồ đạc: viền mực, vân gỗ, nếp chăn, đường may gối, chậu cây và bát đĩa có chất liệu thống nhất. Đồ có thể di chuyển vẫn được dựng riêng theo trạng thái của hành trình.
- Tám cảnh truyện: đầu ngõ, hành lang, quán trưa, công ty, xe khách, nhà mẹ, góc ăn tối và cầu thang. Nhân vật đứng riêng trên nền, có bàn ở các cảnh ăn uống, chân dung áp sát khung thoại ở các cảnh đứng; tránh thân người bị cắt lơ lửng.
- Các chi tiết riêng của truyện vẫn có điều kiện: ảnh căn phòng trên tủ lạnh, Gai và lồng Mướp trên xe, chỗ nằm của Mướp ở hành lang.
- Ba sắc thái tiếp tục lấy theo cốt truyện: nhàn nhã, u buồn và kinh dị tâm lý.

## Animation Mướp

`CatArt` dùng 20 sprite 2D cùng tạo hình: đi 8 khung, ngồi/đuôi/chớp mắt 4, nằm/thở 4, cúi ăn 4. Giai đoạn đi được đồng bộ với quãng đường mèo di chuyển. Hoạt động ăn, ngủ và chơi chọn animation tương ứng; pounce có nhịp nhấc người. Giảm chuyển động sẽ giữ khung tĩnh. Những đoạn kết không còn Mướp vẫn tôn trọng trạng thái truyện.

## Tài sản

Được tạo bằng công cụ imagegen tích hợp và sao chép vào dự án:

- `assets/environment/room-shell-2d.png` — 1380×1140, RGBA; prompt: [ROOM-ART-PROMPT.txt](ROOM-ART-PROMPT.txt).
- `assets/environment/story-backgrounds-2d.png` — 1330×1182, atlas 8 cảnh; prompt: [SCENE-ART-PROMPT.txt](SCENE-ART-PROMPT.txt).
- `assets/characters/muop-animation-2d.png` — 1229×1280, 20 khung; prompt: [CAT-ANIMATION-PROMPT.txt](CAT-ANIMATION-PROMPT.txt).
- `assets/characters/muop-animation-2d.json` — vùng sprite và điểm đặt chân, tính từ alpha; giữ nguyên tệp ảnh.

Đây là sprite và minh họa 2D. Các chuyển động tương tác, cửa, trời mưa, ánh đèn, đồ vật và trạng thái cây/mèo tiếp tục do game điều khiển.

## Kiểm tra

Ảnh và log: `export/art-style/`.

- 153.453 kiểm tra logic: 0 lỗi.
- Cả 8 cảnh mới được dựng với văn bản và đạo cụ của truyện, xem lại ảnh sau khi sửa bố cục.
- Animation: xác nhận 20 khung, 8 khung đi riêng, các chu kỳ 4 khung và chế độ giảm chuyển động; 0 lỗi.
- Các động tác thực tế của An, chăm Mướp và chơi cùng Mướp: 0 lỗi.
- Bộ kiểm tra trò chơi nhỏ: 0 lỗi.
- Bộ kiểm tra đoạn dài, cuộn, focus và chạm đúp: 0 lỗi.
- Lượt rà cuối với nội dung hiện tại: 255 câu, 55 hoạt động, 16 bảng, 39 kết; 0 lỗi.
- APK đã xác minh chứa đủ ba tệp ảnh môi trường/animation và JSON 20 khung, không chứa ảnh thử nghiệm gần hiện thực. Đã cài cập nhật và mở trên TECNO LH7n; log tiến trình game không có lỗi runtime, bản lưu vẫn đọc được. Ảnh máy thật: `export/art-style/tecno-installed.png`.

Việc thay hình ảnh không đổi cấu trúc bản lưu hoặc vị trí tương tác trong phòng.
