"""Kombo videosunun başlangıç görselini oyun boyuna indirir (demirci_resim_kare.py'nin yöntemi) ve önizler.

Girdi : demirci_kombo_baslangic_v1.png. Ölçek, baş boyu beklemedekiyle aynı olsun diye elle ölçülen iki noktadan gelir.
Çıktı : demirci_kombo_baslangic_kare.png, demirci_kombo_baslangic_onizleme.png (solda üretilen, ortada indirilmiş, sağda bekleme)
Çalıştır (anim klasöründe):  python tools/demirci_kombo_baslangic.py [olc]
"""
import json, math, sys
from PIL import Image, ImageDraw, ImageFont
import demirci_resim_kare as K
from demirci_resim_kare import A, zemin, figurler, paletler, indir
K.W, K.H = 420, 340
# Kaynak görselde elle okunan noktalar: baş (tepe, çene), kor, kabza ucu, namlu dibi, namlu ucu
N = json.load(open(f"{A}/demirci_kombo_baslangic.json")) if sys.argv[1:] != ["olc"] else None

if __name__ == "__main__":
    im = Image.open(f"{A}/demirci_kombo_baslangic_v1.png").convert("RGB"); m = zemin(im, 10 ** 9); kutu = figurler(m)      # namlunun grisi zemine yakın: çizgiyle kapalı alan zemin sayılmaz
    print(im.size, "zemin", im.getpixel((8, 8)), kutu)
    if N:
        x0, y0, x1, y1 = kutu[0]; S = (N["cene"] - N["tepe"]) / N["bas_boy"]; sol, ust = (x0 + x1) / 2 - 210 * S, y1 - 325 * S; g, k = paletler(); kor = [(N["kor"][0] - sol) / S, (N["kor"][1] - ust) / S]; o = indir(im, m, S, sol, ust, kor, g, k)
        celik = [(v, v + 1, v + 4) for v in range(90, 236, 18)] + [c for c in g if sum(c) < 130]; a = Image.new("L", im.size); ImageDraw.Draw(a).polygon([tuple(n) for n in N["namlu"]], fill=255); a = a.load(); p = im.load()
        for y in range(K.H):                                # oyun paletinde açık çelik yok ve namlu zemine yakın: yalnız namlu kaynaktan gri basamaklara iner
            for x in range(K.W):
                v = [p[e, j] for j in range(int(ust + y * S), int(ust + (y + 1) * S)) for e in range(int(sol + x * S), int(sol + (x + 1) * S)) if 0 <= e < im.width and 0 <= j < im.height and a[e, j]]
                if len(v) > 30: dk = [c for c in v if sum(c) < 130]; u = dk if len(dk) >= len(v) / 2 else [c for c in v if sum(c) >= 130]; c = tuple(sorted(q[t] for q in u)[len(u) // 2] for t in range(3)); o.putpixel((x, y), min(celik, key=lambda q: sum((q[t] - c[t]) ** 2 for t in range(3))) + (255,))
        o.save(f"{A}/demirci_kombo_baslangic_kare.png"); b = o.getbbox()
        uz = lambda a, b: math.dist(N[a], N[b]) / S
        print("ölçek", round(S, 3), "kutu", b, "boy", b[3] - b[1], "kılıç", round(uz("kabza", "uc")), "namlu", round(uz("dip", "uc")), "boya oranı", round(math.dist(N["kabza"], N["uc"]) / (y1 - y0), 2))
        z = (150, 151, 156); H2 = 680; p = Image.new("RGB", (H2 + 840 + 460, H2 + 34), z); p.paste(im.resize((H2, H2), Image.LANCZOS), (0, 34)); d = ImageDraw.Draw(p); d.font = ImageFont.truetype("arial.ttf", 20)
        q = o.resize((840, 680), 0); p.paste(q, (H2, 34), q); i = Image.open(f"{A}/demirci_idle_katman/birlikte/00.png"); c = i.getbbox(); i = i.crop(c); i = i.resize((i.width * 2, i.height * 2), 0); p.paste(i, (H2 + 840 + 120, 34 + 650 - i.height), i)
        for x, t in ((10, "üretilen"), (H2 + 10, "oyun boyuna inmiş (2 kat)"), (H2 + 850, "oyundaki bekleme (2 kat)")): d.text((x, 8), t, fill=(20, 20, 20))
        p.save(f"{A}/demirci_kombo_baslangic_onizleme.png")
