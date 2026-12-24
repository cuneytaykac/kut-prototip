"""Koşu 4'ün oyun boyası (al gömlek, sürmeli önlük), bölge bölge. Kredisiz; oyuna ve ortak boya.py'ye dokunmaz. Kural demirci_kosu3_boya2 ile aynı.

Askı, bileklik ve boyun bu koşuda boyadan önce katman ayrımında (demirci_kosu4_katman) doğru yerine yazıldı; burada piksel taşınmaz.
python -B tools/demirci_kosu4_boya2.py <ortak not klasörü>
  → demirci_kosu4_al2/<katman>/NN.png, birlikte/  ve  demirci_kosu4_boya_sayfasi.png (38 kare)
"""
import os, sys
sys.dont_write_bytecode = True
T_ = os.path.dirname(os.path.abspath(__file__)); A = os.path.normpath(T_ + "/.."); sys.path[:0] = [T_]
import demirci_kosu4_katman as Q
import demirci_kosu3_boya2 as B
from PIL import Image, ImageDraw
from demirci_kosu3_boya import AD, SIRA
ELLE = {(9, "kol"): [((156, 163, 172, 174), 0, "deri")], (30, "kol"): [((181, 141, 189, 153), .10, "al")],
        (5, "uzak_kol"): [([(107, 153), (116, 151), (126, 145), (132, 146), (132, 169), (107, 169)], 0, "deri")], (6, "uzak_kol"): [((116, 159, 132, 170), 0, "deri")], (7, "uzak_kol"): [((124, 130, 138, 156), 0, "deri")],
        (31, "uzak_kol"): [((118, 157, 139, 179), 0, "deri")], (27, "uzak_kol"): [((174, 146, 190, 165), 0, "deri")],           # sırtın ardından görünen uzak bileklik
        (33, "uzak_kol"): [((99, 186, 118, 198), .36, "ten"), ((114, 183, 122, 194), .36, "ten")],                             # bulanık elin açık kenarı
        (10, "uzak_kol"): [((180, 146, 190, 158), 0, "al")], (26, "uzak_kol"): [([(178, 134), (193, 134), (193, 149), (187, 150), (182, 154), (178, 154)], 0, "al")]}
#                                                     # (kare, katman): [(kutu ya da çokgen, en az parlaklık, malzeme[, en çok parlaklık])]; gözle bulunan yerler


def kenar(ham, im):
    """Dirsek teninin açık kenarı kumaş sanılıp al olmuşsa geri al: parlak piksel, çevresinde boyanmamış ten."""
    a, b = ham.load(), im.load(); w, h = im.size; k = im.getbbox()
    if not k: return im
    for _ in range(2):
        g = [(x, y) for y in range(max(1, k[1]), min(h - 1, k[3])) for x in range(max(1, k[0]), min(w - 1, k[2])) if a[x, y][3] and a[x, y] != b[x, y] and max(a[x, y][:3]) >= 105 and sum(a[x + u, y + v][3] and a[x + u, y + v] == b[x + u, y + v] and max(a[x + u, y + v][:3]) >= 115 for u in (-1, 0, 1) for v in (-1, 0, 1)) >= 3]
        for n in g: b[n] = a[n]
    return im


def kare(n, elle=True):
    J = Q.eklem(n); r = {}
    for t in SIRA:
        y = f"{A}/demirci_kosu4_katman/{t}/{n:02d}.png"
        if not os.path.exists(y): continue
        im = Image.open(y).convert("RGBA")
        r[t] = kenar(im, B.kol(im, J["y" if t == "kol" else "u"], t == "uzak_kol", ELLE.get((n, t), ()) if elle else ())) if t in ("kol", "uzak_kol") else B.bas(im) if t == "bas" else B.cirak_kat(AD[t], im) if t in AD else im
    return r


if __name__ == "__main__":
    H = f"{A}/demirci_kosu4_al2"; Y = []
    for n in range(38):
        top = Image.new("RGBA", (Q.K.W, Q.K.H))
        for t, im in kare(n).items(): os.makedirs(f"{H}/{t}", exist_ok=True); im.save(f"{H}/{t}/{n:02d}.png"); top.alpha_composite(im)
        os.makedirs(f"{H}/birlikte", exist_ok=True); top.save(f"{H}/birlikte/{n:02d}.png"); Y.append(top)
    kut = (28, 20, 290, 330); s = 10; w, h = kut[2] - kut[0], kut[3] - kut[1]; b = 26; o = Image.new("RGB", (s * w, 4 * (h + b + 6) + 40), (22, 21, 26)); d = ImageDraw.Draw(o); yazi = B.yazi
    d.text((12, 20), "Yeni koşu (run_v3), 38 kare, oyun boyası. Çizim boyu 294 px; oyunda bunun yarısı görünür. Oyuna girmedi.", font=yazi(22), fill=(255, 214, 150), anchor="lm")
    for n in range(38):
        x, y = n % s * w, 40 + n // s * (h + b + 6); d.text((x + 6, y + 13), str(n), font=yazi(15), fill=(220, 215, 205), anchor="lm"); p = Image.new("RGB", (w - 2, h - 2), (205, 172, 97)); a = Y[n].crop(kut); p.paste(a, (0, 0), a); o.paste(p, (x, y + b))
    o.save(f"{A}/demirci_kosu4_boya_sayfasi.png"); print(o.size)
