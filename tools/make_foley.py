"""Tạo tiếng động cho game bằng tổng hợp (numpy/scipy), không dùng bản thu của ai.
Chạy: python tools/make_foley.py   -> assets/audio/td/*.wav (24 kHz, mono, 16 bit)"""
import os, wave
import numpy as np
from scipy.signal import butter, sosfilt, sosfiltfilt

SR = 24000
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio", "td")
R = np.random.default_rng(10)
S = {}      # tên -> (sóng, độ to đỉnh)


def t(s): return np.arange(int(SR * s)) / SR
def noise(s): return R.standard_normal(int(SR * s))
def band(x, lo, hi, n=2): return sosfilt(butter(n, [lo, min(hi, SR / 2 - 100)], "band", fs=SR, output="sos"), x)
def low(x, f, n=2): return sosfilt(butter(n, f, "low", fs=SR, output="sos"), x)
def high(x, f, n=2): return sosfilt(butter(n, f, "high", fs=SR, output="sos"), x)
def dec(s, tau, att=0.002):
    q = t(s); return np.minimum(q / att, 1) * np.exp(-q / tau)
def tone(f, s, ph=0.0):
    f = np.broadcast_to(f, (int(SR * s),)); return np.sin(2 * np.pi * np.cumsum(f) / SR + ph)
def put(dst, x, at, k=1.0):
    i = int(at * SR); n = min(len(x), len(dst) - i)
    if n > 0: dst[i:i + n] += x[:n] * k
def room(x, wet=0.18, tail=0.25):
    """Tiếng vang của phòng nhỏ lát gạch."""
    out = np.concatenate([x, np.zeros(int(SR * tail))]); dry = out.copy()
    for d, g in [(0.007, .5), (0.013, .42), (0.021, .34), (0.034, .25), (0.052, .17), (0.081, .1), (0.12, .06)]:
        k = int(d * SR); out[k:] += low(dry, 3800)[:-k] * g * wet * 2
    return out
def loop(x, fade=0.35):
    """Nối đuôi vào đầu cho vòng lặp không vấp."""
    n = int(fade * SR); a = np.sqrt(np.linspace(0, 1, n)); y = x[:-n].copy()
    y[:n] = x[:n] * a + x[-n:] * a[::-1]; return y
def env_noise(s, rate, lo=0.3, hi=1.0):
    k = max(2, int(s * rate)); p = R.uniform(lo, hi, k); return np.interp(np.linspace(0, k - 1, int(SR * s)), np.arange(k), p)
def pops(s, per_s, f=(900, 4200), tau=(0.002, 0.008)):
    y = np.zeros(int(SR * s))
    for _ in range(int(s * per_s)):
        d = R.uniform(*tau); L = d * 7
        put(y, tone(R.uniform(*f), L) * dec(L, d, 0.0005), R.uniform(0, s - L), R.uniform(.2, 1) ** 2)
    return y


# --- giao diện
S["cham"] = (room(tone(520, .06) * dec(.06, .012) + .5 * band(noise(.06), 1500, 5000) * dec(.06, .004), .08, .05), .28)
S["chon"] = (room(tone(660, .16) * dec(.16, .035) + .5 * tone(990, .16) * dec(.16, .03), .12, .1), .3)
x = band(noise(.34), 1400, 7500) * env_noise(.34, 60) * np.sin(np.pi * t(.34) / .34) ** 1.6
S["giay"] = (room(x, .1, .1), .34)
y = np.zeros(int(SR * .5))
for k, f in enumerate([523.25, 659.25, 783.99]): put(y, (tone(f, .4) + .25 * tone(f * 2.01, .4)) * dec(.4, .11, .004), k * .07)
S["tot"] = (room(y, .2, .2), .36)
S["truot"] = (room(low(tone(np.linspace(210, 120, int(SR * .2)), .2) * dec(.2, .05) + .3 * noise(.2) * dec(.2, .015), 900), .1, .1), .42)
S["bat"] = (room(tone(880, .1) * dec(.1, .02) + .5 * tone(1320, .1) * dec(.1, .016), .1, .08), .3)
y = np.zeros(int(SR * .62))
for a in (0, .3): put(y, low(np.sign(tone(172, .2)) * .6 + tone(344, .2) * .3, 1100) * np.minimum(1, np.minimum(t(.2), .2 - t(.2)) / .015), a)
S["dien_thoai"] = (room(y, .1, .1), .4)
S["xu"] = (room(sum(tone(f, .4) * dec(.4, d) * g for f, d, g in [(3100, .06, 1), (4870, .05, .6), (6930, .03, .35)]), .15, .1), .2)

# --- bước chân (dép trên gạch), bốn kiểu
for k in range(4):
    f = R.uniform(78, 105); n = .2
    x = tone(np.linspace(f * 1.5, f, int(SR * n)), n) * dec(n, .028) + .55 * band(noise(n), 350, 1700) * dec(n, .014) + .16 * high(noise(n), 2500) * np.roll(dec(n, .02), int(.03 * SR))
    S[f"buoc_{k}"] = (room(x, .16, .15), .34)

# --- bếp
s = 3.4; x = band(noise(s), 2600, 9500) * env_noise(s, 25, .45, 1) + 1.6 * pops(s, 46, (1500, 6500), (.001, .004)) + .2 * band(noise(s), 300, 900)
S["xeo"] = (loop(x), .3)
s = 3.4; y = np.zeros(int(SR * s))
for _ in range(80):
    d = R.uniform(.03, .09); f0 = R.uniform(170, 520); put(y, tone(np.linspace(f0, f0 * R.uniform(1.5, 2.3), int(SR * d)), d) * np.sin(np.pi * t(d) / d) ** 2, R.uniform(0, s - .1), R.uniform(.2, 1))
S["soi"] = (loop(low(y, 1500) + .12 * band(noise(s), 300, 2200) * env_noise(s, 12)), .3)
S["cat_banh"] = (room(band(noise(.2), 700, 4800) * np.sin(np.pi * t(.2) / .2) ** 2 * .5 * env_noise(.2, 90) + np.concatenate([np.zeros(int(.13 * SR)), tone(190, .07) * dec(.07, .014)])[:int(.2 * SR)] * 1.2, .14, .12), .42)
for k in range(3):
    b = R.uniform(1900, 2700)
    S[f"thia_{k}"] = (room(sum(tone(b * m, .35) * dec(.35, d) * g for m, d, g in [(1, .07, 1), (2.32, .045, .55), (3.9, .025, .3)]) + .3 * high(noise(.35), 3000) * dec(.35, .003), .2, .15), .17)
y = np.zeros(int(SR * .7))
for a in (0, .22, .43): put(y, band(noise(.13), 500, 1900) * np.sin(np.pi * t(.13) / .13) ** 2 + .8 * tone(np.linspace(260, 420, int(SR * .13)), .13) * dec(.13, .03), a)
S["uong"] = (room(y, .1, .1), .24)

# --- nước
s = 3.4; y = np.zeros(int(SR * s))
for _ in range(190):
    d = R.uniform(.012, .04); f0 = R.uniform(500, 1900); put(y, tone(np.linspace(f0, f0 * 1.5, int(SR * d)), d) * dec(d, d / 3), R.uniform(0, s - .05), R.uniform(.1, 1) ** 2)
S["rot"] = (loop(y + .22 * band(noise(s), 600, 3800) * env_noise(s, 18, .6, 1)), .28)
S["voi"] = (loop(band(noise(3.4), 500, 6000) * env_noise(3.4, 14, .8, 1) + .4 * y), .26)
S["tam"] = (loop(band(noise(3.4), 900, 8500) * env_noise(3.4, 9, .85, 1) + .5 * band(noise(3.4), 250, 900) + .5 * pops(3.4, 40, (700, 2500))), .24)

# --- đồ đạc
y = np.zeros(int(SR * 1.0))
for a in (0, .21, .5): put(y, low(noise(.22), 1300) * env_noise(.22, 70) * np.sin(np.pi * t(.22) / .22) + .9 * tone(125, .22) * dec(.22, .03), a, R.uniform(.6, 1))
S["thung"] = (room(y, .15, .15), .36)
y = np.zeros(int(SR * 1.1))
for a in (0, .3, .6): put(y, band(noise(.3), 900, 4200) * np.sin(np.pi * t(.3) / .3) ** 2, a)
S["lau"] = (room(y, .1, .1), .2)
S["dat"] = (room(tone(160, .16) * dec(.16, .022) + .5 * band(noise(.16), 500, 2200) * dec(.16, .01), .16, .14), .4)
S["cong_tac"] = (room(band(noise(.06), 1500, 6500) * dec(.06, .004) + .6 * tone(900, .06) * dec(.06, .006), .15, .1), .36)
s = .5; S["den_chop"] = (room((np.sign(tone(100, s)) * .3 + tone(200, s) * .5 + tone(400, s) * .3) * env_noise(s, 40, 0, 1) * dec(s, .18) + band(noise(s), 2500, 7000) * dec(s, .006), .1, .1), .2)
s = .95; f = 330 + 120 * np.sin(2 * np.pi * 1.1 * t(s)) + 30 * env_noise(s, 25, -1, 1); q = np.sin(np.pi * t(s) / s) ** 1.3
S["cua_ket"] = (room(band(np.sign(tone(f, s)) * env_noise(s, 55, .1, 1), 500, 3200) * q, .2, .2), .17)
S["cua_dong"] = (room(tone(np.linspace(130, 75, int(SR * .3)), .3) * dec(.3, .05) + .5 * low(noise(.3), 1200) * dec(.3, .025) + np.concatenate([np.zeros(int(.05 * SR)), band(noise(.25), 2000, 6000) * dec(.25, .006) * .5]), .25, .25), .42)
S["may_anh"] = (room(np.concatenate([band(noise(.05), 1500, 7000) * dec(.05, .008), np.zeros(int(.05 * SR)), band(noise(.09), 900, 5000) * dec(.09, .012)]), .1, .1), .34)
s = .5; S["but_lan"] = (room((band(noise(s), 900, 4200) * (.35 + .65 * (np.sin(2 * np.pi * 21 * t(s)) > .3)) * dec(s, .2) + .6 * tone(1500, s) * dec(s, .01)), .14, .1), .24)
s = .5; S["bang_keo"] = (room(band(noise(s), 1300, 8000) * (.25 + .75 * (np.sin(2 * np.pi * 95 * t(s)) > .2)) * np.sin(np.pi * t(s) / s) ** .6, .08, .08), .27)
s = 1.6; S["roc_giay"] = (loop(band(noise(s), 700, 4200) * (.5 + .5 * np.sin(2 * np.pi * 47 * t(s)) ** 2) * env_noise(s, 20, .5, 1), .2), .2)
s = 2.6; S["re"] = (loop(high(noise(s), 900) * env_noise(s, 12, .5, 1) + 1.2 * pops(s, 18, (1500, 5000)), .3), .16)
notes = [(0, 392), (.4, 440), (.8, 523.25), (1.6, 440), (2.0, 392), (2.4, 329.63), (3.2, 349.23), (3.6, 392), (4.0, 440), (4.8, 392), (5.6, 329.63)]
y = np.zeros(int(SR * 6.8))
for a, f in notes: put(y, (tone(f * (1 + .004 * np.sin(2 * np.pi * 5 * t(.9))), .9) + .3 * tone(2 * f, .9)) * dec(.9, .35, .02), a)
S["bai_hat"] = (loop(band(y, 350, 3000), .3), .3)

# --- Mướp
def meow(s, f0, f1, f2, open_=1.0):
    n = int(SR * s); q = np.linspace(0, 1, n)
    f = np.interp(q, [0, .25, .6, 1], [f0, f1, f1 * .97, f2]) * (1 + .012 * np.sin(2 * np.pi * 7 * t(s)[:n]))
    ph = 2 * np.pi * np.cumsum(f) / SR; out = np.zeros(n)
    form = np.interp(q, [0, .35, .7, 1], [900, 900 + 900 * open_, 1500, 750])
    for h in range(1, 15):
        fh = f * h; g = np.exp(-((fh - form) / 520) ** 2) + .55 * np.exp(-((fh - 2900) / 700) ** 2) + .22 / h; out += np.where(fh < 11000, g, 0) * np.sin(ph * h)
    out += .1 * band(noise(s)[:n], 1500, 6000) * np.std(out)
    return room(out * np.sin(np.pi * q ** .75) ** .9, .16, .2)
S["meo_0"] = (meow(.62, 520, 760, 470), .3)
S["meo_1"] = (meow(.36, 600, 720, 640, .5), .24)
S["meo_2"] = (meow(.85, 480, 700, 410), .28)
s = 4.4; cyc = 1.1; q = (t(s) % cyc) / cyc; inh = q < .47
rate = np.where(inh, 24.5, 22.0); g = (np.maximum(0, np.sin(2 * np.pi * np.cumsum(rate) / SR)) ** 6)
amp = np.where(inh, np.sin(np.pi * q / .47), 1.25 * np.sin(np.pi * np.clip((q - .5) / .5, 0, 1))) + .06
S["gu"] = (loop(low(high(noise(s) + 2 * tone(62, s), 45), 950) * g * amp, .04), .42)
y = np.zeros(int(SR * 1.2))
for a in np.arange(0, 1.05, .21): put(y, band(noise(.1), 900, 4500) * env_noise(.1, 160, 0, 1) * dec(.1, .03) + .5 * tone(700, .1) * dec(.1, .006), a + R.uniform(0, .04), R.uniform(.5, 1))
S["hat"] = (room(y, .12, .1), .24)

# --- nền và tiếng ngoài kia
s = 8.0
S["phong"] = (loop(low(noise(s), 240) * .9 + .25 * tone(50, s) + .3 * tone(100, s) + .12 * tone(150, s) + .05 * band(noise(s), 500, 1800) * env_noise(s, 3, .6, 1), .8), .09)
s = 8.0; q = t(s); a = ((q * 1.0) % 1 < .42) * np.maximum(0, np.sin(2 * np.pi * 30 * q)) ** 2; b = ((q * 1.25 + .5) % 1 < .3) * np.maximum(0, np.sin(2 * np.pi * 26 * q)) ** 2
S["de"] = (loop(low(tone(4300, s) * a + .6 * tone(3750, s) * b, 6000), .1), .05)
s = 6.0; q = t(s); f = 92 * np.interp(q, [0, 2.6, 3.4, 6], [1.07, 1.05, .95, .9]) + 6 * np.sin(2 * np.pi * .4 * q)
x = np.sign(tone(f, s)) * .5 + tone(2 * f, s) * .4 + .5 * noise(s) * .5; S["xe"] = (low(x, 620) * np.exp(-((q - 3) / 1.25) ** 2), .16)
y = np.zeros(int(SR * 1.9))
for a in (0, .34, 1.15): put(y, band(np.sign(tone(np.linspace(520, 330, int(SR * .16)), .16)) + .7 * noise(.16), 350, 1500) * np.sin(np.pi * t(.16) / .16) ** .7, a)
S["cho"] = (room(low(y, 1100), .5, .4), .1)
s = 5.0; y = np.zeros(int(SR * s)); a = .1
while a < s - .5:
    d = R.uniform(.09, .24); f = R.uniform(115, 210); put(y, (np.sign(tone(np.linspace(f, f * R.uniform(.85, 1.15), int(SR * d)), d)) + .3 * noise(d)) * np.sin(np.pi * t(d) / d), a, R.uniform(.4, 1)); a += d + R.choice([.02, .05, .3], p=[.5, .35, .15])
S["tivi"] = (low(band(y, 180, 700), 480) * np.minimum(1, np.minimum(t(s), s - t(s)) / .8), .11)
y = np.zeros(int(SR * 1.2))
for a in (0, .16, .32, .75, .9): put(y, tone(np.linspace(R.uniform(3000, 3500), R.uniform(3900, 4700), int(SR * .09)), .09) * np.sin(np.pi * t(.09) / .09), a)
S["chim"] = (room(y, .2, .2), .1)
s = 7.0; y = low(band(noise(s), 250, 1500) * env_noise(s, 7, .3, 1), 1300)
for _ in range(16): f = R.uniform(1800, 3300); put(y, tone(f, .2) * dec(.2, .04), R.uniform(0, s - .5), R.uniform(.1, .5))
S["quan"] = (loop(y, .6), .13)
s = 7.0; S["ngo"] = (loop(low(noise(s), 420) * env_noise(s, 1.2, .5, 1) + .05 * band(noise(s), 800, 2400), .8), .11)

os.makedirs(OUT, exist_ok=True)
for name, (x, peak) in S.items():
    x = x - np.mean(x); x = x / np.max(np.abs(x)) * peak
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes())
print(len(S), "tiếng", round(sum(len(x) for x, _ in S.values()) * 2 / 1e6, 2), "MB")
