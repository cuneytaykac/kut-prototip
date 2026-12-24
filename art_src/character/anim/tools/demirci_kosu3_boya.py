"""Yeni koşunun katmanlarını oyunun BUGÜNKÜ boyasıyla (al gömlek, al kuşak) boyar. Boya kuralı değiştirilmez: design/ui/preview/kul_bozkiri/gorunus_2/1/araclar/boya.py, cirak_kat.

Girdi : demirci_kosu3_katman/ . Çıktı: demirci_kosu3_al/<katman>/NN.png, birlikte/ . Yüz, kılıç, namlu ve kor boyanmaz.
Çalıştır (anim klasöründe):  python -B tools/demirci_kosu3_boya.py [kaynak klasörü] [çıktı klasörü]
"""
import glob, os, sys
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); girdi = sys.argv[1:]; sys.argv = [sys.argv[0], "1"]       # boya.py ilk eki takım numarası sayar
sys.path.insert(0, f"{A}/../../../design/ui/preview/kul_bozkiri/gorunus_2/1/araclar")
from PIL import Image
from boya import cirak_kat
AD = {"gomlek": "shirt", "kusak": "sash", "cizme": "boots", "pantolon": "trousers", "onluk": "apron", "kin": "scabbard", "kol": "arm", "uzak_kol": "arm_far", "bas": "head"}
SIRA = ["uzak_kol", "kin", "cizme", "pantolon", "bas", "yuz", "gomlek", "onluk", "kilic", "namlu", "kusak", "kor", "kol"]


def boya(kaynak, hedef):
    for f in sorted(glob.glob(f"{kaynak}/birlikte/*.png")):
        n = os.path.basename(f); top = None
        for t in SIRA:
            y = f"{kaynak}/{t}/{n}"
            if not os.path.exists(y): continue
            im = Image.open(y).convert("RGBA")
            if t in AD: im = cirak_kat(AD[t], im)
            os.makedirs(f"{hedef}/{t}", exist_ok=True); im.save(f"{hedef}/{t}/{n}"); top = top or Image.new("RGBA", im.size); top.alpha_composite(im)
        os.makedirs(f"{hedef}/birlikte", exist_ok=True); top.save(f"{hedef}/birlikte/{n}")
    print(hedef)


if __name__ == "__main__": boya(girdi[0] if girdi else f"{A}/demirci_kosu3_katman", girdi[1] if len(girdi) > 1 else f"{A}/demirci_kosu3_al")
