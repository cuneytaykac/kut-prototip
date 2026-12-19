"""Körmös v6: üç kusur düzeltmesi ve katmanlara ayırma (yerel, kredisiz).
Girdi kormos_v6_govde.png (üretilen, değişmez) + v5 katmanları (maske). Çıktı kormos/kormos_v6_{duzgun,beden,giyim,bas,silah,eller,goz_isik,birlesik,katmanlar}.png
Görünen her piksel düzeltilmiş gövdeden gelir; yalnız giysinin ALTINDA kalan ten elle tamamlanır."""
import sys
from yerel_v4 import *
import yerel_v4 as V
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from taslak import kucuk
oku = lambda k: Image.open(KL + f'kormos_{k}.png').convert('RGBA')
SIRA6 = ('beden', 'giyim', 'bas', 'silah', 'eller'); TENLER = set(RAMPA) | {(181, 187, 184)}
def komsu(m, sart):
    """Maskeyi, koşula uyan 4-komşularla bir piksel büyütür."""
    return m | {(x + i, y + j) for x, y in m for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)) if sart(x + i, y + j)}
def cok(ps): q = maske(ps).load(); return {(x, y) for y in range(TUV[1]) for x in range(TUV[0]) if q[x, y]}
def uzuv(p, M, P, w0, w1, isik=(.35, 1.0)):
    """Giysi altı uzuv: M içinde kalan, yumuşak silindir gölgeli ten."""
    L = sum(math.dist(a, b) for a, b in zip(P, P[1:]))
    for x, y in M:
        n, t = seg(x, y, P); w = w0 + (w1 - w0) * t / L; u = n / w
        if abs(u) > 1: continue
        p[x, y] = (SIYAH if abs(n) > w - 1 else ten(152 - 78 * abs(u - isik[0]) ** 1.7 - ((x * 3 + y * 5) % 7 - 3))) + (255,)
def ara(v):
    """Ten rampasında ara ton: koyular mavimsi kalır."""
    U = RAMPA + [(181, 187, 184), (204, 208, 204)]
    for a, b in zip(U, U[1:]):
        if v <= lum(b): k = max(0, (v - lum(a)) / (lum(b) - lum(a))); return tuple(round(a[i] + (b[i] - a[i]) * k) for i in range(3))
    return U[-1]
def duzelt():
    g = oku('v6_govde'); p = g.load(); gv, bv = oku('v5_giyim').load(), oku('v5_beden').load(); W, H = TUV
    # 1a kuşak: v5 laciverti, parlaklık üretilenden
    lac = {(x, y) for y in range(180, 262) for x in range(225, 320) if gv[x, y][3] and gv[x, y][:3] in LACI}
    for x, y in lac:
        if p[x, y][3]: L = lum(p[x, y]); p[x, y] = (round(L * .88), round(L), round(min(255, L * 1.25 + 1)), 255)
    # 1b bacak lekesi: kas çizgileri ve yara korunur, kalan küçük koyu/açık öbek silinir
    cz = [[(262, 640), (238, 700), (214, 760), (200, 800)], [(232, 800), (244, 836), (238, 872)], [(262, 790), (270, 830), (262, 880)], [(164, 862), (180, 884), (206, 884), (228, 866)], [(560, 670), (584, 740), (600, 810)], [(548, 918), (568, 934), (594, 930), (614, 910)], [(618, 840), (634, 872), (630, 905)]]
    K_ = [D(q) for q in cz] + [[(293, 236), (297, 241), (300, 247), (302, 252)]]
    bac = {(x, y) for x, y in cok([[(228, 214), (243, 219), (243, 275), (236, 290), (192, 290), (192, 250)], [(283, 225), (314, 225), (345, 300), (300, 302), (283, 276)]]) if bv[x, y][3] and bv[x, y][:3] in TENLER and p[x, y][3] and not gv[x, y][3]}
    ic = {(x, y) for x, y in bac if all((x + i, y + j) in bac for i in (-1, 0, 1) for j in (-1, 0, 1)) and min(abs(seg(x, y, q)[0]) for q in K_) > 2.1}
    Lm = Image.new('L', TUV); lp = Lm.load()
    for y in range(H):
        for x in range(W): lp[x, y] = round(lum(p[x, y])) if p[x, y][3] else 0
    f = {q: lp[q] for q in bac}
    for _ in range(2):                                                   # yalnız bacak teninden okuyan geniş ortanca
        h = {}
        for x, y in ic:
            v = sorted(f[x + i, y + j] for i in range(-3, 4) for j in range(-3, 4) if (x + i, y + j) in f and i * i + j * j < 11); h[x, y] = v[len(v) * 11 // 20]
        f.update(h)
    for q in ic: p[q] = ara(f[q]) + (255,)
    # 1c sol kelepçe: kol sargısı temiz, halka net, zincir halkanın altındaki kulptan sarkar
    kol = cok([[(191, 156), (200, 155), (222, 160), (222, 193), (207, 193), (189, 176), (186, 170), (190, 167)]]); zin = cok([[(174, 169), (187, 169), (190, 176), (207, 193), (216, 193), (216, 224), (174, 224)]]); es = {}
    sol = {q for q in kol | zin if p[q][3] and not (bv[q][:3] in TENLER)}
    iz = {q for q in cok([[(192, 156), (204, 156), (206, 172), (190, 172), (189, 169), (191, 163)]]) if p[q][3]}; kol |= iz; sol |= iz     # bilekteki eski halka izi
    for q in sol: es[q] = p[q]; p[q] = (0, 0, 0, 0)
    for x, y in sol & kol:
        dx, dy = x - 191, y - 160; t = dx * .8 + dy * .6; n = -dx * .6 + dy * .8; b = (t + n * .18) / 8; s = b - math.floor(b); k = 1 if s > .86 else 2
        p[x, y] = BEZ[max(0, k - (n > 8))] + (255,)
    for x, y in sol - kol:                                               # iki alan arasında kalan delik
        if not p[x, y][3] and sum(1 for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)) if p[x + i, y + j][3]) > 2: p[x, y] = BEZ[0] + (255,); kol.add((x, y))
    for x in range(203, 213):
        for y in range(182, 193):
            if not p[x, y][3] and y < x - 15: p[x, y] = BEZ[1] + (255,); kol.add((x, y)); sol.add((x, y))
    for x, y in sol & kol:
        if any(not p[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): p[x, y] = SIYAH + (255,)
    P = egri([(213, 160), (208, 174), (194, 187)]); Lk = seg(*P[-1], P)[1]; onc = {q for q in cok([[(160, 100), (240, 100), (240, 230), (160, 230)]]) if p[q][3]}; yeni = set()
    for y in range(152, 200):
        for x in range(180, 226):
            n, t = seg(x, y, P); u = t / Lk
            if abs(n) > 5.6 or not 0 < u < 1 or (p[x, y][3] and bv[x, y][:3] in TENLER and x < 205): continue
            k = 0 if abs(n) > 4.7 or u > .97 else 7.4 - abs(u - .5) * 5 if 2.9 < abs(n) else 1 if 2.1 < abs(n) <= 2.9 else 6 - abs(u - .5) * 6
            p[x, y] = METAL[max(0, min(7, round(k)))] + (255,); yeni.add((x, y))
    # ilmek (kullanıcı kararı): alt yarısı üretilen zincirin kendi pikselleri, üst halkalar kelepçenin dudağına bağlanır
    once = g.copy(); KAY = 3
    for (x, y), c in es.items():
        if y >= 197: L = min(150, lum(c) * 1.3 + (6 if lum(c) > 30 else 0)); p[x + KAY, y] = sec(METAL, L) + (255,)
    for k, x, y in ((('i', 187, 190), ('o', 185, 182), ('i', 207, 190), ('o', 205, 182))): halka(g, x, y, k)
    p = g.load(); o_ = once.load()
    for y in range(180, 198):
        for x in range(182, 214):
            c = p[x, y]
            if c != o_[x, y] and c[:3] in METAL[2:5]: p[x, y] = METAL[METAL.index(c[:3]) + 1] + (255,)
    yeni |= {(x, y) for y in range(178, 226) for x in range(174, 222) if p[x, y][3] and p[x, y] != o_[x, y]}
    g.save(KL + 'kormos_v6_duzgun.png'); return g, (sol & kol) | yeni
def ayir(F, sol):
    f = F.load(); bv = oku('v5_beden').load(); gi, ba = oku('v5_giyim'), oku('v5_bas'); gv, hv = gi.load(), ba.load(); W, H = TUV
    dolu = {(x, y) for y in range(H) for x in range(W) if f[x, y][3]}; bas_ = {q for q in dolu if hv[q][3]}
    ust_ = {q for q in dolu if gv[q][3]}
    koyu = lambda q: bv[q][3] and bv[q][:3] not in TENLER
    pes = {q for q in cok([[(229, 188), (315, 188), (315, 224), (283, 224), (283, 303), (242, 303), (242, 219), (229, 214)]]) & dolu if koyu(q)}
    sag = {q for q in cok([[(326, 201), (337, 188), (357, 177), (366, 180), (366, 202), (373, 204), (373, 231), (360, 231), (360, 212), (333, 212), (330, 206)]]) & dolu if koyu(q)}
    bez = {q for q in cok([[(190, 280), (246, 286), (246, 349), (206, 349), (190, 300)], [(296, 288), (352, 296), (352, 352), (318, 352), (296, 305)]]) & dolu if bv[q][:3] in BEZ}
    sar = komsu(bez, lambda x, y: (x, y) in dolu and bv[x, y][:3] == SIYAH); M = (ust_ | pes | sag | sar | (sol & dolu)) - bas_
    yalniz = {q for q in dolu - bas_ - M if not bv[q][3]}; M |= {q for q in yalniz if any((q[0] + i, q[1] + j) in M for i in (-1, 0, 1) for j in (-1, 0, 1))}   # kenar artığı giyime
    kalan = dolu - bas_ - M                                              # bedende kopuk kalan birkaç piksel de giyimindir
    while kalan:
        y1 = [kalan.pop()]; k = 0
        while k < len(y1):
            x, y = y1[k]; k += 1
            for i in (-1, 0, 1):
                for j in (-1, 0, 1):
                    if (x + i, y + j) in kalan: kalan.discard((x + i, y + j)); y1.append((x + i, y + j))
        if len(y1) < 60: M |= set(y1)
    b = Image.new('RGBA', TUV); g = b.copy(); h = b.copy(); bp, gp, hp = b.load(), g.load(), h.load()
    for q in dolu: (hp if q in bas_ else gp if q in M else bp)[q] = f[q]
    for y in range(H):                                                   # başın altında kalan kürk ve boyun v5'ten
        for x in range(W):
            if (x, y) in bas_:
                if gv[x, y][3]: gp[x, y] = gv[x, y]
                if bv[x, y][3]: bp[x, y] = bv[x, y]
    for q in ust_ & M:                                                   # üst giyimin altı: v5 gövde teni
        if bv[q][3] and not koyu(q): bp[q] = bv[q]
        elif bv[q][3] and q[1] < 186: bp[q] = bv[q]
    tum = M | bas_
    # bel: son ten satırı aşağı uzar, sonra düz koyu iç bez (çıplaklık yok)
    for x in range(232, 314):
        for y in range(187, 246):
            if (x, y) not in tum: continue
            sl, sg = 238 - max(0, y - 196) * .3, 304 + max(0, y - 198) * .33
            if not sl <= x <= sg: continue
            if y < 205: v = [lum(bv[i, k]) for i in range(x - 5, x + 6) for k in range(176, 189) if bv[i, k][3] and bv[i, k][:3] in TENLER]; bp[x, y] = (SIYAH if x < sl + 1 or x > sg - 1 else ten((sum(v) / len(v) if v else 70) - (y - 188) * .7 - (8 if abs(x - 272) < 1 else 0))) + (255,)
    for x, y in cok([[(235, 204), (306, 204), (313, 223), (300, 233), (270, 240), (264, 246), (258, 240), (242, 232), (230, 215)]]) & tum:
        u = (x - 270) / 42; s = (y + 4 * u * u) % 9; bp[x, y] = (BEZ[0] if y < 206 or s < 1 else BEZ[2] if s < 4 and u < .3 else BEZ[1]) + (255,)
    for x, y in pes:                                                     # iç bacaklar: komşu ten rengi uzar, dışı siyah çizgi
        if y < 226 or bp[x, y][3]: continue
        a = 263 - (y - 238) * 20 / 35; c = 265 + (y - 238) * 18 / 40
        if x < 264 and x <= a and y < 276: bp[x, y] = (SIYAH if x > a - 1.2 else ten(82 - (x - 243) * 1.1)) + (255,)
        elif x >= 264 and x >= c and y < 280: bp[x, y] = (SIYAH if x < c + 1.2 else ten(92 + (x - 264) * 2.6)) + (255,)
    uzuv(bp, sar & cok([[(180, 280), (250, 280), (250, 352), (180, 352)]]), [(220, 280), (222, 320), (222, 351)], 20, 11); uzuv(bp, sar & cok([[(290, 285), (356, 285), (356, 356), (290, 356)]]), [(317, 288), (328, 322), (337, 356)], 21, 11)
    uzuv(bp, sol, [(190, 161), (228, 189)], 11, 15, (-.3, 1)); uzuv(bp, sag, [(341, 180), (349, 216)], 17, 12)
    for x, y in cok([[(188, 154), (204, 154), (208, 176), (190, 174)]]) & M:
        if not bp[x, y][3] or bp[x, y][:3] not in TENLER: bp[x, y] = ten(104) + (255,)
    for x, y in [q for q in M if bp[q][3]]:                              # giysi altının dış çizgisi
        if any(not bp[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): bp[x, y] = SIYAH + (255,)
    e = Image.new('RGBA', TUV); ev = oku('v5_eller').load(); ep = e.load()
    for q in dolu - M - bas_:
        if ev[q][3]: ep[q] = f[q]
    R = {'beden': b, 'giyim': g, 'bas': h, 'silah': oku('v5_silah'), 'eller': e, 'goz_isik': oku('v5_goz_isik')}
    for k, im in R.items(): im.save(KL + f'kormos_v6_{k}.png')
    return R
def fark(a, b): a, b = a.load(), b.load(); return sum(1 for y in range(TUV[1]) for x in range(TUV[0]) if a[x, y] != b[x, y] and (a[x, y][3] or b[x, y][3]))
if __name__ == '__main__':
    F, sol = duzelt(); ayir(F, sol); R = {k: oku('v6_' + k) for k in SIRA6 + ('goz_isik',)}                   # dosyadan geri okunur
    tek = oku('v6_duzgun'); print('silahsız fark', fark(ust(R, ('beden', 'giyim', 'bas')), tek))
    t2 = tek.copy(); t2.alpha_composite(oku('v5_silah')); t2.alpha_composite(R['eller']); A = ust(R, SIRA6); print('baltalı fark', fark(A, t2)); A.save(KL + 'kormos_v6_birlesik.png'); G = A.copy(); G.alpha_composite(R['goz_isik'])
    print('düzeltmeyle değişen', fark(tek, oku('v6_govde')))
    kirp = lambda o: o.crop(o.getbbox()); cr = kirp(Image.open(K + '../../character/player_demirci/hedef_294.png').convert('RGBA')); W = 2100; s = Image.new('RGB', (W, 2560), (238, 240, 240)); d = ImageDraw.Draw(s); yaz = lambda x, y, m, b=32: d.text((x, y), m, font=font(b, True), fill=YAZI)
    yaz(40, 16, 'Körmös v6: düzeltildi ve katmanlara ayrıldı', 44); d.rectangle((0, 130, W, 850), fill=ZEMIN); d.rectangle((0, 850, W, 862), fill=KOYU); x = 40
    for ad, im in (('Birleşik', kirp(A)), ('ÇIRAK', cr)): yaz(x, 84, ad); koy(s, im.resize((im.width * 2, im.height * 2), 0), x, 850); x += im.width * 2 + 50
    for j, (ad, k) in enumerate((('Bacak: önce', (188, 206, 352, 306)), ('Kelepçe: tek zincir', (160, 118, 242, 222)))):
        X = x + j * 560; yaz(X, 136, ad, 26); yaz(X, 498, ad.replace('önce', 'yeni').replace('tek zincir', 'yeni ilmek'), 26)
        for r, im in enumerate((oku('v6_duzgun_tek_zincir' if j else 'v6_govde'), tek)): z = 3; q = im.crop(k); q = q.resize((q.width * z, q.height * z), 0); d.rectangle((X, 172 + r * 362, X + q.width, 172 + r * 362 + q.height - 1), fill=(190, 197, 198)); s.paste(q, (X, 172 + r * 362), q)
    yaz(40, 885, 'Katmanlar, arkadan öne'); n = 3; w = (W - 80 - 40) // 3
    for i, (ad, k) in enumerate((('1 beden', 'beden'), ('2 giyim', 'giyim'), ('3 baş', 'bas'), ('4 silah', 'silah'), ('5 eller', 'eller'), ('6 göz ışığı', 'goz_isik'))):
        X, Y_ = 40 + i % 3 * (w + 20), 935 + i // 3 * 540; q = R[k].crop((86, 36, 386, 376)); h = Image.new('RGBA', q.size, (188, 195, 196, 255)); h.putalpha(A.crop((86, 36, 386, 376)).getchannel('A')); h.alpha_composite(q); h = h.resize((450, 510), 0) if 0 else h.resize((300, 340), 0)
        h = h.resize((450, 510), Image.NEAREST); d.rectangle((X, Y_, X + w, Y_ + 522), fill=ZEMIN); s.paste(h, (X + (w - 450) // 2, Y_ + 8), h); d.text((X + 12, Y_ + 8), ad, font=font(26, True), fill=YAZI)
    yaz(40, 2025, 'Oyundaki boy: göz ışığı kapalı ve açık'); P = W // 2 - 50
    for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((62, 68, 75), (32, 34, 40)))):
        x0 = 40 + j * (P + 20); d.rectangle((x0, 2080, x0 + P, 2510), fill=gok); d.rectangle((x0, 2495, x0 + P, 2515), fill=yr); X = x0 + 60
        for im in (kirp(A), kirp(G), cr): q = kucuk(im); koy(s, q, X, 2495); X += q.width + 90
    s.save(KL + 'kormos_v6_katmanlar.png')
    if len(sys.argv) > 1:
        z = Image.new('RGB', (1960, 1320), (205, 210, 211))
        for i, im in enumerate((tek, R['beden'])): q = im.crop((160, 118, 240, 228)).resize((960, 1320), 0); z.paste(q, (i * 980, 0), q)
        z.save(sys.argv[1] + '/v6k.png')
