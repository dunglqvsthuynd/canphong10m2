# Căn phòng 10 mét vuông — hướng giao diện

Game kể chuyện đời thường, 15 buổi tối, nhịp chậm; căn phòng thay đổi cùng những lựa chọn nhỏ của An. Giao diện phải dành chỗ cho căn phòng và giúp người chơi đọc lâu thoải mái.

## Hệ thiết kế

- Nhàn nhã: nền xanh lá trầm `#263E39`, bảng `#30463F`, giấy `#F1E9D9`, điểm nhấn đèn vàng `#E6BF80`.
- U buồn: nền xanh đêm `#172B3A`, bảng `#203540`, giấy xanh nhạt `#E1E7E7`, điểm nhấn `#AEC8DB`.
- Kinh dị tâm lý: nền `#0A1318`, bảng `#1A2B2E`, khung đọc tối `#192B30`, chữ sáng `#E5E2D5`, viền đồng trầm `#C9967E`. Không rung chữ, không chớp sáng liên tục.
- Be Vietnam Pro Regular: nội dung, có dấu tiếng Việt đầy đủ. SemiBold: tên nhân vật, tiêu đề, hành động chính. Patrick Hand chỉ dành cho trang sổ tay.
- Lề 24–32, khoảng cách 8/12/16/24/32; góc 12 cho nút, 24 cho bảng. Viền mảnh và bóng nhẹ tạo độ sâu, không dùng cùng một kiểu khung cho mọi thứ.
- Bố cục: thông tin buổi tối ở trên → căn phòng ở giữa → hoạt động bên dưới. Menu chính như bìa truyện: tên, căn phòng, lời dẫn ngắn, một nút chính.

```
Buổi tối / thời tiết           Sức / cánh cửa

                 Căn phòng

Tâm trạng                      Số việc còn lại
Các góc trong phòng
Điện thoại / Sổ tay / Cài đặt / Đi ngủ
```

## Hội thoại

Khung đọc đổi theo sắc thái truyện, cùng một hệ bố cục và độ dễ đọc. Tên người nói và ngữ cảnh riêng một hàng; lời kể mang nhãn “Lời kể”. Nội dung căn trái, giãn dòng thoáng, giữ nguyên văn truyện. Lựa chọn trung tính, không tô một câu trả lời thành “đúng”. Giá và điều kiện nằm ở dòng chú thích, trạng thái khóa hiện bằng chữ. Chạm lần đầu hiện hết chữ, lần sau chuyển câu; có chặn chạm đúp và ngăn chọn hai lần. Khung tự điều chỉnh, nội dung quá dài cuộn được, bàn phím đưa lựa chọn đang focus vào vùng nhìn.

## Sắc thái đi theo cốt truyện

- Chăm sóc, nấu ăn, kết nối với mẹ/chị Linh và những tối đủ yên → nhàn nhã. Các kết `Nhà`, `Hai cái bóng`, `Một mình, không trống`, `Chậm thôi` giữ sự ấm áp phù hợp từng đoạn.
- Căng thẳng hoặc thu mình → u buồn. Mưa chỉ hiện khi ngày trong truyện có mưa, không tự biến một buổi tối thành buồn.
- Tiếng gõ cửa chưa được đáp, nín thở và tiếp tục tránh mặt → kinh dị tâm lý. Nghe rõ giọng chú trông trọ thì trở lại buồn; mở cửa nhận cháo thì chuyển ấm, bật sáng. Im lặng sau tiếng gõ và cửa khép tới 21 tạo sự căng thẳng kéo dài.
- Các kết `Một căn phòng khác` và `Lại thứ Hai` dùng sắc thái kinh dị vì chính văn bản kể về vòng lặp căn phòng/ngày tháng. Kết ẩn theo sắc thái được gắn trong dữ liệu truyện; giữ lựa chọn xem/bỏ qua có sẵn.
- Hệ thống chỉ có ba sắc thái `vui`, `buon`, `kinh_di`. Các thẻ cũ `yen` và `u_uat` được đọc tương thích, bản lưu không đổi cấu trúc. Không có nút đổi giao diện tách khỏi cốt truyện.
- Dùng lại các tệp âm thanh đang có trong app; không tạo thêm nhạc hay âm thanh.

## Phạm vi và kiểm tra

Đồng bộ menu, HUD, bệ hoạt động, thoại, bảng trượt, cài đặt, tin nhắn, sổ tay, chuyển ngày và kết. Giữ nguyên luật chơi và dữ liệu lưu. Kiểm tra parser Godot, bộ kiểm tra logic, mọi câu thoại ở chữ lớn, các hoạt động/bảng/kết và các tỉ lệ điện thoại/tablet bằng bộ kiểm tra có sẵn. Xem ảnh thực tế để sửa cân đối sau khi chạy.
