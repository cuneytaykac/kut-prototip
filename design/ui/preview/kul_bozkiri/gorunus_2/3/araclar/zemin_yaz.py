# Odaların zemini (oyunun döşeme kurallarıyla) tek resim olarak yazılır: python zemin_yaz.py
import sys
from sahne import oda, zemin, S
for ad, od, ku, iz in (("a", "Steppe3_Climb", (276, 199), [("iz_kaburga", 470, 416)]), ("b", "Steppe1_Fight", (212, 2), [("iz_kaburga", 296, 224)])):
    if len(sys.argv) < 2 or ad in sys.argv[1]: 
        z = zemin(oda(od), ku, iz)
        if ad == "a": z.paste((0, 0, 0, 0), (420, 0, 700, 60))   # odada bir üst kattaki basamağın yalnız altı görünüyordu
        z.save(S + f"zemin_{ad}.png")
