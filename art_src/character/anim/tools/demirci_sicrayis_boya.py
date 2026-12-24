"""Sıçrayışın iki klibinin oyun boyası (al gömlek, sürmeli önlük), bölge bölge. Kredisiz; oyuna ve ortak boya.py'ye dokunmaz. Kural koşununkiyle aynı (demirci_kosu3_boya2, demirci_kosu4_boya2).
python -B tools/demirci_sicrayis_boya.py <ortak not klasörü> [agac|yay]
  → demirci_sicrayis_{agac,yay}_al/<katman>/NN.png, birlikte/  ve  demirci_sicrayis_{ad}_boya_sayfasi.png (34 kare)
"""
import math, os, sys
sys.dont_write_bytecode = True
T_ = os.path.dirname(os.path.abspath(__file__)); A = os.path.normpath(T_ + "/.."); sys.path[:0] = [T_]; AR = sys.argv[2:]
import demirci_kosu3_boya2 as B
import demirci_sicrayis_katman as M
from PIL import Image, ImageDraw
from demirci_kosu3_boya import AD, SIRA
ELLE = {"agac": {(14, "kol"): [((264, 182, 276, 197), .45, "ten")]},
        "yay": {(10, "uzak_kol"): [([(262, 240), (262, 262), (240, 262), (240, 255), (256, 243)], .28, "al")], (12, "kol"): [([(281, 232), (290, 232), (298, 240), (298, 243), (288, 244), (281, 242)], .28, "al")], (13, "kol"): [([(289, 220), (302, 228), (302, 231), (296, 231), (291, 235), (289, 232)], .28, "al")],
                (14, "kol"): [([(290, 214), (303, 220), (303, 223), (297, 223), (292, 230), (290, 230)], .28, "al")], (15, "uzak_kol"): [([(284, 203), (304, 213), (304, 219), (292, 224), (284, 222)], .28, "al")], (16, "uzak_kol"): [([(284, 203), (304, 213), (304, 219), (292, 224), (284, 222)], .28, "al")],
                (17, "kol"): [([(290, 200), (305, 207), (305, 211), (297, 212), (292, 217), (290, 214)], .28, "al")], (18, "kol"): [([(290, 200), (305, 207), (305, 211), (297, 212), (292, 217), (290, 214)], .28, "al")], (19, "kol"): [([(289, 201), (304, 207), (304, 211), (296, 212), (291, 217), (289, 214)], .28, "al")],
                (21, "uzak_kol"): [([(289, 188), (296, 188), (296, 194), (289, 194)], .5, "ten")], (22, "kol"): [([(253, 202), (278, 211), (278, 218), (262, 214), (253, 209)], .28, "al")], (24, "kol"): [([(212, 203), (233, 203), (233, 212), (226, 212), (222, 209), (212, 210)], .28, "al")],
                (12, "uzak_kol"): [([(275, 222), (284, 224), (298, 236), (298, 243), (285, 244), (275, 244)], .28, "al")], (20, "uzak_kol"): [((283, 194, 289, 206), .28, "al")], (22, "uzak_kol"): [((275, 183, 288, 195), .28, "al"), ([(286, 194), (290, 194), (293, 206), (293, 212), (286, 210)], .5, "ten")], (25, "uzak_kol"): [((271, 168, 284, 181), .28, "al")], (27, "uzak_kol"): [((269, 161, 281, 175), .28, "al")]}}
#                                                     # {(kare, katman): [(kutu ya da çokgen, en az parlaklık, malzeme[, en çok parlaklık])]}; gözle bulunan yerler
AL = {tuple(c) for c in B.T["al"]} if isinstance(B.T["al"], (list, tuple)) else {tuple(c) for c in B.T["al"].values()}


def bilek(ham, im, j, uzak, elle=()):
    """Dirsekten sonra al olmaz: bilekliğin açık kenarı deridir. Uzak elin gölgede kalan yeri de tendir."""
    a, b = ham.load(), im.load(); k = im.getbbox(); el = [B.icinde(q[0], im.size) for q in elle if q[2] == "al" and isinstance(q[0], list)]
    if not k: return im
    for y in range(k[1], k[3]):
        for x in range(k[0], k[2]):
            if not a[x, y][3] or a[x, y] == b[x, y]: continue
            p, u = B.K.parca((x, y), j["omuz"], j["dirsek"]); q, w = B.K.parca((x, y), j["dirsek"], j["el"]); s = u if p < q else 1 + max(0, w); c = a[x, y][:3]
            if any(q((x, y)) for q in el): continue
            if uzak and max(c) >= 90 and (s > 1.6 or math.dist((x, y), j["el"]) < 11): b[x, y] = a[x, y]     # bilekliğin en açık tonu 87
            elif s > 1.2 and b[x, y][:3] in AL: b[x, y] = tuple(B.T["deri"][min(255, round(B.L_(c) * 1.35))]) + (255,)
    return im


def kenar(ham, im):
    """Dirsek teninin açık kenarı kumaş sanılıp al olmuşsa geri al: parlak piksel, çevresinde boyanmamış ten."""
    a, b = ham.load(), im.load(); w, h = im.size; k = im.getbbox()
    if not k: return im
    for _ in range(2):
        g = [(x, y) for y in range(max(1, k[1]), min(h - 1, k[3])) for x in range(max(1, k[0]), min(w - 1, k[2])) if a[x, y][3] and a[x, y] != b[x, y] and max(a[x, y][:3]) >= 105 and sum(a[x + u, y + v][3] and a[x + u, y + v] == b[x + u, y + v] and max(a[x + u, y + v][:3]) >= 115 for u in (-1, 0, 1) for v in (-1, 0, 1)) >= 3]
        for n in g: b[n] = a[n]
    return im


def kare(ad, n):
    J = M.eklem(ad, n, M.pikseller(ad, n)); r = {}
    for t in SIRA:
        y = f"{A}/demirci_sicrayis_{ad}_katman/{t}/{n:02d}.png"
        if not os.path.exists(y): continue
        im = Image.open(y).convert("RGBA"); r[t] = bilek(im, kenar(im, B.kol(im, J["y" if t == "kol" else "u"], t == "uzak_kol", ELLE[ad].get((n, t), ()))), J["y" if t == "kol" else "u"], t == "uzak_kol", ELLE[ad].get((n, t), ())) if t in ("kol", "uzak_kol") else B.bas(im) if t == "bas" else B.cirak_kat(AD[t], im) if t in AD else im
    return r


def sayfa(ad, Y, cikti, s=9):
    K = [a.getbbox() for a in Y.values()]; w, h = max(k[2] - k[0] for k in K) + 12, max(k[3] - k[1] for k in K) + 12; b = 24; o = Image.new("RGB", (s * w, -(-len(Y) // s) * (h + b) + 40), (22, 21, 26)); d = ImageDraw.Draw(o)
    d.text((12, 20), f"Sıçrayış, {'ağaç' if ad == 'agac' else 'yay'}: {len(Y)} kare, oyun boyası. Çizim boyu 294 px; oyunda bunun yarısı görünür. Oyuna girmedi.", font=B.yazi(22), fill=(255, 214, 150), anchor="lm")
    for j, (n, a) in enumerate(Y.items()): k = a.getbbox(); x, y = j % s * w, 40 + j // s * (h + b); d.text((x + 6, y + 12), str(n), font=B.yazi(15), fill=(220, 215, 205), anchor="lm"); p = Image.new("RGB", (w - 2, h - 2), (205, 172, 97)); a = a.crop((k[0] - 6, k[1] - 6, k[0] - 6 + w - 2, k[1] - 6 + h - 2)); p.paste(a, (0, 0), a); o.paste(p, (x, y + b))
    o.save(cikti); print(cikti, o.size)


if __name__ == "__main__":
    for ad in [a for a in AR if a in ("agac", "yay")] or ("agac", "yay"):
        H = f"{A}/demirci_sicrayis_{ad}_al"; Y = {}
        for n in range(34):
            top = Image.new("RGBA", (M.W, M.H))
            for t, im in kare(ad, n).items(): os.makedirs(f"{H}/{t}", exist_ok=True); im.save(f"{H}/{t}/{n:02d}.png"); top.alpha_composite(im)
            os.makedirs(f"{H}/birlikte", exist_ok=True); top.save(f"{H}/birlikte/{n:02d}.png"); Y[n] = top
        sayfa(ad, Y, f"{A}/demirci_sicrayis_{ad}_boya_sayfasi.png")
