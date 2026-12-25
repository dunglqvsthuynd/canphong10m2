# Đặc tả UI và tương tác 1.3 — Người ở lại

**Trạng thái:** đặc tả để triển khai; chưa phải tính năng đã hoàn tất.

**Mốc mã nguồn:** `6aebb9a`, bản chơi được 1.2.0.

**Căn cứ:** [ghi chép chơi trên TECNO](PAPER-BRIDE-REFERENCE.md), [13 ảnh thực tế](screenshots/paper-bride-3/README.md) và các yêu cầu của người dùng trong `TIEN-DO.md`.

## 1. Kết quả cần đạt

Người chơi quan sát tranh, chạm để khám xét, chọn một món trong túi và chạm đích để dùng. Hoạt cảnh diễn ra ngay tại cảnh hoặc cận cảnh đang chơi. Chỉ những thao tác mang ý nghĩa giải đố mới cần người chơi trực tiếp điều khiển.

Ví dụ nghiệm thu: chạm gương để xem gần → chọn khăn ở thanh túi → chạm mặt gương → khăn tự lau trên chính mặt gương đó → ngày hẹn lộ ra, thanh túi và nút quay lại vẫn ở vị trí cũ. Không xuất hiện màn bàn thao tác, mũi tên kéo hay nút “Điều khiển bằng nút”.

## 2. Phạm vi và điều giữ nguyên

- Godot 4.8, GDScript, renderer Compatibility, Android và Windows.
- Giữ 5 chương, 6 địa điểm, 7 câu đố, 14 vật phẩm và 3 kết cục hiện có.
- Giữ package `com.canphong.muoimetvuong`, khóa ký đang dùng, save `nguoi-o-lai-v1.json`, phiên bản dữ liệu `1`, các ID vật phẩm/câu đố/kết cục.
- Chỉ cài và thử trên TECNO LH7n; không thao tác Samsung/Sony.
- Không xóa tiến độ hoặc gỡ game để cập nhật. Không đưa dữ liệu chơi thật vào fixture kiểm thử hay Git.
- Không cần chơi hết Paper Bride; không lấy việc reverse thêm làm điều kiện chặn triển khai.
- Tranh, nhân vật, nhạc, lời thoại và lời giải vẫn là nội dung riêng của Người ở lại. Ảnh tham chiếu chỉ ở tài liệu, bị loại khỏi build.
- Không thêm hệ thống tiền, quảng cáo, năng lượng hoặc mạng vào luồng chơi.

## 3. Quy tắc chạm đã chốt

| Tình huống | Hành vi bắt buộc |
| --- | --- |
| Chạm ô vật phẩm chưa chọn | Chọn ngay; đổi viền, hiện tên ngắn. Không mở thẻ chi tiết. |
| Chạm lại ô đang chọn | Bỏ chọn. Nút kính lúp riêng mới mở thẻ quan sát. |
| Chọn một món khác | Chuyển lựa chọn, không đổi góc nhìn. |
| Kính lúp khi đã chọn đồ | Mở thẻ hình + mô tả + gợi ý riêng. Đóng thẻ về đúng góc nhìn và giữ lựa chọn. |
| Chạm vật trong cảnh, chưa cầm đồ | Mở cận cảnh nếu cần khám xét; đọc giấy hoặc chạy hành động đơn giản tương ứng. |
| Chạm một vật nhặt lộ sẵn | Một chạm bắt đầu hoạt cảnh nhặt vào túi tại chỗ; không bắt kéo vào hình túi. |
| Chạm một vật chứa | Mở/nâng vật chứa tại chỗ, lộ đồ bên trong; đồ bên trong cần được chạm để nhặt. |
| Cầm đúng đồ, chạm đích ở cảnh rộng | Hoạt cảnh chạy ở cảnh rộng; không tự đẩy sang màn khác chỉ để biểu diễn. |
| Cầm đúng đồ, chạm đích ở cận cảnh | Hoạt cảnh chạy ở cận cảnh đó; cùng instance góc nhìn và HUD. |
| Cầm sai đồ | Một lời nhận xét ngắn, không mở popup, không mất đồ và không tự đưa đáp án. |
| Chạm khoảng trống | Không kích hoạt vật; chạm lần đầu có thể chỉ đóng lời nhận xét ngắn. |
| Chạm trong khi hoạt cảnh chạy | Không khởi động thêm hành động, không tua nhanh và không nhận thưởng lặp. |
| Mở lại vật đã hoàn thành | Hiện trạng thái cuối, không phát lại thưởng. |

**Phân biệt:** xoay bánh mã số, gõ chuông, chọn thứ tự, đổi mảnh thư là giải đố; lau, tra chìa, mở nắp, rót gạo là hành động tự chạy. Không biến mọi đồ vật thành minigame cử chỉ.

## 4. Hệ thống góc nhìn

- Có một khu chơi bền vững, không tạo một màn toàn trang mới mỗi lần dùng đồ.
- Góc nhìn có ID và cha. Quay lại rút đúng một cấp; không nhảy thẳng về phòng khi đang ở chi tiết lồng nhau.
- Cận cảnh giữ chất liệu nền, vị trí bộ phận và quan hệ không gian. Một ổ khóa có thể phóng lớn; không đặt hình khóa nhỏ lơ lửng giữa một trang đen dài.
- Thanh túi và vị trí HUD giữ ổn định giữa cảnh rộng và cận cảnh. Không nhân đôi thanh túi trong một popup.
- Giữ tỉ lệ hình. Không kéo giãn tranh vuông thành dọc; không crop mất vật bắt buộc. Nếu cần hình dọc/cận cảnh có độ phân giải tốt hơn thì phải làm tài sản phù hợp.
- Camera, hình vẽ, vùng chạm và đầu công cụ dùng một phép biến đổi tọa độ chung. Vùng đen/letterbox không được bắt chạm vật.
- Mặc định không hiện chấm, tên vật hay khung đánh dấu. Điều hướng bàn phím là chế độ chủ động riêng; không để khung focus sót lại khi chuyển sang cảm ứng.

### Chuỗi mẫu bắt buộc ở phòng số 10

`room → room.bed → nhấc gối → chạm chìa lộ ra → chọn chìa → room.drawer → chạm ổ → tự mở → chạm khăn → room.mirror → chọn khăn → tự lau → đọc ngày → room.tin.lock → tự nhập mã → chạm diêm → chọn diêm → thắp đèn → room.chest.lock → giải thứ tự → lấy tay nắm → lắp và mở cửa`.

Nhấc gối chỉ đặt cờ `pillow_lifted`; chưa đặt `taken_pillow`, chưa thêm chìa. Khi thực sự nhặt chìa mới sử dụng logic thưởng cũ của `pillow`. Save cũ đã có `taken_pillow=true` luôn được coi là đã nhặt, không tạo lại chìa.

## 5. HUD và túi đồ

- Thiết kế theo chiều rộng logic 720; bố cục dùng container/anchor, không đặt tọa độ màn hình vật lý.
- Túi mặc định hiện **5 ô**, kể cả khi trống. Nếu có hơn 5 món dùng phân trang có nút trái/phải; đổi trang không tự chọn đồ. Khi chọn đồ bằng bàn phím, tự đưa trang chứa món đó vào tầm nhìn.
- Ô đồ chỉ có hình; tên món đang chọn hiện ở dải nhỏ phía trên. Tên đầy đủ vẫn có tooltip/nhãn truy cập để hỗ trợ bàn phím.
- Nút kính lúp nằm cố định cạnh tên đồ; vô hiệu khi không chọn món. Một nguồn lựa chọn duy nhất: `CaseState.selected`.
- HUD dùng vùng chạm tối thiểu 96×96 đơn vị logic ở bề rộng 720; hình glyph có thể nhỏ hơn. Kiểm tra lại khả năng chạm thực tế trên TECNO, không suy từ kích thước icon.
- Cài đặt, gợi ý và quay lại là các điều khiển sát mép khu chơi. Sổ tay/bản đồ có thể nằm trong menu phụ, tránh hàng nút lớn chiếm đáy cảnh.
- Tên chương/phòng được giới thiệu ngắn khi vào, có thể xem lại trong menu; bỏ dãy thống kê thường trực dưới cảnh. Lỗi lưu phải còn thông báo nhìn thấy được.

## 6. Lời thoại, giấy tờ và gợi ý

- `story`: lời thoại cốt truyện theo trang, có tên người nói; chạm lần đầu hiện hết chữ, lần tiếp mới qua trang. Không để một chạm xuyên từ lời thoại xuống vật phía sau.
- `remark`: câu ngắn khi thử sai hoặc quan sát, tối đa hai dòng trên cỡ chữ thường; tự ẩn sau 2,5 giây, không đổi góc nhìn.
- `document`: ảnh giấy/nội dung cần đọc nằm trong lớp đọc riêng; đóng về chính góc nhìn trước, sổ tay giữ bản đầy đủ.
- `item`: thẻ quan sát có hình, mô tả, ba mức gợi ý đang có. Không tự mở mức 2/3. Đồ hết công dụng phải nói rõ.
- Panel dùng chung ngôn ngữ chất liệu, nhưng cận cảnh không bị bọc trong cùng panel với cài đặt.
- Font thân Be Vietnam Pro; font tiêu đề Patrick Hand chỉ dùng cho tiêu đề ngắn. Tôn trọng cỡ chữ 24/28/32, cuộn phần nội dung dài, không cuộn mất nút đóng.

## 7. Thứ tự lớp và xử lý Back

Lớp: nền cảnh → vật nền → đạo cụ → hoạt cảnh → HUD → dải thoại → lớp giấy/gợi ý/cài đặt. Một lớp chặn nhập phải chặn thật, không để sự kiện xuống lớp dưới.

Back/Esc xử lý một việc theo thứ tự: đóng panel trên cùng → kết thúc trang thoại hiện tại → hủy hoạt cảnh chưa hoàn tất → về góc nhìn cha → bỏ đồ đang cầm → tạm dừng. Giữ chống sự kiện Back kép của Android đang có; một cử chỉ chỉ chuyển một trạng thái.

Trong hoạt cảnh: không mở bản đồ, đổi phòng, đổi món hoặc mở panel phụ. Back được phép hủy và giữ nguyên dữ liệu trước hành động. Khi ứng dụng xuống nền, hủy hành động chưa commit, ngừng âm lặp; khi quay lại ở đúng góc nhìn trước đó, không tự trao thưởng.

## 8. Giao dịch trạng thái

`CaseState.inspect()` hiện có tác dụng phụ: nhặt đồ, ghi bằng chứng, thêm manh mối và lưu. Vì vậy **không gọi nó để “xem trước” trước khi hoạt cảnh chạy**.

Luồng mới: chuẩn bị hành động thuần đọc → kiểm tra điều kiện → khóa đầu vào → phát hoạt cảnh → kiểm tra lại điều kiện → áp kết quả đúng một lần → lưu → cập nhật hình và lời nhận xét. Mỗi hành động đang chờ có token; callback cũ hoặc callback lặp không được thay đổi state.

- Kết quả cuối và lần lưu đi cùng nhau; không tiêu thụ đồ ở giữa hoạt cảnh.
- Thử sai, mở cận cảnh, chọn đồ, đổi trang túi không làm thay đổi inventory/flags/evidence/solved.
- Trạng thái góc nhìn, popup, hoạt cảnh, mã đang nhập và đồ đang chọn là tạm thời, không thêm vào save.
- Mất tiến trình giữa hoạt cảnh: tải lại trạng thái trước hành động. Mất tiến trình sau commit: tải lại trạng thái sau hành động, không thưởng lần hai.
- Giữ logic lựa chọn ba kết cục, nhánh bằng chứng tùy chọn và quay lại trước lựa chọn cuối.

### Đồ lộ ra sau mở khóa và chuyển save 1.2

Tám nguồn thưởng `room/drawer`, `room/tin`, `room/chest`, `hall/bells`, `hall/knot`, `shrine/meal`, `kitchen/radio`, `archive/cabinet` đổi sang **hoàn thành → lộ đồ → chạm nhặt**. Mở/giải đúng chỉ lưu cờ hoàn thành; chạm đồ mới thêm inventory và đặt `reward_taken_<room_id>_<object_id>=true`. `take` của API hành động phải hỗ trợ chính object nguồn thưởng, không cần đổi ID cũ.

Riêng `kitchen/tap` là biến đổi nguyên tử `bowl → water` sau hoạt cảnh hứng; không bắt nhặt lại bát nước từ một vị trí mơ hồ. Đồ nhặt trực tiếp giữ `taken_<id>` hiện có.

Save mới có cờ boolean `contextual_rewards_v1=true`. Khi tải save cũ chưa có cờ này, nguồn thưởng nào đã hoàn thành theo cờ/`solved` cũ được đánh dấu đã nhận thưởng, kể cả vật đã tiêu thụ nên không còn trong túi. Sau đó đặt marker trên bản state trong bộ nhớ và lưu cùng lần lưu hợp lệ tiếp theo. Không đoán “chưa nhận” chỉ vì inventory không có món đó. Marker và cờ mới vẫn là boolean trong schema 1.

## 9. Mỹ thuật và hoạt cảnh

- Bảng màu: mực xanh tối `#0D191E`, giấy ngà `#E5DAC3`, đồng cũ `#BDA47C`, chỉ đỏ trầm `#A85348`. Màu chọn cần rõ nhưng không phát quang xanh neon giống ảnh mẫu.
- Đạo cụ dùng chung mẫu ở cảnh, túi và cận cảnh; giữ tỉ lệ, hướng sáng, độ cũ và bóng tiếp xúc. Hình trong cảnh không được trông như sticker.
- Các mốc tiếp xúc cần kiểm tra: răng chìa–ổ, trục–lỗ tay nắm, khăn–mặt kính, đầu diêm–bấc, lưỡi kéo–chỉ, đầu tua vít–ốc, miệng vòi–bát, hai đầu cầu chì–ngàm.
- Sai lệch điểm tiếp xúc không quá 6 đơn vị logic trong ảnh nghiệm thu ở bề rộng 720; kiểm cả sau resize và ở hai mức zoom.
- Thời lượng mục tiêu: nhặt đồ 0,45–0,8 giây; tra chìa/mở nắp/lắp đồ 0,9–1,5 giây; lau/hứng/rót 1,5–2,4 giây; cảnh mở ảnh mặt dây 2–3 giây. Đây là thông số thiết kế của game mình, không phải thời gian đã đo ở Paper Bride.
- Giảm chuyển động: thay quỹ đạo lớn bằng chuyển mờ 0,3–0,6 giây; giữ đủ thời gian đọc kết quả. Không flash mạnh, không rung liên tục.
- Dùng Imagegen cho tranh gốc hoặc chỉnh ảnh khi cần. Không dùng mã vẽ hình đơn giản thay cho bộ phận phải có hình rõ trong bản cuối.

## 10. Âm thanh

Giữ nhạc và bus hiện tại. Cue phát đúng mốc tiếp xúc/hoàn tất, không phát lại cùng một tiếng ở callback kết quả. Tiếng nước chỉ chạy khi dòng nước hiện; hủy, đóng view hoặc xuống nền phải dừng ngay. Tắt âm và điều chỉnh âm lượng có hiệu lực khi đang chạy hoạt cảnh. Không thay đổi âm lượng hệ thống.

## 11. Cổng chất lượng

1. **G1 — phòng đầu:** đi trọn chuỗi ở mục 4 bằng cảm ứng; không còn màn bàn thao tác; ảnh/vùng chạm/đồ trong túi khớp nhau.
2. **G2 — toàn chiến dịch:** tất cả 6 địa điểm, 7 câu đố, 14 vật phẩm và 3 kết cục chạy qua UI mới.
3. **G3 — dữ liệu và thiết bị:** save 1.2 đọc được; hủy/đổi nền không thưởng sớm; kiểm trên TECNO và các kích thước kiểm thử hiện có.
4. **G4 — phát hành:** build, cài cập nhật, kiểm log, hash và gói phát hành; tài liệu/Git đánh dấu đúng phần đã xong.

Kế hoạch thực hiện, tệp và các ca kiểm tra: [kế hoạch triển khai](superpowers/plans/2026-12-25-contextual-gameplay-ui.md).
