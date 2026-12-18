"""İki koşuyu aynı ölçütle ölçer. Çalıştır (anim klasöründe): python tools/kosu_olc.py"""
import json, os, sys
from PIL import Image
def im(d, t, i): return Image.open(f"{d}/{t}/{i:02d}.png").convert("RGBA")
def orta(q, y0, y1):
    a = q.getchannel("A").load(); b = q.getbbox(); v = [x for y in range(y0, y1) for x in range(q.width) if a[x, y]]; return sum(v) / len(v) if v else 0
def olc(ad, d, ms, kol, govde, yer):
    n = len(ms); R = []
    for i in range(n):
        g, b = im(d, "birlikte", i), im(d, "bas", i).getbbox(); k = im(d, govde, i); kb = im(d, "kusak", i).getbbox(); kl = [im(d, t, i).getbbox() for t in kol]; kl = [x for x in kl if x]; y = im(d, "yuz", i).getbbox(); z = k.getbbox()
        bel = im(d, "cizme", i).getbbox()[3]
        ust, alt = orta(k, z[1] + 8, z[1] + 20), orta(k, z[1] + 55, z[1] + 67)
        R.append(dict(ust=g.getbbox()[1], ayak=yer - bel, yuzx=y[2], yuzy=y[3], saccx=y[0] - b[0], sacy=b[3] - y[3], egim=ust - alt, kusak=kb[0], kol=(min(x[0] for x in kl), max(x[2] for x in kl)) if kl else None))
    f = lambda k: (min(r[k] for r in R), max(r[k] for r in R), round(max(r[k] for r in R) - min(r[k] for r in R), 1))
    print(f"\n{ad}: {n} kare, ms {ms}, tur {sum(ms)}")
    for k, t in (("ust", "baş tepesi y"), ("ayak", "iki ayağın en alçağı yerden px"), ("yuzx", "yüz x"), ("yuzy", "yüz y"), ("saccx", "saçın yüzün arkasına uzaması"), ("sacy", "ensenin yüze göre y"), ("egim", "omuz-bel yatay farkı"), ("kusak", "kuşak ucu x")):
        print(f"  {t:34} en az/çok/fark", tuple(round(v, 1) for v in f(k)), [round(r[k], 1) for r in R])
    print("  kol", [r["kol"] for r in R])
if __name__ == "__main__":
    olc("ESKİ ÇIRAK", "run_katman", [80, 80, 84, 102, 80, 80, 80, 54, 94, 66, 80], ("el",), "kaftan", 321)
    j = json.load(open("demirci_run_katman/klip.json")); olc("DEMİRCİ", "demirci_run_katman", j["ms"], ("kol", "uzak_kol"), "gomlek", 320)
