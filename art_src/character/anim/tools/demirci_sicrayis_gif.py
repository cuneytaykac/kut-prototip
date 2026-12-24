"""Sıçrayışın GIF'i, OYUN HIZINDA ve oyunun uzaklığında: üstte bugün, altta yeni kareler. Sahne, yol, nesnenin bükülmesi ve 35 ms'lik duraklama demirci_sicrayis_hedef.py'ninkiyle aynı; yalnız manken yerine videodan çevrilen çırak konur. Kredisiz.
python -B tools/demirci_sicrayis_gif.py <ortak not klasörü> [ham: boyasız kareler] [son: çıktının adına ek]   → demirci_sicrayis_{agac,yay}_{oyun}.gif, _yavas.gif
"""
import os, sys
sys.dont_write_bytecode = True
T = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [T]; AR = sys.argv[1:]; sys.argv = [sys.argv[0], AR[0]]
from functools import lru_cache
from PIL import Image
import demirci_sicrayis_hedef as H
A, S, KOK = os.path.join(T, ".."), H.S, (200, 390); HAM = "ham" in AR; EK = next((a for a in AR[1:] if a != "ham"), "oyun")
eski = H.oyuncu


def oyuncu(ad, n):
    if ad == "bugun" or n < 0 or n >= S.KARE: return eski(ad, n)
    im = Image.open(f"{A}/demirci_sicrayis_{ad}_kare/{n:02d}.png" if HAM else f"{A}/demirci_sicrayis_{ad}_al/birlikte/{n:02d}.png").convert("RGBA"); w, h = im.size
    return im.convert("RGBa").resize((w // 2, h // 2), Image.BOX).convert("RGBA"), (KOK[0] // 2, KOK[1] // 2), S.kok(n)


if __name__ == "__main__":
    H.oyuncu = oyuncu; H.resimler = lru_cache(None)(oyuncu); H.KOLR = ((214, 44, 44), (44, 52, 70))
    for ad, nes, y in (("agac", "leap_tree", "ağaç"), ("yay", "leap_bow", "yay")): H.film(nes, (("bugun", f"Bugün, {y}"), (ad, f"Yeni, {y}")), f"{A}/demirci_sicrayis_{ad}_{EK}")
