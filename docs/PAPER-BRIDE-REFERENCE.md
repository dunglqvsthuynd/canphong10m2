# Ghi chép chơi thử Paper Bride 3 trên TECNO

Cập nhật: 25/12/2026. Đây là checkpoint đang làm, **chưa chơi hết game và chưa hoàn thành bản UI tiếp theo**.

## 1. Mục tiêu người dùng

Lấy cách bố trí UI và luồng tương tác của Paper Bride làm tham chiếu cho Người ở lại. Người chơi tự tìm vật trên tranh, chọn vật phẩm rồi chạm đúng đích. Hành động thực hiện bằng hoạt cảnh; không mở bài tập kéo tay/lau tay cho mọi đồ vật. Cận cảnh chỉ hiện phần cần xử lý và phải hợp với bối cảnh.

Người dùng yêu cầu cài và chơi trực tiếp trên máy, không chỉ đánh giá ảnh trên store. Sau đó yêu cầu ghi Markdown, đánh dấu đến đâu ghi đến đó và push checkpoint lên GitHub.

## 2. Nguồn và thiết bị

- XAPK do người dùng cung cấp: `C:\Users\tinsi\Downloads\Paper+Bride+3+Unresolved+Love_1.6.2_APKPure.xapk`.
- SHA-256: `95fee80d876a9db3de4d4b2d4505343d98e0e1e9605345747c7629d728652926`.
- Package: `com.funnygames.zjy3hw`, phiên bản 1.6.2/code 10602.
- Đã cài base APK và ba split arm64/en/mdpi lên **TECNO LH7n, 1080×2460**.
- Ban đầu thiếu tài nguyên, Play tải gói 119 MB bị đứng. Người dùng tự tải xong và báo tiếp tục. Sau đó đã vào và chơi được game thực tế.
- XAPK, APK và capture thô nằm trong `reference/paper-bride-3/`, bị loại khỏi Git, Godot import và bản xuất. Theo yêu cầu bàn giao mới, [13 ảnh thực tế đã chọn](screenshots/paper-bride-3/README.md) được sao chép vào `docs/screenshots/` để commit; toàn bộ `docs/*` vẫn bị loại khỏi build. Không đưa tài nguyên Paper Bride vào game.

## 3. Đã thực sự chơi đến đâu

- [x] Vào menu, chạm để bắt đầu.
- [x] Qua hội thoại mở đầu, cảnh xe bị sa lầy và hướng dẫn di chuyển.
- [x] Đi từ cảnh xe tới bờ sông và vào góc nhìn gần sát nước.
- [x] Nhặt tấm ván, xem thẻ vật phẩm và mở gợi ý trong phần hướng dẫn.
- [x] Quay lại xe, chọn ván ở túi, chạm đất trước bánh xe để sử dụng.
- [x] Ván được dùng, biến mất khỏi túi; game chuyển lời thoại/trạng thái tiếp theo. Không yêu cầu kéo ván bằng tay.
- [x] Chạm xe để tiếp tục, qua đoạn dẫn truyện và vào Chương I trong nhà.
- [x] Xem lịch trên tường ở cận cảnh, quay lại phòng.
- [x] Mở menu cài đặt chung để xem cách tổ chức panel; không đổi tài khoản, không mua đồ.
- [x] Xem gần tủ bên trái; chạm phần tủ dưới để mở hai cánh bằng hoạt cảnh.
- [x] Chạm búp bê bên trong để vào một lớp cận cảnh nữa, thấy nắp và ốc vít trên thân.
- [x] Quay lại tủ, chạm ổ khóa để vào cận cảnh sáu bánh số.
- [ ] Chưa giải xong ổ khóa sáu số.
- [ ] Chưa hoàn thành Chương I, chưa kiểm tra các chương sau.
- [ ] Chưa xác nhận đầy đủ quy tắc dùng lại đồ, ghép đồ, nhiều trang túi, mọi loại minigame hoặc cơ chế lưu của game tham chiếu.

**Điểm dừng trên máy:** cận cảnh ổ khóa sáu số của tủ trong Chương I. Không bấm Restart hoặc xóa dữ liệu.

## 4. UI và thao tác quan sát được

### Cảnh là nơi chơi chính

Đồ vật được vẽ trong bối cảnh. Chạm lịch mở góc nhìn gần lịch; chạm tủ mở góc nhìn gần tủ. Không phải mỗi lần đều thay thành một biểu tượng đồ vật trên nền đen và một danh sách nút hành động.

Trong các màn đã thử, khu chơi giữ các vị trí HUD khá ổn định: cài đặt phía trên trái, gợi ý phía trên phải, quay lại ở góc trái của cảnh gần, năm ô túi phía dưới. Trên màn TECNO dài vẫn có khoảng đen ngoài vùng nội dung; không nên suy diễn rằng cảnh luôn phủ kín toàn bộ màn hình vật lý.

### Chọn đồ và xem chi tiết là hai việc

Trong bước dùng ván, **chạm một lần vào ô túi là chọn vật phẩm**: ô có viền sáng và tên hiện phía trên. Màn chơi vẫn còn nguyên. Có biểu tượng kính lúp để xem vật đã chọn. Không cần mở thẻ, chọn thêm nút “Dùng”, rồi mới được quay ra chạm đích.

Thẻ nhận ván trong hướng dẫn có hình, tên, mô tả, nút xem gợi ý và nút đóng. Khi xin gợi ý, phần công dụng hiện ngay trong thẻ. Chưa đủ bằng chứng để khẳng định mọi lần nhặt đồ đều bắt buộc hiện thẻ giống hệt bước hướng dẫn này.

### Hành động nằm tại vị trí có ý nghĩa

Đã chọn ván rồi chạm vùng đất trước bánh xe, game tự xử lý hành động; không chuyển sang bàn thao tác để người chơi tự kéo. Chạm cửa tủ dưới làm hai cánh mở và lộ đồ trong cùng góc nhìn. Không có nút “điều khiển từng bước” cho các hành động này.

Ảnh chụp sau dùng ván xác nhận kết quả và lời thoại, nhưng chưa ghi được trọn đường di chuyển của ván bằng video. Không ghi một thời lượng hoặc đường bay chính xác khi chưa đo.

### Cận cảnh có thể lồng nhau

Đã đi theo chuỗi **phòng → tủ → búp bê**, và **tủ → ổ khóa**. Nút quay lại đưa về góc nhìn trước. Túi đồ và HUD vẫn là các thành phần quen thuộc, không bị thay bằng một ứng dụng nhỏ có bộ nút hoàn toàn khác.

Ổ khóa mở thành một hình phóng lớn với sáu bánh số nằm trên thân khóa. Đã xem được UI này; chưa thử đủ để kết luận thao tác từng bánh, tự kiểm đáp án hay điều kiện mở thành công.

### Lời thoại và panel có vai trò khác nhau

Lời nhân vật được đặt trên dải màu xanh có chất liệu, phủ phần dưới cảnh; có tên người nói, chữ hiện dần và cách tiếp tục. Cảnh và nhân vật vẫn hiện phía sau.

Menu cài đặt và thẻ vật phẩm là panel riêng: nền giấy/vải cũ, mép loang, trang trí đồng bộ, phần cảnh phía sau tối xuống, nút đóng rõ. Bài học là dùng panel cho nội dung cần đọc/chọn, không dùng một popup chung cho mọi loại tương tác.

## 5. Nhật ký bằng chứng cục bộ

Capture gốc nằm trong `reference/paper-bride-3/runtime/`. Một phần ảnh trong bảng được chọn để lưu tại [gallery trong repo](screenshots/paper-bride-3/README.md), kèm chú thích và SHA-256. Ảnh chỉ dùng cho tài liệu, không nhúng vào bản game.

| Nhóm | Ảnh | Điều được xác nhận |
| --- | --- | --- |
| Khởi động | `07-ready.png` | Vào được menu thật, đúng code 10602. |
| Hội thoại | `10-story.png`, `27-house.png`, `30-explore.png` | Nhân vật, dải lời thoại, tên và chữ trong cảnh. |
| Di chuyển | `13-scene.png`, `14-river.png`, `18-use-prompt.png` | Mũi tên trong cảnh, góc nhìn rộng/gần, nút quay lại. |
| Vật phẩm/gợi ý | `15-pickup-1.png`, `16-item-hint.png`, `17-inventory.png` | Thẻ vật, gợi ý tại chỗ, đồ vào túi. |
| Chọn và dùng | `19-plank-select.png`, `20-selected.png`, `21-use-1.png`, `22-after-use.png` | Chọn trong túi rồi chạm đích; kết quả và lời thoại. |
| Menu | `36-menu-check.png` | Panel cài đặt chung thực tế. |
| Manh mối | `37-calendar.png` | Lịch được phóng gần trong vùng chơi. |
| Tủ và đồ bên trong | `38-drawer.png`, `40-padlock.png`, `41-cabinet-open.png`, `42-doll.png` | Tủ mở tại chỗ, đồ bên trong dẫn đến cận cảnh tiếp. |
| Khóa số | `43-lock-detail.png` | UI ổ khóa sáu bánh số; chưa giải xong. |

Kiểm kê archive trước đó: `xapk-inventory.json`, `apk-members.json`. Mã `assets/www/index.html` trong APK là bộ khởi động tải tài nguyên, không phải mã gameplay đã được giải dịch.

REA MCP không có trong phiên. REA CLI thử chạy nhưng không khởi động với Node 24.13 hiện có (`rea-help.txt`). Vì vậy không có Evidence ID của REA hay tuyên bố đã decompile logic gameplay. Các kết luận UI ở trên dựa trên thao tác và ảnh từ TECNO.

## 6. So với Người ở lại 1.2 hiện tại

| Phần | Người ở lại 1.2 | Thay đổi cần làm tiếp |
| --- | --- | --- |
| Chọn vật | Mở màn chi tiết rồi bấm hành động dùng | Chạm ô túi để chọn ngay; tách nút xem kỹ/gợi ý. |
| Dùng vật | Tạo một màn hoạt cảnh riêng | Ưu tiên chạy ngay tại cảnh hoặc cận cảnh hiện hành. |
| Cận cảnh | Một vật phóng trên nền tối, nhiều khoảng trống | Dùng góc nhìn có ngữ cảnh, giữ vật đích và chi tiết cần tương tác. |
| Túi đồ | Thẻ có tên, kích thước/bố cục khác giữa các màn | Một dải ô ảnh ổn định; viền chọn rõ, tên chỉ hiện khi cần. |
| Lời nhận xét | Thường mở màn chi tiết mới | Dải lời thoại ngắn phủ cảnh hoặc phản hồi tại chỗ. |
| Đi lại | Chủ yếu menu Địa điểm | Thêm lối đi/mũi tên theo bối cảnh; vẫn có thể giữ bản đồ hỗ trợ. |
| Mã khóa | Bảng nút chung và nút kiểm tra | Điều khiển gắn vào hình của từng khóa/câu đố. |

## 7. Kế hoạch tiếp theo — chưa triển khai

Đã có [đặc tả chốt hành vi](UI-INTERACTION-SPEC.md) và [kế hoạch T0–T11](superpowers/plans/2026-12-25-contextual-gameplay-ui.md), gồm tệp cần sửa, API, test, ma trận đồ vật/câu đố và các gate nghiệm thu. Dùng kế hoạch đó khi bắt đầu triển khai.

Người dùng đã làm rõ: **không cần chơi hết; chơi để biết cách game vận hành rồi áp dụng**. Vòng chơi thử hiện tại đủ để bắt đầu các thay đổi dưới đây. Không coi việc chưa hoàn thành Chương I là lý do trì hoãn triển khai.

1. Tách trạng thái khám xét, chọn đồ, cận cảnh, đang chạy hoạt cảnh và đang giải đố; tránh mở lại màn khi chỉ chọn đồ.
2. Làm một thanh túi đồ dùng chung cho cảnh rộng và cảnh gần; nút kính lúp mở thẻ quan sát riêng.
3. Chạy hoạt cảnh dùng đồ trong góc nhìn đang chơi. Đầu chìa, bấc đèn và vùng tác động lấy từ tọa độ thật của ảnh.
4. Đổi các phản hồi ngắn sang dải thoại; chỉ mở panel khi xem giấy, gợi ý hoặc cài đặt.
5. Làm cận cảnh có ngữ cảnh cho một chuỗi hoàn chỉnh ở phòng đầu, chơi thử rồi mới mở rộng sang các phòng khác.
6. Thử sai đích, hủy, chạm liên tục, quay lại nhiều lớp, lưu/tải và cập nhật trên TECNO.

Giữ tranh, nhân vật, nhạc và câu chuyện riêng của Người ở lại. Học cấu trúc tương tác và cách bố trí; không chép tài nguyên hoặc lời giải của Paper Bride vào game.

## 8. Trạng thái checkpoint

**Đã có:** bản Người ở lại 1.2 hoạt động; chơi thử Paper Bride như mục 3; ghi nhận UI thực tế và danh sách chênh lệch.

**Chưa có:** bản UI mới triển khai theo các ghi chép này. Không đánh dấu hoàn thành chỉ vì đã bỏ kéo tay ở bản 1.2; phần hoạt cảnh còn bị tách thành màn riêng.
