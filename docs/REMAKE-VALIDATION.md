# Báo cáo nghiệm thu — Người ở lại 1.0.0

Ngày kiểm tra: 25/12/2026. Engine: Godot 4.8 stable. Đây là báo cáo các kiểm tra đã thực hiện, không phải khẳng định game không thể có lỗi trên mọi thiết bị.

## Tiến trình và lưu game

`tests/mystery_logic.gd`: **202 kiểm tra, 0 lỗi**.

Đã đi từ trạng thái mới đến cả ba kết cục; kiểm tra đồ dùng bắt buộc, công cụ dùng lại, thao tác sai không mất đồ, khóa chưa đủ điều kiện, phần thưởng không nhân đôi, tải lại qua từng chương, bản lưu hỏng cú pháp và hỏng trường dữ liệu, giữ bản dự phòng tốt sau khôi phục, bằng chứng còn tìm được sau câu đố cuối và thứ tự xem kết cục khác nhau.

Log: `export/mystery-logic.log`.

## Chơi qua giao diện

`tests/mystery_ui.gd` chạy qua toàn bộ các hotspot và câu đố bằng sự kiện con trỏ/cảm ứng vào viewport; chọn vật phẩm, cuộn, đi bản đồ và chọn kết cục qua nút giao diện. Mỗi lượt lưu **17 ảnh**, đều kết thúc với **0 lỗi**:

| Cửa sổ | Chế độ |
| --- | --- |
| 450 × 800 | Chuột, cỡ chữ mặc định, chuyển động bật. |
| 540 × 1170 | Chuột, màn hình dài, chuyển động bật. |
| 360 × 640 | Sự kiện cảm ứng, chữ 32, giảm chuyển động. |

Kiểm tra bổ sung: Tab/Shift+Tab không thoát bảng đọc; lớp hiển thị và lớp chọn vật thống nhất; thanh công cụ nằm trong viewport; kết cục không bị đóng nhầm; dữ liệu tiến độ và hồ sơ kết cục tải lại được. Bài test dùng đường lưu riêng theo process, gán trước `_ready()`, không ghi vào hồ sơ của người chơi.

Logs: `export/mystery-ui-450.log`, `export/mystery-ui-540.log`, `export/mystery-ui-touch.log`. Ảnh ở `export/mystery-review/`.

## Kiểm tra bản Android

APK đã cài thành công trên thiết bị arm64 kết nối bằng ADB và trên máy giả lập Android 36 x86_64 riêng. Điện thoại vật lý đang khóa màn hình nên không dùng kết quả đó để khẳng định đã chơi trên máy thật.

Trên Android giả lập đã kiểm tra trực tiếp: khởi động menu, tạo câu chuyện, tiếp tục sau khi khởi động lại, nhặt chìa dưới gối, chọn đồ trong túi và mở ngăn kéo, dùng khăn lau gương, mở bàn phím số trong game, nhập 1708 và nhận diêm. Đọc lại file lưu của ứng dụng để xác nhận kết quả của các lần chạm. Nút Back sau khi dùng đồ đã trở lại cảnh đúng một lần. Màn hình hệ thống và phần điều hướng không che các nút chính.

Ảnh tiêu biểu: `android-menu.png`, `android-room.png`, `android-back.png`, `android-puzzle.png`, `android-puzzle-solved.png` trong thư mục review.

Máy giả lập dùng SwiftShader có cảnh báo biên dịch shader 3D của engine ở giới hạn uniform. Game dùng cảnh 2D và vẫn hiển thị/tương tác đúng; không ghi nhận lỗi GDScript trong lượt chơi Android. Đây là giới hạn kiểm chứng đồ họa của môi trường giả lập, chưa phải phép đo hiệu năng trên điện thoại thật.

## Âm thanh

`tests/mystery_audio.tscn` thu đầu ra thực của bus game sau khi trộn nhạc, mưa và các hiệu ứng. Phân tích PCM cho thấy **0 mẫu clipping**; khi đặt cả hai thanh âm lượng về 0, bản thu có **peak = 0, RMS = 0**. Giữ nguyên âm lượng và trạng thái mute của hệ thống.

Nhạc có nối loop bằng equal-power overlap, các hiệu ứng có fade mép và gain riêng; nhạc/mưa hạ khi đọc. File WAV gốc và bản tiếp tục của Sound được giữ riêng khỏi build. Kiểm tra kỹ thuật âm thanh không thay thế đánh giá nghe và playtest của người chơi.

Log: `export/mystery-audio.log`. Số đo các asset: `assets/audio/mystery/mix-report.json`.

## Review độc lập và những lỗi đã sửa

- Người giữ đủ bằng chứng trước đây không tới được kết cục “Người được đợi” từ mốc cuối. Thêm lựa chọn giữ hồ sơ cho riêng mình, sửa lời kết và test cả thứ tự truth → release → truth.
- Trường `elapsed`/`hints` hỏng kiểu dữ liệu có thể chặn bản dự phòng. Kiểm tra kiểu, tính hữu hạn và giá trị không âm trước khi nhận bản lưu.
- Bài test UI từng đổi đường lưu sau `_ready()`. Chuyển sang gán trước khi vào cây cảnh và tách theo process.
- Android có thể phát cả `ui_cancel` và thông báo Back cho cùng cử chỉ. Gom về một bộ xử lý có chống lặp và kiểm chứng lại trên APK.
- Túi đồ trống từng làm chữ xếp dọc và đẩy thanh công cụ ra khỏi màn hình. Sửa giới hạn kích thước; kiểm tra lại ba tỷ lệ.
- Các lớp đạo cụ, thời tiết và nhãn tương tác được tách thứ tự rõ ràng; vùng chọn đi từ lớp trước ra sau.

## Bản bàn giao

Windows là EXE x86_64 độc lập có PCK nhúng. Android là APK ký debug để cài trực tiếp, gồm arm64-v8a và x86_64. Không phải cấu hình phát hành lên cửa hàng. Mã nguồn, hướng dẫn, nguồn tài sản và lời giải được giữ cùng dự án. Các cảnh và save sinh hoạt cũ vẫn còn để tham chiếu.
