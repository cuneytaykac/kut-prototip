# Kızıl ordu renk tablosu. Düşman resimleri tek katman ve gri: her piksel malzemesine göre ayrılır (ten / demir / deri / kuşak),
# sonra o malzemenin rampasıyla boyanır. Çırak kendi katmanlarıyla boyanır. Kare elle boyanmaz, her kareye aynı kural işler.
from PIL import Image, ImageChops, ImageDraw, ImageFilter
import ctypes, sahne, cirak as CK
ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x40)      # düşük öncelik
hx = lambda s: tuple(int(s[i:i + 2], 16) for i in (1, 3, 5))
def rampa(*d):
    d = [(v, hx(c)) for v, c in d]; t = []
    for v in range(256):
        for (v0, c0), (v1, c1) in zip(d, d[1:]):
            if v <= v1 or v1 == d[-1][0]:
                f = min(max((v - v0) / (v1 - v0), 0), 1); t.append(tuple(round(c0[i] + (c1[i] - c0[i]) * f) for i in range(3))); break
    return t
# ---- düşman: kızıl toprak boyalı ten, paslı demir, kara deri. Her birinin kendi vurgusu
TEN = rampa((0, '#170911'), (30, '#380f18'), (62, '#68191d'), (98, '#962824'), (132, '#b43c2d'), (165, '#c6563c'), (195, '#d4865f'), (225, '#e6bd94'))
DEMIR = rampa((0, '#0c121c'), (45, '#2a2b33'), (80, '#575049'), (115, '#94866c'), (150, '#cfc29a'), (190, '#fff6d6'), (225, '#fffef4'))
DERI = rampa((0, '#0d0a10'), (35, '#241519'), (70, '#472a27'), (105, '#74493a'), (150, '#b08a66'), (200, '#ecd8b0'))
KEMIK = rampa((0, '#3a0712'), (30, '#7d0f1c'), (60, '#c01d26'), (90, '#e8352d'), (130, '#ff6a48'))
BOYA = rampa((0, '#4a0713'), (40, '#8a0f1e'), (80, '#c81c24'), (120, '#f03a2c'), (170, '#ff7a50'))       # savaş boyası ve peştamal
TOZ = (196, 186, 164)                                                                                                            # omuzdaki kül tozu
KARA = rampa((0, '#0c0a10'), (40, '#241217'), (80, '#4a2222'), (120, '#7c3f33'), (180, '#bd8a68'))
# ---- çırak: çivit mavi; başlık ve kuşak kül beyazı; Kor olduğu gibi
GOMLEK = rampa((0, '#0b1136'), (35, '#152879'), (62, '#1f45b8'), (88, '#2d66de'), (112, '#5a96f4'), (150, '#bcdcff'))
ONLUK = rampa((0, '#120b0a'), (35, '#33201a'), (62, '#5a3a29'), (90, '#8a5d3f'), (130, '#cf9f72'))
PANTOLON = rampa((0, '#0d1236'), (28, '#1c2a68'), (50, '#304a9c'), (80, '#5f80cc'), (120, '#b4c8ee'))
MESIN = rampa((0, '#0d0808'), (28, '#2b1a15'), (55, '#54362a'), (85, '#8f6549'), (120, '#d8b088'))
KUL = rampa((0, '#5a4d42'), (35, '#a08e74'), (62, '#d9c8a2'), (90, '#f6eac6'), (130, '#fffbe6'))
CIRAK = dict(shirt=GOMLEK, apron=ONLUK, trousers=PANTOLON, boots=MESIN, sash=KUL, scabbard=MESIN)

def lum(p): return (p[0] + 2 * p[1] + p[2]) // 4

def yumusak(im, f, r):
    """f(piksel) değerinin çevre ortalaması (saydamlar sayılmaz), 0-255"""
    px = list(im.get_flattened_data()); a = Image.new("L", im.size); a.putdata([p[3] for p in px]); v = Image.new("L", im.size)
    v.putdata([max(0, min(255, round(f(p) * p[3] / 255))) for p in px]); b = ImageFilter.BoxBlur(r)
    A, V = list(a.filter(b).get_flattened_data()), list(v.filter(b).get_flattened_data())
    return [min(255, q * 255 // max(w, 1)) for q, w in zip(V, A)]

# Balta ağzı, miğfer, omuzluk, peştamal ve savaş boyası resimde ayrı katman değil. Bu maskeler o katmanın yerini tutar
# (sola bakan figürün kutusuna göre, 1080p pikseli). Oyuna girerken her kare için gerekir; kural denemesi: maske_kurali.py
def cizgi(x0, y0, x1, y1, w): return [(x0, y0), (x0 + w, y0 - w * .3), (x1 + w * .6, y1), (x1, y1 + w * .5)]
MASKE = {
 ("idle", 0): dict(demir=[[(0, 24), (40, 24), (46, 43), (38, 68), (0, 68)], [(74, 0), (103, 0), (103, 19), (89, 21), (75, 20)], [(103, 26), (132, 24), (132, 55), (120, 52), (103, 40)]],
                   bez=[[(77, 88), (97, 90), (97, 130), (76, 130)]],
                   boya=[[(76, 22), (102, 22), (102, 27), (76, 27)], cizgi(72, 39, 80, 60, 5), cizgi(81, 38, 89, 61, 5), cizgi(118, 58, 128, 62, 5), [(57, 100), (76, 96), (76, 101), (57, 105)], [(55, 108), (75, 104), (75, 109), (55, 113)]]),
 ("attack", 5): dict(demir=[[(107, 33), (152, 33), (152, 72), (125, 84), (103, 84), (119, 56)], [(41, 32), (66, 32), (66, 56), (53, 58), (42, 52)]],
                     bez=[[(30, 118), (50, 118), (50, 152), (30, 152)]],
                     boya=[[(40, 57), (66, 57), (66, 61), (40, 61)], cizgi(29, 66, 35, 90, 5), cizgi(38, 70, 45, 95, 5), [(4, 133), (24, 129), (24, 134), (4, 138)], [(3, 141), (22, 137), (22, 142), (3, 146)]]),
 ("okcu", 0): dict(demir=[], bez=[[(53, 27), (80, 29), (80, 36), (53, 34)], [(52, 96), (84, 96), (84, 122), (52, 122)]],
                   boya=[[(52, 87), (92, 84), (92, 96), (52, 98)], [(90, 53), (108, 51), (108, 56), (90, 58)], [(91, 62), (108, 60), (108, 64), (91, 66)], cizgi(62, 47, 69, 62, 4), cizgi(70, 46, 77, 62, 4)])}

def maske_resmi(boyut, bx, L):
    m = Image.new("L", boyut); d = ImageDraw.Draw(m)
    for q in L: d.polygon([(x + bx[0], y + bx[1]) for x, y in q], fill=255)
    return m.get_flattened_data()

def gurultu(x, y, s=7):
    n = (x * 374761393 + y * 668265263 + s * 982451653) & 0xffffffff; n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff; return ((n ^ (n >> 16)) & 1023) / 1023

# ---- aşı boyası: mat kızıl toprak, yalnız ışık alan yüzeyde. Altı kömür ve kül moru. Maske yok, kural yalnız açıklığa (ve çeliğin hafif maviliğine) bakar
SOGUK = rampa((0, '#180a0f'), (32, '#3a1620'), (60, '#5e2a2f'), (90, '#7e4444'), (120, '#9c6b64'), (155, '#b39f9d'), (195, '#d8cbbd'), (230, '#efe6d8'))      # ten gölgesi: kömürden kül moruna
CELIK = rampa((0, '#0b0c12'), (32, '#1b1d26'), (60, '#343840'), (90, '#585d64'), (120, '#848886'), (155, '#b6b7ae'), (195, '#dfddd0'), (230, '#f6f3e8'))
ASI = rampa((0, '#1c0e13'), (45, '#451a1c'), (75, '#741c1a'), (105, '#94241c'), (135, '#a72d20'), (165, '#b23827'), (200, '#bb4e38'), (235, '#c07c62'))
KUSAK = rampa((0, '#2a0910'), (30, '#5a1018'), (60, '#8d1a1d'), (90, '#ad2a23'), (130, '#c8503a'))
KULU = rampa((0, '#241f22'), (40, '#4d4645'), (80, '#807872'), (120, '#a59e95'), (170, '#bfbaae'), (230, '#d2cdbf'))     # külle solmuş
PAS = rampa((0, '#140a0c'), (45, '#3a1415'), (80, '#64201a'), (115, '#842c1d'), (150, '#983823'), (185, '#a74a2d'), (225, '#b57552'))
KOMUR = rampa((0, '#0d090c'), (25, '#1d1519'), (50, '#35282b'), (85, '#544646'), (125, '#7a7573'), (180, '#aaa59c'))
ara = lambda a, b, v: min(1, max(0, (v - a) / (b - a)))

def karisim(L_, l): return tuple(sum(t[l][i] * k for t, k in L_) for i in range(3))

def govdeye_yakin(m, kok, r):
    """Balta ağzını boyadan çıkarır: ayak eksenine r pikselden uzak kopuk parçaların en uçtaki. Yere uzanan el (alçak ve yakın) boyalı kalır"""
    a = m.filter(ImageFilter.MinFilter(5)); w, h = a.size; px = a.load(); g = set((x, y) for y in range(h) for x in range(w) if px[x, y]); sil = Image.new("L", a.size)
    s = sil.load(); uc = (r, ())
    while g:
        q = [g.pop()]; P = []
        while q:
            x, y = q.pop(); P.append((x, y))
            for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if n in g: g.remove(n); q.append(n)
        dx = abs(sum(p[0] for p in P) / len(P) - kok[0]); yuk = kok[1] - sum(p[1] for p in P) / len(P)
        if len(P) > 30 and dx > uc[0] and not (yuk < 60 and dx < 90): uc = (dx, P)
    for p in uc[1]: s[p] = 255
    return ImageChops.subtract(m, sil.filter(ImageFilter.MaxFilter(9)))

def dusman(f, okcu=False, maske=None):
    """Körmös ve Okçu. maske artık kullanılmaz (eski çağrılar bozulmasın diye duruyor)"""
    im, kok = f; w, h = im.size; px = list(im.get_flattened_data()); mavi = yumusak(im, lambda p: 128 + (p[2] - p[1]) * 9, 3); cl = yumusak(im, lum, 3); cg = yumusak(im, lum, 9); ku = yumusak(im, lambda p: 128 + (p[2] - p[1]) * 9, 2.4); o = []
    # boya yalnız kalın yüzeye: balta ağzı gibi ince parlak şerit çelik kalır
    PU = [min(c, g + 14) - .62 * (m - (128 if okcu else 140)) for m, c, g in zip(mavi, cl, cg)]; t0 = Image.new("L", im.size); t0.putdata([255 if q > (60 if okcu else 70) and p[3] > 150 else 0 for q, p in zip(PU, px)])
    t0 = govdeye_yakin(t0, kok, 60)
    KA = list(t0.filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MaxFilter(15)).filter(ImageFilter.BoxBlur(1)).get_flattened_data())
    for n, (p, m, c, k0, g, puan, ka) in enumerate(zip(px, mavi, cl, ku, cg, PU, KA)):
        if p[3] == 0: o.append(p); continue
        l = lum(p); y = kok[1] - n // w                                              # ayaktan yükseklik, piksel
        kus = ara(205, 222, k0) * (1 - ara(78, 92, c)) if not okcu else 0
        boya = ara(52, 74, puan) if okcu else ara(57, 80, puan) * ara(70, 82, g); boya *= ka / 255 * ara(24, 58, l); cel = 0 if okcu else max(ara(148, 166, m) * (1 - ara(60, 84, puan)), (1 - ka / 255) * ara(100, 122, c)) * (1 - kus) * (1 - .55 * ara(178, 215, l))
        boya = int(boya * 4 + .5) / 4
        q = karisim(((SOGUK, (1 - boya - kus) * (1 - cel)), (CELIK, (1 - boya - kus) * cel), (ASI, boya), (KUSAK, kus)), l)
        s = 1 - ara(14, 54, y)                           # dizden aşağısı külle solar
        if s > 0: s = int(s * 4 + .5 * ((n % w + n // w) % 2)) / 4 * .82; q = [a + (b * 1.0 - a) * s for a, b in zip(q, KULU[l])]
        o.append(tuple(max(0, min(255, round(v))) for v in q) + (p[3],))
    y = Image.new("RGBA", im.size); y.putdata(o); return y, kok

def domuz(f):
    """Kül Domuzu: sırtı kömür, gövdesi pas kızılı, demir yüz çelik, bacakları küllü. Maske yok"""
    im, kok = f; w, h = im.size; px = list(im.get_flattened_data()); mavi = yumusak(im, lambda p: 128 + (p[2] - p[1]) * 9, 2.2); cl = yumusak(im, lum, 3.2); o = []; bx = im.getbbox(); boy = bx[3] - bx[1]
    for n, (p, m, c) in enumerate(zip(px, mavi, cl)):
        if p[3] == 0: o.append(p); continue
        l = lum(p); y = kok[1] - n // w; x = (n % w - bx[0]) / (bx[2] - bx[0]); yy = (n // w - bx[1]) / boy
        if l > 178 and (x < .32 or yy < .36): q = CELIK[l]                            # diş ve sırt dikeni
        else:
            dem = ara(185, 210, m) * (1 if x < .36 else 0); ten = ara(56, 84, c) * (1 - dem)
            q = karisim(((CELIK, dem), (PAS, ten), (KOMUR, 1 - dem - ten)), l)
        s = 1 - ara(4, 34, y)
        if s > 0: s = int(s * 4 + .5 * ((n % w + n // w) % 2)) / 4 * .7; q = [a + (b - a) * s for a, b in zip(q, KULU[l])]
        o.append(tuple(max(0, min(255, round(v))) for v in q) + (p[3],))
    y = Image.new("RGBA", im.size); y.putdata(o); return y, kok

def cevir(f):
    return f[0].transpose(Image.FLIP_LEFT_RIGHT), (f[0].width - f[1][0], f[1][1])

def kol_kumasi(im):
    """Kıvrık kolun pikselleri: orta kahve ve büyük parça. Parmak arasındaki küçük koyu çizgiler ten olarak kalır"""
    w, h = im.size; px = im.load(); ok = {(x, y) for y in range(h) for x in range(w) if px[x, y][3] and 84 < px[x, y][0] <= 172 and lum(px[x, y]) > 52}; H = []
    while ok:
        q = [ok.pop()]; P = []
        while q:
            x, y = q.pop(); P.append((x, y))
            for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if n in ok: ok.remove(n); q.append(n)
        H.append(P)
    b = max(map(len, H), default=0)
    return {n for P in H if len(P) > max(34, b * .45) for n in P}

def cirak(hareket, i=0, sol=False):
    """13 katman; tablo hangi katmanın hangi rampaya döneceğini söyler. Yüz, saç, el ve Kor'a dokunulmaz"""
    k = CK.klip(hareket); hepsi = None
    for ad in k["sira"][k["kare_sira"][i]]:
        f = CK.cirak(hareket, i, sol, yalniz=ad)
        im, kok = f
        if hepsi is None: hepsi = Image.new("RGBA", im.size)
        if ad in CIRAK:
            r = CIRAK[ad]; y = Image.new("RGBA", im.size); y.putdata([r[lum(p)] + (p[3],) for p in im.get_flattened_data()]); im = y
        elif ad in ("arm", "arm_far", "head"):
            o = []; kum = kol_kumasi(im) if ad != "head" else (); w = im.width
            for n, p in enumerate(im.get_flattened_data()):
                R, G, B, A = p; l = lum(p)
                if A == 0: o.append(p); continue
                doy = R - B
                if ad == "head": o.append(KUL[min(255, round(l * .92))] + (A,) if doy > 60 and R > 110 and G < R * .72 else p)      # alın bağı
                elif (n % w, n // w) in kum: o.append(GOMLEK[l] + (A,))                                                       # kıvrık kol
                elif R > 108: o.append(p)                                                                                     # ten
                else: o.append(MESIN[l] + (A,))                                                                              # bileklik
            y = Image.new("RGBA", im.size); y.putdata(o); im = y
        hepsi.alpha_composite(im)
    return hepsi, kok

SICAK_GOLGE = (62, 14, 22)      # düşmanın sağ alt gölgesi: petrol değil, koyu şarap (kayadan ayrılsın)
def isikli(f, uc=(255, 250, 214), golge=(8, 40, 54), g=.80):
    """Sahnenin ışığı: sol üst kenarda ince limon hat, sağ alt yüzde hafif petrol. Boy ve çizim değişmez"""
    im, kok = f; a = im.getchannel("A").point(lambda v: 255 if v > 110 else 0); o = im.copy()
    kay = lambda dx, dy: ImageChops.subtract(a, ImageChops.offset(a, dx, dy))
    alt = ImageChops.multiply(ImageChops.subtract(a, ImageChops.offset(a, -5, -4)).filter(ImageFilter.BoxBlur(1.5)).point(lambda v: round(v * .42)), a)
    t = Image.new("RGBA", im.size, golge + (255,)); t.putalpha(alt); o.alpha_composite(t)
    for dx, dy, q in ((3, 3, .28), (2, 2, .50), (1, 1, g)):
        t = Image.new("RGBA", im.size, uc + (255,)); t.putalpha(ImageChops.multiply(kay(dx, dy).point(lambda v: round(v * q)), a)); o.alpha_composite(t)
    return o, kok
