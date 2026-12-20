"""Parry denemesinin yedi sesini üretir: üç çarpma, aynılarının sert hâli, bir savurma (yalnız standart kütüphane, dış servis yok).

Kullanım: python tools/trial/make_parry_sounds.py
Çıktı:    assets/trial/parry_*.wav (44,1 kHz, tek kanal, 16 bit)
"""
import math

from make_trial_sounds import RATE, add_metal, add_noise, burst, save, silence


def add_thump(buf, gain, top, bottom, decay):
    """Alttaki tok darbe: hızla pesleşen kalın ton."""
    phase = 0.0
    for i in range(len(buf)):
        t = i / RATE
        phase += 2 * math.pi * (bottom + (top - bottom) * math.exp(-t / 0.018)) / RATE
        buf[i] += gain * min(t / 0.001, 1.0) * math.exp(-t / decay) * math.sin(phase)


def clash(name, pitch, seed, hard=False):
    """Keskin vuruş + çınlayan metal + tok darbe. Çift parçalar hafif vuruşur: çınlama canlı kalır."""
    b = silence(0.5 if hard else 0.42)
    add_noise(b, 2.6, 1800, 12000, burst(0.006, 0.0003), seed)
    add_noise(b, 1.0, 500, 3500, burst(0.022), seed + 10)
    ring = [(1180, 0.42, 0.075), (2090, 0.50, 0.115), (2106, 0.34, 0.115), (3320, 0.42, 0.105),
            (3347, 0.24, 0.10), (4870, 0.26, 0.070), (6730, 0.16, 0.040)]
    add_metal(b, [(f * pitch, g, d) for f, g, d in ring], 0.001)
    add_metal(b, [(430 * pitch, 0.45, 0.035)])
    add_thump(b, 1.15, 210, 68, 0.060)
    if hard:  # çınlama aynı; altına daha derin ve uzun darbe. Toplam yumuşak sınırlanır: tepe normalinki kadar
        add_thump(b, 2.3, 130, 46, 0.110)
        add_noise(b, 2.2, 60, 420, burst(0.035), seed + 20)
        top = max(abs(s) for s in b)
        b = [math.tanh(1.6 * s / top) for s in b]
    save(name, b, 0.9)


def swing():
    """Boşa savurma: kısa, kısık hava sesi."""
    b = silence(0.16)
    add_noise(b, 2.0, 500, 2600, lambda t: math.sin(min(t / 0.13, 1.0) * math.pi) ** 2, 41)
    save("parry_swing", b, 0.7)


if __name__ == "__main__":
    clash("parry_1", 1.0, 21)
    clash("parry_2", 1.07, 22)
    clash("parry_3", 0.94, 23)
    clash("parry_hard_1", 1.0, 21, True)
    clash("parry_hard_2", 1.07, 22, True)
    clash("parry_hard_3", 0.94, 23, True)
    swing()
