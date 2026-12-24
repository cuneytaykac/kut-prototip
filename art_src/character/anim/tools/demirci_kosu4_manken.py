"""Koşunun yeni KOL hedefi: demirci_kosu3_manken'in aynısı, yalnız iki kol ve omuzların yeri değişir. Yalnız örnek; oyuna girmez. Kredisiz.

Bacak, gövde, baş, basışlar, tur (38 kare) ve yer aynen eski manken; betik bunu sayıyla denetler.
Neden: eski hedefte dirsek hep 71-101 derece arasında kilitliydi, iki kol birbirinin tam aynasıydı (kullanıcı, 24 Aralık: "koşuda kollar hâlâ robotik gibi").
Ölçüt (kullanıcı, 24 Aralık): "yavaşken güzel ama bizim oyunda bu kadar yavaş değil": tur oyunda 633 ms. Bu yüzden az sayıda iri duruş, uçlarda kısa kalış, büyük yay.
Kural: kol karşı bacakla gider; dirsek önden gider, el arkadan gelir; arkada kol dirsekten açılır, öne gelirken kapanır, önde yumruk gövdenin dışına çıkar.
İki hâl var: kosu (ilk taslak: yalnız kol) ve kosu_omuz (önerilen: kol + omuz ve göğüs; göğüslük koyu gri, omuzlarla döner).
python -B tools/demirci_kosu4_manken.py [çıktı klasörü] [kol | omuz]   → 00..85.png, manken_sayfa.png, ölçü yazısı (varsayılan: omuz)
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import demirci_kosu3_manken as M
from PIL import Image, ImageDraw

ESKI = M.kosu
ARKA = .855                                         # yakın kolun en arkada olduğu evre: iki bacağın en açık olduğu an
# kolun turu: 0 = kol en arkada, .5 = karşı kol en arkada. (evre, üst kol açısı: + öne) ve (evre, dirseğin iç açısı: 180 = düz kol)
UST = [(0, -70), (.07, -62), (.14, -42), (.22, -10), (.30, 20), (.38, 40), (.46, 49), (.52, 48), (.59, 36), (.67, 10), (.75, -20), (.83, -46), (.91, -64)]
DIR = [(0, 124), (.06, 110), (.13, 90), (.21, 73), (.29, 66), (.37, 69), (.45, 80), (.52, 92), (.59, 98), (.67, 104), (.75, 118), (.83, 133), (.90, 138), (.96, 133)]
OMUZ = .060                                         # omuzların öne arkaya kayması (boy); eskisi .046


def egri(K, p):
    """Dönen, taşmayan yumuşak eğri (Fritsch-Carlson): uçlarda durur, ara noktalarda fazladan salınmaz"""
    p %= 1; n = len(K); X = [k[0] for k in K]; Y = [k[1] for k in K]; h = [(X[(i + 1) % n] - X[i]) % 1 for i in range(n)]; e = [(Y[(i + 1) % n] - Y[i]) / h[i] for i in range(n)]; m = []
    for i in range(n):
        a, b = e[i - 1], e[i]; ha, hb = h[i - 1], h[i]
        m.append(0 if a * b <= 0 else 3 * (ha + hb) / ((2 * hb + ha) / a + (hb + 2 * ha) / b))
    for i in range(n):
        t = (p - X[i]) % 1
        if t < h[i] or i == n - 1:
            t /= h[i]; j = (i + 1) % n
            return (2 * t ** 3 - 3 * t * t + 1) * Y[i] + (t ** 3 - 2 * t * t + t) * h[i] * m[i] + (-2 * t ** 3 + 3 * t * t) * Y[j] + (t ** 3 - t * t) * h[i] * m[j]


def kol(f): return egri(UST, f), 180 - egri(DIR, f)


def kosu(p):
    """Eski turun aynısı; yalnız kollar (yko, uko) ve omuzların yeri (yo, uo) yeni"""
    s = math.cos(2 * math.pi * (p - ARKA)); return dict(ESKI(p), yo=-.012 - OMUZ * s, uo=.012 + OMUZ * s, yko=kol(p - ARKA), uko=kol(p - ARKA + .5))


# Üçüncü hâl (Şef'in denetimi, 24 Aralık): omuzlar kolu sürükler, göğüs döner. Baş, kalça ve bacak yine aynı.
OMUZ_B = .074                                       # omuzların öne arkaya kayması (boy)
ONCE = .040                                         # omuz koldan bu kadar önce döner (tur): kolu gövde sürükler, el en sonda kalır
IN = .014                                           # basan ayağın omzu bu kadar iner, öteki kalkar (boy)


def kosu_omuz(p):
    s = math.cos(2 * math.pi * (p - ARKA + ONCE)); y = math.cos(2 * math.pi * (p - M.S / 2)); return dict(kosu(p), yo=-.012 - OMUZ_B * s, uo=.012 + OMUZ_B * s, yoy=-IN * y, uoy=IN * y)


M.kosu = kosu                                       # poz() ve gerisi yeni kolları kullanır
KOLLAR = ("yo", "uo", "yko", "uko", "yoy", "uoy")


def eski_poz(n):
    M.kosu = ESKI
    try: return M.poz(n)
    finally: M.kosu = kosu


def ayni_mi():
    """86 karenin hepsinde kollar dışındaki her sayı eskisiyle aynı mı"""
    return max(abs(a - b) for n in range(M.KARE) for k, v in M.poz(n).items() if k not in KOLLAR for a, b in (zip(v, eski_poz(n)[k]) if isinstance(v, tuple) else [(v, eski_poz(n)[k])]))


def olc(kosu_, a, adim=38):
    """Bir turda: üst kol, dirsek ve elin yolu (147 piksel boyda, omuza göre ve gövdeye göre)"""
    u, d, el = [], [], []
    for i in range(adim):
        z = kosu_(i / adim); J = M.eklem(z); q, f = z[a + "ko"]; u.append(q); d.append(180 - f); el.append((J[a]["el"][0] * 147, J[a]["el"][1] * 147))
    yol = [math.dist(el[i], el[(i + 1) % adim]) for i in range(adim)]
    return dict(ust=(min(u), max(u)), dirsek=(min(d), max(d)), yol=sum(yol), hizli=max(yol), yavas=min(yol), en=max(x for x, _ in el) - min(x for x, _ in el), boy=max(y for _, y in el) - min(y for _, y in el), el=el)


GOGUS = (138, 140, 147)                             # mankenin göğüslüğü: gövdeden koyu, uzak kol ve bacaktan açık


if __name__ == "__main__":
    C = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "demirci_kosu4_manken"); os.makedirs(C, exist_ok=True); omuzlu = "kol" not in sys.argv[2:]
    M.kosu = son = kosu_omuz if omuzlu else kosu; F = [M.poz(n) for n in range(M.KARE)]; M.kosu = ESKI; G = [M.poz(n) for n in range(M.KARE)]; M.kosu = son
    print("kollar disinda en buyuk fark:", max(abs(a - b) for f, g in zip(F, G) for k, v in f.items() if k not in KOLLAR for a, b in (zip(v, g[k]) if isinstance(v, tuple) else [(v, g[k])])))
    for ad, k in (("eski", ESKI), ("yeni kol", kosu), ("yeni kol + omuz", kosu_omuz)):
        for a in "yu":
            o = olc(k, a); X = [M.eklem(k(i / 38)) for i in range(38)]; x = [(J[a]["omuz"][0] - J["omuz"][0]) * 147 for J in X]; y = [(J[a]["omuz"][1] - J["omuz"][1]) * 147 for J in X]
            print(f"{ad} {a}: ust kol {o['ust'][0]:.0f}..{o['ust'][1]:.0f}  dirsek {o['dirsek'][0]:.0f}..{o['dirsek'][1]:.0f}  elin yolu {o['yol']:.0f} px/tur, en hizli {o['hizli']:.1f} px/kare, en yavas {o['yavas']:.1f}, yayin eni {o['en']:.0f} boyu {o['boy']:.0f}  omuz yatay {max(x) - min(x):.1f} dusey {max(y) - min(y):.1f}")
    F = [M.ciz(z, n=n, onluk=GOGUS if omuzlu else None) for n, z in enumerate(F)]
    for n, f in enumerate(F): f.save(f"{C}/{n:02d}.png")
    w = 190; o = Image.new("RGB", (10 * w, 9 * w), (0, 0, 0)); d = ImageDraw.Draw(o)
    for n, f in enumerate(F): o.paste(f.resize((w, w), Image.LANCZOS), (n % 10 * w, n // 10 * w)); d.text((n % 10 * w + 4, n // 10 * w + 3), str(n), fill=(255, 255, 0))
    o.save(f"{C}/manken_sayfa.png"); print(C)
