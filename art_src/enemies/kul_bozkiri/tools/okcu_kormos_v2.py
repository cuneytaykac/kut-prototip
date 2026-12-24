"""Okçu Körmös v2 taslağı (kredisiz, yerel). Karar (22 Aralık): sıradan asker, baltalıyla aynı ordu; kaftan ve sadak yok,
oklar omuza ve sırta saplı; sivri keçe börk. Kaynak: onaylı Körmös v6 katmanları. Çıktı okcu_kormos/.
Kullanım: python tools/okcu_kormos_v2.py"""
import math, random, sys, os, json
sys.path.insert(0, os.path.dirname(__file__))
from okcu_kormos import ac, bos, lum, maske, kontur, golge, giyim_okcu, yay, egri, W, H, O, CIZ, KUMAS, KEMIK, DEMIR, BOYNUZ
from PIL import Image, ImageDraw, ImageFilter
TEN = [(57, 64, 73), (87, 92, 99), (125, 133, 139), (145, 152, 152), (165, 171, 169)]
KECE = [(35, 38, 44), (47, 51, 58), (60, 64, 72), (74, 79, 87), (90, 95, 103)]   # keçe: kumaştan bir basamak açık, mat

# ---------- inceltme: gövde dar ve dik; ayaklar biraz daha kapalı ----------
CX, YB = 265, 200
def k_y(y): return .86 if y < 250 else .86 - (y - 250) / 121 * .07      # aşağıda daha dar: duruş kapanır
def e_y(y): return (YB - y) * .06 if y < YB else 0                       # bel üstü arkaya yatar: göğüs dik
def ileri(x, y): return CX + (x + e_y(y) - CX) * k_y(y), y               # kaynaktan hedefe (nokta taşımak için)
def incelt(im):
    p = im.load(); o = bos(); q = o.load()
    for y in range(H):
        k = k_y(y); e = e_y(y)
        for x in range(W):
            xs = int(round(CX + (x - CX) / k - e))
            if 0 <= xs < W and p[xs, y][3]: q[x, y] = p[xs, y]
    return o

# ---------- baş: aynı yüz, miğfer yerine dokulu keçe börk ----------
def doku(m, rampa, tane=2, seed=3):
    """Keçe dokusu: ışık sol üstten, üstüne iri taneli, düzensiz leke (plastik düzlük olmasın)."""
    rnd = random.Random(seed); o = golge(m, rampa); p = o.load(); x0, y0, x1, y1 = m.getbbox()
    for by in range(y0, y1, tane):
        for bx in range(x0, x1, tane):
            d = rnd.choice((-1, 0, 0, 0, 1))
            if not d: continue
            for y in range(by, min(by + tane, y1)):
                for x in range(bx, min(bx + tane, x1)):
                    if p[x, y][3]:
                        i = max(0, min(len(rampa) - 1, rampa.index(p[x, y][:3]) + d)); p[x, y] = rampa[i] + (255,)
    return o
def bas_v2():
    b = ac('bas'); p = b.load()
    for y in range(H):
        for x in range(W):
            if p[x, y][3] and (y < 86 or (y < 90 and x < 287)): p[x, y] = (0, 0, 0, 0)
    o = bos()
    ens = [(283, 84), (297, 82), (305, 96), (307, 116), (297, 120), (289, 104)]          # enseyi örten keçe kulaklık
    o.alpha_composite(kontur(doku(maske(ens), KECE[:4], seed=5)))
    kub = [(243, 84), (248, 68), (257, 54), (267, 43), (277, 35), (285, 32), (288, 40), (290, 56), (291, 70), (291, 84)]
    o.alpha_composite(kontur(doku(maske(kub), KECE)))
    q = ImageDraw.Draw(o)
    q.line([(280, 32), (275, 60), (272, 82)], fill=KECE[1] + (255,))                    # dikiş: keçenin ekli yeri
    for y in range(40, 82, 5): q.point((277 - (y - 40) * .12 + 2, y), fill=KECE[0] + (255,))
    kv = [(236, 80), (294, 79), (297, 84), (295, 92), (238, 93), (234, 87)]             # kıvrık keçe kenar (kürk değil)
    o.alpha_composite(kontur(doku(maske(kv), KECE[1:], seed=9)))
    q = ImageDraw.Draw(o); q.line([(238, 86), (294, 85)], fill=KECE[0] + (255,))
    b.alpha_composite(o); return b

# ---------- saplı oklar: seyrek, ayrı yönlere; ucu etin içinde ----------
SAP = (100, 104, 108)   # ok gövdesi: soluk, ölü ağaç; kahveye kaçmayan gri
def saplı_ok(q, x, y, aci, uz, tuy=17):
    """(x, y) saplandığı yer; aci: dikeyden saat yönüne derece (sağ = arka)."""
    sx, sy = math.sin(math.radians(aci)), -math.cos(math.radians(aci))
    ux, uy = x + uz * sx, y + uz * sy
    q.line([(x, y), (ux, uy)], fill=SAP + (255,), width=3)
    for j in range(tuy):                                          # tüy: iki yana açık, uca doğru incelir
        px, py = ux - j * sx, uy - j * sy; g = 1 + (j > 1) + (j > 3) + (3 < j < tuy - 3)
        q.line([(px + g * sy, py - g * sx), (px - g * sy, py + g * sx)], fill=KEMIK[1 + (j % 4 == 1)] + (255,))
    q.line([(ux - tuy * sx, uy - tuy * sy), (ux, uy)], fill=KEMIK[0] + (255,))
def oklar(OKS, on):
    o = bos(); q = ImageDraw.Draw(o)
    for x, y, a, u, o_ in OKS:
        if o_ == on: saplı_ok(q, x, y, a, u)
    o = kontur(o); q = ImageDraw.Draw(o)
    for x, y, a, u, o_ in OKS:                                    # saplandığı yerde çatlak (kan yok)
        if o_ == on and on: q.line([(x - 2, y + 1), (x + 2, y - 1)], fill=CIZ); q.point((x, y + 2), fill=CIZ)
    return o
def kayis_omuz(q, a, b):
    q.line([a, b], fill=(39, 42, 48, 255), width=5); q.line([a, b], fill=(69, 73, 80, 255), width=2)

def kur_hazir():
    L = {}
    beden = incelt(ac('beden')); g = incelt(giyim_okcu()); el = incelt(ac('eller'))
    dx = round(ileri(270, 110)[0] - 270)
    bas = bas_v2().transform((W, H), Image.AFFINE, (1, 0, -dx, 0, 1, 0), Image.NEAREST)
    goz = ac('goz_isik').transform((W, H), Image.AFFINE, (1, 0, -dx, 0, 1, 0), Image.NEAREST)
    return beden, g, el, bas, goz, dx
OKLAR_1 = [(314, 114, 26, 50, True), (324, 142, 70, 54, False), (314, 178, 100, 66, False)]   # x, y, açı, boy, önde mi
def duruş_1():
    beden, g, el, bas, goz, dx = kur_hazir(); L = {}
    L['oklar_arka'] = oklar(OKLAR_1, False); L['beden'] = beden
    q = ImageDraw.Draw(g); kayis_omuz(q, (294, 116), (312, 108)); L['giyim'] = g             # çapraz kayış omzun üstünden arkaya geçer
    L['oklar_on'] = oklar(OKLAR_1, True); L['bas'] = bas
    L['yay'], _ = yay(198, 146); L['eller'] = el; L['goz_isik'] = goz
    return L
SIRA_1 = ['oklar_arka', 'beden', 'giyim', 'oklar_on', 'bas', 'yay', 'eller']

# ---------- çizilen uzuvlar (duruş 2 ve 3 için kaba taslak) ----------
def kapsul(p1, p2, r1, r2, rampa=TEN, cizgi=True):
    """İki uç arasında daralan uzuv; ışık sol üstten. Kas izi için ortasına bir açık çizgi."""
    m = Image.new('L', (W, H)); d = ImageDraw.Draw(m); n = 24
    for i in range(n + 1):
        u = i / n; x = p1[0] + (p2[0] - p1[0]) * u; y = p1[1] + (p2[1] - p1[1]) * u; rr = r1 + (r2 - r1) * u
        d.ellipse((x - rr, y - rr, x + rr, y + rr), fill=255)
    return kontur(golge(m, rampa)) if cizgi else golge(m, rampa)
def sargi(p1, p2, r1, r2):
    """Sargılı baldır: koyu bant, uzuna dik çizgiler (v6 sargısı gibi)."""
    o = kapsul(p1, p2, r1, r2, [(24, 28, 34), (39, 42, 48), (57, 64, 73), (77, 85, 94)]); q = ImageDraw.Draw(o)
    dx, dy = p2[0] - p1[0], p2[1] - p1[1]; L = math.hypot(dx, dy); nx, ny = -dy / L, dx / L
    for s in range(6, int(L) - 2, 7):
        x = p1[0] + dx * s / L; y = p1[1] + dy * s / L; rr = r1 + (r2 - r1) * s / L
        q.line([(x - nx * rr, y - ny * rr), (x + nx * rr, y + ny * rr)], fill=CIZ)
    return o
def kelepce(p1, p2, u=.82, r=13):
    o = bos(); q = ImageDraw.Draw(o); x = p1[0] + (p2[0] - p1[0]) * u; y = p1[1] + (p2[1] - p1[1]) * u
    dx, dy = p2[0] - p1[0], p2[1] - p1[1]; L = math.hypot(dx, dy); ux, uy = dx / L * 5, dy / L * 5
    q.line([(x - ux, y - uy), (x + ux, y + uy)], fill=(39, 42, 48, 255), width=2 * r); return kontur(o)
def zincir(q, x, y, n=4):
    for i in range(n):
        yy = y + i * 7; q.ellipse((x - 3 + (i % 2), yy, x + 3 + (i % 2), yy + 8), outline=DEMIR[1] + (255,), width=2)
def parca(im, kutu, poly=None):
    m = Image.new('L', (W, H)); ImageDraw.Draw(m).polygon(poly, fill=255) if poly else m.paste(255, kutu)
    o = bos(); o.paste(im, (0, 0), m); return o
def kaydir(im, dx, dy): return im.transform((W, H), Image.AFFINE, (1, 0, -dx, 0, 1, -dy), Image.NEAREST)
YAKIN_KOL_P = [(150, 108), (236, 108), (242, 150), (244, 204), (190, 210), (150, 180)]
UZAK_KOL_P = [(318, 140), (350, 126), (380, 196), (380, 260), (318, 260), (316, 180)]
YAKIN_YUM = (166, 118, 214, 172)   # yay tutan yumruk (başparmak yukarı), duruş 1'deki tutuş (198, 146)
UZAK_YUM = (322, 204, 374, 258)    # sarkan yumruk

def duruş_2():
    """Omzundaki oku çekiyor: uzak kol yukarı, el okun tüyünün altında; yay ön elde aşağıda."""
    L = duruş_1(); el0 = L['eller']; beden = L['beden']; g = L['giyim']
    for im in (beden, g, el0): im.paste((0, 0, 0, 0), (0, 0), maske(UZAK_KOL_P))
    S, E, HND = (322, 126), (360, 100), (334, 76)
    kol = bos(); kol.alpha_composite(kapsul(S, E, 14, 11)); kol.alpha_composite(kapsul(E, HND, 11, 9)); kol.alpha_composite(kelepce(E, HND, .7, 11))
    yum = kaydir(parca(ac_inc('eller'), YAKIN_YUM), HND[0] - 190, HND[1] - 146)
    ok = bos(); q = ImageDraw.Draw(ok); saplı_ok(q, 320, 104, 24, 66); ok = kontur(ok)        # ok yarı çekilmiş: ucu omuzdan çıkıyor
    L['oklar_on'] = bos(); L['cekilen_ok'] = ok; L['uzak_kol'] = kol; L['uzak_yumruk'] = yum
    return L
SIRA_2 = ['oklar_arka', 'uzak_kol', 'beden', 'giyim', 'bas', 'yay', 'eller', 'cekilen_ok', 'uzak_yumruk']
_inc = {}
def ac_inc(n):
    if n not in _inc: _inc[n] = incelt(ac(n))
    return _inc[n].copy()

def duruş_3():
    """Diz çökmüş, yay gerili: arka diz yerde, ön diz yukarıda; ok çırağın beli hizasında (yerden ~19,5 birim)."""
    D = 92; L = {}
    ust = bos(); ust.alpha_composite(ac_inc('beden')); ust.alpha_composite(ac_inc('giyim'))
    for poly in (YAKIN_KOL_P, UZAK_KOL_P): ust.paste((0, 0, 0, 0), (0, 0), maske(poly))
    pest = parca(ac_inc('giyim'), None, [(226, 236), (276, 236), (278, 268), (224, 268)])
    ust.paste((0, 0, 0, 0), (0, 244, W, H)); ust.alpha_composite(pest)
    ust = kaydir(ust, 0, D)
    dx = round(ileri(270, 110)[0] - 270)
    bas = kaydir(bas_v2(), dx, D); goz = kaydir(ac('goz_isik'), dx, D)
    q = ImageDraw.Draw(ust); kayis_omuz(q, (294, 116 + D), (312, 108 + D))
    H1, H2 = (238, 330), (288, 330); K1, K2 = (194, 292), (262, 354)
    arka = bos(); arka.alpha_composite(kapsul(H2, K2, 20, 15)); arka.alpha_composite(sargi(K2, (334, 358), 12, 10))
    cz = bos(); ImageDraw.Draw(cz).polygon([(326, 349), (346, 344), (358, 352), (356, 371), (326, 371)], fill=(39, 42, 48, 255)); arka.alpha_composite(kontur(cz))
    on = bos(); on.alpha_composite(kapsul(H1, K1, 22, 16))
    baldir = parca(ac_inc('beden'), (186, 288, 252, 372)); baldir.alpha_composite(parca(ac_inc('giyim'), (186, 288, 252, 372)))
    on.alpha_composite(kaydir(baldir, K1[0] - 224, 0))
    G, S1 = (126, 214), (236, 222)                                # yay kolu: omuzdan öne, omuz hizasında
    S2, E2, HND = (318, 214), (372, 200), (284, 214)              # çeken kol: dirsek arkada yukarıda, el çenede
    yk = bos(); yk.alpha_composite(kapsul(S1, (G[0] + 18, G[1]), 14, 10)); yk.alpha_composite(kelepce(S1, (G[0] + 18, G[1]), .8, 11))
    q = ImageDraw.Draw(yk); zincir(q, G[0] + 30, G[1] + 8)
    ck = bos(); ck.alpha_composite(kapsul(S2, E2, 14, 12)); ck.alpha_composite(kapsul(E2, (HND[0] + 14, HND[1]), 12, 10)); ck.alpha_composite(kelepce(E2, HND, .78, 11))
    yum1 = kaydir(parca(ac_inc('eller'), YAKIN_YUM), G[0] - 190, G[1] - 146)
    yum2 = kaydir(parca(ac_inc('eller'), UZAK_YUM), HND[0] - 344, HND[1] - 228)
    y, ip = yay(G[0] - 4, G[1], ger=1.0, cek=(HND[0] - 6, HND[1]))
    ok = bos(); q = ImageDraw.Draw(ok)
    q.line([(HND[0] - 6, HND[1]), (G[0] - 30, G[1])], fill=SAP + (255,), width=3)
    q.polygon([(G[0] - 42, G[1]), (G[0] - 30, G[1] - 5), (G[0] - 30, G[1] + 5)], fill=DEMIR[2] + (255,))
    ok = kontur(ok)
    OKS = [(324, 142 + D, 70, 54, False), (316, 168 + D, 104, 60, False)]                     # omuzdaki çekildi: sırtta iki ok kaldı
    L.update({'oklar_arka': oklar(OKS, False), 'arka_bacak': arka, 'cekme_kolu': ck, 'govde': ust, 'on_bacak': on,
              'oklar_on': oklar(OKS, True), 'bas': bas, 'yay': y, 'ok': ok, 'yay_kolu': yk, 'eller': bos(), 'goz_isik': goz})
    L['eller'].alpha_composite(yum1); L['eller'].alpha_composite(yum2)
    return L
SIRA_3 = ['oklar_arka', 'arka_bacak', 'cekme_kolu', 'govde', 'on_bacak', 'oklar_on', 'bas', 'yay', 'ok', 'yay_kolu', 'eller']
KABA = [(52, 58, 70), (96, 103, 114), (150, 157, 162), (196, 201, 202)]
def kaba(im):
    """Kaba poz taslağı görünümü: dört düz ton; çizilmiş uzuv ile hazır parça aynı dilde okunsun, bitmiş resim sanılmasın."""
    o = im.copy(); p = o.load()
    for y in range(H):
        for x in range(W):
            c = p[x, y]
            if c[3] and c[:3] != CIZ[:3]: l = lum(c); p[x, y] = KABA[0 if l < 50 else 1 if l < 95 else 2 if l < 140 else 3] + (255,)
    return o
def yaz(ad, L, sira):
    k = f'{O}katman_{ad}/'; os.makedirs(k, exist_ok=True); o = bos()
    for i, n in enumerate(sira + ['goz_isik']):
        L[n].save(f'{k}{i:02d}_{n}.png')
        if n != 'goz_isik': o.alpha_composite(L[n])
    o.save(f'{O}okcu_{ad}.png'); g = o.copy(); g.alpha_composite(L['goz_isik']); g.save(f'{O}okcu_{ad}_goz_yanik.png')
    kb = kaba(o); kb.save(f'{O}okcu_{ad}_kaba.png'); kb.alpha_composite(L['goz_isik']); kb.save(f'{O}okcu_{ad}_kaba_goz_yanik.png')
    json.dump({'tuval': [W, H], 'zemin_y': 371, 'sira': sira + ['goz_isik'], 'not': 'Körmös v6 ile aynı tuval ve zemin; göz ışığı yalnız saldırı hazırlığında'}, open(f'{k}katman.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    return o
def referans(ad, kaynak, siluet=False):
    """Üretim referansı: figür 4 kat (en yakın komşu), 1432 kare, düz yeşil zemin (#28BE50); v5 referansıyla aynı düzen."""
    im = Image.open(kaynak).convert('RGBA'); b = im.getbbox(); f = im.crop(b); f = f.resize((f.width * 4, f.height * 4), Image.NEAREST)
    if siluet: s = Image.new('RGBA', f.size, (0, 0, 0, 255)); s.putalpha(f.getchannel('A').point(lambda v: 255 if v > 127 else 0)); f = s
    z = Image.new('RGB', (1432, 1432), (40, 190, 80)); z.paste(f, ((1432 - f.width) // 2, (1432 - f.height) // 2), f); z.save(f'{O}{ad}')
if __name__ == '__main__':
    random.seed(7); yaz('v2_1_hazir', duruş_1(), SIRA_1)
    random.seed(7); yaz('v2_2_ok_cekme', duruş_2(), SIRA_2)
    random.seed(7); yaz('v2_3_diz_gerili', duruş_3(), SIRA_3)
    referans('uretim_ref_1_hazir.png', f'{O}okcu_v2_1_hazir.png')
    referans('uretim_ref_3_siluet_yedek.png', f'{O}okcu_v2_3_diz_gerili.png', siluet=True)
