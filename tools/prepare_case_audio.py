"""Edit the generated Sound recordings and existing project foley for the campaign.

No music is synthesized here. Originals and continuation files remain in source/.
"""
from pathlib import Path
import json
import subprocess
import wave
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "assets/audio/mystery"
SOURCE = DEST / "source"

def read(path):
    with wave.open(str(path), "rb") as w:
        assert w.getsampwidth() == 2
        return np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").reshape(-1, w.getnchannels()).astype(np.float64) / 32768, w.getframerate()

def write(name, audio, rate, target_peak=-8, fade=0.012):
    peak = max(np.max(np.abs(audio)), 1e-9)
    audio = audio * 10 ** (target_peak / 20) / peak
    n = min(int(rate * fade), len(audio) // 4)
    if n:
        audio[:n] *= np.linspace(0, 1, n)[:, None]
        audio[-n:] *= np.linspace(1, 0, n)[:, None]
    with wave.open(str(DEST / (name + ".wav")), "wb") as w:
        w.setnchannels(audio.shape[1])
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(np.rint(np.clip(audio, -1, 1) * 32767).astype("<i2").tobytes())
    return {"seconds": round(len(audio) / rate, 3), "peak_db": round(20 * np.log10(max(np.abs(audio).max(), 1e-9)), 2), "rms_db": round(20 * np.log10(max(np.sqrt(np.mean(audio ** 2)), 1e-9)), 2)}

def main():
    report = {}
    music, rate = read(SOURCE / "music-60s-5da30e1b18d8.wav")
    # A three-second equal-power overlap removes the recorded end/start discontinuity.
    overlap = int(rate * 3)
    theta = np.linspace(0, np.pi / 2, overlap)[:, None]
    seam = music[-overlap:] * np.cos(theta) + music[:overlap] * np.sin(theta)
    music = np.concatenate([music[overlap:-overlap], seam])
    # Preserve the original dynamic range; the in-game music bus controls its level.
    report["night"] = write("night", music, rate, -7, 0)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(DEST / "night.wav"), "-c:a", "libvorbis", "-q:a", "6", str(DEST / "night.ogg")], check=True)
    effects, rate = read(SOURCE / "music-18s-6ff00db77ae1.wav")
    for name, start, end, peak in [("tap", 0.0, 0.7, -14), ("unlock", 4.5, 5.8, -9), ("bell", 7.1, 9.6, -12), ("knock", 10.4, 11.9, -13), ("match", 15.3, 16.8, -12)]:
        report[name] = write(name, effects[int(start * rate):int(end * rate)].copy(), rate, peak)
    for name, original, peak in [("page", "giay", -17), ("pickup", "dat", -16), ("travel", "buoc_0", -18), ("error", "but_lan", -20)]:
        data, rate = read(ROOT / ("assets/audio/td/" + original + ".wav"))
        report[name] = write(name, data, rate, peak)
    (DEST / "mix-report.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps(report, indent=2))

if __name__ == "__main__":
    main()
