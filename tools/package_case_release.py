"""Verify and package the two already-exported campaign builds."""
from pathlib import Path
import hashlib
import json
import wave
import zipfile
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "export"
EXE = OUT / "Nguoi-o-lai-1.2.0.exe"
APK = OUT / "can-phong-10m2-nguoi-o-lai-1.2.0.apk"

def main():
    assert EXE.read_bytes()[:2] == b"MZ", "Invalid Windows executable"
    with zipfile.ZipFile(APK) as apk:
        assert apk.testzip() is None, "APK CRC failure"
        names = apk.namelist()
        assert "lib/arm64-v8a/libgodot_android.so" in names
        assert "lib/x86_64/libgodot_android.so" in names
        assert any("THIRD-PARTY-NOTICES.txt" in n for n in names)
        assert not any("mystery/source/" in n or n.endswith(".dat") for n in names)
    for name, silent in [("audio-mix.wav", False), ("audio-muted.wav", True)]:
        with wave.open(str(OUT / "mystery-review" / name)) as w:
            data = np.frombuffer(w.readframes(w.getnframes()), dtype="<i2")
        assert len(data) > 0 and not np.any(np.abs(data.astype(np.int32)) >= 32767), "Clipped or empty audio capture"
        assert bool(np.max(np.abs(data.astype(np.int32))) == 0) == silent, "Audio mute verification failed"
    readme = OUT / "CHOI-GAME.txt"
    readme.write_text(
        "CĂN PHÒNG 10m² — NGƯỜI Ở LẠI\nPhiên bản 1.2.0\n\n"
        "Mở Nguoi-o-lai-1.2.0.exe để chơi trên Windows.\n"
        "Không cần cài thêm Godot.\n\n"
        "Quan sát tranh, chạm đồ vật để xem gần và chọn nhặt đồ vào túi.\n"
        "Chạm hình trong túi để xem chi tiết, gợi ý riêng và chọn sử dụng. Túi cuộn ngang.\n"
        "Cách dùng đồ: bài tập ngắn. Địa điểm: di chuyển. Sổ tay: manh mối.\n"
        "Chọn đồ phù hợp rồi chạm đích. Hoạt cảnh tự chạy, không cần kéo/lau bằng tay.\n"
        "Trong Cài đặt có âm lượng, cỡ chữ và giảm chuyển động.\n\n"
        "Game tự lưu. Không giới hạn lượt và không mất đồ khi thử sai.\n"
        "5 chương · 6 địa điểm · 7 câu đố · 3 kết cục.\n"
        "Có thể quay lại trước lựa chọn cuối để tìm kết cục khác.\n\n"
        "Cảm ơn bạn đã ở lại tới bình minh.\n", encoding="utf-8-sig")
    archive_path = OUT / "Nguoi-o-lai-1.2.0-Windows.zip"
    with zipfile.ZipFile(archive_path, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as archive:
        for source, name in [(EXE, EXE.name), (readme, readme.name), (ROOT / "THIRD-PARTY-NOTICES.txt", "THIRD-PARTY-NOTICES.txt"), (ROOT / "assets/fonts/BeVietnamPro-OFL.txt", "FONT-LICENSE.txt")]:
            archive.write(source, "Nguoi-o-lai/" + name)
    with zipfile.ZipFile(archive_path) as archive:
        assert archive.testzip() is None
    manifest = {}
    for path in [EXE, APK, archive_path]:
        manifest[path.name] = {"bytes": path.stat().st_size, "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
    (OUT / "nguoi-o-lai-release.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print(json.dumps({"builds_verified": len(manifest), "apk_abis": ["arm64-v8a", "x86_64"], "audio": "no clipping; mute is silent"}))

if __name__ == "__main__":
    main()
