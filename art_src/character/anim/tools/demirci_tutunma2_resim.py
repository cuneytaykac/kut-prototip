"""Asılı duruş resmini (demirci_tutunma2_asili_v1.png) oyun boyuna indirir, bekleme duruşuyla karşılaştırma sayfası yapar.
Figüre dokunulmaz; yalnız zemin, blok ve bloğun siyah kenar çizgisi silinir. Katman ve paket yok.
Çalıştır (anim klasöründe): python tools/demirci_tutunma2_resim.py
"""
import os
from PIL import Image, ImageDraw, ImageFont
from demirci_yesil_kare import A, parcalar, indir, paletler
S = 5.76                                                       # başın boyu ve eni beklemeyle eşitlenerek bulundu
CIZGI = [(660, 0, 1440, 212), (686, 196, 712, 224), (686, 584, 712, 700), (690, 1984, 712, 2560), (692, 690, 712, 732)]     # bloğun çizgisi, figürün dışında kalan yerler
W, H = 130, 400
def kaynak():
    im = Image.open(f"{A}/demirci_tutunma2_asili_v1.png").convert("RGB"); w, h = im.size; b = im.tobytes()
    m = Image.frombytes("L", (w, h), bytes(255 if max(b[i + 1], b[i + 2]) - b[i] > 35 else 0 for i in range(0, len(b), 3))); d = ImageDraw.Draw(m)
    for k in CIZGI: d.rectangle(k, fill=255)
    g = parcalar(m)[0]; t = bytearray(b"\xff" * (w * h))
    for n in g: t[n] = 0
    return im, Image.frombytes("L", (w, h), bytes(t))
def ort(im, kutu=None):
    p = [c for c in (im.crop(kutu) if kutu else im).convert("RGBA").get_flattened_data() if c[3]]; return tuple(round(sum(c[i] for c in p) / len(p)) for i in range(3))
OLCU = """Ölçü (kaynak px; elle okundu, ±2)
- baş eni: 63 → 68 (+%8)
- önlük boyu: 135 → 123 (−%9)
- Kor'dan kuşağa: 46 → 43
- köşe, ayakta olsa ayağının geleceği yerin
  46 birim üstünde
- iki elin tepesi arasında 14 px fark
  (ekranda 7 px)

İyi: elle asılı, baş kenarın altında, kılıç kında,
iki el boş, giysi tam, yüz tanınıyor.
Kusur: blok üç boyutlu; yakın el ve diz bloğun
ön yüzünde; renkler canlı, gölge az, çizgi kalın
ve siyah. Renkler kaba kıyas: resimde küçük alan."""
def yaz(d, x, y, t, b=24, r=(35, 35, 35)): d.multiline_text((x, y), t, fill=r, font=ImageFont.truetype("arial.ttf", b), spacing=7)
if __name__ == "__main__":
    im, m = kaynak(); g, k = paletler(); kutu = Image.eval(m, lambda v: 255 - v).getbbox(); print("kaynak kutu", kutu)
    x0, y0 = kutu[0] - 4 * S, kutu[1] - 6 * S; o = indir(im, m, S, x0, y0, W, H, ((542 - x0) / S, (1196 - y0) / S), g, k); o.save(f"{A}/demirci_tutunma2_asili_kare.png"); print("kare kutu", o.getbbox())
    i = Image.open(f"{A}/demirci_idle_katman/birlikte/00.png").convert("RGBA")
    ham = Image.composite(Image.new("RGBA", im.size), im.convert("RGBA"), m); KX, KY = 74, 14      # düz köşenin karedeki yeri: uzak elin altı, yakın elin üstü arası
    def orta(c, kutu=None):                                     # çizgi ve koyu gölge hariç ortanca renk
        q = [v[:3] for v in (c.crop(kutu) if kutu else c).convert("RGBA").get_flattened_data() if v[3] and sum(v[:3]) > 110]; return tuple(sorted(v[t] for v in q)[len(q) // 2] for t in range(3))
    R = [("yüz teni", "yuz", (570, 880, 660, 980)), ("gömlek", "gomlek", (690, 1000, 760, 1300)), ("önlük", "onluk", (470, 1560, 680, 1920)), ("kuşak", "kusak", (430, 1440, 680, 1520)), ("pantolon", "pantolon", (720, 1680, 900, 1820)), ("çizme", "cizme", (540, 2160, 640, 2260))]
    S0 = Image.new("RGB", (1900, 1500), "white"); d = ImageDraw.Draw(S0); Z = (214, 208, 196)
    yaz(d, 20, 12, "1. Üretilen resim (1440×2560)"); S0.paste(im.resize((450, 800)), (20, 50))
    yaz(d, 500, 12, "2. Bekleme ve asılı duruş, aynı ölçekte (2 kat büyük)"); P = Image.new("RGB", (330, 400), Z); P.paste(i, (-60, 60), i); P.paste(o, (190, 4), o)
    S0.paste(P.resize((660, 800), 0), (500, 50))
    yaz(d, 1200, 12, "3. Aynı figür düz köşede (blok değişti, figür aynı)"); P = Image.new("RGB", (330, 400), Z); q = ImageDraw.Draw(P); q.rectangle([100 + KX, KY - 4, 330, 400], fill=(120, 116, 112)); P.paste(o, (100, -4), o); S0.paste(P.resize((660, 800), 0), (1200, 50))
    yaz(d, 20, 870, "4. Ekrandaki boy (1080p)"); P = Image.new("RGB", (450, 230), Z); q = ImageDraw.Draw(P); i2 = i.resize((160, 165), 0); P.paste(i2, (10, 50), i2); q.rectangle([240 + KX // 2, 12 + KY // 2, 450, 230], fill=(120, 116, 112)); o2 = o.resize((W // 2, H // 2), 0); P.paste(o2, (240, 12), o2); S0.paste(P, (20, 910))
    P = Image.new("RGB", (450, 230), "white"); P.paste((0, 0, 0), (10, 50), i2); P.paste((0, 0, 0), (240, 12), o2); S0.paste(P, (20, 1160)); yaz(d, 20, 1400, "Siyah gölge")
    yaz(d, 500, 870, "Renk (ortanca; sol bekleme, sağ resmin ham hâli)")
    for n, (ad, t, kutu) in enumerate(R):
        a, b = orta(Image.open(f"{A}/demirci_idle_katman/{t}/00.png")), orta(ham, kutu); y = 915 + n * 62; d.rectangle([500, y, 580, y + 50], fill=a); d.rectangle([585, y, 665, y + 50], fill=b); yaz(d, 680, y + 10, f"{ad}: {a} → {b}", 22); print(ad, a, b)
    yaz(d, 1200, 870, OLCU); S0.save(f"{A}/demirci_tutunma2_resim_onizleme.png")
