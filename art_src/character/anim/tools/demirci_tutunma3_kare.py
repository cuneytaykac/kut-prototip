"""Tutunma videosunun (demirci_tutunma3_v1.mp4) karelerini oyun boyuna sadık indirir: yeşil zemin ve mavi blok silinir, hücrenin orta rengi, ortak palet.

Video 60 birim geniş; oyunda 1 birim 8 piksel, yani tuval 480x480 ve video olduğu gibi iner (kaydırma yok). Duvar yüzü tuvalde x 376, asılı duruşun kökü y 432.
Çıktı: demirci_tutunma3_kare/NNN.png, klip.json. Tek işlemle çalışır (bilgisayarı yormasın).
Çalıştır (anim klasöründe):  python tools/demirci_tutunma3_kare.py
"""
import glob, json, os, sys
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from demirci_yesil_kare import A, parcalar, indir, paletler
V = f"{A}/demirci_tutunma3_v1_frames"; D = f"{A}/demirci_tutunma3_kare"; W = H = 480; DUVAR = 376; KOK_Y = 432


def zemin(r, g, b): return g - max(r, b) > 22 or b - max(r, g) > 22 or min(g, b) - r > 40


def is_(f, g, k):
    im = Image.open(f).convert("RGB"); w, h = im.size; S = w / W; d = im.tobytes()
    m = Image.frombytes("L", (w, h), bytes(255 if zemin(d[i], d[i + 1], d[i + 2]) else 0 for i in range(0, len(d), 3))); ob = parcalar(m, 12); t = bytearray(b"\xff" * (w * h))
    for q in ob:
        for n in q: t[n] = 0
    m = Image.frombytes("L", (w, h), bytes(t)); e = bytearray(d)
    for i in range(0, len(e), 3): e[i + 2] = min(e[i + 2], max(e[i], e[i + 1]) + 6)      # kenara bulaşan mavi
    im = Image.frombytes("RGB", (w, h), bytes(e)); p = im.load()
    kor = [(x, y) for y in range(h) for x in range(w) if t[y * w + x] == 0 and p[x, y][0] > 235 and p[x, y][1] > 172 and p[x, y][0] - p[x, y][2] > 135]
    if kor: c0 = max(kor, key=lambda a: sum((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 < 25 for b in kor)); kor = [b for b in kor if (c0[0] - b[0]) ** 2 + (c0[1] - b[1]) ** 2 < 25]
    kx, ky = (sum(x for x, _ in kor) / len(kor) / S, sum(y for _, y in kor) / len(kor) / S) if kor else (-999, -999)
    o = indir(im, m, S, 0, 0, W, H, (kx, ky), g, k); n = os.path.basename(f)[:3]; o.save(f"{D}/{n}.png")
    return {"video": int(n), "kutu": o.getbbox(), "parca": [len(q) for q in ob[:5]], "kor": (round(kx), round(ky)), "korda": len(kor)}


if __name__ == "__main__":
    F = sorted(glob.glob(f"{V}/*.png")); N = {int(a) for a in sys.argv[1:]}; F = [f for f in F if not N or int(os.path.basename(f)[:3]) in N]; os.makedirs(D, exist_ok=True); g, k = paletler(); R = []
    for f in F: R.append(is_(f, g, k)); r = R[-1]; print(r["video"], "kutu", r["kutu"], "parça", r["parca"], "kor", r["kor"], r["korda"], flush=True)
    if not N: json.dump(R, open(f"{D}/klip.json", "w"))
