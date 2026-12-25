# Căn phòng 10m² — Người ở lại

**Checkpoint đang làm:** xem [TIEN-DO.md](TIEN-DO.md) và [ghi chép chơi thử Paper Bride 3 trên TECNO](docs/PAPER-BRIDE-REFERENCE.md). Bản 1.2 đã chạy được; đợt chỉnh UI tiếp theo theo tham chiếu chưa triển khai xong.

**Bàn giao triển khai 1.3:** [đặc tả](docs/UI-INTERACTION-SPEC.md) · [kế hoạch chi tiết T0–T11](docs/superpowers/plans/2026-12-25-contextual-gameplay-ui.md) · [ảnh mẫu thực tế](docs/screenshots/paper-bride-3/README.md). Bắt đầu từ T0; từng task có đầu ra, test và tiêu chí nghiệm thu.

Một game kinh dị giải đố tiếng Việt, kể trọn câu chuyện qua **5 chương, 6 địa điểm, 7 câu đố và 3 kết cục**. An trở về khu trọ sau cuộc gọi từ người chị đã mất tích mười năm. Muốn đưa chị ra khỏi đêm lặp lại, An phải tìm lại cả tên chị lẫn sự thật bị che giấu.

## Chơi ngay

- Windows: mở [Nguoi-o-lai-1.2.0.exe](export/Nguoi-o-lai-1.2.0.exe). Bản độc lập, dữ liệu game được đóng trong EXE.
- Android: cài [can-phong-10m2-nguoi-o-lai-1.2.0.apk](export/can-phong-10m2-nguoi-o-lai-1.2.0.apk). APK ký bằng khóa debug của môi trường phát triển, dành cho cài trực tiếp; hỗ trợ arm64 và x86_64.
- Chạy từ mã nguồn: mở `project.godot` bằng Godot 4.8, bấm F6 ở `scenes/mystery.tscn` hoặc F5 để chạy game.

## Điều khiển

Quan sát tranh rồi chạm đồ vật để xem gần; cảnh không hiện dấu chấm hoặc nhãn chỉ sẵn vị trí. Chạm đồ nhặt được để xem hoạt cảnh đưa vào túi. Túi đồ dùng hình ảnh thật, cùng mẫu và chất liệu với đồ trong cảnh.

Chạm hình vật trong túi để đọc chi tiết, chọn sử dụng hoặc xin ba mức gợi ý riêng. Chọn đồ rồi chạm đích trong cảnh hoặc trong cận cảnh. Hoạt cảnh tự tra/xoay chìa, lau gương, châm đèn, cắt chỉ, hứng nước, đặt bát, rót gạo, tháo ốc hoặc lắp cầu chì. Không cần kéo hay vuốt bằng tay. Hủy giữa hoạt cảnh không mất đồ và không nhận thưởng sớm.

**Cách dùng đồ** có bài tập không thay đổi tiến độ. **Địa điểm** để di chuyển, **Sổ tay** lưu manh mối. Tab chuyển nút; Enter/Space chọn; Esc/Quay lại trở về. Trong cảnh, mũi tên và Enter hỗ trợ khám xét bằng bàn phím. Mã khóa và thứ tự câu đố vẫn do người chơi tự giải.

Game không giới hạn lượt, không mất vật phẩm khi dùng sai và tự lưu sau mỗi tương tác quan trọng. Bạn có thể quay lại trước lựa chọn cuối để tìm các kết cục còn lại.

## Các phần đã làm lại

- Chiến dịch point-and-click nguyên bản thay cho vòng chơi sinh hoạt của màn chính cũ.
- Phòng đầu được vẽ đồng bộ kiến trúc–đồ vật; cận cảnh cắt từ chính bức tranh. Bộ hình đồ nhặt được dùng chung trong cảnh, túi và thao tác, giữ sắc độ trầm. Không hiện marker mặc định. Popup có chất liệu mực/giấy cũ, gỗ tối và chỉ đỏ.
- Nhạc nền nguyên bản, hiệu ứng mở khóa/chuông/gõ cửa/diêm, các bus nhạc–mưa–UI–foley riêng, limiter và hạ nền khi đọc. Không thay đổi âm lượng hệ thống.
- Chỉnh riêng nhạc/tiếng động, cỡ chữ 24/28/32, giảm chuyển động và rung khi mở khóa.
- Lưu nguyên tử với bản dự phòng đã kiểm tra hợp lệ. Bản lưu mới `nguoi-o-lai-v1.json` tách khỏi `save.json` của game cũ.

## Kiểm chứng

Xem [thiết kế và kiểm chứng cận cảnh 1.2](docs/FOCUSED-INTERACTIONS.md), [nguồn tài sản](docs/REMAKE-ASSETS.md), và [lời giải có spoiler](docs/NGUOI-O-LAI-WALKTHROUGH.md). Báo cáo 1.0 và 1.1 được giữ để đối chiếu lịch sử.

Kiểm tra logic:

```powershell
godot_console --headless --path . --script tests/mystery_logic.gd
```

Chơi toàn bộ qua sự kiện chuột/cảm ứng thật trong viewport; 34 ảnh ở chế độ thường, 22 ảnh ở chế độ giảm chuyển động:

```powershell
godot_console --path . --resolution 450x800 res://tests/mystery_ui.tscn -- res://export/mystery-review/450x800
```

Chữ lớn, giảm chuyển động, cảm ứng:

```powershell
godot_console --path . --resolution 360x640 res://tests/mystery_ui.tscn -- res://export/mystery-review/360-touch accessible
```

Xuất game:

```powershell
godot_console --headless --path . --export-release Windows export/Nguoi-o-lai-1.2.0.exe
godot_console --headless --path . --export-debug Android export/can-phong-10m2-nguoi-o-lai-1.2.0.apk
```

Các script, cảnh và dữ liệu sinh hoạt cũ vẫn được giữ trong dự án để tham chiếu. Màn chính mặc định hiện là bản Người ở lại.
