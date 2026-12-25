# Tài sản sản xuất cho Người ở lại

Các hình và âm thanh sau được tạo riêng cho bản làm lại. Công cụ tạo hình là **Imagegen tích hợp**; nhạc và strip tiếng động được tạo bằng **Sound**. Không lấy nhạc, hình, câu đố hoặc nhân vật từ Áo Cưới Giấy.

## Hình ảnh

- `assets/environment/nguoi-o-lai-atlas.png`: một atlas 3 × 2, gồm phòng trọ, hành lang, bếp, gian thờ, kho và sân thượng.
- `assets/environment/nguoi-o-lai-props-clean.png`: sprite atlas 5 × 4 nền alpha, gồm 20 đạo cụ/nhân vật. Cắt vùng trực tiếp khi vẽ, không sửa ảnh gốc.
- `assets/environment/nguoi-o-lai-props.png`: bản atlas trước bước làm sạch nền, lưu để đối chiếu; được loại khỏi build.
- `scripts/mystery/case_icons.gd` và `icon.svg`: bộ icon vector và biểu tượng ứng dụng được viết riêng.

### Prompt nền

> A single production game environment background atlas, six panels in a perfectly regular 3-column by 2-row grid, no gutters or borders. Each panel square. Original Vietnamese folk horror point-and-click game, abandoned Hanoi rental house during a rainy night. Hand-painted detailed watercolor and gouache, etched linework, worn plaster, deep teal-blue shadows, restrained warm sepia highlights and tiny vermilion accents. Clear readable midtones. No text, UI, figures or gore. Straight-on slightly elevated camera. Top left: tiny shabby rental bedroom, green plaster, barred moonlit window, bed lower left, desk lower right. Top middle: narrow damp boarding-house corridor, railings, lanterns, doors to the right. Top right: communal kitchen, antique tiles, ceramic bowls, sink to right. Bottom left: remembrance room with empty wooden offering table, red drapes, candlelight. Bottom middle: dusty record storage room, shelves and papers, worktable at bottom. Bottom right: wet rooftop before dawn, low parapet, misty skyline, crescent moon and red string. Leave space for separately overlaid interactive props. Coherent muted palette and cinematic light throughout.

### Prompt đạo cụ

> One production sprite atlas in a regular 5-column by 4-row grid. Isolated props, full silhouettes, consistent front or slightly elevated view, transparent margins, no labels or grid. Detailed hand-painted gouache with etched contours, aged wood, oxidized brass, ivory paper, cool teal shadows and amber highlights. Order, left to right, top to bottom: framed factory-worker photograph; cloudy ornate mirror; wooden locked drawer; vintage red combination biscuit tin; antique oil lamp; wooden trunk with four symbol tiles; weathered wooden door; four bronze bells; tangled vermilion thread with a brass key; electrical fuse box; sewing scissors; ivory ceramic bowl; old faucet on a tiled backplate; earthenware rice jar; teal transistor radio; pinned aged notice; open record book; torn letter in four pieces; red-handled screwdriver; full-length back view of an adult Vietnamese woman in old blue factory-worker clothes, long straight black hair, arms down, no face visible, no bridal costume or gore.

### Prompt chỉnh alpha

> Remove the entire white/light-gray background completely to alpha zero, including spaces between props. Preserve the exact same twenty props, five-column four-row grid, ordering, silhouettes, details, proportions and centers. No white matte, halo or translucent backdrop. Preserve ivory colors inside the bowl, papers and photograph; remove only the surrounding background.

### Hình bổ sung bản 1.1

- `assets/environment/nguoi-o-lai-room-v2.png`: tranh phòng trọ vuông 1254 px, tạo riêng bằng Imagegen. Giường, ảnh, gương, ngăn kéo, hộp, đèn, rương và cửa được vẽ cùng phối cảnh và ánh sáng. Cận cảnh cắt trực tiếp từ tranh này.
- `assets/environment/nguoi-o-lai-items.png`: atlas alpha 4 × 4, 1254 px, tạo riêng bằng Imagegen; gồm 14 vật phẩm, ổ khóa và túi. Vùng cắt được khai báo trong `case_items.gd`; giữ tỉ lệ khi vẽ, dùng chung cho cảnh, túi và thao tác.
- Định hướng prompt: tranh gouache kinh dị dân gian Việt nguyên bản; tường xanh rêu cũ, gỗ mòn, đồng xỉn, ánh trăng lạnh, điểm sáng ấm tiết chế; không chữ, marker hoặc giao diện. Atlas yêu cầu nền trong suốt, vật trọn dáng và cùng chất liệu. Không dùng tài sản của game tham chiếu.
## Âm thanh

- Tiếng hứng nước dùng bản thu có sẵn `assets/audio/td/rot.wav`, lặp khi giữ vòi và dừng khi thả/hủy.
- `assets/audio/mystery/night.ogg`: bản loop 57 giây từ take nhạc 60 giây, nối chồng equal-power 3 giây; giữ dải động và khoảng trống cho tiếng động.
- `tap`, `unlock`, `bell`, `knock`, `match`: cắt từ take Sound, fade mép và cân gain riêng.
- `page`, `pickup`, `travel`, `error`: cân lại từ foley sẵn có của dự án.
- Mưa: tài sản `assets/audio/mua.wav` của dự án.
- Bản gốc được lưu ở thư mục `assets/audio/mystery/source/`, không đưa vào build.
- `tools/prepare_case_audio.py` chỉ chỉnh, cắt và phối các bản thu có sẵn; không sáng tác hoặc tổng hợp nhạc.

### Prompt nhạc

> Original instrumental soundtrack for an intimate Vietnamese folk-horror mystery in a rain-soaked boarding house at 2 AM. Exceptionally restrained and cinematic, 58 BPM, spacious soft felt-piano single notes, distant breathy bamboo-flute textures, sparse muted plucked monochord harmonics and deep warm bowed drone. Melancholy human longing beneath subtle unease. No recognizable existing tune, vocals, speech, percussion hits or jump scares. Quiet sustained air texture at beginning and end for looping. Clear high-fidelity stereo, ample headroom, no distortion or harsh high frequencies. Develop quietly over sixty seconds, sparse enough for reading dialogue.

### Prompt tiếng động

> Clean high-fidelity isolated foley strip, eighteen seconds, for a tactile folk-horror puzzle game. No music, voice or background bed. Distinct cues separated by silence: small wooden UI tap; delicate old-paper page turn; brass key sliding into a lock and gentle unlocking click; tiny warm bronze bell; distant low wooden double knock; brief dry puzzle-error rattle; match strike and a small wick catching. Soft natural decay, centered close sounds with a broader image only for bell and knock. Subtle, precise, warm, suitable for headphones, no loud impacts or harsh transients.

Một số cue giấy/lỗi trong take mới không đủ tín hiệu, nên dùng foley đã có của dự án cho các chức năng đó. Mọi file xuất đều giữ headroom. Xem báo cáo đo tại `assets/audio/mystery/mix-report.json` và báo cáo kiểm tra bản phối trong `docs/REMAKE-VALIDATION.md`.

Phông chữ Be Vietnam Pro thuộc SIL Open Font License; bản giấy phép ở `assets/fonts/BeVietnamPro-OFL.txt`. Godot Engine được dùng theo giấy phép MIT.
