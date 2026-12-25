# Kiểm tra giao diện — 24/12/2026

## Kết quả

- Godot 4.8: import và xuất Android thành công.
- Logic: 103.188 kiểm tra, 0 lỗi; 400 hành trình, đi qua 151/151 câu, gặp 35/35 kết.
- Rà giao diện chữ lớn nhất, có chuyển động: mỗi cỡ màn hình kiểm tra 151 câu, 32 hoạt động, 16 bảng, 35 kết; 0 lỗi.
- Các kích thước cửa sổ thực tế được Godot báo: 540×960, 540×1061, 480×1061, 768×1024. Hai yêu cầu cửa sổ dài hơn đã được hệ điều hành giới hạn theo chiều cao màn hình desktop.
- Chơi tuần đầu bằng thao tác chạm: tới tối 8, 28 ảnh. Chơi tuần hai có chuyển động: tới tối 16, 28 ảnh.
- `tests/ui_review.tscn`: 0 lỗi; đoạn dài cuộn được, focus tới lựa chọn cuối, chạm đầu hiện đủ câu, chặn chạm đúp và trả lời lặp.
- `tests/story_atmospheres.tscn`: 0 lỗi; đúng ba sắc thái; kiểm tra trực tiếp các câu trong `knock`, chọn mở cửa, tiếp tục tránh mặt và điều kiện kết `phong_khac`. Đèn tắt ở đầu cảnh gõ cửa, sáng khi mở cửa.
- `tests/secret.tscn`: xem, bỏ qua và mở lại kết ẩn đều qua, 0 lỗi.
- Đã xem ảnh menu, màn chơi, lựa chọn dài, điện thoại, sổ tay, cài đặt và cả ba sắc thái.

## Bản xuất

`export/can-phong-10m2-ui.apk`: Android debug, 54,1 MiB, đã ký và qua bước xác minh của trình xuất. Kiểm tra ZIP không có mục hỏng; có đủ 35 kết với đúng ba sắc thái. Không đóng gói ảnh kiểm tra, tài liệu, mã kiểm tra hay thư mục export vào app.

Ảnh: `export/ui-after/review/`, `export/ui-after/story/`. Log: `export/ui-after/*.log`.

Kiểm tra hiển thị chạy bằng OpenGL Compatibility trên desktop; chưa cài và chạy trên thiết bị Android thật. Godot có cảnh báo MSAA 2D chưa được hỗ trợ trong trình dựng này; không có lỗi script hoặc lỗi xuất trong bản cuối.
