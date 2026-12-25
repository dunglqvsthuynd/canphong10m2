# Nhân vật và chuyển động tự nhiên hơn

> Đây là ghi chép của bản thử nghiệm trước. Hướng hiện tại đã sửa thành **2D vẽ tay** theo yêu cầu người dùng; xem [CHARACTERS.md](CHARACTERS.md) và [CHARACTER-2D-PROMPT.txt](CHARACTER-2D-PROMPT.txt). Tệp ảnh gần hiện thực bên dưới không còn được dùng hoặc đóng gói vào APK.

## Những điểm sửa sau khi xem lại

Tạo hình trước còn giống hình giấy: mắt và mặt khá giống nhau, cánh tay thiếu khớp, bàn chân không bám theo quãng đường di chuyển. Đã kiểm tra lại ảnh trong game và trên TECNO, sau đó sửa:

- Dùng một atlas tranh nhân vật bán hiện thực, có khuôn mặt, tuổi tác, chất da, tóc và vải riêng cho từng người Việt Nam trong truyện. Ảnh dùng chung trong cảnh truyện và chân dung hội thoại.
- Trong phòng, giữ nhân vật 2D có khớp để thực hiện hoạt động: vai–khuỷu–cổ tay, hông–gối–bàn chân. Tay cầm đồ được giới hạn tầm với; động tác chỉ vào chiều sâu có cẳng tay ngắn theo phối cảnh.
- Bước chân tính theo quãng đường đi, có nhịp đặt chân và nhấc chân; giảm tốc chạy ngang phòng. Dáng đứng, ngồi và cầm sách được xem lại theo ảnh thực tế.
- Cổ nối vào vai; đầu nhỏ hơn; thân áo lấy chất liệu từ atlas; áo phía sau không lộ mặt trước.
- Khung thoại chiếm tối đa 62% chiều cao, nội dung dài cuộn được và có gợi ý cuộn. Nhờ đó cảnh hội thoại vẫn thấy mặt người nói.

Các cảnh truyện dùng hình vẽ 2D có chuyển động nhẹ. Chuyển động thao tác trong phòng dùng khớp; ảnh chân dung giữ biểu cảm trung tính thay vì áp một khuôn mặt cười cho mọi sắc thái.

## Tệp ảnh và phương pháp

Tệp trong dự án: `assets/characters/cast-realistic-v1.png` (1586×992, RGBA, atlas 4 cột × 2 hàng). Tạo bằng công cụ imagegen tích hợp, sau đó sao chép nguyên ảnh vào dự án. Các vùng sprite được chọn khi dựng hình, không cắt sửa tệp gốc.

## Prompt đã dùng

Create ONE production-ready character portrait sprite atlas for a Vietnamese narrative game titled Căn phòng 10 mét vuông. This is a SINGLE ATLAS texture, exactly FOUR equal columns and TWO equal rows, all eight cells the same dimensions, no gutters, transparent canvas, landscape aspect 8:5 (ideally 2048 x 1280). Every character centered strictly inside their own cell with 10% clear margin left/right/top, uniform waist-up framing, complete head and shoulders and torso down to waist, bodies never cross cell boundaries. No borders, backgrounds, lettering, labels, UI, or text. Style: sophisticated semi-realistic hand-painted visual-novel character art, natural Vietnamese facial anatomy, believable adults, subtle brush texture and soft material rendering, warm neutral daylight from upper left, gentle form shadows, natural eyes and lips, distinct face structures and ages, understated candid expressions, no anime, no chibi, no cartoon vector, no plastic doll skin, no exaggerated big heads. Neutral attentive expression appropriate to quiet bittersweet everyday drama, facing camera in a gentle three-quarter stance, hands comfortably together at waist if visible. Distinct characters in exact reading order: top row column1 An female, Vietnamese 23, slender oval face, dark chin-length bob with small brass hair clip, warm ochre open overshirt over ivory T-shirt; column2 An male, Vietnamese 23, lean angular face, short naturally parted black hair, muted slate-blue overshirt over ivory T-shirt; column3 Linh, Vietnamese woman 29, lively intelligent face, round thin bronze glasses, dark hair casually tied high, forest green rolled-sleeve blouse; column4 Mother, Vietnamese woman 54, fuller gentle face, fine smile lines and graying low bun, dusty rose blouse with sparse tiny embroidered flowers, small gold earrings. Bottom row column1 caretaker, Vietnamese man 58, sun-weathered broad face, short salt-and-pepper hair, neat faint moustache, khaki short-sleeve shirt with pen in breast pocket; column2 elderly plant seller, Vietnamese woman 73, slender wrinkled face with kind alert eyes, silver hair, traditional conical straw hat (entire hat fits inside cell), muted lavender floral blouse; column3 Mrs Sau, Vietnamese woman 66, rounder face and warm weathered skin, graying loosely tied hair, muted teal striped blouse with pale linen apron, no hat; column4 Mướp, a realistic brown striped Vietnamese tabby cat sitting upright, pale muzzle and white chest, amber-green eyes, ears alert, complete body and tail, scaled to occupy about 75% cell height. Painting quality must be polished, emotionally grounded and substantially more lifelike than simple drawn shapes. Clean actual alpha transparency around every isolated figure.

## Kiểm tra

Rà giao diện: 224 câu, 32 hoạt động, 16 bảng, 37 kết, 0 lỗi. Kiểm tra động tác nam/nữ, cả ba sắc thái và lượt chơi tuần hai đều qua. Kiểm tra đoạn dài, cuộn, focus và chặn chạm đúp đều qua. Xem lại ảnh từng động tác và ảnh trên TECNO; giữ nguyên luật và dữ liệu lưu.

Ảnh và log nằm trong `export/realism/`.
