# Kiểm chứng bản 1.1.0 — tìm và sử dụng vật phẩm

Ngày kiểm tra: 25/12/2026. Godot 4.8, Windows; APK Android cùng package và khóa ký với bản trước. Không đổi cấu trúc tiến độ hoặc xóa bản lưu.

## Hình ảnh và cách chơi

Phòng đầu là một tranh đồng bộ, đồ nội thất nằm trong tranh. Cận cảnh dùng vùng cắt từ chính tranh; vật nhặt được dùng chung atlas ở cảnh, túi và bàn thao tác. Màu đồng cũ, xanh rêu, ngà ố được hạ sắc độ để hợp ánh sáng nền. Cảnh giữ tỉ lệ vuông trên màn hình dài, không kéo giãn đồ vật. Không có chấm hoặc nhãn chỉ sẵn vị trí trong chế độ chạm/chuột.

Mỗi vật phẩm có chi tiết quan sát, hành động riêng và ba mức gợi ý tự chọn. Thao tác gồm nhấc, kéo, xoay, lau, cắt, quẹt diêm, châm lửa, hứng/rót nước, rót gạo, lắp cầu chì và mở mặt dây. Bàn phím có cách chọn cảnh và điều khiển từng bước. Bài tập không thay đổi tiến độ.

## Kết quả tự động

- Logic: **258 kiểm tra, 0 lỗi** (`export/controls-logic.log`).
- Toàn bộ chiến dịch và cả ba kết cục: **22 mốc chụp, 0 lỗi** ở 450×800, 540×1170 và 360×640; cấu hình 360 dùng cảm ứng, chữ lớn và giảm chuyển động.
- Luồng UI phát sự kiện chuột/cảm ứng thật vào viewport. Kiểm tra hủy trước khi nhặt, hủy sau khi đặt chìa, dùng sai đích, xoay ngược làm giảm tiến độ, rời vòi ngừng nước và tiếng nước, tải lại tiến độ, đóng popup bằng Back, và bài tập bằng Tab/Enter.
- Kiểm tra tỉ lệ cảnh bằng kích thước thực của Control; ảnh ở `export/controls-review/`.
- Âm thanh: bản phối không chạm ngưỡng clipping; tắt âm cho mẫu im lặng. Tiếng nước dừng khi thả/hủy. Log ở `export/controls-audio.log`.
- Windows và Android xuất thành công. Công cụ `tools/package_case_release.py` kiểm CRC, kiến trúc arm64/x86_64, giấy phép, âm thanh và tạo SHA-256 trong `export/nguoi-o-lai-release.json`.
- Đã cài cập nhật bản cuối lên TECNO LH7n bằng `adb install -r`: thành công, phiên bản 1.1.0/code 18. So sánh nội dung bản lưu trước/sau cài giống hoàn toàn; báo cáo `export/controls-review/tecno-update.json`. Game mở được, log tiến trình không có lỗi script hoặc crash.

Các kiểm tra này xác nhận luồng chơi và các tình huống đã nêu; đánh giá độ khó và cảm giác tìm đồ vẫn có thể tiếp tục tinh chỉnh từ phản hồi chơi thực tế.
