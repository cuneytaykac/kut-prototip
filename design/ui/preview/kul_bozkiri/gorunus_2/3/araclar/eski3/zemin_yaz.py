# Odaların zemini (oyunun döşeme kurallarıyla) tek resim olarak yazılır: python zemin_yaz.py
import sys
from sahne import oda, zemin, S
for ad, od, ku, iz in (("a", "Steppe3_Climb", (276, 199), [("iz_teker", 352, 434), ("iz_kaburga", 470, 416), ("iz_zincir", 594, 430)]), ("b", "Steppe1_Fight", (212, 2), [("iz_kaburga", 296, 224), ("iz_zincir", 520, 247)])):
    if len(sys.argv) < 2 or ad in sys.argv[1]: zemin(oda(od), ku, iz).save(S + f"zemin_{ad}.png")
