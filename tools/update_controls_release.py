from pathlib import Path

root = Path(__file__).resolve().parents[1]
for relative in ["project.godot", "export_presets.cfg", "tools/package_case_release.py", "README.md"]:
    path = root / relative
    text = path.read_text(encoding="utf-8-sig").replace("1.0.0", "1.1.0")
    if relative == "export_presets.cfg": text = text.replace("version/code=17", "version/code=18")
    path.write_text(text, encoding="utf-8")

path = root / "scripts/mystery/case_game.gd"
text = path.read_text(encoding="utf-8")
text = text.replace("Phiên bản 1.0 ·", "Phiên bản 1.1 ·")
text = text.replace("Trong đó có danh sách đồ vật nếu bạn dùng bàn phím.", "Khi cảnh được chọn bằng Tab, dùng mũi tên và Enter để khám xét bằng bàn phím.")
keyboard_help = "\\n\\nMáy tính: nhấn Tab tới cảnh, dùng mũi tên chọn và Enter để xem gần."
while keyboard_help + keyboard_help in text:
    text = text.replace(keyboard_help + keyboard_help, keyboard_help)
if "Máy tính: nhấn Tab tới cảnh" not in text:
    text = text.replace("Không dùng được? Cất đồ để quan sát tiếp, hoặc xin gợi ý riêng của vật phẩm.", "Không dùng được? Cất đồ để quan sát tiếp, hoặc xin gợi ý riêng của vật phẩm." + keyboard_help)
path.write_text(text, encoding="utf-8")

path = root / "tools/package_case_release.py"
text = path.read_text(encoding="utf-8")
text = text.replace("Chạm/nhấp đồ vật để khám xét. Chọn đồ trong túi rồi chạm nơi muốn dùng.", "Quan sát tranh, chạm đồ vật để xem gần và thao tác nhặt đồ vào túi.")
text = text.replace("Chạm lại đồ đang chọn để xem mô tả hoặc cất đi. Túi cuộn ngang.", "Chạm hình trong túi để xem chi tiết, gợi ý riêng và chọn sử dụng. Túi cuộn ngang.")
text = text.replace("Địa điểm: đi lại và danh sách đồ vật. Sổ tay: manh mối. Gợi ý: ba mức.", "Cách dùng đồ: bài tập ngắn. Địa điểm: di chuyển. Sổ tay: manh mối.")
text = text.replace("Tab chuyển nút; Enter chọn; Esc đóng bảng hoặc tạm dừng.", "Làm theo hướng dẫn để kéo, xoay, lau, cắt, rót. Hủy thao tác không mất đồ.")
path.write_text(text, encoding="utf-8")
