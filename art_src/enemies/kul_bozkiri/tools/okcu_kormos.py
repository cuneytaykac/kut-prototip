"""Okçu Körmös görünüş taslağı v1 (eski: kaftan ve sadaklı; çıktısı okcu_kormos/v1/ altına _v1 adıyla taşındı). v2: okcu_kormos_v2.py. Kaynak: onaylı Körmös v6 katmanları (beden, giyim, baş, eller).
Yeni çizilenler: börk, kaftan, yay, ok, sadak. Çıktı okcu_kormos/. Kullanım: python tools/okcu_kormos.py [A|B]"""
import math, random, sys
from PIL import Image, ImageDraw, ImageFilter
V = 'kormos/kormos_v6_'; O = 'okcu_kormos/'; W, H = 539, 411
CIZ = (11, 13, 17, 255)
KUMAS = [(24, 28, 34), (39, 42, 48), (53, 56, 63), (69, 73, 80)]        # v6 kuşak ve peştamalın koyu grileri
KURK = [(13, 14, 18), (21, 24, 26), (28, 30, 33), (39, 42, 48), (53, 56, 63)]
BOYNUZ = [(24, 28, 34), (39, 42, 48), (57, 64, 73), (77, 85, 94)]        # yay gövdesi: kara boynuz
KEMIK = [(87, 92, 99), (125, 133, 139), (165, 171, 169)]                 # yay uçları ve ok tüyü
DEMIR = [(40, 46, 54), (77, 85, 94), (125, 133, 139)]
def ac(n): return Image.open(V + n + '.png').convert('RGBA')
def bos(): return Image.new('RGBA', (W, H))
def lum(c): return (c[0] * 30 + c[1] * 59 + c[2] * 11) / 100
def maske(poly): m = Image.new('L', (W, H)); ImageDraw.Draw(m).polygon(poly, fill=255); return m
def kontur(im, renk=CIZ, ic=False):
    """Saydama değen her dolu piksele 1 px koyu çizgi."""
    p = im.load(); o = im.copy(); q = o.load()
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            if p[x, y][3] and any(not p[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): q[x, y] = renk
    return o
def golge(m, rampa, isik=(-1, -1), duz=None, kum=None):
    """Maske içini rampadan boyar: ışık sol üstten (v6 gibi); kenara yakın koyu. kum: alttaki resmin ışığından iz."""
    o = bos(); p = o.load(); M = m.load(); kb = m.getbbox(); x0, y0, x1, y1 = kb; cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    ic = m.filter(ImageFilter.MinFilter(5)).load(); ic2 = m.filter(ImageFilter.MinFilter(9)).load()
    K = kum.load() if kum else None
    for y in range(y0, y1):
        for x in range(x0, x1):
            if not M[x, y]: continue
            t = .55 - .5 * ((x - cx) / (x1 - x0 + 1) * isik[0] * -1 + (y - cy) / (y1 - y0 + 1) * isik[1] * -1)
            t += .18 * (ic[x, y] > 0) + .12 * (ic2[x, y] > 0) - .2
            if K: t += (lum(K[x, y]) - 120) / 260
            k = max(0, min(len(rampa) - 1, int(t * len(rampa))))
            p[x, y] = rampa[k] + (255,)
    return o
random.seed(7)

# ---------- baş: miğfer yerine börk (keçe başlık, kürk kenar) ----------
def bas_bork(tip='A'):
    b = ac('bas'); p = b.load()
    for y in range(H):                                            # miğferin kubbesi ve alın demiri gider; yüz, kulak kalır
        for x in range(W):
            if p[x, y][3] and (y < 86 or (y < 90 and x < 287)): p[x, y] = (0, 0, 0, 0)
    o = bos()
    def kurk(x0, x1, ust, alt, yumru=0):
        k = bos(); kp = k.load()
        for x in range(x0, x1):
            u = ust(x) + random.randint(-2, 1); a_ = alt(x) + random.randint(-1, 2)
            for y in range(u, a_):
                s = 1 - (y - u) / max(1, a_ - u); kp[x, y] = KURK[min(4, max(0, int(s * 2.6 + random.random() * 1.8 - (x - x0) / (x1 - x0) * 1.2 + yumru)))] + (255,)
        return kontur(k)
    if tip == 'A':   # sivri keçe börk, arkasında enseyi örten kulaklık
        ens = [(282, 84), (296, 82), (304, 96), (306, 114), (296, 118), (288, 104)]
        o.alpha_composite(kontur(golge(maske(ens), KUMAS)))
        kub = [(241, 84), (247, 66), (258, 50), (270, 38), (280, 30), (286, 36), (290, 52), (292, 68), (292, 84)]
        o.alpha_composite(kontur(golge(maske(kub), KUMAS + [(77, 85, 94)])))
        q = ImageDraw.Draw(o)
        for a_, c in (((272, 40), (262, 82)), ((282, 34), (279, 82))): q.line([a_, c], fill=KUMAS[0] + (255,))
        o.alpha_composite(kurk(237, 296, lambda x: 79 + (2 if x < 240 or x > 292 else 0), lambda x: 90 - (3 if x > 289 else 0)))
    else:            # kalpak: bütünü kürk, tepesi yuvarlak, öne hafif eğik
        o.alpha_composite(kurk(237, 296, lambda x: int(52 + ((x - 268) / 29) ** 2 * 14) - (3 if x < 262 else 0), lambda x: 90 - (3 if x > 289 else 0), -.3))
        q = ImageDraw.Draw(o); q.line([(242, 84), (291, 84)], fill=KURK[0] + (255,))
    b.alpha_composite(o); return b

# ---------- giyim: omuzluk ve kürk yaka gider, kaftan gelir ----------
def giyim_okcu():
    g = ac('giyim'); p = g.load()
    for y in range(H):
        for x in range(W):
            if p[x, y][3] and ((x > 284 and y < 146) or (x > 276 and y < 120)): p[x, y] = (0, 0, 0, 0)
    return g
GOVDE = [(214, 112), (236, 102), (248, 99), (262, 102), (284, 102), (306, 105), (322, 110), (330, 124), (328, 150), (328, 176), (330, 202), (240, 204), (230, 178), (224, 150), (216, 128)]
ETEK = [(236, 200), (328, 198), (334, 236), (342, 278), (328, 284), (318, 282), (306, 244), (262, 244), (248, 290), (236, 294), (224, 290), (228, 240)]
KAFTAN = [(40, 44, 51), (55, 59, 67), (69, 73, 80), (82, 87, 95), (95, 101, 109), (110, 116, 124)]   # zeminden (41, 46, 61) ayrılsın diye bir basamak açık
def kaftan(beden):
    A = beden.getchannel('A'); m = Image.new('L', (W, H)); m.paste(maske(GOVDE), (0, 0), A)    # gövdenin kendi kenarı
    kum = beden.filter(ImageFilter.BoxBlur(2)); K = kum.load(); M = m.load(); o = bos(); p = o.load()
    ic = m.filter(ImageFilter.MinFilter(5)).load()
    for y in range(H):
        for x in range(W):
            if M[x, y]:
                t = (lum(K[x, y]) - 70) / 120 - (0 if ic[x, y] else .25); p[x, y] = KAFTAN[max(0, min(5, int(t * 6)))] + (255,)
    e = maske(ETEK); ep = bos(); q = ep.load(); E = e.load(); B = beden.load()
    for y in range(H):
        for x in range(W):
            if E[x, y]:
                k = 2 + (lum(B[x, y]) > 150 if B[x, y][3] else 0) - (1 if (x - 236) % 23 < 2 else 0) - (y > 270)
                q[x, y] = KAFTAN[max(0, min(5, k))] + (255,)
    sac = ep.load()                                               # etek ucu yırtık, peştamal gibi
    for x in range(220, 346):
        for d in range(random.randint(0, 7)):
            for y in range(H - 1, 200, -1):
                if sac[x, y][3]: sac[x, y] = (0, 0, 0, 0); break
    o2 = bos(); o2.alpha_composite(kontur(ep)); o2.alpha_composite(kontur(o))
    kp = o2.load(); bp = beden.load()                             # kol ağzı: kaftanın tene değdiği kenar koyu
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            if kp[x, y][3] and any(not kp[x + i, y + j][3] and bp[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): kp[x, y] = CIZ
    q = ImageDraw.Draw(o2)
    q.line([(248, 100), (258, 128), (276, 160), (298, 202)], fill=(100, 108, 116, 255), width=4)      # sağa kavuşan yaka, açık kenar
    q.line([(245, 100), (255, 128), (273, 160), (294, 202)], fill=CIZ, width=1)
    return o2

# ---------- yay: kısa, ters kıvrımlı (Türk-Moğol yayı); ip sağda, okçuya dönük ----------
YARIM = [(0, 0), (2, -14), (6, -32), (12, -50), (19, -66), (24, -78), (24, -81), (17, -92), (10, -100)]   # tutamaktan üst uca; x+ ipe doğru
def egri(P, n=120):
    """Noktalardan yumuşak geçen eğri (Catmull-Rom)."""
    P = [P[0]] + P + [P[-1]]; L = []
    for i in range(1, len(P) - 2):
        a, b, c, d = P[i - 1], P[i], P[i + 1], P[i + 2]
        for s in range(n // (len(P) - 3)):
            u = s / (n // (len(P) - 3))
            L.append(tuple(.5 * (2 * b[k] + (-a[k] + c[k]) * u + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * u * u + (-a[k] + 3 * b[k] - 3 * c[k] + d[k]) * u ** 3) for k in (0, 1)))
    return L + [P[-2]]
def yay(gx, gy, olcek=1.0, ger=0.0, cek=None, aci=0):
    """ger: kollar ipe doğru daha çok eğilir. cek: ipin çekildiği nokta. aci: yayın eğimi (derece)."""
    def don(dx, dy):
        c, s = math.cos(math.radians(aci)), math.sin(math.radians(aci)); return gx + dx * c - dy * s, gy + dx * s + dy * c
    Y = [(dx * olcek + ger * 14 * (abs(dy) / 100) ** 1.5 * (abs(dy) < 80), dy * olcek) for dx, dy in YARIM]
    ust = [don(*p) for p in egri(Y)]; alt = [don(x, -y) for x, y in egri(Y)]
    n = len(ust); kopru = int(n * .74)
    o = bos(); q = ImageDraw.Draw(o)
    ip = [ust[-1], ust[kopru]] + ([cek] if cek else []) + [alt[kopru], alt[-1]]
    for yarim in (ust, alt):
        for i in range(n - 1):
            t = i / n; kal = 7 if t < .1 else (6 if t < .4 else (5 if t < .74 else 4))
            q.line([yarim[i], yarim[i + 1]], fill=(BOYNUZ[2] if t < .74 else KEMIK[0]) + (255,), width=kal)
    o = kontur(o); q = ImageDraw.Draw(o)
    for yarim in (ust, alt):                                      # sırtta ışık, kulakta kemik ışığı
        for i in range(6, n - 2):
            t = i / n; x, y = yarim[i]; q.point((round(x) - 1, round(y)), fill=(KEMIK[0] if t < .74 else KEMIK[2]) + (255,))
    a = don(-3, -10); b = don(-3, 10); q.line([a, b], fill=KUMAS[2] + (255,), width=7)          # tutamak sargısı
    o = kontur(o); q = ImageDraw.Draw(o); q.line(ip, fill=(165, 171, 169, 255), width=1)
    return o, ip

# ---------- sadak (sağ kalçada, arkada) ve oklar ----------
def sadak(x0=344, y0=170):
    """Sağ kalçada, belden asılı, dibi yuvarlak okluk; arkaya yatık, oklar tüyü yukarıda."""
    o = bos(); m = maske([(x0 - 2, y0 + 6), (x0 + 18, y0 + 2), (x0 + 30, y0 + 74), (x0 + 30, y0 + 88), (x0 + 24, y0 + 96), (x0 + 16, y0 + 96), (x0 + 10, y0 + 84)])
    k = golge(m, [KUMAS[0], KUMAS[1], KUMAS[2], KUMAS[3]]); o.alpha_composite(kontur(k)); q = ImageDraw.Draw(o)
    for d, g in ((6, 20), (52, 16)): q.line([(x0 - 1 + d * .14, y0 + 6 + d), (x0 + 19 + d * .14, y0 + 2 + d)], fill=DEMIR[1] + (255,), width=2)
    q.line([(x0 + 4, y0 + 20), (x0 + 16, y0 + 80)], fill=KUMAS[0] + (255,))
    ok = bos(); r = ImageDraw.Draw(ok)
    for i, a in enumerate((-20, -12, -4, 4)):
        x, y = x0 + 3 + i * 4, y0 + 6 - i; uz = 38; sx, sy = math.sin(math.radians(a)), -math.cos(math.radians(a))
        r.line([(x, y), (x + uz * sx, y + uz * sy)], fill=KUMAS[3] + (255,), width=2)
        for j in range(0, 17):
            px, py = x + (uz - j) * sx, y + (uz - j) * sy; g = 3 if 2 < j < 14 else 2
            r.line([(px + g * sy, py + g * sx), (px - g * sy, py - g * sx)], fill=KEMIK[1 + (j % 3 == 0)] + (255,))
    return o, kontur(ok)

def kur(tip='A'):
    beden = ac('beden'); L = {}
    L['sadak'], L['ok'] = sadak()
    L['beden'] = beden
    L['kaftan'] = kaftan(beden)
    L['giyim'] = giyim_okcu()
    L['bas'] = bas_bork(tip)
    y, ip = yay(184, 146)
    L['yay'] = y
    L['eller'] = ac('eller'); L['goz_isik'] = ac('goz_isik')
    return L
# ---------- gerilmiş duruş: yay kolu öne uzanır, çeken el çenede ----------
YAKIN_KOL = [(156, 120), (205, 120), (214, 150), (230, 180), (226, 200), (196, 200), (160, 170)]       # ön kolun önkolu ve yumruğu
UZAK_KOL = [(322, 104), (346, 120), (372, 200), (372, 256), (330, 256), (322, 180), (316, 150)]          # uzak kolun tamamı (omuzdan yumruğa)
def parca(im, poly): m = maske(poly); o = bos(); o.paste(im, (0, 0), m); return o
def tasi(pr, a, b, a2, b2):
    """Parçayı a→b doğrusu a2→b2 olacak biçimde döndürüp taşır (boy aynı kalır, ölçek yok)."""
    a1 = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0])); a3 = math.degrees(math.atan2(b2[1] - a2[1], b2[0] - a2[0]))
    r = pr.rotate(a1 - a3, Image.NEAREST, center=a, translate=(a2[0] - a[0], a2[1] - a[1])); return r
def kur_ger(tip='A'):
    beden = ac('beden'); eller = ac('eller'); tam = beden.copy(); tam.alpha_composite(ac('giyim')); tam.alpha_composite(eller)
    ont = parca(tam, YAKIN_KOL); uz = parca(tam, UZAK_KOL)
    b = beden.copy(); b.paste((0, 0, 0, 0), (0, 0), maske(YAKIN_KOL)); b.paste((0, 0, 0, 0), (0, 0), maske([(324, 140), (346, 124), (380, 200), (380, 260), (326, 260), (326, 190)]))
    L = {}
    L['sadak'], ok_sadak = sadak()
    L['beden'] = b
    kf = kaftan(beden); kf.paste((0, 0, 0, 0), (0, 0), maske([(324, 140), (346, 124), (380, 200), (380, 260), (336, 260), (330, 190)])); L['kaftan'] = kf
    g = giyim_okcu(); g.paste((0, 0, 0, 0), (0, 0), maske(UZAK_KOL[:3] + [(372, 256), (326, 256)])); g.paste((0, 0, 0, 0), (0, 0), maske(YAKIN_KOL)); g.paste((0, 0, 0, 0), (150, 140, 236, 220)); L['giyim'] = g
    L['bas'] = bas_bork(tip)
    OMUZ = (226, 122); YUM = (92, 128)                            # yay kolu: uzak kolun tamamı, omuzdan yumruğa yatay
    kol = tasi(uz, (322, 110), (350, 234), OMUZ, (OMUZ[0] - 1, OMUZ[1] + 0.06) if False else (YUM[0] + 12, YUM[1]))
    L['yay_kolu'] = kol
    CENE = (296, 132); DIRSEK = (342, 134)                        # çeken kol: önkol göğsün önünde, dirsek omzun arkasına girer
    ust = parca(tam, [(304, 100), (330, 104), (346, 122), (342, 172), (324, 174), (306, 140)])      # uzak kolun üst kolu, geriye yatay
    L['ceken_kol'] = tasi(ont, (220, 192), (184, 146), DIRSEK, CENE)
    y, ip = yay(YUM[0], YUM[1], ger=1.0, cek=(CENE[0] - 8, CENE[1])); L['yay'] = y
    o = bos(); q = ImageDraw.Draw(o)                              # ok: ipten yayın önüne
    q.line([(CENE[0] - 8, CENE[1]), (YUM[0] - 26, YUM[1] - 6)], fill=KUMAS[3] + (255,), width=2)
    q.polygon([(YUM[0] - 38, YUM[1] - 7), (YUM[0] - 26, YUM[1] - 11), (YUM[0] - 26, YUM[1] - 2)], fill=DEMIR[2] + (255,))
    o = kontur(o); o.alpha_composite(ok_sadak); L['ok'] = o
    E = L['yay_kolu']; m = Image.new('L', (W, H)); m.paste(255, (0, 0, YUM[0] + 26, H)); el = bos(); el.paste(E, (0, 0), m); E.paste((0, 0, 0, 0), (0, 0), m)
    m = maske([(CENE[0] - 26, CENE[1] - 26), (CENE[0] + 20, CENE[1] - 26), (CENE[0] + 20, CENE[1] + 22), (CENE[0] - 26, CENE[1] + 22)]); c = L['ceken_kol']; el.paste(c, (0, 0), Image.composite(c.getchannel('A'), Image.new('L', (W, H)), m)); c.paste((0, 0, 0, 0), (0, 0), m)
    L['eller'] = el; L['goz_isik'] = ac('goz_isik')
    return L
SIRA_GER = ['sadak', 'beden', 'yay', 'yay_kolu', 'kaftan', 'giyim', 'bas', 'ok', 'ceken_kol', 'eller']
SIRA = ['ok', 'sadak', 'beden', 'kaftan', 'giyim', 'bas', 'yay', 'eller']
def yaz(ad, L, sira):
    import os, json
    k = f'{O}katman_{ad}/'; os.makedirs(k, exist_ok=True); o = bos()
    for i, n in enumerate(sira + ['goz_isik']):
        L[n].save(f'{k}{i:02d}_{n}.png')
        if n != 'goz_isik': o.alpha_composite(L[n])
    o.save(f'{O}okcu_{ad}.png'); g = o.copy(); g.alpha_composite(L['goz_isik']); g.save(f'{O}okcu_{ad}_goz_yanik.png')
    json.dump({'tuval': [W, H], 'zemin_y': 371, 'sira': sira + ['goz_isik'], 'not': 'Körmös v6 ile aynı tuval ve zemin; göz ışığı yalnız saldırı hazırlığında'}, open(f'{k}katman.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    return o
if __name__ == '__main__' and sys.argv[1:] == ['hepsi']:
    for tip in 'AB':
        random.seed(7); yaz(tip, kur(tip), SIRA); random.seed(7); yaz(tip + '_ger', kur_ger(tip), SIRA_GER)
elif __name__ == '__main__':
    tip = sys.argv[1] if len(sys.argv) > 1 else 'A'; L = kur(tip); o = bos()
    for k in SIRA: o.alpha_composite(L[k])
    o.save(O + f'deneme_{tip}.png')
    L = kur_ger(tip); o = bos()
    for k in SIRA_GER: o.alpha_composite(L[k])
    o.save(O + f'deneme_{tip}_ger.png')
