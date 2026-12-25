# Rà chuyển động · 0.7.1

Áp dụng `review-animations` và `emil-design-eng` từ bộ skill Emil Kowalski đã cài. Điều chỉnh cho Godot và nhịp đọc truyện của game; không áp máy móc các quy tắc CSS vào renderer native.

| Trước | Sau | Lý do |
| --- | --- | --- |
| Mỗi lần nhấn/thả tạo tween riêng, có thể chạy chồng | Mỗi control giữ một tween, hủy tween cũ và tiếp tục từ scale đang hiển thị | Chạm nhanh hoặc đổi ý không làm nút giật hay kẹt nhỏ |
| Kéo tay ra ngoài, ẩn nút giữa lúc nhấn chưa dọn chuyển động | Thả khi ra ngoài/mất focus; đưa về trạng thái hoàn chỉnh khi ẩn | Phản hồi khớp với thao tác hủy và lần mở tiếp theo |
| Danh sách dùng BACK, chỉ báo dùng ELASTIC tới 350 ms | Danh sách cubic-out 180 ms; chỉ báo phóng tối đa 4%, tổng 260 ms | Nhẹ, gọn, hợp cả cảnh buồn và kinh dị |
| Bảng mở rồi từng dòng cũng hiện lại khi resize hoặc đổi cài đặt | Chỉ chuyển động mở bảng; nội dung cập nhật ngay | Tránh chuyển động lặp và nhấp nháy khi người chơi đọc |
| Giảm chuyển động chỉ bỏ qua tạo tween mới | Dừng tween đang chạy và phục hồi alpha/scale khi tương tác | Không để UI mắc ở trạng thái trung gian |

Quyết định: **Approve trong phạm vi thay đổi này**. Phản hồi nhấn 100 ms, thả 160 ms, không bounce; bàn phím phản hồi ngay. Animation kể chuyện và Mướp giữ nhịp riêng, không áp giới hạn thời gian của nút bấm.

Kiểm chứng:

- `tests/motion_interruptions.tscn`: chạm nhanh, đảo chiều, kéo ra ngoài, ẩn/hiện, kết nối lặp, bàn phím, giảm chuyển động và mức phóng chỉ báo; 0 lỗi.
- `tests/ui_review.tscn`: đoạn dài, cuộn/focus, chạm hiện chữ và chặn chạm đúp; 0 lỗi.
- `tests/cat_animation_review.tscn`: đủ 20 khung, chu kỳ đi/ngồi/nằm/ăn và giảm chuyển động; 0 lỗi.
- `tests/ui_play.tscn` với `UI_MOTION=1`: đi từ ngày 1 sang tối 8, 28 ảnh, không kẹt.
- Log và ảnh: `export/art-style/motion-*.log`, `export/art-style/motion-play/`, `export/art-style/motion-polish/`.

APK: `export/can-phong-10m2-ui.apk`, version 0.7.1, code 10.

Đã cài bằng `adb install -r` lên TECNO LH7n. Xác nhận trên máy: versionName 0.7.1, versionCode 10, tiến trình chạy và log không có lỗi runtime. Menu vẫn đọc được hành trình 15 tối và 1/39 kết. Ảnh máy thật: `export/art-style/motion-polish/tecno.png`; log: `export/art-style/motion-device.log`.
