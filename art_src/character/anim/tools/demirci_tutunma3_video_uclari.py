"""Tutunma videolarının başlangıç ve bitiş kareleri (yerelde; yükleme ayrı ve onaylı iştir).

960 x 960, 1 birim = 16 piksel (oyun karesi 2 kat), 60 birim geniş: 480p videoda figür yaklaşık 395 piksel boyda. Düz yeşil zemin, düz mavi blok, yalnız kendi palet renklerimiz.
B: taslak duruş → kopuş, bitişte aynalı jump_rise 00.   A: duvarın yanında jump_fall → asılı duruş (bitiş karesi B'den gelir).
"""
import sys, os, json
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from demirci_yesil_kare import A

YESIL, MAVI, KENAR, KAT = (3, 132, 53), (40, 90, 230), 960, 2
DUVAR_X, KOK_Y = 47, 54                     # duvar yüzü ve asılı duruşun kökü (birim, sol üstten)


def zemin():
    z = Image.new("RGB", (KENAR, KENAR), YESIL); z.paste(MAVI, (DUVAR_X * 16, 0, KENAR, KENAR)); return z


def oturt(z, im, kok, x, y):
    """im'in kök pikseli, karede (x, y) birimine gelir; tam kat büyütme, yumuşatma yok."""
    b = im.resize((im.width * KAT, im.height * KAT), Image.NEAREST); z.paste(b, (round(x * 16 - kok[0] * KAT), round(y * 16 - kok[1] * KAT)), b); return z


def kare(klip, n, ayna=False):
    k = json.load(open(f"{A}/demirci_{klip}_katman/klip.json", encoding="utf-8")); im = Image.open(f"{A}/demirci_{klip}_katman/birlikte/{n:02d}.png").convert("RGBA"); kx, ky = k["ayak"][:2]
    return (im.transpose(Image.FLIP_LEFT_RIGHT), (im.width - kx, ky)) if ayna else (im, (kx, ky))


if __name__ == "__main__":
    j = json.load(open(f"{A}/demirci_tutunma3_taslak_v1.json", encoding="utf-8")); t = Image.open(f"{A}/demirci_tutunma3_taslak_v1.png").convert("RGBA")
    oturt(zemin(), t, (j["duvar_piksel"], j["kok"][1]), DUVAR_X, KOK_Y).save(f"{A}/demirci_tutunma3_B_bas.png")
    im, kok = kare("jump_rise", 0, True); oturt(zemin(), im, kok, 18, KOK_Y - 4).save(f"{A}/demirci_tutunma3_B_son.png")
    im, kok = kare("jump_fall", 0); oturt(zemin(), im, kok, DUVAR_X - 13, KOK_Y).save(f"{A}/demirci_tutunma3_A_bas.png")
    print("tamam")
