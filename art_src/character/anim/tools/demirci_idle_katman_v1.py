"""Demirci çırağının beklemesi (nefes): duruşun 11 katmanını tam piksel kaydırır; yeni piksel uydurmaz, üretim gerektirmez.

Girdi : ../player_demirci/katman/<ad>.png (durus.py). Duruş değişirse bu betiği yeniden çalıştırmak yeter.
Çıktı : demirci_idle_katman/<ad>/NN.png, birlikte/NN.png, klip.json; demirci_idle_katman.gif, demirci_idle_katman_denetim.png
Çalıştır (anim klasöründe):  python tools/demirci_idle_katman.py
"""
import json, os, sys
from PIL import Image, ImageChops, ImageDraw
A = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); K = os.path.join(A, "..", "player_demirci")
sys.path.insert(0, K)
from durus import SIRA
DST = os.path.join(A, "demirci_idle_katman"); AYAK = (57, 297)
MS = [240, 200, 170, 170, 260, 260, 200, 190, 200, 250]
NEFES = [0, 0, 1, 2, 3, 3, 3, 2, 1, 1]       # göğüs ve baş kaç piksel yukarıda (2 px = ekranda 1 px)
KOL = [0] + NEFES[1:2] + NEFES[1:9]          # omuz ve kol bir kare gecikmeli
BAS_X = [0, 0, 0, 0, 1, 1, 1, 1, 0, 0]
ETEK = [0, 1, 1, 2, 2, 1, 0, -1, -1, 0]      # önlüğün eteği, en alttaki satırın yana kayması
UC = [0, 0, 1, 2, 3, 3, 2, 1, 0, -1]         # kuşağın sarkan ucu
KOR = [0, 0, 0, 1, 2, 2, 1, 1, 0, 0]         # parlaklık basamağı
BEL = 140                                    # kemerin (133-148) altında kalan satır: gövde buradan esner, dikiş görünmez
BOS = (0, 0, 0, 0)


def esnet(im, d):
    """BEL'in üstünü d piksel yukarı alır; açılan satırlara BEL satırını yineler."""
    o = im.copy(); o.paste(im.crop((0, d, im.width, BEL + 1)), (0, 0)); satir = im.crop((0, BEL, im.width, BEL + 1))
    for y in range(BEL - d + 1, BEL + 1): o.paste(satir, (0, y))
    return o


def salla(im, uc, ust, alt):
    """ust satırından aşağısını, alt satırında uc piksele varacak biçimde basamak basamak yana kaydırır."""
    o = im.copy()
    for y in range(ust, im.height):
        dx = round(uc * min(1, (y - ust) / (alt - ust)))
        if dx:
            r = im.crop((0, y, im.width, y + 1)); o.paste(BOS, (0, y, im.width, y + 1)); o.paste(r, (dx, y))
    return o


def kaydir(im, dx, dy):
    o = Image.new("RGBA", im.size); o.paste(im, (dx, dy)); return o


def parlat(im, n):
    """Kor'u açar: n=1 iç halkalar, n=2 dış halka da bir ton parlar. Koyu dış hat ve boyu değişmez."""
    o = im.copy(); p = o.load(); lum = lambda c: sum(c[:3]); ton = sorted({c[:3] for _, c in im.getcolors(9999) if c[3] and (c[0] - c[2] > 120 or lum(c) > 600)}, key=lum)
    for y in range(o.height):
        for x in range(o.width):
            c = p[x, y][:3]
            if p[x, y][3] and n and c in ton and (n == 2 or ton.index(c) > 0): p[x, y] = ton[min(len(ton) - 1, ton.index(c) + 1)] + (255,)
    return o


def delik(im):
    """Dışarıya bağlı olmayan saydam piksel sayısı."""
    m = Image.new("L", (im.width + 2, im.height + 2)); m.paste(im.getchannel("A"), (1, 1)); ImageDraw.floodfill(m, (0, 0), 128)
    return m.histogram()[0]


def main():
    L = {t: Image.open(f"{K}/katman/{t}.png").convert("RGBA") for t in SIRA}; H = []; renk = set()
    for t in SIRA + ("birlikte",): os.makedirs(f"{DST}/{t}", exist_ok=True)
    for i in range(len(MS)):
        d = NEFES[i]; F = dict(L)
        for t in ("bas", "yuz"): F[t] = kaydir(L[t], BAS_X[i], -d)
        F["gomlek"] = esnet(L["gomlek"], d); F["onluk"] = salla(esnet(L["onluk"], d), ETEK[i], 150, 244)
        F["kusak"] = salla(L["kusak"], UC[i], 150, 215); F["kor"] = parlat(kaydir(L["kor"], 0, -d), KOR[i]); F["kol"] = kaydir(L["kol"], 0, -KOL[i])
        q = Image.new("RGBA", L["kol"].size)
        for t in SIRA: F[t].save(f"{DST}/{t}/{i:02d}.png"); q.alpha_composite(F[t])
        q.save(f"{DST}/birlikte/{i:02d}.png"); H.append(q); renk |= {c for _, c in q.getcolors(99999)}
        assert all(v in (0, 255) for v in q.getchannel("A").tobytes()), "yarı saydam piksel"
        for t in SIRA: assert sum(v > 0 for v in F[t].getchannel("A").tobytes()) >= sum(v > 0 for v in L[t].getchannel("A").tobytes()), f"{t}: tuvalden taşan piksel"
        for yok in (None, "kol", "onluk", "kusak"):
            c = Image.new("RGBA", q.size); e = c.copy()
            for t in SIRA:
                if t != yok: c.alpha_composite(F[t]); e.alpha_composite(L[t])
            print(f"kare {i} {'tam' if not yok else yok + ' yok'}: delik {delik(c)} (duruşta {delik(e)})", end=" | ")
        print("üst", q.getbbox()[1], "alt", q.getbbox()[3])
    durus = Image.open(f"{K}/hedef_294.png").convert("RGBA")
    print("kare 0 duruşla aynı:", not ImageChops.difference(H[0], durus).getbbox(alpha_only=False), "| renk", len(renk), "| süre", sum(MS))
    json.dump({"sira": list(SIRA), "ms": MS, "ayak": AYAK}, open(f"{DST}/klip.json", "w"), indent=1)
    B = (54, 66, 62); G = []
    for q in H:                                                # solda 3 kat, sağda oyundaki boy (147 px)
        g = Image.new("RGB", (111 * 3 + 70, 900), B); z = q.resize((333, 900), 0); g.paste(z, (0, 0), z); k = q.resize((56, 150), Image.BOX); g.paste(k, (340, 742), k); G.append(g)
    G[0].save(DST + ".gif", save_all=True, append_images=G[1:], duration=MS, loop=0)
    s = Image.new("RGB", (5 * 333, 2 * 924), B); c = ImageDraw.Draw(s)
    for i, q in enumerate(H):
        x, y = i % 5 * 333, i // 5 * 924; z = q.resize((333, 900), 0); s.paste(z, (x, y + 24), z); c.text((x + 6, y + 6), f"{i}  {MS[i]} ms  nefes {NEFES[i]}", fill=(255, 230, 120))
    s.save(DST + "_denetim.png")


if __name__ == "__main__":
    main()
