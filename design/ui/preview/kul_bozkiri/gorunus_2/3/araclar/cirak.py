# Çırağın oyundaki gerçek kareleri: assets/character/player_demirci katmanlarını sırayla bindirir, yarıya indirir (1080p boyu)
import re
from functools import lru_cache
from PIL import Image
from sahne import P, res

A = P + "assets/character/player_demirci/"


@lru_cache(None)
def klip(ad):
    s = open(f"{A}clips/{ad}.tres", encoding="utf-8").read(); say = lambda k: [int(v) for v in re.search(k + r" = PackedInt32Array\(([^)]*)\)", s).group(1).split(",") if v.strip()]
    sira = [re.findall(r'"([a-z_]+)"', p) for p in re.findall(r"PackedStringArray\(([^)]*)\)", s.split("draw_orders = ")[1].split("\n")[0])]
    hucre = say("frame_cells") if "frame_cells" in s else []; ms = say("frame_ms"); b = [int(v) for v in re.search(r"bounds = Rect2i\(([^)]*)\)", s).group(1).split(",")]
    return dict(ms=ms, sira=sira, kare_sira=say("frame_orders"), hucre=hucre or list(range(len(ms))), sinir=b)


@lru_cache(None)
def katman(ad, hareket):
    s = open(f"{A}base/{ad}.tres", encoding="utf-8").read(); m = re.search(r'\[sub_resource[^\]]*id="s_' + hareket + r'"\](.*?)(?=\n\[|\Z)', s, re.S)
    if not m: return None
    g = m.group(1); hc = [int(v) for v in re.search(r"cell = Rect2i\(([^)]*)\)", g).group(1).split(",")]
    return f"{A}base/{ad}/{hareket}.png", int(re.search(r"columns = (\d+)", g).group(1)), hc


@lru_cache(None)
def cirak(hareket, i=0, sol=False, yalniz=None, boya=None):
    """Döner: resim, kökün (ayak noktası) resimdeki yeri. yalniz: tek katman (ör. 'ember')"""
    k = klip(hareket); x, y, w, h = k["sinir"]; x -= 2 + x % 2; y -= 2 + y % 2; w += 6 + w % 2; h += 6 + h % 2; w += w % 2; h += h % 2
    t = Image.new("RGBA", (w, h)); n = k["hucre"][i]
    for ad in k["sira"][k["kare_sira"][i]]:
        q = katman(ad, hareket)
        if q is None or (yalniz and ad != yalniz): continue
        yol, sut, (cx, cy, cw, ch) = q; r = res(yol); u, v = n % sut * cw, n // sut * ch
        if u + cw <= r.width and v + ch <= r.height: f = r.crop((u, v, u + cw, v + ch)); t.alpha_composite(boya(ad, f) if boya else f, (cx - x, cy - y))
    ox, oy = -x, -y
    if sol: t = t.transpose(Image.FLIP_LEFT_RIGHT); ox = w - ox
    return t.convert("RGBa").resize((w // 2, h // 2), Image.BOX).convert("RGBA"), (ox // 2, oy // 2)


if __name__ == "__main__":
    import sys
    o = Image.new("RGBA", (1900, 420), (205, 172, 97, 255)); x = 60
    for ad, n in (("idle", 1), ("run", 2), ("attack_1", 4), ("attack_1_rec", 1), ("attack_2", 3), ("attack_3", 3)):
        for i in range(n):
            f, (a, b) = cirak(ad, i); o.alpha_composite(f, (x - a if x - a > 0 else 0, 200 + (200 if ad.startswith("attack_2") or ad.startswith("attack_3") else 0) - b if 200 - b > 0 or ad.startswith("attack_") and False else max(0, 200 - b))); x += 130
    o.save(sys.argv[1]); print([klip(a)["ms"] for a in ("attack_1", "attack_1_rec", "attack_2", "attack_2_rec", "attack_3", "attack_3_rec")])
