# Cận cảnh và hoạt cảnh — bản 1.2

## Cách chơi đã sửa theo phản hồi

Chạm đồ vật trong tranh mở một góc nhìn chỉ có vật cần xem, nút quay lại và nội dung liên quan. Đây là một góc nhìn của game, không còn bảng giấy chứa bài tập kéo/lau/xoay. Hình vật phẩm và gợi ý cũng dùng góc nhìn gọn này.

Chọn đồ trong túi, sau đó chạm đích trong cảnh hoặc trong cận cảnh. Nếu phù hợp, hoạt cảnh tự thực hiện hành động. Chọn sai chỉ hiện một câu phản hồi ngay tại chỗ. Việc tìm đồ, đọc manh mối, nhập mã và chọn thứ tự câu đố vẫn do người chơi thực hiện.

| Đối tượng | Hoạt cảnh tự chạy |
| --- | --- |
| Gối/đồ nhặt | Nhấc gối, lộ chìa rồi đưa vào túi; đồ lộ sẵn bay vào túi. |
| Chìa và ổ khóa | Đưa đầu chìa tới đúng lỗ trong hình rồi xoay. |
| Gương | Khăn tự di chuyển qua mặt kính, bụi mở dần và lộ ngày hẹn. |
| Đèn | Quẹt diêm, đưa lửa tới bấc và bắt lửa. |
| Tay nắm | Gắn bộ phận vào lỗ cửa rồi xoay. |
| Chỉ đỏ | Kéo di chuyển qua các sợi chỉ và lộ chìa. |
| Vòi nước | Đặt bát dưới đầu vòi, nước chảy và bát đầy. |
| Lễ vật | Đặt nguyên bát nước xuống mâm; gạo mới được đổ ra đĩa. |
| Radio | Đầu tua vít vào ốc, xoay rồi tháo nắp sau. |
| Hộp điện | Cầu chì vào khe giữa hai ngàm, điện sáng. |
| Mặt dây | Đưa lên trước Mai, mở nắp và hiện ảnh. |

Các mốc tiếp xúc được khai báo theo tỉ lệ của chính vùng ảnh đang vẽ, gồm lỗ khóa, đầu vòi và bấc đèn. Vùng chạm đạo cụ tính theo hình đã giữ tỉ lệ và alpha; khoảng trống quanh hình không còn là nút vô hình. Đồ đã lấy không còn bắt chạm. Không thêm chấm đánh dấu trong cảnh.

## Tính toàn vẹn tiến độ

Hoạt cảnh chỉ phát kết quả một lần ở khung cuối. Chạm liên tục không tua nhanh hoặc khởi động lại. Quay lại khi chưa chạy xong giữ nguyên vật phẩm và trạng thái thế giới; âm nước dừng khi đóng cận cảnh. Giảm chuyển động dùng chuyển mờ ngắn thay cho đường bay. Dùng lại định dạng lưu và package Android cũ.

## Kiểm chứng

- `tests/mystery_geometry.tscn`: 46 kiểm tra vùng chạm, vùng ảnh, tiếp xúc, hoạt cảnh tự chạy, chạm lặp và âm nước. 0 lỗi.
- `tests/mystery_logic.gd`: 258 kiểm tra tiến trình và cả ba kết cục. 0 lỗi.
- `tests/mystery_ui.tscn`: chạy toàn bộ game bằng sự kiện đầu vào; gồm chọn vật ngay trong cận cảnh, xác nhận không mở popup thứ hai, hủy giữa hoạt cảnh và tải lại tiến độ. 34 ảnh ở chế độ thường, 22 ảnh với cảm ứng/chữ lớn/giảm chuyển động.
- Log và hình chụp: `export/context-*.log`, `export/context-review/`.
- Bản cuối đã chạy toàn bộ ba kết cục ở 540×1230: 34 ảnh, 0 lỗi (`export/context-release-tall.log`); 450×800: 34 ảnh, 0 lỗi; cảm ứng/chữ lớn/giảm chuyển động 360×640: 22 ảnh, 0 lỗi.
- Đã xuất và kiểm CRC/SHA-256 Windows và Android 1.2.0. Bản phối không clipping, tắt âm cho mẫu im lặng.
- Đã cài cập nhật lên TECNO LH7n, code 19, mở game thành công. Nội dung bản lưu giống hoàn toàn trước/sau cài (`export/context-review/tecno-update.json`); log tiến trình không có lỗi script/crash. Ảnh thực tế trên TECNO xác nhận cận cảnh mới đang hiển thị.

Tài liệu 1.1 và thiết kế kéo tay trước đó được giữ làm lịch sử; thao tác hiện hành là mô tả trong tài liệu này.
