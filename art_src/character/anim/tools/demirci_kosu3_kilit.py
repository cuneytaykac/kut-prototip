"""Yeni koşuda karenin BÜTÜN hâlinde ne kadar kayacağını bulur: basan ayak her karede tam 17,33 piksel (gövdenin bir fizik adımında aldığı yol) geri gitsin.

Girdi: demirci_kosu3_kare_ham/ (demirci_kosu3_kare.py ham). Ayağın yeri resimden izlenir (demirci_kosu3_kayma.basislar).
Basışta kayma = olması gereken yer - ölçülen yer; ortası sıfır olsun diye iki yana paylaştırılır. Uçuşta bir basışın sonundan ötekinin başına düzgün geçer. Sonuç tam piksele yuvarlanır (1 piksel = yarım ekran pikseli).
Çıktı: demirci_kosu3_kilit.json. Çalıştır (anim klasöründe):  python tools/demirci_kosu3_kilit.py
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image
import demirci_kosu3_kayma as K
from demirci_kosu3_kare import A, KOK, TUR
ADIM = K.HIZ / 60 * K.BIRIM; N = len(TUR)


def bul(klasor):
    F = [Image.open(f"{klasor}/{i:02d}.png").convert("RGBA") for i in range(N)]; B = K.basislar(F, KOK[1], ADIM); D = {}
    for b in B:
        d = [b[0][1] - ADIM * j - x for j, (_, x, _) in enumerate(b)]; o = (max(d) + min(d)) / 2
        for (i, _, _), v in zip(b, d): D[i] = v - o
    dolu = sorted(D); kay = dict(D)
    for i in range(N):                                          # uçuş: iki basış arasında yumuşak geçiş
        if i in D: continue
        a = max((j for j in dolu if j < i), default=dolu[-1] - N); c = min((j for j in dolu if j > i), default=dolu[0] + N); t = (i - a) / (c - a); t = t * t * (3 - 2 * t); kay[i] = D[a % N] + (D[c % N] - D[a % N]) * t
    return B, [round(kay[i], 2) for i in range(N)]


if __name__ == "__main__":
    B, kay = bul(f"{A}/demirci_kosu3_kare_ham"); tam = [round(v) for v in kay]
    json.dump({"kay": tam, "kay_olculen": kay, "basislar": [[i for i, *_ in b] for b in B], "adim_kaynak_piksel": ADIM}, open(f"{A}/demirci_kosu3_kilit.json", "w"), indent=1)
    print("kayma (kaynak piksel)", tam); print("en çok %.1f ekran pikseli; kareden kareye en çok %.1f" % (max(map(abs, tam)) / 2, max(abs(a - b) for a, b in zip(tam, tam[1:] + tam[:1])) / 2))
