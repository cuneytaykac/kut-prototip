"""Isı denemesinin yedi geçici sesini üretir (yalnız standart kütüphane, dış servis yok).

Kullanım: python tools/trial/make_trial_sounds.py
Çıktı:    assets/trial/*.wav (44,1 kHz, tek kanal, 16 bit)
"""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 44100
OUT = Path(__file__).resolve().parents[2] / "assets" / "trial"


def silence(seconds):
    return [0.0] * int(RATE * seconds)


def add_metal(buf, partials, start=0.0):
    """partials: (frekans, güç, sönme süresi). Uyumsuz oranlar metal gibi duyulur."""
    first = int(start * RATE)
    for freq, gain, decay in partials:
        for i in range(first, len(buf)):
            t = (i - first) / RATE
            env = math.exp(-t / decay)
            if env < 0.0005:
                break
            buf[i] += gain * env * math.sin(2 * math.pi * freq * t)


def add_noise(buf, gain, low, high, envelope, seed):
    """low–high arası (yaklaşık) süzülmüş gürültü; envelope(t) anlık güç."""
    rng = random.Random(seed)
    a_high = 1 - math.exp(-2 * math.pi * high / RATE)
    a_low = 1 - math.exp(-2 * math.pi * low / RATE)
    fast = slow = 0.0
    for i in range(len(buf)):
        fast += a_high * (rng.uniform(-1, 1) - fast)
        slow += a_low * (fast - slow)
        buf[i] += gain * envelope(i / RATE) * (fast - slow)


def burst(decay, attack=0.001):
    return lambda t: min(t / attack, 1.0) * math.exp(-t / decay)


def save(name, buf, peak):
    top = max(abs(s) for s in buf)
    fade = int(RATE * 0.01)
    data = bytearray()
    for i, s in enumerate(buf):
        s = s / top * peak * min(1.0, (len(buf) - i) / fade)
        data += struct.pack("<h", int(s * 32767))
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(bytes(data))
    print(f"{name}.wav  {len(buf) / RATE:.2f} sn")


def hit_cold():
    """Tok: kısa, boğuk, çınlamayan demir."""
    b = silence(0.22)
    add_metal(b, [(310, 0.9, 0.030), (547, 0.6, 0.022), (905, 0.3, 0.014)])
    add_noise(b, 1.6, 200, 1800, burst(0.018), 1)
    save("hit_cold", b, 0.65)


def hit_red():
    """Çınlayan: aynı demir artık ses veriyor."""
    b = silence(0.55)
    add_metal(b, [(620, 0.6, 0.10), (1480, 0.7, 0.14), (2370, 0.45, 0.10), (3710, 0.25, 0.06)])
    add_noise(b, 1.0, 900, 6000, burst(0.014), 2)
    save("hit_red", b, 0.65)


def hit_white():
    """Parlak vuruş ve ardından kıvılcım yağmuru çıtırtısı."""
    b = silence(0.75)
    add_metal(b, [(780, 0.7, 0.12), (1930, 0.8, 0.20), (3120, 0.6, 0.16), (4890, 0.4, 0.10), (195, 0.7, 0.05)])
    add_noise(b, 1.6, 1200, 9000, burst(0.025), 3)
    rng = random.Random(4)
    for _ in range(26):
        add_metal(b, [(rng.uniform(3500, 8500), rng.uniform(0.08, 0.28), 0.004)], rng.uniform(0.04, 0.5) ** 1.2)
    save("hit_white", b, 0.8)


def bellows():
    """Körük: kabaran soluk, sonunda alev alması."""
    b = silence(0.95)

    def swell(t):
        return math.sin(min(t / 0.42, 1.0) * math.pi / 2) ** 2 * (1.0 if t < 0.42 else math.exp(-(t - 0.42) / 0.16))

    add_noise(b, 2.2, 120, 900, swell, 6)
    add_noise(b, 1.1, 900, 5000, lambda t: swell(t) * min(t / 0.42, 1.0) ** 2, 7)
    phase = 0.0
    for i in range(len(b)):
        t = i / RATE
        phase += 2 * math.pi * (90 + 170 * min(t / 0.42, 1.0)) / RATE
        b[i] += 0.28 * swell(t) * math.sin(phase)
    save("bellows", b, 0.85)


def steam():
    """Buhar: suya giren kızgın demirin tıslaması."""
    b = silence(1.3)
    add_noise(b, 1.8, 2500, 12000, lambda t: min(t / 0.004, 1.0) * (0.6 * math.exp(-t / 0.10) + 0.5 * math.exp(-t / 0.42)), 8)
    add_noise(b, 1.5, 150, 700, burst(0.12), 9)
    add_metal(b, [(240, 0.5, 0.10), (1330, 0.2, 0.08)])
    save("steam", b, 0.85)


def darken():
    """Kararma: sönerek pesleşen demir, küçük soğuma tıkırtıları."""
    b = silence(0.8)
    phase = 0.0
    for i in range(len(b)):
        t = i / RATE
        phase += 2 * math.pi * (520 * math.exp(-t / 0.30) + 95) / RATE
        b[i] += 0.6 * min(t / 0.01, 1.0) * math.exp(-t / 0.24) * (math.sin(phase) + 0.35 * math.sin(2.76 * phase))
    for at in (0.30, 0.41, 0.56):
        add_metal(b, [(1750, 0.14, 0.012), (2900, 0.08, 0.008)], at)
    save("darken", b, 0.6)


def warning():
    """Titreşim uyarısı: 1,5 sn, giderek sıklaşan metal zırıltısı."""
    b = silence(1.5)
    beat = 0.0
    for i in range(len(b)):
        t = i / RATE
        beat += (11 + 13 * t / 1.5) / RATE
        pulse = math.exp(-(beat % 1.0) * 5.0)
        tone = math.sin(2 * math.pi * 880 * t) + 0.6 * math.sin(2 * math.pi * 1415 * t) + 0.3 * math.sin(2 * math.pi * 2330 * t)
        b[i] += (0.45 + 0.55 * t / 1.5) * pulse * tone
    save("warning", b, 0.4)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for make in (hit_cold, hit_red, hit_white, bellows, steam, darken, warning):
        make()
