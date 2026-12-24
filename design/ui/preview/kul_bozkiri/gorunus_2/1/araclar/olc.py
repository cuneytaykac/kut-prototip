# Seçilme ölçüsü: python olc.py <1|3> <kare klasörü>  → açıklık ve dE2000; gri, 480 piksel ve siyah siluet resmi; koyu duvar sınavı
import os, sys
os.environ["KUT_NO"] = sys.argv[1]
from PIL import Image, ImageChops, ImageFilter, ImageDraw
import kur, sahne as sh, cirak as ck
from renk import lab, ort, de00, pikseller, siluet_kenari
C = sys.argv[2]; im = Image.open(C + "/a_dovus.png").convert("RGB"); W, H = im.size
g = im.convert("L"); h = g.histogram(); print("ortalama açıklık (0-255): yeni", round(sum(i * v for i, v in enumerate(h)) / sum(h)))
def doku(q, kutu):   # ince doku: 4 piksel çevre ortalamasından ortalama sapma
    c = q.convert("L").crop(kutu); f = ImageChops.difference(c, c.filter(ImageFilter.BoxBlur(3))).histogram(); return round(sum(i * v for i, v in enumerate(f)) / sum(f), 1)
eski = Image.open(sh.P + "assets/scenery/steppe/plain_mid.png").convert("RGB"); yeni = Image.open(sh.S + "plain_mid.png").convert("RGBA"); yeni.alpha_composite(Image.open(sh.S + "plain_grass.png").convert("RGBA")); eot = Image.open(sh.P + "assets/scenery/steppe/plain_mid.png").convert("RGBA"); eot.alpha_composite(Image.open(sh.P + "assets/scenery/steppe/plain_grass.png").convert("RGBA"))
for ad, k in (("ova uzak bant", (0, 40, 3840, 120)), ("ova orta bant", (0, 120, 3840, 220)), ("ova yakın bant", (0, 220, 3840, 340))): print(f"ince doku {ad}: bugün {doku(eot.convert('RGB'), k)}  yeni {doku(yeni.convert('RGB'), k)}")
B = Image.open(C + "/b_ova.png").convert("RGB") if os.path.exists(C + "/b_ova.png") else None
kes = lambda q: ort([p[:3] for p in q.convert("RGB").get_flattened_data()]); S = lambda ad, k: ort(pikseller(Image.open(sh.S + ad + ".png").crop(k)))
yer = {"ova": kes(im.crop((450, 660, 510, 700))), "gök": kes(im.crop((560, 90, 620, 160))), "duvar": kes(im.crop((1690, 540, 1760, 610))), "toprak üstü": kes(im.crop((200, 790, 1500, 880))), "toprak dibi": kes(im.crop((200, 980, 1500, 1075))), "süs heykel": kes(im.crop((262, 650, 302, 720))), "sıçrama taşı": S("sicrama_tasi", (35, 148, 125, 193)), "kaya ayağı": kes(im.crop((720, 400, 780, 700))), "çadır": kes(im.crop((950, 560, 1040, 700))), "teker": kes(im.crop((1225, 660, 1285, 710)))}
fig = {"Körmös": kur.dusman("idle", 0, True)[0], "Okçu": kur.dusman("okcu")[0], "domuz": kur.domuz(36)[0], "çırak": ck.cirak("attack_1", 3, True, None, kur.cirak_kat)[0], "çırağın gömleği": kur.cirak_kat("shirt", ck.cirak("attack_1", 3, True, "shirt")[0])}
F = {a: ort(pikseller(q)) for a, q in fig.items()}
for a, l in F.items(): print(f"{a} L {l[0]:.0f}: " + ", ".join(f"{y} {de00(l, v):.0f}" for y, v in yer.items()))
print("yerler L:", {a: round(v[0]) for a, v in yer.items()}); print("Körmös–çırak", round(de00(F["Körmös"], F["çırak"])), " domuz–çırak", round(de00(F["domuz"], F["çırak"])), " sıçrama–süs", round(de00(yer["sıçrama taşı"], yer["süs heykel"])), " sıçrama–gök", round(de00(yer["sıçrama taşı"], yer["gök"])), " süs–ova", round(de00(yer["süs heykel"], yer["ova"])), " çatlak taş–süs", round(de00(S("catlak_tas_1", (14, 14, 60, 55)), yer["süs heykel"])))
if B:
    print("b_ova ortalama açıklık", round(kes(B)[0] * 2.55)); AR = {"tepe göğü": kes(B.crop((300, 20, 420, 60))), "ılık gök": kes(B.crop((500, 330, 700, 480))), "ova": kes(B.crop((700, 860, 860, 900))), "ot": kes(B.crop((1000, 790, 1100, 815))), "toprak": yer["toprak üstü"], "domuz": F["domuz"], "Körmös": F["Körmös"]}
    for ad, r in (("uyarı (turkuaz)", (70, 255, 236)), ("kılıç izi", (189, 214, 240)), ("ateş Damgası koyu", (232, 84, 20)), ("ateş Damgası açık", (255, 190, 70))): print(ad, {a: round(de00(lab(*r), v)) for a, v in AR.items()})
# koyu düşman koyu duvarın önünde: en zor yer
s = im.crop((560, 760, 1040, 1080)); m = Image.new("L", s.size); f = kur.isikla(kur.dusman("idle", 0, True), sys.argv[1], sol=False); arka = s.copy(); t = s.convert("RGBA"); t.alpha_composite(f[0], (60, 40)); m.paste(f[0].getchannel("A"), (60, 40)); c = kur.isikla(ck.cirak("attack_1", 3, True, None, kur.cirak_kat), sys.argv[1], sol=False); cm = Image.new("L", s.size); cm.paste(c[0].getchannel("A"), (270, 60)); t.alpha_composite(c[0], (270, 60))
f2 = kur.isikla(kur.dusman("okcu", 0), sys.argv[1], sol=False); t.alpha_composite(f2[0], (330, 50)) if f2[0].width < 150 else None
t = t.convert("RGB"); a, r, o = siluet_kenari(t.convert("RGBA"), arka.convert("RGBA"), m); print(f"duvar önünde Körmös kenarı: açıklık farkı yeten %{a:.0f}, renk farkı yeten %{r:.0f}, ortalama dE {o:.0f}")
a, r, q = siluet_kenari(t.convert("RGBA"), arka.convert("RGBA"), cm); print(f"duvar önünde çırak kenarı: açıklık %{a:.0f}, renk %{r:.0f}, ortalama dE {q:.0f}")
# siyah siluet: her figürün kendi biçimi, aynı ovanın önünde
sl = Image.new("RGB", (960, 230), (226, 198, 150)); x = 20
for q in (ck.cirak("attack_1", 3, True)[0], ck.cirak("run", 3)[0], kur.dusman("idle", 0, True)[0], kur.dusman("attack", 5)[0], kur.dusman("okcu")[0], kur.domuz(36)[0]):
    k = Image.new("RGBA", q.size, (0, 0, 0, 255)); k.putalpha(q.getchannel("A").point(lambda v: 255 if v > 127 else 0)); b_ = k.getbbox(); k = k.crop(b_); sl.paste(k, (x, 222 - k.height), k); x += k.width + 18
o = Image.new("RGB", (1920, 1590), (20, 20, 20)); B = B or im
for n, q in enumerate((im, B)): o.paste(q.convert("L").convert("RGB").resize((955, 537), Image.LANCZOS), (n * 965, 0)); o.paste(q.resize((480, 270), Image.LANCZOS), (n * 490, 547)); o.paste(q.resize((96, 54), Image.BOX).resize((465, 262), 0), (980 + n * 475, 547))
o.paste(t.resize((960, 640), 0), (0, 830)); o.paste(sl, (960, 830)); o.paste(B.crop((1040, 760, 1520, 1000)).resize((960, 480), 0), (960, 1065)); o.save(C + "/denetim.png")
for ad, q in fig.items():
    p = [lab(*c[:3])[0] for c in q.convert("RGBA").get_flattened_data() if c[3] > 128]; print(f"{ad}: karanın payı (L<25) %{round(100 * sum(v < 25 for v in p) / len(p))}")
