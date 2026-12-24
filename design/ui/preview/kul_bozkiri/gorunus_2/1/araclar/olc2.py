# python olc2.py <kare klasörü>: seçilme ölçüleri (dE2000), ince doku, açıklık
import sys
from PIL import Image, ImageChops, ImageFilter
import sahne as sh, kur, cirak as ck, canli
from renk import lab, ort, de00, pikseller
C = sys.argv[1]; A, B = (Image.open(f"{C}/{x}.png").convert("RGB") for x in ("a_dovus", "b_ova"))
kes = lambda q, k: ort([p[:3] for p in q.crop(k).get_flattened_data()]); L = lambda q: round(sum(i * v for i, v in enumerate(q.convert("L").histogram())) / (q.width * q.height))
print("açıklık a", L(A), " b", L(B))
q = B.convert("L")
for ad, k in (("uzak", (480, 700, 830, 760)), ("orta", (700, 760, 1400, 810)), ("yakın", (720, 820, 1000, 900))):
    c = q.crop(k); f = ImageChops.difference(c, c.filter(ImageFilter.BoxBlur(3))).histogram(); print("ince doku", ad, round(sum(i * v for i, v in enumerate(f)) / sum(f), 1))
yer = {"ova": kes(B, (700, 760, 1000, 900)), "gök": kes(A, (400, 420, 640, 560)), "bulut": kes(A, (450, 130, 640, 210)), "duvar": kes(A, (1700, 540, 1880, 760)), "süs heykel": ort(pikseller(Image.open(sh.S + "balbal_1.png"))), "kırılan kaya": ort(pikseller(Image.open(sh.S + "catlak_tas_1.png")))}
fig = {"Körmös": kur.dusman("idle", 0, True)[0], "Okçu": kur.dusman("okcu")[0], "domuz": kur.domuz(36)[0], "çırak": ck.cirak("attack_1", 3, True, None, kur.cirak_kat)[0]}
for n in "123":
    t = Image.open(canli.TAS + f"tas_{n}_aksam.png").convert("RGBA"); t.alpha_composite(Image.open(canli.TAS + f"tas_{n}_aksam_bez.png").convert("RGBA")); fig[f"sıçrama taşı {n}"] = t
F = {a: ort(pikseller(v)) for a, v in fig.items()}
for a, l in F.items(): print(f"{a}: " + ", ".join(f"{y} {de00(l, v):.0f}" for y, v in yer.items()) + (f", Körmös {de00(l, F['Körmös']):.0f}" if a != "Körmös" else ""))
for ad, r in (("uyarı", (70, 255, 236)), ("ateş koyu", (232, 84, 20)), ("ateş açık", (255, 190, 70))): print(ad, {a: round(de00(lab(*r), v)) for a, v in yer.items() if a in ("ova", "gök", "duvar")}, "Körmös", round(de00(lab(*r), F["Körmös"])))
