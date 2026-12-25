"""Tổng hợp toàn bộ âm thanh của game bằng code (không dùng mẫu ngoài). Chạy: python tools/make_music.py"""
import numpy as np, wave, os
SR = 24000
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
rng = np.random.default_rng(10)
def hz(m): return 440.0 * 2 ** ((m - 69) / 12)

class Loop:
    """Bản nhạc vòng: phần ngân ở cuối cộng ngược về đầu nên lặp không có vết nối."""
    def __init__(s, sec): s.n = int(sec * SR); s.x = np.zeros(s.n)
    def add(s, t, y, g=1.0): np.add.at(s.x, (int(t * SR) + np.arange(len(y))) % s.n, y * g)
    def reverb(s, sec, mix, dark):
        k = min(int(sec * SR), s.n); ir = rng.standard_normal(k) * np.exp(-5.5 * np.arange(k) / k)
        ir = lp(ir, dark); ir /= np.sqrt((ir ** 2).sum())
        s.x = s.x + mix * np.fft.irfft(np.fft.rfft(s.x) * np.fft.rfft(ir, s.n), s.n)
        return s
def lp(x, fc):
    f = np.fft.rfftfreq(len(x), 1 / SR); return np.fft.irfft(np.fft.rfft(x) / (1 + (f / fc) ** 4) ** .5, len(x))
def bp(x, a, b): return lp(x, b) - lp(x, a)
def env(n, a, d):
    t = np.arange(n) / SR; return np.minimum(t / a, 1) * np.exp(-t / d) * np.minimum((n - np.arange(n)) / (0.05 * SR), 1)
def piano(m, dur=4.0, soft=1.0):
    f = hz(m); t = np.arange(int(dur * SR)) / SR; y = 0
    for k, a in enumerate([1, .42, .2, .09, .05], 1):
        y = y + a * np.exp(-soft * (k - 1) * .6) * np.sin(2 * np.pi * f * k * (1 + 0.0003 * k * k) * t) * np.exp(-t * (0.7 + .5 * k) * (f / 300) ** .4)
    return y * env(len(t), .008, dur)
def kalimba(m, dur=1.6):
    f = hz(m); t = np.arange(int(dur * SR)) / SR
    return (np.sin(2*np.pi*f*t) * np.exp(-t*3.2) + .28*np.sin(2*np.pi*f*2.76*t) * np.exp(-t*11) + .1*np.sin(2*np.pi*f*5.4*t)*np.exp(-t*24)) * env(len(t), .003, 3)
def pad(ms, dur, det=.004, harm=(1, .3, .12)):
    t = np.arange(int(dur * SR)) / SR; y = 0
    for m in ms:
        for d in (-det, 0, det):
            for k, a in enumerate(harm, 1): y = y + a * np.sin(2*np.pi*hz(m)*(1+d)*k*t + rng.uniform(0, 6.28))
    return y / (3 * len(ms)) * np.sin(np.pi * np.linspace(0, 1, len(t))) ** .7

def save(name, x, rms):
    x = x - x.mean(); x = x * rms / np.sqrt((x ** 2).mean()); x = np.tanh(x * 1.1) / 1.1
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1) * 32000).astype("<i2").tobytes())
    print(f"{name:6} {len(x)/SR:5.1f}s đỉnh {abs(x).max():.2f} nối {abs(x[0]-x[-1]):.3f}")

# VUI: đô trưởng, 100 nhịp/phút, kalimba nảy và bè trầm bước đều
b = .6; L = Loop(b * 64)
prog = [(48, [60,64,67,71]), (45, [60,64,67,69]), (41, [60,65,69,72]), (43, [59,62,67,71])] * 4
mel = {0:[(0,79),(1.5,76),(2,79),(3,84)], 1:[(0,83),(1,81),(2,76)], 2:[(0,77),(1,81),(1.5,79),(3,76)], 3:[(0,74),(2,79)],
       8:[(0,84),(1,83),(1.5,79),(3,76)], 9:[(0,81),(1.5,84),(3,83)], 10:[(0,81),(1,77),(2,76),(3,74)], 11:[(0,79),(1,74),(2,71)],
       12:[(0,72),(1,76),(2,79),(3,83)], 13:[(0,84),(2,81)], 14:[(0,81),(1,79),(2,77),(3,76)], 15:[(0,74),(1.5,76),(3,79)]}
for i, (bass, ch) in enumerate(prog):
    T = i * 4 * b
    L.add(T, pad(ch, 4.6 * b), .5)
    for q in (0, 2): L.add(T + q * b, piano(bass + (7 if q else 0), 1.6), .5)
    for q in range(8): L.add(T + q * b / 2 + rng.uniform(0, .012), kalimba(ch[[0,2,1,3,2,1,3,2][q]] + 12), .20 + .07 * (q % 2 == 0))
    for q, m in mel.get(i, []): L.add(T + q * b, kalimba(m + 0, 2.2), .55)
    for q in range(4): n = rng.standard_normal(1500) * np.exp(-np.arange(1500) / 260); L.add(T + (q + .5) * b, n - lp(n, 5000), .05)
save("vui", L.reverb(1.6, .22, 5000).x, .13)

# YÊN: pha trưởng, 63 nhịp/phút, đàn thưa
b = .95; L = Loop(b * 48)
prog = [[53,57,60,64],[52,55,59,62],[50,53,57,60],[48,52,55,59],[53,57,60,64],[52,55,60,64]] * 2
mel = [[(0,76),(2,72)],[(1,71),(3,67)],[(0,69),(2.5,72)],[(1,67)],[(0,72),(1,76),(3,79)],[(2,76)],[(0,74),(2,72)],[(1,71)],[(0,69),(1.5,65),(3,69)],[(1,64)],[(0,69),(2,72)],[(0,67)]]
for i, ch in enumerate(prog):
    T = i * 4 * b; L.add(T, pad(ch, 5.2 * b), .8)
    for k, m in enumerate(ch): L.add(T + k * b * .5 + .01, piano(m, 4, 1.6), .34)
    for q, m in mel[i]: L.add(T + q * b, piano(m, 4, 1.3), .5)
save("yen", L.reverb(2.6, .4, 3200).x, .10)

# BUỒN: la thứ, 50 nhịp/phút, giai điệu đi xuống
b = 1.2; L = Loop(b * 40)
prog = [[45,52,57,60],[41,48,53,57],[43,50,55,59],[40,47,52,56],[45,52,57,60],[38,45,50,53],[41,48,53,57],[40,47,52,56],[38,45,53,57],[45,52,57,60]]
mel = [[(0,76),(2,74),(3,72)],[(0,72),(2.5,69)],[(0,71),(2,74)],[(0,71),(2,68)],[(0,72),(1,71),(2,69)],[(0,77),(2,76),(3,74)],[(0,72),(2,69)],[(0,68),(2,71)],[(0,69),(1.5,65),(3,64)],[(0,69)]]
for i, ch in enumerate(prog):
    T = i * 4 * b; L.add(T, pad(ch[1:], 5 * b, .005), .75)
    L.add(T, piano(ch[0], 5, 1.5), .55); L.add(T + 2 * b, piano(ch[1], 4, 1.8), .3); L.add(T + b, piano(ch[2], 4, 1.8), .25); L.add(T + 3 * b, piano(ch[3], 4, 1.8), .25)
    for q, m in mel[i]: L.add(T + q * b + rng.uniform(0, .03), piano(m, 5, 1.2), .62)
save("buon", L.reverb(3.4, .55, 2400).x, .11)

# U UẤT: nền rền lệch tông, gió, tim đập chậm, vài nốt chỏi rất thưa
S = 44.0; L = Loop(S); t = np.arange(L.n) / SR
for f, a in [(55,.8),(55.5,.8),(110.3,.5),(116.5,.28),(165.2,.22),(220.8,.16),(233.2,.13),(311.0,.05)]:
    f = round(f * S) / S; k = round(S / rng.uniform(9, 17)); L.x += a * np.sin(2*np.pi*f*t) * (.6 + .4 * np.sin(2*np.pi*k*t/S + rng.uniform(0, 6)))
wind = bp(rng.standard_normal(L.n), 260, 900); L.x += wind / wind.std() * .22 * (.5 + .5 * np.sin(2*np.pi*3*t/S))
for i in range(20):
    for d, g in ((0, 1.0), (.32, .65)):
        q = np.arange(int(.35 * SR)) / SR; L.add(i * 2.2 + d, np.sin(2*np.pi*(62*q + 5*np.exp(-q*30))) * np.exp(-q*13) + .3*np.sin(2*np.pi*124*q)*np.exp(-q*18), 1.3 * g)
for T, m in [(3,76),(3.5,77),(12,71),(19,82),(19.6,81),(28,70),(28.2,64),(36,75),(37.1,76)]: L.add(T, piano(m, 6, .8), .5)
save("u_uat", L.reverb(4.5, .7, 1800).x, .12)

# MƯA + GÕ CỬA + CỬA ĐÓNG
S = 14.0; L = Loop(S); n = rng.standard_normal(L.n); L.x = bp(n, 700, 5200) * .5 + bp(rng.standard_normal(L.n), 150, 500) * .8
for _ in range(420):
    q = np.arange(400) / SR; L.add(rng.uniform(0, S), np.sin(2*np.pi*rng.uniform(900, 3200)*q) * np.exp(-q * 330), rng.uniform(.1, .7))
save("mua", L.x, .07)
def hit(f, d, g): q = np.arange(int(.5 * SR)) / SR; n = lp(rng.standard_normal(len(q)), 1500); return g * (np.sin(2*np.pi*f*q) * np.exp(-q*d) + .5*np.sin(2*np.pi*f*2.3*q)*np.exp(-q*d*1.6) + .5*n*np.exp(-q*80))
L = Loop(2.6)
for T, g in ((.1, 1), (.5, .85), (.9, 1)): L.add(T, hit(165, 26, g))
save("go_cua", L.reverb(.9, .3, 1500).x, .09)
L = Loop(3.0); L.add(.1, hit(85, 12, 1)); L.add(.17, hit(240, 40, .4)); save("dong_cua", L.reverb(2.0, .5, 900).x, .10)
