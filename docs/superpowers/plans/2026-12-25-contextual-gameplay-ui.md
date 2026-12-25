# Contextual Gameplay UI Implementation Plan — Người ở lại 1.3

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:executing-plans` to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Thực hiện tuần tự, cập nhật checkpoint sau mỗi task; không tự mở công việc song song khi chưa cần thiết.

**Goal:** Thay luồng màn thao tác rời của 1.2 bằng chọn vật phẩm một chạm, cận cảnh có ngữ cảnh và hoạt cảnh chạy ngay tại vị trí đang chơi; đưa toàn chiến dịch qua luồng mới mà giữ được save cũ.

**Architecture:** Giữ `CaseState` làm nguồn tiến độ duy nhất, thêm API chuẩn bị hành động thuần đọc và áp kết quả sau hoạt cảnh. Giữ một khu chơi/HUD bền vững; camera và vùng chạm của `CaseArt` dùng cùng phép biến đổi, view stack chỉ quản lý góc nhìn tạm thời. Tách thanh túi, dải thoại, thẻ vật phẩm và UI giải đố khỏi `case_game.gd`; `CaseInteraction` trở thành lớp hoạt cảnh phủ khu chơi, không tạo màn mới.

**Tech Stack:** Godot 4.8, GDScript, Compatibility renderer, UI tạo bằng code theo cấu trúc dự án hiện tại; không thêm framework/dependency runtime.

**Spec:** [UI-INTERACTION-SPEC.md](../../UI-INTERACTION-SPEC.md). Đọc thêm [ghi chép chơi thực tế](../../PAPER-BRIDE-REFERENCE.md) và [bộ ảnh TECNO](../../screenshots/paper-bride-3/README.md). Những quyết định trong đặc tả là thiết kế cho game mình, không phải tuyên bố đã reverse được toàn bộ Paper Bride.

**Baseline:** `6aebb9a`, 1.2.0/code 19. **Trạng thái kế hoạch:** chưa bắt đầu sửa gameplay theo kế hoạch này. Chỉ tài liệu và ảnh tham chiếu được thêm trong commit kế hoạch.

## Global Constraints

- Godot 4.8; GDScript; Android và Windows; Compatibility renderer.
- 5 chương, 6 địa điểm, 7 câu đố, 14 vật phẩm, 3 kết cục hiện có.
- Package `com.canphong.muoimetvuong`; save `nguoi-o-lai-v1.json`; phiên bản dữ liệu `1`; giữ các ID tiến độ đang có.
- Không gỡ game hoặc xóa save; chỉ cài/thử trên TECNO LH7n.
- Không chấm chỉ sẵn đồ, không kéo/lau thủ công, không màn bàn thao tác riêng cho hành động dùng đồ.
- Bản đồ, cỡ chữ 24/28/32, giảm chuyển động, tắt âm và điều hướng bàn phím vẫn hoạt động.
- XAPK và tài nguyên giải nén ở `reference/` không vào Git/build. Ảnh chọn để nghiên cứu ở `docs/screenshots/` được vào Git nhưng không vào APK/EXE.
- Không cần chơi hết game tham chiếu. Ưu tiên áp dụng các quan sát đã đủ bằng chứng.
- Không phát hành một phòng mới kèm các phòng sau còn dùng luồng cũ dưới nhãn bản hoàn thiện.

## Review Focus

| Điều kiện dễ lọt | Kỳ vọng và task chịu trách nhiệm |
| --- | --- |
| Back kép của Android đúng lúc nhận đồ | Một lần hủy hoặc một lần hoàn tất; không mở pause ngoài ý muốn, không nhận hai lần — T1, T5, T11. |
| Save 1.2 đã dùng chìa nhưng chưa lau gương | Hiện đúng ngăn kéo mở/khăn trong túi; không làm lại chìa; không bắt chơi từ đầu — T6, T11. |
| Resize hoặc cỡ chữ lớn khi đang zoom | Đầu công cụ và vùng chạm vẫn khớp hình; nút quay lại và túi không ra ngoài màn — T2, T3, T5. |
| Mất focus/xuống nền giữa dòng nước | Dừng tiếng nước, không commit sớm; resume có thể thử lại — T5, T10. |
| Vật mảnh hoặc bị vật khác che | Chạm đúng phần nhìn thấy; khoảng trong suốt không giành thao tác của vật sau — T2, T8. |

## 1. Bản đồ tệp và trách nhiệm

| Tệp | Thay đổi |
| --- | --- |
| `scripts/mystery/case_state.gd` | API chuẩn bị/áp hành động, kiểm điều kiện, save tương thích. |
| `scripts/mystery/case_game.gd` | Điều phối nhập, view stack, token hành động, kết quả; bỏ việc dựng lại cả màn khi dùng đồ. |
| `scripts/mystery/case_art.gd` | Camera, chuyển đổi tọa độ, vẽ/pick cùng dữ liệu, trạng thái vật trước/sau hành động. |
| `scripts/mystery/case_view_data.gd` — mới | Khai báo view, cha, crop/camera, target, anchor, lối đi; tham chiếu ID trong `CaseData`. |
| `scripts/mystery/case_view_stack.gd` — mới | Stack góc nhìn và Back, không chứa tiến độ hay bản sao inventory. |
| `scripts/mystery/case_inventory_bar.gd` — mới | Năm ô ảnh, phân trang, chọn/bỏ chọn, kính lúp, keyboard focus. |
| `scripts/mystery/case_dialogue.gd` — mới | Lời thoại theo trang và nhận xét ngắn; chặn xuyên chạm. |
| `scripts/mystery/case_object_card.gd` — mới | Thẻ quan sát/gợi ý, dùng `CaseSheetFrame`, không làm màn chọn đồ bắt buộc. |
| `scripts/mystery/case_interaction.gd` | Đổi thành renderer/timeline hoạt cảnh trên view hiện hành. |
| `scripts/mystery/case_puzzle_view.gd` — mới | Widget giải đố gắn vào vật đích, không quyết định thưởng. |
| `scripts/mystery/case_data.gd`, `case_items.gd` | Giữ nội dung/đáp án; sửa lời hướng dẫn và mô tả cho đúng hành vi mới. |
| `scripts/mystery/case_audio.gd` | Cue theo timeline, dừng loop và cập nhật gain khi đang phát. |
| `assets/environment/contextual/` — mới khi cần | Tranh/cận cảnh nguyên bản đúng ngữ cảnh, không ảnh của game tham chiếu. |
| `tests/mystery_actions.gd`, `.tscn` — mới | Hành động thuần đọc, commit/cancel/duplicate và tương thích save. |
| `tests/mystery_views.gd`, `.tscn` — mới | Camera, view stack, hit testing, tính đầy đủ dữ liệu target. |
| `tests/mystery_ui_contracts.gd`, `.tscn` — mới | Các ca UI nhỏ theo nhóm `inventory`, `dialogue`, `animation`, `puzzles`, `lifecycle`. |
| `tests/mystery_logic.gd`, `mystery_geometry.gd`, `mystery_ui.gd`, `mystery_audio.gd` | Giữ các mục tiêu hồi quy; chuyển cách kích hoạt sang giao diện mới khi cần. |
| `docs/1.3-VALIDATION.md` — mới | Báo cáo thật sau khi chạy; không điền PASS trước. |

Không tách lại toàn bộ menu cũ, hệ thống sinh hoạt cũ hoặc các module không liên quan chỉ để chỉnh kiến trúc.

## 2. Hợp đồng giữa các thành phần

### 2.1. Tiến độ và giao dịch hành động

Thêm vào `CaseState`:

```gdscript
func preview_action(kind: String, object_id: String, item_id: String = "", answer: String = "") -> Dictionary
func apply_action(prepared: Dictionary) -> Dictionary
```

`kind` thuộc `reveal`, `take`, `use`, `read`, `solve`. Kết quả chuẩn bị có: `allowed: bool`, `kind`, `room_id`, `object_id`, `item_id`, `answer`, `animation_id`, `reason`, `precondition: Dictionary`. Nếu không được phép, có `reason` ngắn và không có hiệu ứng.

`precondition` là bản chụp các điều kiện tiến độ liên quan, không bao gồm `elapsed`, trạng thái chuột hoặc góc nhìn. `apply_action()` kiểm lại phòng, ID, đồ đang có, cờ và điều kiện câu đố; không tin một Dictionary tùy ý chỉ vì có `allowed=true`. Kết quả thành công giữ các trường đang dùng như `text`, `destination`, `new_chapter`; kết quả không còn hợp lệ là `kind="rejected"`.

Trong `case_game.gd`, một `_pending_action: Dictionary` và `_action_token: int` quản lý callback. Token tăng khi bắt đầu/hủy; callback chỉ commit khi token vẫn hiện hành. Xóa pending trước khi phát kết quả sang UI để chống callback lặp. Không lưu token/pending vào save.

`inspect()` cũ không được gọi để preview. Giữ tạm các entry point cũ trong quá trình chuyển, rồi bỏ nhánh UI dùng chúng ở T9; không để hai đường cùng trao thưởng.

**Chính sách thưởng:** thêm `CaseData.REWARD_DELIVERY` cho tám nguồn trong đặc tả, giá trị `"reveal_then_take"`; `kitchen/tap` dùng `"transform"`. State không đọc chính sách từ module trình bày. Với nguồn reveal, `apply_action(use/solve)` chỉ đặt flag/solved, còn `preview_action("take", object_id)` nhận diện phần thưởng từ object hoặc puzzle liên kết và kiểm `reward_taken_<room_id>_<object_id>`. Đây là thay đổi hành vi có chủ đích, phải có test save cũ.

**Chuyển save:** marker boolean `contextual_rewards_v1`. Save mới đặt true. Save 1.2 thiếu marker: nguồn thưởng đã hoàn thành được coi là đã nhận, bất kể món còn trong túi hay đã dùng; đặt các cờ claimed tương ứng trong bộ nhớ rồi marker true. Save sau đó vẫn dùng schema 1. Không ghi file chỉ để preview/mở view.

### 2.2. Góc nhìn và tọa độ

```gdscript
# CaseViewStack
func reset(room_id: String) -> void
func push(view_id: String) -> bool
func pop() -> String
func current_id() -> String
func depth() -> int

# CaseViewData
static func view(view_id: String) -> Dictionary
static func target(view_id: String, target_id: String) -> Dictionary

# CaseArt
func set_view(view_id: String) -> void
func world_to_local(world_uv: Vector2) -> Vector2
func local_to_world(local_point: Vector2) -> Vector2
func content_rect() -> Rect2
```

View có `room_id`, `parent_id`, `source_rect` theo UV thế giới và danh sách target. Target có `object_id` logic, `operation`, vùng hình/polygon, `layer`, `anchor`, điều kiện hiện và trạng thái cuối. Target bên trong gối có thể là ID trình bày riêng nhưng phải ánh xạ về object `pillow` của tiến độ.

`CaseArt` làm chủ phép biến đổi. UI, pick và animation không tự tính các công thức tâm màn hình khác nhau. `object_rect()`/`visible_rect()` trả vùng đã biến đổi theo camera hiện tại; hit-test đi ngược qua chính phép biến đổi đó.

### 2.3. Widget và hoạt cảnh

```gdscript
# CaseInventoryBar
signal item_pressed(id: String)
signal inspect_requested(id: String)
func present(items: Array, selected_id: String) -> void
func set_busy(value: bool) -> void

# CaseDialogue
signal finished
func show_lines(lines: Array[Dictionary], blocking: bool = true) -> void
func show_remark(text: String, seconds: float = 2.5) -> void
func advance() -> void

# CaseObjectCard
signal closed
signal hint_requested(item_id: String, level: int)
func present(item_id: String, hint_level: int = -1) -> void

# CaseInteraction (giữ tên class để chuyển từng bước)
signal completed(action_token: int)
signal cancelled(action_token: int)
signal cue_requested(id: String)
signal flow_changed(enabled: bool)
func bind_view(art: CaseArt) -> void
func play(prepared: Dictionary, action_token: int, reduce_motion: bool) -> void
func cancel() -> void

# CasePuzzleView
signal answer_changed(puzzle_id: String, answer: String)
func open(puzzle_id: String, art: CaseArt) -> void
func reset_input() -> void
func close() -> void
```

Chỉ coordinator gọi `CaseState.apply_action()`. Renderer, túi đồ và puzzle widget không thêm đồ, đặt cờ hay ghi save.

## 3. Luồng trạng thái và ưu tiên nhập

Các trạng thái trình bày: `EXPLORE`, `CLOSEUP`, `ANIMATING`, `PUZZLE`, `DIALOGUE`, `PANEL`. `CaseState.selected` là lựa chọn tạm duy nhất, không thêm một bản sao vào view stack.

| Trạng thái | Cho phép | Chặn |
| --- | --- | --- |
| EXPLORE/CLOSEUP | Chọn đồ, kính lúp, chạm target, đi qua lối đã mở | Target không còn hiện/đồ đã nhặt. |
| ANIMATING | Back hủy; thay đổi âm lượng qua setting hệ thống có sẵn | Dùng đồ tiếp, thay view/phòng, mở panel mới. |
| PUZZLE | Điều khiển puzzle, Back; HUD còn hiện | Một tap vào bánh số không đồng thời dùng món đang chọn lên vật sau. |
| DIALOGUE chặn | Hiện hết chữ/qua trang, Back theo đặc tả | Chạm xuyên vào cảnh/túi. |
| PANEL | Điều khiển panel, đóng, cuộn | Cảnh và HUD phía sau. |

Khi nhận `NOTIFICATION_APPLICATION_PAUSED`, hủy action chưa commit, ngừng loop, lưu state đã commit. Không dùng “thời gian trôi khi app nghỉ” để hoàn tất action ở nền.

## 4. Các task triển khai

### T0 — Khóa baseline và bộ kiểm chứng an toàn

**Files:** `TIEN-DO.md`; tạo `docs/1.3-VALIDATION.md`; các harness mới chỉ tạo khi task sử dụng.

**Depends:** không. **Produces:** baseline có thể chạy lại, fixture tách khỏi save thật.

- [ ] Chạy logic, geometry và một lượt UI 1.2 trước khi sửa; ghi commit, command và kết quả vào báo cáo. Số hiện có là 258 logic/46 geometry, không coi các số đó là bằng chứng của bản mới.
- [ ] Đặt mọi test tạo game vào `user://qa-1.3-<pid>-<case>.json` và collection tương ứng; cleanup chỉ các tệp test biết chính xác tên.
- [ ] Thêm các fixture save từ dữ liệu tổng hợp bằng `CaseState`, không sao chép save người chơi: mới bắt đầu; đã nhặt chìa; drawer mở; đã mở hall; đủ lễ; trước kết thúc.
- [ ] Xác nhận `git ls-files reference export .godot` rỗng; ảnh mẫu chỉ nằm dưới `docs/screenshots/` và preset vẫn loại `docs/*`.
- [ ] Commit: `test: establish isolated contextual UI baseline`.

**Gate:** chạy baseline thành công, test không chạm save thật. Nếu baseline đang lỗi, ghi lỗi cụ thể và sửa trong phạm vi liên quan trước khi thay UI.

### T1 — Tách chuẩn bị hành động khỏi áp kết quả

**Modify:** `case_state.gd`; **Create/Test:** `tests/mystery_actions.gd`, `tests/mystery_actions.tscn`.

**Consumes:** ID/điều kiện từ `CaseData`. **Produces:** `preview_action()`/`apply_action()` theo mục 2.1.

- [ ] Viết test `preview_is_read_only`: so sánh sâu `to_dict()` trước/sau preview `take`, `use`, `read`, `solve`; cả preview hợp lệ và sai đều không ghi file hoặc phát `changed`.
- [ ] Chạy `godot_console --headless --path . res://tests/mystery_actions.tscn`; xác nhận test đỏ vì API mới chưa có hoặc mutation chưa tách.
- [ ] Chuyển các nhánh thưởng/tiêu thụ/ghi bằng chứng thành thao tác state có kiểm tra điều kiện. Một action hợp lệ gọi lưu/`changed` một lần, không vừa gọi `inspect()` vừa gọi `use_item()` để nhận hai kết quả.
- [ ] Thêm kiểm tra `apply_revalidates`, `duplicate_apply_is_noop`, `wrong_item_keeps_inventory`, `read_records_once`, `solve_keeps_existing_ending_rules`. Dictionary giả hoặc prepared từ phòng trước phải bị từ chối.
- [ ] Thêm `reveal pillow`: cờ `pillow_lifted=true`, chưa có chìa; `take pillow` sau reveal mới cho chìa và `taken_pillow`. Giữ trường hợp save cũ đã taken.
- [ ] Thêm ca `unlock_reveals_without_granting`, `revealed_reward_can_be_taken_once`, `legacy_consumed_reward_does_not_respawn`, `water_transform_is_atomic`; triển khai chính sách thưởng và marker đúng mục 2.1. Một nguồn đã claimed không mở lại target nhặt.
- [ ] Chạy lại action tests và logic tests; sửa test điều khiển cũ khi cần nhưng giữ các kỳ vọng nhiệm vụ/kết cục. Không bỏ assertion khó để lấy số PASS.
- [ ] Commit: `refactor: separate action preview from committed progress`.

**Gate:** preview không tác dụng phụ; áp cùng kết quả hai lần không nhân đôi đồ/notes/save effects.

### T2 — View stack, camera và hình học dùng chung

**Create:** `case_view_stack.gd`, `case_view_data.gd`, `tests/mystery_views.gd`, `.tscn`. **Modify:** `case_art.gd`.

**Produces:** API view/camera ở mục 2.2; trước hết khai báo `room`, `room.bed`, `room.drawer`, `room.drawer.lock`, `room.mirror`, `room.tin.lock`, `room.lamp`, `room.chest.lock`, `room.door`.

- [ ] Viết ca đỏ: `nested_back_pops_one_level`, `invalid_parent_rejected`, `camera_round_trip`, `letterbox_is_not_a_target`, `alpha_margin_does_not_steal_tap`.
- [ ] Chạy `godot_console --headless --path . res://tests/mystery_views.tscn`; ghi lỗi trước sửa.
- [ ] Khai báo camera/view không sao chép toàn bộ logic `CaseData`. Crop thế giới và target trong view là dữ liệu trình bày; ID logic tiếp tục lấy từ `CaseData`.
- [ ] Đưa vẽ, pick, vùng focus và anchor qua cùng transform; clip theo `content_rect`. Pick theo phần đang nhìn thấy và thứ tự lớp; kiểm phần opaque trước, chỉ dùng sai số hỗ trợ chạm tối đa 12 đơn vị logic khi không có hit rõ.
- [ ] Test các điểm chạm chuẩn được đối chiếu bằng mắt trên ảnh, không chỉ lấy lại tâm từ chính `object_rect()` để tự chứng minh hàm đúng. Thử đầu gối, khóa ngăn kéo, thân đèn, khoảng trống và vùng vật che nhau.
- [ ] Kiểm round-trip sai số dưới 0,5 đơn vị logic ở hai camera và ba kích thước; taken/hidden target không còn được keyboard chọn.
- [ ] Commit: `feat: add contextual views with shared draw and hit transforms`.

**Gate:** Back đúng từng cấp; không méo tranh; không tap nhầm từ vùng đen hoặc margin sprite.

### T3 — Khu chơi bền vững và túi đồ năm ô

**Create:** `case_inventory_bar.gd`, `tests/mystery_ui_contracts.gd`, `.tscn`. **Modify:** `case_game.gd` (`_build_game`, `_refresh`, `_select_item`, `_hold_item`, `_put_away`).

**Consumes:** `CaseState.selected`, view stack. **Produces:** HUD và `CaseInventoryBar` mục 2.3.

- [ ] Thêm nhóm test `inventory`: first tap chọn mà không tạo `modal`; tap lại bỏ; đổi đồ không đổi view; kính lúp phát đúng ID; empty bag vẫn có 5 ô; 6/11 món phân trang đúng.
- [ ] Chạy `godot_console --path . --resolution 450x800 res://tests/mystery_ui_contracts.tscn -- inventory`; xác nhận khác biệt với luồng 1.2.
- [ ] Dựng một lần các lớp art/action/HUD/dialogue/modal; refresh cập nhật dữ liệu widget, không tháo và tạo lại toàn màn mỗi lần `changed`.
- [ ] Bỏ caption thường trực dưới mọi icon và dòng thống kê thường trực. Hiện tên đồ chọn + kính lúp. Giữ lối truy cập sổ tay, bản đồ, cách chơi, cài đặt và cảnh báo lưu lỗi.
- [ ] Đặt vùng chạm HUD tối thiểu 96×96 logic, giữ 5 ô cân nhau; Enter/Space hoạt động, đổi trang bằng nút có focus; không bắt người dùng phải cuộn ngang chính xác vào một icon.
- [ ] Chạy nhóm test ở 450×800 và 360×640, cỡ chữ 32; kiểm mất focus và chọn món cuối trang rồi quay lại trang trước.
- [ ] Commit: `feat: add persistent inventory with direct item selection`.

**Gate:** quy trình chọn→dùng không có bước mở thẻ bắt buộc; một thanh túi dùng chung cho wide/closeup.

### T4 — Dải lời thoại, thẻ quan sát và panel theo vai trò

**Create:** `case_dialogue.gd`, `case_object_card.gd`. **Modify:** `case_game.gd` (`_object_detail`, `_item_hint`, `_sheet`, `_handle_back`), `case_sheet_frame.gd` khi cần. **Test:** nhóm `dialogue` trong UI contracts.

- [ ] Viết ca đỏ: câu thử sai không tạo màn mới; tap hoàn tất chữ không đồng thời chọn vật sau; đóng item card giữ view/lựa chọn; cấp gợi ý tăng chỉ khi chủ động yêu cầu.
- [ ] Chạy nhóm `dialogue` với cỡ chữ 24 và 32, xác nhận các lỗi layout/hành vi của bản cũ trước khi thay.
- [ ] Dựng dải thoại trên phần thấp của cảnh, tên người nói riêng, chữ hiện dần; `show_remark` 2,5 giây không dùng hàng nút hành động. Giảm chuyển động hiện chữ ngay.
- [ ] Thẻ vật phẩm có hình/mô tả/gợi ý và nút đóng cố định; panel theo nội dung, không kéo một trang khung rỗng tới hết màn. Nội dung dài cuộn bên trong, không đẩy nút đóng ra ngoài.
- [ ] Giữ giấy tờ/bằng chứng ở lớp đọc, ghi sổ một lần khi thật sự đọc; không trao bằng chứng chỉ vì mở một thumbnail.
- [ ] Chạy test chặn xuyên tap và vòng focus Tab/Shift+Tab; xem lại ảnh lời thoại, thẻ và giấy cạnh ảnh mẫu bằng mắt.
- [ ] Commit: `feat: separate dialogue remarks and item reading panels`.

**Gate:** phản hồi ngắn không gián đoạn thành popup; gợi ý vẫn tự chọn; không cắt chữ trên TECNO.

### T5 — Hoạt cảnh tại chỗ và coordinator có token

**Modify:** `case_interaction.gd`, `case_game.gd` (`_inspect`, `_launch_interaction`, `_apply_inspection`, `_close_sheet`, `_notification`), `case_audio.gd`. **Test:** nhóm `animation`, `mystery_actions`, `mystery_geometry`.

- [ ] Viết ca đỏ: chọn khăn và tap gương giữ nguyên view/HUD instance; animation layer là con khu chơi; không gọi `_detail_layout()`; trước frame cuối chưa có reward; callback hai lần chỉ commit một lần.
- [ ] Thêm ca cancel trước bắt đầu, giữa timeline, sát frame cuối; callback cũ sau cancel không được tác động một action mới.
- [ ] Đổi `CaseInteraction` sang API mục 2.3. Timeline lấy vị trí từ target/anchor trong `CaseArt`, không dùng các tâm giả như `size * Vector2(0.70, 0.53)` làm vị trí tương tác cho mọi món.
- [ ] Coordinator chuẩn bị action → lưu token → khóa input → phát animation → áp kết quả. `_close_sheet()` không tự phá hủy một hoạt cảnh không thuộc panel; đường hủy phải rõ và được test.
- [ ] Chạy các mode phòng đầu: lift/collect, key, wipe, ignite, handle; kiểm đầu công cụ đúng vị trí ở cả wide và closeup. Resize giữa animation phải tính lại transform, không dùng tọa độ global đã cache.
- [ ] Dừng cue loop trên mọi đường cancel/xuống nền/đổi view; cue mở khóa/diêm phát ở đúng mốc, không lặp khi show kết quả.
- [ ] Chạy các lệnh đầy đủ trong mục 7 cho nhóm `animation`, `mystery_actions.tscn`, `mystery_geometry.tscn`; chụp đầu/tiếp xúc/cuối, commit `feat: run item actions in the active scene view`.

**Gate:** không có màn thao tác rời trong chuỗi phòng đầu; dữ liệu chưa commit không bị thay đổi bởi animation.

### T6 — Hoàn thiện mỹ thuật và chuỗi phòng đầu (chuẩn bị G1)

**Modify:** `case_view_data.gd`, `case_art.gd`, `case_data.gd`, `case_items.gd`; tài sản mới trong `assets/environment/contextual/`; cập nhật `docs/REMAKE-ASSETS.md`. **Test:** UI contracts và `tests/mystery_ui.gd` phần phòng đầu.

- [ ] Lập manifest ảnh cần làm: cảnh phòng dọc nếu cần; giường/gối và vùng giấu chìa; mặt ngăn kéo mở/đóng; ổ cửa; mặt khóa rương/hộp; các trạng thái gương/đèn. Tận dụng crop gốc đủ nét, không phóng một lỗ khóa vài chục pixel lên toàn màn.
- [ ] Tạo/chỉnh minh họa bằng Imagegen từ tranh nguyên bản của dự án; yêu cầu cùng phối cảnh, ánh sáng và chất liệu. Mỗi ảnh có nguồn/prompt trong tài liệu, không lấy hình từ Paper Bride.
- [ ] Tách bộ phận cần di chuyển khỏi ảnh tĩnh hoặc chuẩn bị trạng thái trước/sau; không để gối cũ vẫn in dưới gối đang bay, chìa đã nhặt còn hiện, hoặc nắp mở mà thân vẫn vẽ nguyên khóa đóng.
- [ ] Điền và kiểm anchor theo ảnh cuối; ghi các điểm kiểm độc lập trong fixture QA. Sai lệch tiếp xúc tối đa 6 logic ở width 720; không hiện overlay debug trong bản thường.
- [ ] Dùng save mới đi toàn chuỗi mục 4 đặc tả bằng cảm ứng; dùng save “drawer mở” để đi tiếp; dùng save đã nhặt chìa để xác nhận không sinh lại chìa.
- [ ] Kiểm thử cảm giác thực: người mới vào nhận ra đồ đã chọn, biết quay lại, phân biệt vật chỉ để đọc và vật cần dùng. Không cần chữ hướng dẫn kéo, không có popup thừa sau mỗi động tác.
- [ ] Chụp bộ ảnh phòng đầu và ghi kết quả thực; chưa đóng G1 nếu khóa hộp/rương còn dùng UI cũ. Commit: `feat: complete first-room contextual art and item actions`.

**Gate:** mỹ thuật, hoạt cảnh và nhận đồ phòng đầu đã đạt; kiểm trọn chuỗi G1 sau T7 để bao gồm khóa hộp/rương mới.

### T7 — Câu đố gắn với vật thể, không bảng nhập chung

**Create:** `case_puzzle_view.gd`. **Modify:** `case_game.gd` (`_puzzle`, `_check_puzzle`, fragment handlers), `case_view_data.gd`. **Test:** nhóm `puzzles`; logic cũ về đáp án/kết cục vẫn giữ.

- [ ] Viết ca đỏ cho từng loại: mã số nhận bàn phím; chạm khu vực thật của chuông; đổi hai mảnh thư; sai không trao đồ; Back thoát không đặt `solved`.
- [ ] Dựng đúng 7 widget theo ma trận mục 5. Đáp án vẫn chỉ từ `CaseData.PUZZLES`; không rải bản sao đáp án vào renderer/test helper.
- [ ] Mã số dùng bánh số trên hình khóa, tap tăng và bàn phím nhập trực tiếp; số thử ban đầu là 0. Đợi input ổn định 250 ms rồi kiểm, không phát lỗi liên tục khi người chơi còn xoay.
- [ ] Chuỗi 3/4 bước kiểm khi đủ số bước; sai chỉ xóa chuỗi nhập, không xóa đồ/lễ vật. Thư sai giữ vị trí mảnh để người chơi sửa tiếp.
- [ ] `answer_changed` đi qua preview/apply; đúng mới mở khóa và nhận đồ. Inventory/HUD không bị tạo lại; target đố chặn tap xuống đồ phía sau.
- [ ] Chạy toàn bộ nhóm puzzle và keyboard; thử nhập đúng trước khi đủ điều kiện cốt truyện phải bị chặn. Chạy lượt UI tới hết phòng đầu bằng widget thật.
- [ ] Commit: `feat: place puzzle controls on their illustrated objects`.

**Gate G1:** đủ 7 widget có UI theo vật; chơi phòng đầu từ đầu tới mở hành lang bằng cảm ứng, không dev shortcut hoặc hướng dẫn miệng bên ngoài. Hai khóa hộp/rương phải dùng widget mới trước khi nhân rộng.

### T8 — Mở rộng sang năm địa điểm còn lại và lối đi

**Modify:** `case_view_data.gd`, `case_art.gd`, `case_interaction.gd`, `case_data.gd`, `case_items.gd`, `_travel`/`_map` trong `case_game.gd`; ảnh contextual khi cần. **Test:** view coverage + UI contracts + full UI.

- [ ] Viết kiểm tra coverage tất cả 33 object ID hiện có đều có tuyến khám xét/tác động hợp lệ; mọi vật bắt buộc có thể tới bằng chuột/cảm ứng/bàn phím.
- [ ] Từng phòng làm đủ một chuỗi trong ma trận mục 6 rồi mới sang phòng tiếp: hall → kitchen → shrine → archive → roof. Mỗi phòng phải có ảnh rộng, cận cảnh cần thiết, hit target, trạng thái sau và lối quay về.
- [ ] Bổ sung timeline cut/fill/place-water/pour-rice/driver/fuse/locket. Đặt nguyên bát nước lên mâm, không đổ nước vào một chiếc bát thứ hai.
- [ ] Thêm mũi tên/lối đi theo bối cảnh, chỉ hiện với tuyến đi hợp lệ; mở cửa không đồng nghĩa tự teleport. Bản đồ vẫn truy cập được để tránh backtracking mệt mỏi.
- [ ] Cắt chỉ làm lộ chìa, mở radio làm lộ cầu chì; phải chạm nhận đồ đã lộ. Không cộng thưởng ngay lúc chỉ mới mở một lớp nhìn. Giữ tương thích các cờ thưởng cũ.
- [ ] Kiểm phần bị che, đồ mảnh, đồ đã lấy, lối đi khóa và quay lại sau khi lên sân thượng lấy bằng chứng còn thiếu. Mỗi thay đổi art phải cập nhật hit data cùng commit.
- [ ] Chạy full UI từng khi hoàn tất phòng mới nếu nó thay tiến trình; commit từng phòng với trạng thái trong `TIEN-DO.md`, không chờ gom cả năm phòng mới đánh dấu.

**Gate:** mọi tuyến bắt buộc và bằng chứng tùy chọn đi được; không có phòng rơi lại luồng màn thao tác 1.2.

### T9 — Tích hợp toàn bộ UI và bỏ đường cũ

**Modify:** `case_game.gd`, `case_interaction.gd`, `case_state.gd`, `tests/mystery_ui.gd`, `tests/mystery_logic.gd`, README và lời giải. **Consumes:** T1–T8.

- [ ] Tìm toàn bộ call site `_detail_layout`, `_launch_interaction`, `state.inspect`, `alternate_step`, hướng dẫn kéo/lau/vuốt; phân loại đường còn cần đọc giấy và đường gameplay cũ cần bỏ.
- [ ] Bỏ màn riêng cho dùng đồ và các cờ trạng thái UI trùng nguồn. Xóa callback không còn được dùng sau khi các call site đã chuyển, không xóa các tính năng story/ending còn cần.
- [ ] Đổi tutorial: một bước chọn đồ, một bước chạm đích, một bước xem kính lúp; tập không làm thay đổi save thật. Không hiện tutorial dài ở mọi lần Continue.
- [ ] Cập nhật mục tiêu, mô tả, gợi ý và hướng dẫn để nói cùng một cách dùng; mỗi món hết công dụng có thông báo đúng state.
- [ ] Full UI dùng sự kiện input và các nút hiển thị, không gọi thẳng `state.solve`, nút dev hoặc callback kết quả để vượt phần khó.
- [ ] Đi ba kết cục, quay lại checkpoint cuối và gom đủ bằng chứng; giữ kiểm tra focus/Back/tràn bố cục cũ. Ghi rõ assertion nào được thay vì hành vi đổi và giữ kỳ vọng tiến độ tương đương.
- [ ] Commit: `refactor: retire standalone interaction screens after campaign migration`.

**Gate G2:** toàn chiến dịch chỉ còn một mô hình tương tác nhất quán; ba kết cục đi qua UI.

### T10 — Âm thanh, chuyển động, lifecycle và hiệu năng

**Modify:** `case_audio.gd`, `case_interaction.gd`, `case_dialogue.gd`, xử lý pause/resume trong `case_game.gd`. **Test:** nhóm `lifecycle`, `mystery_audio.tscn`, capture trên TECNO.

- [ ] Thêm ca xuống nền tại 10%/50%/90% của nhặt đồ, tra chìa và hứng nước; resume không tự thưởng, không treo input, không còn tiếng nước.
- [ ] Chỉnh cue theo mốc: diêm bắt lửa, chìa mở, chỉ đứt, đồ vào túi; một cue/mốc, không phát thêm cùng cue ở hàm hiển thị kết quả.
- [ ] Chỉnh `reading`/duck nhạc theo dialogue/panel, không dựa duy nhất vào `modal != null`. Chuyển view không làm nhạc restart.
- [ ] Test mute ngay khi nước đang chảy, music-only/effects-only, giảm chuyển động và text lớn; ưu tiên tái dùng audio gốc đang có. Nếu cần nhạc mới, dùng Sound theo workflow dự án.
- [ ] Đo bằng Godot profiler và quan sát thiết bị: 10 lần vào/ra cùng closeup không tăng node/player/tween tồn đọng; không đọc GPU Image/get_image mỗi frame để pick; tải/cached texture theo view.
- [ ] Mục tiêu: 60 fps ở cảnh tĩnh, không có lần đứng hình >100 ms do nạp đồng bộ trong lượt lặp đã warm cache; nếu TECNO không đạt, ghi số đo và sửa nguyên nhân trước khi kết luận. Không coi profiler desktop là bằng chứng hiệu năng điện thoại.
- [ ] Commit: `fix: stabilize contextual action audio lifecycle and performance`.

**Gate:** không loop âm treo, không action treo, không leak tăng theo số lần mở view; báo cáo hiệu năng thực.

### T11 — Save cũ, thiết bị thật và phát hành

**Modify:** các test hồi quy, `export_presets.cfg`, `project.godot`, `tools/package_case_release.py`, tài liệu bản phát hành. **Create:** cập nhật thực `docs/1.3-VALIDATION.md`.

- [ ] Chạy fixture save 1.2 ở sáu mốc của T0; kiểm notes, inventory, evidence, unlocked, solved và kết cục. Load luôn reset chọn đồ/view/pending nhưng giữ tiến độ.
- [ ] Riêng fixture đã mở drawer và đã tiêu thụ cloth, đã dùng kitchen_key, hoặc đã lấy mặt dây: marker chuyển đổi không tạo lại đồ. Fixture bản mới đã mở drawer nhưng chưa chạm khăn: reload phải còn khăn lộ để nhặt.
- [ ] Thử frame sát commit + Back kép, file lưu lỗi, bản dự phòng, đóng app rồi tải lại; không sửa schema hoặc ID nếu không có lý do đã ghi trong tài liệu.
- [ ] Chạy các lệnh mục 7 và xem ảnh thực, không chỉ đọc exit code. Xác nhận chữ, hit target, thứ tự lớp, trạng thái trước/sau cho từng loại action.
- [ ] Sau khi G1–G3 đạt, đặt bản `1.3.0`, Android code `20`, Windows version `1.3.0.0`; cập nhật mọi link/script cùng commit, không đổi bằng thay chuỗi mù làm hỏng version bốn phần.
- [ ] Xuất Windows/APK và kiểm gói; không chứa `reference/`, `docs/screenshots/`, save thật, file gốc của model âm thanh hoặc tệp bí mật. Giữ notice/font license.
- [ ] Xác nhận serial là TECNO, chụp hash save trước và ngay sau `adb install -r` trước khi mở game; hai nội dung giống nhau. Mở Continue và chơi kiểm tra phần liên quan mà không tự làm hộ tiến độ của người dùng.
- [ ] Ghi version/code, kết quả test, ảnh, log, hash, hạn chế còn lại; commit và push `main` theo ủy quyền. Dùng tag `v1.3.0` sau khi bản đã cài/kiểm đạt.

**Gate G3/G4:** update không mất save, không runtime error trong luồng thử, build/hash kiểm thành công, Git phản ánh đúng bản phát hành.

## 5. Ma trận bảy câu đố

Đây là thiết kế sẽ triển khai, không phải mô tả đầy đủ cơ chế Paper Bride chưa chơi tới.

| ID | UI và input | Điều kiện/kết quả phải giữ |
| --- | --- | --- |
| `tin` | Bốn bánh số gắn nắp hộp; keyboard nhập số vào bánh đang focus | Manh mối ngày trên gương; giữ đáp án gốc và nhận diêm. |
| `chest` | Bốn ô biểu tượng trên khóa rương, đổi từng ô và đọc trái→phải | Cần đèn sáng; đúng thứ tự gốc mới mở, lộ tay nắm. |
| `bells` | Chạm bốn hình chuông trong cận cảnh; cue có cao độ khác | Chuỗi từ bảng chim; đủ bốn tiếng mới xét, sai xóa chuỗi nhập. |
| `meal` | Chạm nước/gạo/lửa trên mâm, không dùng bảng ba nút tách cảnh | Phải đủ lễ vật; thứ tự đúng lộ chìa kho; sai không mất lễ. |
| `cabinet` | Bốn bánh năm sinh trên khóa tủ, khác art hộp thiếc | Cần suy luận từ sổ; đúng mới mở, lộ mặt dây. |
| `letter` | Bốn mảnh trên nền giấy; chạm hai mảnh để đổi chỗ | Kiểm sau khi đổi, sai giữ bố cục đang thử; đúng ghi thư/bằng chứng một lần. |
| `release` | Ba dấu/hành động ở nút chỉ và đèn trong cùng cảnh nghi thức | Cần đã trao mặt dây; thứ tự đúng mở lựa chọn kết cục; không tự chọn kết thúc. |

## 6. Ma trận phòng, vật và hoạt cảnh

Mỗi dòng phải có dữ liệu view, target đang nhìn thấy, trạng thái sau và ca input thử. Các ID dưới đây là ID hiện có, không đổi để tiện nối save.

| Phòng | Object ID | Tuyến cần làm |
| --- | --- | --- |
| `room` | `pillow` | Giường → nhấc gối → chìa lộ → chạm nhặt; phân biệt reveal/take. |
| `room` | `photo`, `mirror` | Đọc ảnh/ghi bằng chứng; gương tự lau và giữ ngày sau khi quay lại. |
| `room` | `drawer`, `tin` | Chìa vào khóa → ngăn mở → khăn lộ; mã hộp → diêm lộ. |
| `room` | `lamp`, `chest`, `exit` | Lửa đúng bấc; hình khắc hiện; rương mở; tay nắm vào trục; cửa thành lối đi. |
| `hall` | `notice`, `bells` | Bảng chim là hình để đọc; chuông là target riêng; chìa bếp được nhận đúng một lần. |
| `hall` | `kitchen_door`, `shrine_door` | Khóa/cửa/lối đi trước và sau; quay về hall giữ đúng trạng thái. |
| `hall` | `knot`, `panel` | Cắt chỉ lộ chìa; lắp cầu chì vào khe, sáng điện, mở tuyến roof. |
| `kitchen` | `scissors`, `bowl`, `rice` | Đồ nằm trên bề mặt, chạm nhặt; biến mất và không còn hit/keyboard target sau khi lấy. |
| `kitchen` | `tap` | Đặt bát dưới đúng đầu vòi, nước/mức nước tự chạy, kết quả đổi bowl→water. |
| `kitchen` | `radio` | Góc nhìn nắp sau có ốc, vặn/mở, cầu chì lộ; không vặn vào núm chỉnh sóng ở mặt trước. |
| `shrine` | `meal_note`, `water_place`, `rice_place`, `fire_place` | Đọc lời dặn; đặt nguyên bát; đổ gạo ra đĩa; châm đúng bấc nến; giữ nguyên các phần đã đặt. |
| `shrine` | `meal`, `archive_door` | Giải thứ tự trên mâm; chìa mở kho, lối đi không giành tap của lễ vật. |
| `archive` | `year`, `ledger`, `letter` | Sổ/biên bản/thư đọc được; evidence tùy chọn không khóa theo chương. |
| `archive` | `driver`, `cabinet` | Nhặt tua vít; khóa năm sinh và đồ lộ trong tủ, không tự nhận chỉ vì mở thumbnail. |
| `roof` | `memorial` | Mặt dây mở ảnh trước Mai, đủ thời gian nhìn; một kết quả pendant. |
| `roof` | `release`, `dawn` | Nghi thức và lựa chọn cuối; ba nhánh kết cục, rewind và quay đi lấy thêm bằng chứng. |

**Save đã thưởng đồ theo 1.2:** hiện trạng thái “đã lấy”; không đòi người chơi tìm lại một món không còn trong cảnh. Với đồ vừa lộ nhưng chưa nhặt trong bản mới, dùng cờ boolean bổ sung có tên riêng, vẫn nằm trong `flags` schema 1; kiểm load vắng cờ theo mặc định false.

## 7. Lệnh kiểm chứng

Tạo harness có `extends Node` và `.tscn` cho test cần autoload `Settings`/`Music`. Không chạy script đó trực tiếp bằng `--script SceneTree` rồi nhầm lỗi thiếu autoload thành lỗi gameplay.

```powershell
godot_console --headless --path . --script tests/mystery_logic.gd
godot_console --headless --path . res://tests/mystery_actions.tscn
godot_console --headless --path . res://tests/mystery_views.tscn
godot_console --headless --path . res://tests/mystery_geometry.tscn
godot_console --path . --resolution 450x800 res://tests/mystery_ui_contracts.tscn -- inventory
godot_console --path . --resolution 450x800 res://tests/mystery_ui_contracts.tscn -- dialogue
godot_console --path . --resolution 450x800 res://tests/mystery_ui_contracts.tscn -- animation
godot_console --path . --resolution 450x800 res://tests/mystery_ui_contracts.tscn -- puzzles
godot_console --path . --resolution 450x800 res://tests/mystery_ui_contracts.tscn -- lifecycle
godot_console --path . --resolution 450x800 res://tests/mystery_ui.tscn -- res://export/ui-1.3/450
godot_console --path . --resolution 360x640 res://tests/mystery_ui.tscn -- res://export/ui-1.3/touch accessible
godot_console --path . --resolution 540x1230 res://tests/mystery_ui.tscn -- res://export/ui-1.3/tall
godot_console --path . res://tests/mystery_audio.tscn
```

Thành công nghĩa là exit 0, báo `0 failures`, không `SCRIPT ERROR`/crash/leak chưa giải thích và ảnh nghiệm thu khớp yêu cầu. Số ảnh mới phụ thuộc các mốc được thêm; không sửa bộ đếm để ép bằng 34/22 của baseline.

### Ảnh nghiệm thu cần có

- Mỗi loại action: trước / điểm tiếp xúc / sau. Nhãn file phải nói rõ room + object + phase.
- HUD túi rỗng, 1 món, 5 món, nhiều trang, món đang chọn và kính lúp.
- Wide → closeup → closeup con → Back về từng cấp.
- Mỗi câu đố: trạng thái đầu, thử sai, giải đúng và đồ lộ.
- Cỡ chữ 32 ở lời thoại dài, thẻ đồ, giấy và cài đặt.
- Lưu lỗi, hủy gần commit, resume giữa action và ba kết cục.
- Một bộ ảnh TECNO thực; không dùng toàn ảnh desktop để ghi đã kiểm điện thoại.

### Xuất và cài (chỉ sau các gate)

```powershell
godot_console --headless --path . --export-release Windows export/Nguoi-o-lai-1.3.0.exe
godot_console --headless --path . --export-debug Android export/can-phong-10m2-nguoi-o-lai-1.3.0.apk
python tools/package_case_release.py
adb devices -l
```

Chọn serial có `ro.product.model` đúng TECNO LH7n trước khi `install -r`. Kết nối Wi-Fi có thể đổi; không hard-code IP cũ hoặc dùng `adb -d` khi đang có nhiều máy. Không in nội dung save thật/credential ra log công khai.

## 8. Nhịp commit, checkpoint và bàn giao

- T0 → T1 → T2 → T3 → T4 → T5 → T6 → T7/G1 → T8 → T9/G2 → T10 → T11/G3/G4.
- Sau mỗi task: ghi đã đổi tệp nào, command đã chạy, kết quả thật, ảnh nào kiểm bằng mắt, lỗi còn lại và việc tiếp theo trong `TIEN-DO.md`.
- Nếu dừng giữa task: ghi tên bước cuối đã xong, trạng thái working tree và test đang đỏ; không đánh dấu cả task hoàn thành.
- Push checkpoint có thể kiểm tra lại vào `main` theo yêu cầu người dùng. Không push save thật, credential, XAPK hoặc toàn thư mục capture thô.
- Khi có hình mới cần bàn giao, chọn ảnh liên quan vào `docs/screenshots/nguoi-o-lai-1.3/`, ghi chú phiên bản/thiết bị; không nhét video/ảnh QA lặp vào source asset.
- Nếu gặp hạn chế thực sự: ghi điều kiện tái hiện và ảnh/log; hoàn thành các phần độc lập đã được phép. Không hỏi lại quyền cho việc sửa/chạy test/cài cập nhật đã được ủy quyền.

## 9. Tự rà kế hoạch trước khi triển khai

- [x] Có đường triển khai cho chọn đồ một chạm, xem đồ riêng, cận cảnh, lời thoại, animation tại chỗ, giải đố và đi lại.
- [x] Có ma trận đủ 33 object, 14 item qua các nhánh, 7 puzzle và 3 ending.
- [x] Có ca không trao thưởng sớm, callback cũ, cancel, Back kép, xuống nền và save cũ.
- [x] Ảnh tham chiếu trong Git có nguồn; XAPK/tài nguyên vẫn ngoài repo/build.
- [x] Các API liên task dùng cùng tên trong mục 2; bước T0–T11 đều có đầu ra và gate kiểm chứng.
- [x] Những gì chưa quan sát ở Paper Bride được ghi là thiết kế của game mình, không dùng làm khẳng định runtime.

**Việc thực hiện đầu tiên:** T0, sau đó T1. Chưa sửa code gameplay trong commit chỉ lập kế hoạch này.
