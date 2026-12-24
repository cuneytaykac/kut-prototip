"""Sıçrayış videosunun (demirci_sicrayis_v1, Seedance 2.0 Mini) denetim resimleri. Kredisiz, oyuna dokunmaz.

demirci_sicrayis_v1_manken_video.png  : manken | video | video üstünde mankenin çizgisi; yüklenme, kopuş, tutulan duruş, uçuş, iniş
demirci_sicrayis_v1_gorunus.png       : koşudaki çırak ile sıçrayıştaki yan yana (oyun boyası, aynı ölçek), başlar 3 kat, altta oyun boyunda gölgeler
python -B tools/demirci_sicrayis_kanit.py <ortak not klasörü> <manken kareleri klasörü (000-119.png, 640)>
"""
import os, sys
sys.dont_write_bytecode = True
T_ = os.path.dirname(os.path.abspath(__file__)); A = os.path.normpath(T_ + "/.."); NOT, MK = sys.argv[1:3]; sys.argv = ["x", NOT]; sys.path[:0] = [T_]
from PIL import Image, ImageChops, ImageDraw, ImageFilter
import demirci_sicrayis_hedef as H
from kontrast import yazi
from cirak import cirak
KOYU, ACIK, SARI, ZEMIN = (22, 21, 26), (220, 215, 205), (255, 214, 150), (205, 172, 97)
#      bölüm, video karesi, klipteki yeri
AGAC = [("yüklenme", 12, "0"), ("kopuş", 20, "1"), ("kopuş", 26, "2"), ("tutulan", 30, "4"), ("tutulan", 34, "9"), ("uçuş", 40, "15"), ("uçuş", 45, "18"), ("iniş", 50, "21"), ("iniş", 55, "28"), ("iniş", 59, "33")]
YAY = [("yüklenme", 75, "0"), ("kopuş", 79, "1"), ("kopuş", 80, "2"), ("tutulan", 82, "5"), ("tutulan", 85, "9"), ("toplanma", 92, "11"), ("toplanma", 97, "15"), ("açılma", 105, "23"), ("açılma", 110, "26"), ("iniş", 114, "28")]
es = lambda v: v if v < 62 else 114 if v >= 113 else v + (2 if v in (99, 100, 101, 102, 109, 110) else 1)      # videonun duruşu mankenin hangi karesinde (ölçüldü)


def yesilsiz(im):
    """Yeşil zemini atılmış maske"""
    r, g, b = im.convert("RGB").split(); m = ImageChops.subtract(g, ImageChops.lighter(r, b)); return m.point(lambda v: 0 if v > 26 else 255)


def manken_video():
    s = 236; o = Image.new("RGB", (10 * s, 2 * (3 * s + 58) + 44), KOYU); d = ImageDraw.Draw(o)
    d.text((12, 22), "Sıçrayış: üstte manken, ortada video (Seedance 2.0 Mini), altta videonun üstünde mankenin dış çizgisi (mavi)", font=yazi(24), fill=SARI, anchor="lm")
    for r, (ad, L) in enumerate((("Ağaç", AGAC), ("Yay", YAY))):
        y0 = 44 + r * (3 * s + 58)
        for j, (b, v, k) in enumerate(L):
            m = Image.open(f"{MK}/{es(v):03d}.png").convert("RGB"); w = Image.open(f"{A}/demirci_sicrayis_v1_frames/{v:03d}.png").convert("RGB"); kut = (60, 40, 600, 580)
            c = yesilsiz(m); c = ImageChops.subtract(c.filter(ImageFilter.MaxFilter(3)), c.filter(ImageFilter.MinFilter(3))); u = w.copy(); u.paste((60, 120, 255), (0, 0), c)
            for q, im in enumerate((m, w, u)): o.paste(im.crop(kut).resize((s - 4, s - 4), Image.LANCZOS), (j * s + 2, y0 + 54 + q * s))
            d.text((j * s + 8, y0 + 14), f"{ad}, {b}" if j == 0 or L[j - 1][0] != b else b, font=yazi(19), fill=SARI, anchor="lm"); d.text((j * s + 8, y0 + 38), f"klip karesi {k}, video {v}", font=yazi(15), fill=ACIK, anchor="lm")
    y = f"{A}/demirci_sicrayis_v1_manken_video.png"; o.save(y); print(y, o.size)


def gorunus():
    def al(kl, n): return Image.open(f"{A}/{kl}/birlikte/{n:02d}.png").convert("RGBA")
    ust = [("Koşu (oyundaki)", al("demirci_kosu4_al2", 4)), ("Koşu (oyundaki)", al("demirci_kosu4_al2", 14)), ("Ağaç 0", al("demirci_sicrayis_agac_al", 0)), ("Ağaç 6", al("demirci_sicrayis_agac_al", 6)), ("Ağaç 20", al("demirci_sicrayis_agac_al", 20)),
           ("Yay 0", al("demirci_sicrayis_yay_al", 0)), ("Yay 6", al("demirci_sicrayis_yay_al", 6)), ("Yay 16", al("demirci_sicrayis_yay_al", 16)), ("Yay 27", al("demirci_sicrayis_yay_al", 27))]
    ust = [(a, im.crop(im.getbbox())) for a, im in ust]; w = 300; o = Image.new("RGB", (9 * w, 44 + 30 + 310 + 34 + 270 + 34 + 170), KOYU); d = ImageDraw.Draw(o)
    d.text((12, 22), "Çırağın görünüşü: soldaki iki kare oyundaki koşu, ötekiler yeni sıçrayış. Hepsi aynı ölçekte (çizim boyu 294 piksel), oyunun al boyasıyla", font=yazi(24), fill=SARI, anchor="lm")
    for j, (a, im) in enumerate(ust): p = Image.new("RGB", (w - 4, 306), ZEMIN); p.paste(im, ((w - 4 - im.width) // 2, 302 - im.height), im); o.paste(p, (j * w + 2, 74)); d.text((j * w + 8, 60), a, font=yazi(18), fill=ACIK, anchor="lm")
    y = 74 + 310; d.text((12, y + 17), "Başlar, 3 kat büyük", font=yazi(18), fill=ACIK, anchor="lm")
    for j, (kl, n) in enumerate((("demirci_kosu4_katman", 4), ("demirci_kosu4_katman", 14), ("demirci_sicrayis_agac_katman", 0), ("demirci_sicrayis_agac_katman", 6), ("demirci_sicrayis_agac_katman", 20), ("demirci_sicrayis_yay_katman", 0), ("demirci_sicrayis_yay_katman", 6), ("demirci_sicrayis_yay_katman", 16), ("demirci_sicrayis_yay_katman", 27))):
        b = Image.open(f"{A}/{kl}/bas/{n:02d}.png").getbbox(); kl2 = kl.replace("kosu4_katman", "kosu4_al2").replace("_katman", "_al"); im = al(kl2, n).crop((b[0] - 6, b[1] - 6, b[0] + 92, b[1] + 82)); im = im.resize((im.width * 3, im.height * 3), Image.NEAREST); p = Image.new("RGB", (w - 4, 266), ZEMIN); p.paste(im, (0, 0), im); o.paste(p, (j * w + 2, y + 34))
    y += 34 + 270; d.text((12, y + 17), "Oyun boyunda (147 piksel) düz gölge: bugünkü sıçrayış (dash duruşu), koşu, ağaç fırlama, ağaç iniş, yay fırlama, yay toplanma, yay iniş, düşüş", font=yazi(18), fill=ACIK, anchor="lm")
    def yarim(im): return im.convert("RGBa").resize((im.width // 2, im.height // 2), Image.BOX).convert("RGBA")
    G = [cirak("dash", 0)[0], cirak("run_v3", 4)[0], yarim(al("demirci_sicrayis_agac_al", 6)), yarim(al("demirci_sicrayis_agac_al", 24)), yarim(al("demirci_sicrayis_yay_al", 6)), yarim(al("demirci_sicrayis_yay_al", 16)), yarim(al("demirci_sicrayis_yay_al", 27)), cirak("jump_fall", 2)[0]]
    for j, im in enumerate(G): im = im.crop(im.getbbox()); p = Image.new("RGB", (w - 4, 166), ZEMIN); p.paste((20, 18, 22), ((w - 4 - im.width) // 2, 162 - im.height), im.getchannel("A").point(lambda v: 255 if v > 127 else 0)); o.paste(p, (j * w + 2, y + 34))
    y = f"{A}/demirci_sicrayis_v1_gorunus.png"; o.save(y); print(y, o.size)


if __name__ == "__main__": manken_video(); gorunus()
