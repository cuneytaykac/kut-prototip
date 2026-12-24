"""Onaylı karelerdeki karakter renklerini oyunun kopyasına taşır; kaynak her seferinde asıl projenin gri kareleridir.
python -B karakter_al.py dusman | okcu | domuz | cirak   (Okçu'nun börk ve sadağı ayrı: okcu_isaret.py)"""
import glob, os, sys
sys.argv, SEC = [sys.argv[0], "1"], sys.argv[1:]        # boya.py ilk eki takım numarası sayar
from PIL import Image, ImageChops, ImageDraw, ImageStat
from boya import TABLO, cirak_kat
from renk import rampa
A = os.path.dirname(os.path.abspath(__file__)) + "/"; ASIL = A + "../../../../../../../assets/character/"
YENI = os.environ.get("KUT_OYUN", "C:/Users/User/AppData/Local/Temp/kut_ses/gorunus_1") + "/assets/character/"
T = TABLO["1"]; ac = lambda y: Image.open(ASIL + y + ".png").convert("RGBA")


def yaz(y, im): os.makedirs(os.path.dirname(YENI + y), exist_ok=True); im.save(YENI + y + ".png", optimize=True)
def hucreler(im, a, b):
    w, h = im.width // a, im.height // b
    for i in range(a * b): yield i, (i % a * w, i // a * h, i % a * w + w, i // a * h + h)
def gri(im, k=4):
    s = Image.new("RGBA", im.size, (128, 128, 128, 255)); s.alpha_composite(im); return s.convert("L").resize((im.width // k, im.height // k), Image.BOX)


def ara(kare, kalip, k=4, bolge=None):
    """Kalıbın karede en iyi oturduğu yer (tam boyda sol üst) ve hatası"""
    g = gri(kare, k); w, h = kalip.size; b = bolge or kare.getbbox(); eniyi = (1e9, 0, 0)
    for y in range(max(0, b[1] // k - 3), min(g.height - h, b[3] // k - h + 3) + 1):
        for x in range(max(0, b[0] // k - 3), min(g.width - w, b[2] // k - w + 3) + 1):
            e = ImageStat.Stat(ImageChops.difference(g.crop((x, y, x + w, y + h)), kalip)).sum[0]
            if e < eniyi[0]: eniyi = (e, x, y)
    return eniyi[1] * k, eniyi[2] * k, eniyi[0] / w / h


def dusman():
    G = (192, 68); d = ac("kormos/idle"); ilk = d.crop(next(iter(hucreler(d, 4, 3)))[1]); kalip = gri(ilk.crop((G[0] - 32, G[1] - 28, G[0] + 32, G[1] + 36)))
    for ad, a, b in (("idle", 4, 3), ("hurt", 4, 1), ("walk", 6, 4), ("settle", 4, 2), ("attack", 4, 4), ("parry_reel", 5, 6)):
        im = ac(f"kormos/{ad}"); yeni = rampa(im, T["dusman"]); yuz = rampa(im, T["yuz"]); m = Image.new("L", im.size); goz = ac(f"kormos/{ad}_eye_glow") if ad in ("walk", "settle", "attack") else None; en = 0; sap = 0
        for i, k in hucreler(im, a, b):
            f = im.crop(k)
            if not f.getbbox(): continue
            isik = goz.crop(k).getbbox() if goz else None
            if isik: cx, cy = (isik[0] + isik[2]) / 2, (isik[1] + isik[3]) / 2
            if not isik or i % 5 == 0:
                x, y, e = ara(f, kalip); X, Y = x + 32, y + 28; en = max(en, e)
                if isik: sap = max(sap, abs(X - cx), abs(Y - cy))
                else: cx, cy = X, Y
            ImageDraw.Draw(m).ellipse((k[0] + cx - 26, k[1] + cy - 8, k[0] + cx + 26, k[1] + cy + 34), fill=255)
        yaz(f"kormos/{ad}", Image.composite(yuz, yeni, m)); print(ad, "en kötü eşleşme %.0f, göz ışığından sapma %.0f px" % (en, sap))


def domuz():
    for ad in ("body", "bare_face", "bare_death"): yaz(f"domuz/{ad}", rampa(ac(f"domuz/{ad}"), T["domuz"]))


def okcu():
    for ad in ("idle", "walk", "attack", "hurt", "attack_arms", "attack_belly", "attack_legs"): yaz(f"kormos_archer/{ad}", rampa(ac(f"kormos_archer/{ad}"), T["okcu"]))


def cirak():
    for f in sorted(glob.glob(ASIL + "player_demirci/base/*/*.png")):
        y = f.replace("\\", "/").split("assets/character/")[1][:-4]; ad = y.split("/")[2]
        if ad in ("shirt", "sash", "boots", "trousers", "apron", "scabbard", "arm", "arm_far", "head"): yaz(y, cirak_kat(ad, Image.open(f).convert("RGBA")))
    print("çırak")


if __name__ == "__main__":
    for s in SEC: globals()[s]()
