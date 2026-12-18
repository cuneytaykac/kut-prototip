"""Demirci koşusunun denetimi: kare tablosu, parça çıkarma sınaması, gif ve ölçümler. Çalıştır (anim klasöründe): python tools/demirci_denetim.py"""
import json, os, subprocess, sys
from PIL import Image, ImageDraw, ImageFont
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); D = os.path.join(A, "demirci_run_katman"); k = json.load(open(D + "/klip.json")); R, MS = k["sira"], k["ms"]
F = ImageFont.truetype("arial.ttf", 18); B = (54, 66, 62); X0, X1, Y0 = 46, 250, 20; w, h = (X1 - X0) * 2, 308 * 2
def im(i, off=(), only=None):
    q = Image.new("RGBA", (320, 330))
    for t in R:
        if t not in off and only in (None, t): q.alpha_composite(Image.open(f"{D}/{t}/{i:02d}.png"))
    return q
d = Image.open(A + "/../player_demirci/hedef_294.png").convert("RGBA"); q = Image.new("RGBA", (320, 330)); q.paste(d, (158 - 57, 320 - 297))
T = [("duruş (onaylı)", q)] + [(f"{i}  {MS[i]} ms", im(i)) for i in range(len(MS))] + [("kolsuz (7)", im(7, ("kol",))), ("önlüksüz (3)", im(3, ("onluk",))), ("kuşaksız (0)", im(0, ("kusak",))),
 ("kılıçsız, kınsız (9)", im(9, ("kilic", "kin"))), ("önlük, kuşak, kol yok (7)", im(7, ("onluk", "kusak", "kol")))]
n = 4; o = Image.new("RGB", (n * w, -(-len(T) // n) * (h + 24)), B); c = ImageDraw.Draw(o)
for j, (t, q) in enumerate(T):
    x, y = j % n * w, j // n * (h + 24); q = q.crop((X0, Y0, X1, Y0 + 308)).resize((w, h), 0); o.paste(q, (x, y + 24), q); c.text((x + 8, y + 2), t, font=F, fill=(255, 230, 120))
o.save(D + "_denetim.png")
subprocess.run([sys.executable, A + "/tools/preview_gif.py", D + "/birlikte", D + ".gif", "60", "240", ",".join(map(str, MS))], check=True)
renk = set()
for i in range(len(MS)):
    q = im(i); p = q.load(); assert q.tobytes() == Image.open(f"{D}/birlikte/{i:02d}.png").tobytes(); renk |= {c for _, c in q.getcolors(99999)}
    al = q.getchannel("A").load(); kn = [(x, y) for y in range(1, 329) for x in range(1, 319) if al[x, y] and not all(al[x + a, y + b] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
    dk = sum(sum(p[n][:3]) < 150 for n in kn) / len(kn); b = q.getbbox(); cz = Image.open(f"{D}/cizme/{i:02d}.png").getchannel("A").crop((0, 312, 320, 320)).getbbox()
    print(i, "boy", b[3] - b[1], "en", b[2] - b[0], "koyu kenar %d%%" % (100 * dk), "yere basan x", *((cz[0], cz[2]) if cz else ("havada",)), "yarı saydam", sum(1 for v in q.getchannel("A").tobytes() if 0 < v < 255))
print("renk", len(renk))
