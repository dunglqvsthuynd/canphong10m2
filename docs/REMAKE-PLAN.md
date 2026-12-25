# Căn phòng 10m² — Người ở lại

## Thiết kế

Người chơi là An, trở về căn phòng trọ của chị Mai sau một cuộc gọi lúc 02:15. Khu trọ lặp lại đêm chị biến mất. Lời đồn về một cô dâu là tấm màn che vụ cháy và một lời cầu cứu bị bỏ qua. Bản làm lại giữ Godot 4.8, tiếng Việt, thao tác chạm dọc và tài sản mỹ thuật/âm thanh có sẵn; bổ sung chiến dịch độc lập, không ghi đè bản lưu sinh hoạt cũ.

Hướng đã chọn theo quyền tự quyết của người dùng: phiêu lưu point-and-click với năm chương liên tục; thay vì mở rộng lịch sinh hoạt hoặc làm lại thành game 3D. Tự do quay lại các địa điểm đã mở. Không giới hạn lượt, không trừng phạt thử sai, không cần tra cứu kiến thức nghi lễ ngoài game. Các nghi thức trong truyện là hư cấu.

Vòng chơi: nhìn cảnh → khám xét vật thể → thu thập vật phẩm/manh mối → chọn vật phẩm rồi chạm mục tiêu → giải khóa → đọc ký ức → mở khu vực. Sổ tay ghi lại toàn bộ manh mối. Gợi ý ba nấc theo đúng nút thắt hiện tại. Năm chương, sáu địa điểm, ba kết cục; có thể quay lại điểm lựa chọn cuối để khám phá các kết cục còn lại. Các vật liệu kết hợp thông qua đồ vật trong cảnh, chẳng hạn bát rỗng dùng lên vòi nước.

Mỹ thuật: nền mực xanh than, giấy ngà cũ, điểm đỏ son; cảnh kiến trúc minh họa nhuộm ánh trăng với đạo cụ tương tác vẽ riêng. Mưa, hạt bụi, nến và bóng người có chuyển động giảm được. Giao diện để cảnh là tâm điểm, túi đồ cuộn ngang, bảng đọc cuộn dọc, nút chạm lớn. Có bàn phím, tắt tiếng, giảm chuyển động, điều chỉnh chữ, lưu tự động và sao lưu.

## Kế hoạch triển khai

- [x] 1. `scripts/mystery/case_data.gd`: nội dung cảnh, vật thể, đồ dùng, manh mối, khóa, lời dẫn và các chương. Kiểm tra không có chu trình khiến game bế tắc.
- [x] 2. `scripts/mystery/case_state.gd`: tiến trình, dùng/ghép vật phẩm, giải khóa, điều kiện chương/kết cục, lưu nguyên tử và dự phòng. Test đường đi đầy đủ, thử sai, tải lại và ba kết cục.
- [x] 3. `scripts/mystery/case_art.gd`: cảnh minh họa tương tác, đạo cụ khớp vùng chạm, khí quyển, tiêu điểm và ký hiệu vật phẩm.
- [x] 4. `scripts/mystery/case_game.gd`, `scenes/mystery.tscn`: menu, mở truyện, khám xét, túi đồ, bản đồ, sổ tay, cài đặt, puzzle, gợi ý, chuyển chương và kết cục.
- [x] 5. Chuyển màn chính, cấu hình phiên bản và xuất bản Windows/Android; giữ các cảnh cũ để tham chiếu.
- [x] 6. Kiểm tra parser, test đường chơi tự động, giao diện nhiều tỷ lệ, ảnh chụp các cảnh/khóa/kết cục, sửa các lỗi phát sinh; ghi hướng dẫn chơi và bàn giao bản build.

## Tiêu chí nghiệm thu

Chơi được từ đầu đến cuối bằng thao tác giao diện; mọi vật phẩm bắt buộc đều lấy được, không bị tiêu hao khi dùng sai. Manh mối chính đều lưu trong sổ. Tải lại tại mọi chương không làm mất đồ hay khóa tiến trình. Cửa sổ bật lên không cho chạm xuyên cảnh. Đóng puzzle không đánh dấu đã giải. Mọi nội dung dài đều cuộn được. Không sửa tùy tiện dữ liệu lưu bị hỏng; dùng dự phòng hoặc báo rõ. Mọi kết cục đều có lời giải thích và đường quay lại mốc cuối.

## Quy trình sản xuất và vòng chỉnh trải nghiệm

1. **Pre-production:** đọc dự án cũ, quyết định lại vòng chơi và lập đồ thị phụ thuộc vật phẩm/khóa. Chốt nhân vật, bí ẩn và đường dẫn bằng chứng trước khi viết UI.
2. **Prototype:** chạy hết tiến trình bằng model độc lập; kiểm tra các nhánh sai, công cụ dùng lại và đường quay lại địa điểm.
3. **Production:** dựng sáu cảnh, đạo cụ, các câu đố, sổ tay, lưu game, âm thanh và giao diện.
4. **Playtest:** chơi qua các sự kiện chuột/cảm ứng thực của viewport, không chỉ gọi hàm giải; kiểm tra cỡ chữ, giảm chuyển động, cuộn và điều hướng bàn phím.
5. **Review độc lập:** rà soát tiến trình và dữ liệu lưu; sửa vấn đề tìm đủ bằng chứng trước bị thiếu một kết cục, trường đếm hỏng chặn bản dự phòng và cô lập dữ liệu test trước khi vào cây cảnh.
6. **Polish:** manh mối chuông được trình bày bằng hình tổ chim; mảnh thư thành mặt giấy; chuông, biểu tượng và phần xem cận được trình bày theo vật thể. Cân lại phản hồi sai/đúng theo từng câu đố, âm thanh theo vật dụng.
7. **Release QA:** thử các bản đóng gói Windows/Android, kiểm tra log và asset, ghi lại giới hạn kiểm chứng trong báo cáo.

| Chương | Nhịp cảm xúc | Vai trò của cơ chế chơi |
| --- | --- | --- |
| I | Quen thuộc nhưng có điều sai lệch | Đồ dùng thân thuộc dạy người chơi cách khám xét và dùng vật phẩm. |
| II | Khu trọ dường như vẫn có người | Đếm hình và gõ chuông biến sự im lặng thành một lời đáp. |
| III | Sợ hãi chuyển thành chờ đợi | Nghi thức thực chất là lời dặn về một bữa cơm để phần. |
| IV | Nghi ngờ lời đồn | Người chơi tự ghép thư và đọc chứng cứ, nhận ra Mai là một con người cụ thể. |
| V | Nhớ đúng tên và chọn cách kể lại | Kết cục phụ thuộc cả điều tìm được lẫn cách người chơi giữ/công khai sự thật. |

