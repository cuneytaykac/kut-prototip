"""Dash geçişlerinde başın ekrandaki yer değişimi (px, kaynak x 0,5) ve paketin kaynakla aynılığı; paketteki katmanlardan ölçülür."""
import demirci_kombo_video_oyun as K
from PIL import Image
def kutu(k, n):
    eski = K.KAT; K.KAT = ["head"]; K.oyun.cache_clear(); b = K.oyun(k, n).getbbox(); K.KAT = eski; K.oyun.cache_clear(); return (b[0] + b[2]) / 4, b[1] / 2
o = K.oyun("dash", 0); s = Image.open(f"{K.A}/demirci_dash_katman/birlikte/00.png"); assert o.crop(o.getbbox()).tobytes() == s.crop(s.getbbox()).tobytes(); print("paket = kaynak")
d = kutu("dash", 0); r = [kutu("run", n) for n in range(52)]; f = [(d[0] - x, d[1] - y) for x, y in r]
print("koşu (52 kare) ↔ dash: yatay %.1f..%.1f, dikey %.1f..%.1f" % (min(a for a, _ in f), max(a for a, _ in f), min(b for _, b in f), max(b for _, b in f)))
for a in (("run", 0), ("run", 1), ("idle", 0), ("jump_rise", 5), ("jump_fall", 0), ("attack_1_rec", 0)): x = kutu(*a); print(*a, "→ dash: yatay %.1f dikey %.1f" % (d[0] - x[0], d[1] - x[1]))
