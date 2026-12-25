# Tiến độ / checkpoint

Cập nhật: **25/12/2026**. Đọc file này trước khi tiếp tục công việc.

## Kế hoạch triển khai chi tiết đã bàn giao

- [Đặc tả UI/tương tác 1.3](docs/UI-INTERACTION-SPEC.md): quy tắc chạm, cận cảnh, nhận đồ, Back, save, mỹ thuật và âm thanh.
- [Kế hoạch T0–T11](docs/superpowers/plans/2026-12-25-contextual-gameplay-ui.md): thứ tự thực hiện, tệp/API, test, ma trận 33 object/7 puzzle và các cổng G1–G4.
- [13 ảnh Paper Bride chụp trên TECNO](docs/screenshots/paper-bride-3/README.md) và [3 ảnh baseline game mình](docs/screenshots/nguoi-o-lai-1.2/README.md).
- **Chưa bắt đầu thực thi T0–T11.** Commit kế hoạch chỉ chứa tài liệu/ảnh; không được coi là UI 1.3 đã xong.
- **Bước làm tiếp:** bắt đầu T0, rồi T1. Không cần tiếp tục chơi hết game tham chiếu hoặc xin lại quyền sửa/test/cài cập nhật đã có.

## Đã làm và kiểm tra

- Game hiện tại: **Căn phòng 10m² — Người ở lại 1.2.0**, Godot 4.8, màn chính `scenes/mystery.tscn`.
- 5 chương, 6 địa điểm, 7 câu đố, 3 kết cục. Có hình vật phẩm, gợi ý riêng, lưu dự phòng, UI và âm thanh mới.
- Bản 1.2 bỏ thao tác kéo/lau bằng tay, chuyển sang chạm để chạy hoạt cảnh. Đã cài lên TECNO, giữ nguyên tiến độ.
- Kiểm tra gần nhất của bản 1.2: logic 258/0 lỗi; hình học/hoạt cảnh 46/0 lỗi; UI thường 34 ảnh/0 lỗi, cảm ứng/chữ lớn/giảm chuyển động 22 ảnh/0 lỗi; ba kết cục đi hết.
- Bản Windows/APK ở `export/`, không commit các bản build vào Git. Cách xuất lại ở README.

## Đang làm — cần tiếp tục

Người dùng thấy vị trí và thao tác vẫn chưa giống cách chơi mong muốn. Đã yêu cầu dùng Paper Bride 3 làm tham chiếu, cài lên máy và **chơi thực tế** cả UI lẫn cách dùng đồ.

- [x] Cài bản tham chiếu 1.6.2 lên TECNO; người dùng đã tự tải xong tài nguyên.
- [x] Chơi qua phần ván/xe sa lầy, vào Chương I; thử thẻ vật phẩm, gợi ý, chọn đồ, dùng đồ, cận cảnh, menu, lịch, mở tủ và xem búp bê/khóa.
- [x] Viết ghi chép chi tiết: [docs/PAPER-BRIDE-REFERENCE.md](docs/PAPER-BRIDE-REFERENCE.md).
- [x] Người dùng xác nhận chỉ cần chơi để hiểu và áp dụng, **không cần chơi hết game tham chiếu**. Phần thử hiện có đủ để bắt đầu vòng chỉnh UI đầu tiên; ưu tiên triển khai, không tiếp tục chơi dài chỉ để hoàn thành chương.
- [ ] Chưa giải xong ổ khóa đầu, chưa chơi hết Chương I hoặc các chương sau.

Dòng trên ghi giới hạn bằng chứng, không phải yêu cầu phải chơi tiếp trước khi làm UI.
- [ ] Chưa triển khai bản UI tiếp theo sau khi chơi tham chiếu. Bản 1.2 vẫn mở màn hoạt cảnh riêng; đây chính là phần phải đổi.

## Việc tiếp theo theo ưu tiên

1. Túi đồ: chạm để chọn ngay, kính lúp để xem kỹ/gợi ý; không bắt mở thẻ rồi bấm Dùng mỗi lần.
2. Hoạt cảnh chạy trong cảnh/cận cảnh hiện hành, không đổi sang bàn thao tác riêng.
3. Cận cảnh giữ ngữ cảnh hình ảnh, nút quay lại nhất quán và túi đồ ổn định.
4. Lời nhận xét ngắn hiện trên cảnh; panel riêng cho giấy, gợi ý và cài đặt.
5. Làm và chơi thử một chuỗi hoàn chỉnh trong phòng đầu trước khi nhân rộng. Sau đó kiểm tra lại tiến độ và ba kết cục.

## Tệp quan trọng

- `scripts/mystery/case_game.gd`: UI, túi đồ, panel và luồng tương tác.
- `scripts/mystery/case_interaction.gd`: hoạt cảnh tự chạy hiện tại — cần tích hợp vào cảnh thay vì màn riêng.
- `scripts/mystery/case_art.gd`: ảnh cảnh, lớp vẽ, vùng chạm và điểm tiếp xúc.
- `scripts/mystery/case_data.gd`, `case_state.gd`, `case_items.gd`: nội dung, trạng thái và vật phẩm.
- `docs/FOCUSED-INTERACTIONS.md`: bản 1.2 đã làm, không phải thiết kế cuối theo tham chiếu.
- `tests/mystery_logic.gd`, `tests/mystery_geometry.tscn`, `tests/mystery_ui.tscn`: kiểm chứng.

## Giữ nguyên khi tiếp tục

- Chỉ thao tác/cài trên **TECNO LH7n**; không cài lên Samsung hoặc Sony.
- Không xóa save hoặc gỡ game Người ở lại. Dùng cài cập nhật cùng package/khóa ký.
- Không đưa XAPK hoặc tài nguyên giải nén Paper Bride vào game/repo. Capture thô ở `reference/` bị ignore; ảnh chọn theo yêu cầu người dùng được commit trong `docs/screenshots/`, chỉ phục vụ tài liệu và bị loại khỏi build.
- Không tuyên bố đã chơi hết hoặc reverse được mã gameplay. Chi tiết phần đã quan sát và chưa xác nhận nằm trong tài liệu tham chiếu.
- Repo người dùng chỉ định: `https://github.com/dunglqvsthuynd/canphong10m2.git`, nhánh `main`.
