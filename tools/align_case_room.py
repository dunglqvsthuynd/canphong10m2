"""Author normalized interaction regions for the painted v2 room, without editing art."""
from pathlib import Path
import json
import re

path = Path(__file__).resolve().parents[1] / "scripts/mystery/case_data.gd"
text = path.read_text(encoding="utf-8")
front, marker, back = text.partition('\t"hall": {')
rectangles = {
    "pillow": [0.07, 0.56, 0.22, 0.11],
    "photo": [0.05, 0.25, 0.13, 0.16],
    "mirror": [0.25, 0.145, 0.18, 0.27],
    "drawer": [0.435, 0.51, 0.18, 0.065],
    "tin": [0.35, 0.425, 0.12, 0.075],
    "lamp": [0.61, 0.30, 0.07, 0.195],
    "chest": [0.315, 0.61, 0.29, 0.22],
    "exit": [0.75, 0.115, 0.235, 0.61],
}
lines = []
for line in front.splitlines(keepends=True):
    match = re.search(r'"id": "([a-z_]+)"', line)
    if match and match[1] in rectangles:
        line = re.sub(r'"rect": \[[^]]+\]', '"rect": ' + json.dumps(rectangles[match[1]]), line, count=1)
    lines.append(line)
content = "".join(lines) + marker + back
content = content.replace('"id": "rice", "name": "Hũ gạo"', '"id": "rice", "name": "Gói gạo"')
content = content.replace('Trong hũ còn một gói gạo trắng, để riêng khỏi phần đã mốc.', 'Gói gạo trắng được để riêng trong góc bếp, cách xa phần đồ ăn đã mốc.')
content = content.replace('"rect": [0.06, 0.62, 0.22, 0.13]', '"rect": [0.06, 0.53, 0.15, 0.12]')
content = content.replace('"id": "meal", "name": "Mâm cơm", "rect": [0.40, 0.76, 0.20, 0.14]', '"id": "meal", "name": "Mâm cơm", "rect": [0.12, 0.52, 0.72, 0.30]')
path.write_text(content, encoding="utf-8")
