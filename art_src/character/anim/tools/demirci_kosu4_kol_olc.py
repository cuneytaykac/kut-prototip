"""Koşuda kolların açısı: hedef manken, oyundaki 38 kare ve ham video. Yalnız okur.

Açılar (derece): üst kol 0 = dümdüz aşağı, + öne; dirsek = üst kolla ön kol arasındaki iç açı (180 = dümdüz kol).
Çizimde dirsek = kolun çıplak dirsek teninin ortası; ön kol = derinin (bileklik ve eldiven) ana ekseni; omuz = mankenin omuz eklemi (video onu izliyor).
Çalıştır (anim klasöründe):  python -B tools/demirci_kosu4_kol_olc.py
"""
import colorsys, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image
import demirci_kosu3_katman as K
A = K.A; N4 = K.N4; AL2 = f"{A}/demirci_kosu3_al2"; HAM = f"{A}/demirci_kosu3_katman"


def bolgeler(S):
    S = set(S); R = []
    while S:
        g = [S.pop()]
        for x, y in g:
            for a, b in N4:
                n = (x + a, y + b)
                if n in S: S.remove(n); g.append(n)
        R.append(g)
    return R


ort = lambda g: (sum(x for x, _ in g) / len(g), sum(y for _, y in g) / len(g))
aci = lambda a, b: math.degrees(math.atan2(b[0] - a[0], b[1] - a[1]))      # 0 aşağı, + öne


def eksen(g):
    mx, my = ort(g); xx = sum((x - mx) ** 2 for x, _ in g); yy = sum((y - my) ** 2 for _, y in g); xy = sum((x - mx) * (y - my) for x, y in g)
    return .5 * math.atan2(2 * xy, xx - yy), (mx, my)


def cizim(i, ad, a):
    """Bir karede bir kolun üst kol açısı, dirsek açısı ve elinin yeri (omuza göre, 147 piksellik boyda); görünmüyorsa None"""
    J = K.eklem(i); j = J[a]; h = Image.open(f"{HAM}/{ad}/{i:02d}.png").convert("RGBA"); b = Image.open(f"{AL2}/{ad}/{i:02d}.png").convert("RGBA"); k = b.getbbox()
    if not k: return None
    ph, pb = h.load(), b.load(); ten, deri = [], []
    for y in range(k[1], k[3]):
        for x in range(k[0], k[2]):
            c = pb[x, y]
            if c[3] < 8: continue
            t, s, v = colorsys.rgb_to_hsv(*(q / 255 for q in c[:3]))
            if c[:3] == ph[x, y][:3] and v > .5: ten.append((x, y))
            elif 18 / 360 < t < 50 / 360 and s > .3: deri.append((x, y))
    T = [g for g in bolgeler(ten) if len(g) >= 40]; D = max(bolgeler(deri), key=len, default=[])
    if not T or len(D) < 300: return None
    e = ort(min(T, key=lambda g: math.dist(ort(g), j["dirsek"])))
    if math.dist(e, j["dirsek"]) > 18: return None
    q, m = eksen(D); d = (math.cos(q), math.sin(q))
    if d[0] * (j["el"][0] - j["dirsek"][0]) + d[1] * (j["el"][1] - j["dirsek"][1]) < 0: d = (-d[0], -d[1])
    u = aci(j["omuz"], e); f = math.degrees(math.atan2(d[0], d[1])); uc = max(D + ten, key=lambda n: (n[0] - e[0]) * d[0] + (n[1] - e[1]) * d[1])
    return u, 180 - ((f - u + 180) % 360 - 180), ((uc[0] - j["omuz"][0]) / 2, (uc[1] - j["omuz"][1]) / 2), e


def manken(i, a):
    J = K.eklem(i); j = J[a]; u = aci(j["omuz"], j["dirsek"]); f = aci(j["dirsek"], j["el"]); return u, 180 - ((f - u + 180) % 360 - 180), ((j["el"][0] - j["omuz"][0]) / 2, (j["el"][1] - j["omuz"][1]) / 2)


def ozet(ad, L):
    V = [v for v in L if v]; u = [v[0] for v in V]; d = [v[1] for v in V]; x = [v[2][0] for v in V]; y = [v[2][1] for v in V]
    print(f"{ad:26s} görünen {len(V):2d}  üst kol {min(u):6.1f} .. {max(u):5.1f} (aralık {max(u)-min(u):5.1f})   dirsek {min(d):5.1f} .. {max(d):5.1f} (aralık {max(d)-min(d):4.1f})   el yatay {min(x):5.1f} .. {max(x):5.1f}  düşey {min(y):5.1f} .. {max(y):5.1f} px")


if __name__ == "__main__":
    for a, ad, isim in (("y", "kol", "yakın"), ("u", "uzak_kol", "uzak")):
        m = [manken(i, a) for i in range(38)]; c = [cizim(i, ad, a) for i in range(38)]; ozet(f"manken, {isim} kol", m); ozet(f"oyun kareleri, {isim} kol", c)
        if "-v" in sys.argv:
            for i in range(38): print(f"  {i:2d}  manken {m[i][0]:6.1f} {m[i][1]:6.1f}   çizim " + (f"{c[i][0]:6.1f} {c[i][1]:6.1f}  el {c[i][2][0]:5.1f} {c[i][2][1]:5.1f}" if c[i] else "görünmüyor"))
