"""Tutunup çıkma videosunun (demirci_tutunma_v1.mp4) karelerini oyun boyuna sadık indirir; ölçek kombo videosununkiyle aynı (aynı başlangıç duruşu).

Yeşil zeminin yanında mavi blok da silinir; gövdenin kenarına bulaşan mavi kırpılır. Blok sabittir: köşesi tuvalde KOSE.
Tuval 440x770; kalkış ayağı (92, 740), kök (94, 742). Çıktı: demirci_tutunma_video_kare/NNN.png, klip.json
Çalıştır (anim klasöründe):  python tools/demirci_tutunma_video_kare.py
"""
import glob, json, os
from multiprocessing import Pool
from PIL import Image
from demirci_yesil_kare import A, parcalar, indir, paletler
from demirci_kombo_video_kare import namlu, OLCEK
V = f"{A}/demirci_tutunma_v1_frames"; D = f"{A}/demirci_tutunma_video_kare"; W, H = 440, 770; AX, AY = 92, 740
B = OLCEK * 1440                                               # başlangıç karesinin (1080x1920) kaç pikseli bir oyun pikseli
KOSE = (AX + (535 - 218) / B, AY - 600 / B); SON = (545 / B, -600 / B)      # bloğun sol üst köşesi; kalkıştan bitişe kökün yolu


def zemin(r, g, b): return g - max(r, b) > 22 or b - max(r, g) > 22 or min(g, b) - r > 40


def is_(a):
    f, g, k = a; im = Image.open(f).convert("RGB"); w, h = im.size; S = B * w / 1080; d = im.tobytes()
    m = Image.frombytes("L", (w, h), bytes(255 if zemin(d[i], d[i + 1], d[i + 2]) else 0 for i in range(0, len(d), 3))); ob = parcalar(m, 12); t = bytearray(b"\xff" * (w * h))
    for q in ob:
        for n in q: t[n] = 0
    m = Image.frombytes("L", (w, h), bytes(t)); e = bytearray(d)
    for i in range(0, len(e), 3): e[i + 2] = min(e[i + 2], max(e[i], e[i + 1]) + 6)
    im = Image.frombytes("RGB", (w, h), bytes(e)); sol, ust = 218 * w / 1080 - AX * S, 1860 * w / 1080 - (1920 * w / 1080 - h) / 2 - AY * S      # video 1080x1920'yi enine sığdırıp üstten alttan eşit kırpıyor
    p = im.load()
    kor = [(x, y) for y in range(h) for x in range(w) if t[y * w + x] == 0 and p[x, y][0] > 235 and p[x, y][1] > 172 and p[x, y][0] - p[x, y][2] > 135]
    if kor: c0 = max(kor, key=lambda a: sum((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 < 25 for b in kor)); kor = [b for b in kor if (c0[0] - b[0]) ** 2 + (c0[1] - b[1]) ** 2 < 25]
    kx, ky = ((sum(x for x, _ in kor) / len(kor) - sol) / S, (sum(y for _, y in kor) / len(kor) - ust) / S) if kor else (-999, -999)
    o = indir(im, m, S, sol, ust, W, H, (kx, ky), g, k); n = os.path.basename(f)[:3]; o.save(f"{D}/{n}.png")
    return {"video": int(n), "kutu": o.getbbox(), "parca": [len(q) for q in ob[:4]], "namlu": namlu(o), "kor": (round(kx), round(ky)), "kose": KOSE}


if __name__ == "__main__":
    F = sorted(glob.glob(f"{V}/*.png")); os.makedirs(D, exist_ok=True); g, k = paletler(); print(len(F), "köşe", KOSE, "kökün yolu", SON)
    with Pool(6) as po: R = po.map(is_, [(f, g, k) for f in F], chunksize=2)
    json.dump(R, open(f"{D}/klip.json", "w"))
    for r in R: print(r["video"], "kutu", r["kutu"], "namlu", [(a, b) for a, b, *_ in r["namlu"]], "parça", r["parca"], "kor", r["kor"])
