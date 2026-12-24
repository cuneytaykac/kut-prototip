"""Okçu Körmös v12 kaba pozları: v12'nin kendi parçaları (kesik 339 resim) eklem yerlerinden döndürülerek dizilir. Yalnız poz ve siluet için;
oyuna girmez. Kiriş ve ok çizgi olarak çizilir (eski kiriş silinir). Kredisiz, yerel.
a) sadaktan ok alma  b) oku yaya koyma  c) diz çökmüş, gerili (göz yanık)  d) atıştan sonra diz çökük kalış (ceza anı)  e) yürüyüşten bir adım, yay aşağıda.
Tuval ve kök Körmös v6 ile aynı: 539 x 411, zemin satırı 371, kök x 266; kesik resim tuvale (140, 24) kaydırılarak oturur.
Çıktı: okcu_kormos/v12_poz/<ad>.png, <ad>_isik.png (b ve c: göz oku koyarken yanar, atışta söner), poz_olcu.json."""
import json, math, os
from PIL import Image, ImageDraw, ImageChops
O = 'okcu_kormos/'; P = O + 'v12_poz/'
TUVAL, ZEMIN, KX, KY = (539, 411), 371, 140, 24          # kesik -> tuval kayması
KES = Image.open(O + 'okcu_v12_339_kesik.png').convert('RGBA')
ISIK = Image.open(O + 'okcu_v12_isik.png').convert('RGBA')
V11 = Image.open(O + 'okcu_v11_uretim_339.png').convert('RGBA')        # renk ayırmak için (tonlamadan önce)
def PESTAMAL(c): return c[3] and c[2] - c[0] > 10 and 50 < (c[0] * 299 + c[1] * 587 + c[2] * 114) // 1000 < 190        # tuvalde, ayakta duruşun yerinde
def L(c): return (c[0] * 299 + c[1] * 587 + c[2] * 114) // 1000

# ---- parçalar (kesik koordinatı) ----
TIP_UST, TIP_ALT = (41, 15), (62, 208)                      # kirişin iki ucu (yay uçlarının hemen içi)
PARCA = {                                                     # parçanın kendisi (eklemde bindirme payıyla)
    'yay':         [(0, 0), (66, 0), (66, 126), (38, 126), (38, 168), (66, 168), (66, 216), (0, 216)],
    'on_kol':      [(100, 106), (103, 135), (98, 164), (70, 167), (38, 168), (38, 126), (70, 124), (86, 106)],
    'ust_kol':     [(162, 120), (194, 118), (197, 170), (160, 170), (158, 150)],
    'alt_kol':     [(150, 162), (200, 162), (200, 188), (194, 220), (148, 220), (150, 190)],
    'on_uyluk':    [(84, 198), (131, 198), (134, 272), (86, 272)],
    'on_baldir':   [(80, 250), (131, 250), (136, 347), (80, 347)],
    'arka_uyluk':  [(129, 198), (176, 198), (178, 274), (131, 274)],
    'arka_baldir': [(131, 252), (186, 252), (188, 347), (131, 347)],
}
SIL = {                                                       # gövdeden silinen (parçadan küçük: eklemde gövde kalır)
    'yay': PARCA['yay'],
    'on_kol':      [(90, 112), (93, 135), (90, 163), (70, 167), (38, 168), (38, 126), (70, 124), (84, 112)],
    'ust_kol':     [(166, 136), (194, 134), (197, 170), (162, 170), (162, 150)],
    'alt_kol':     [(161, 162), (200, 162), (200, 188), (194, 220), (161, 220)],
    'on_uyluk':    [(84, 216), (131, 216), (134, 272), (86, 272)],
    'on_baldir':   PARCA['on_baldir'],
    'arka_uyluk':  [(131, 216), (176, 216), (178, 274), (131, 274)],
    'arka_baldir': PARCA['arka_baldir'],
}
OK_B = [(200, 31), (214, 31), (214, 48), (204, 51), (199, 63), (194, 63), (197, 50), (200, 45)]   # sadaktaki üç oktan sağ üstteki
# eklemler (kesik)
OMUZ_ON, BILEK = (95, 125), (20, 135)
OMUZ_ARKA, DIRSEK, YUMRUK = (172, 122), (176, 167), (175, 200)
KALCA_ON, DIZ_ON, BILEK_ON = (110, 212), (115, 260), (118, 330)
KALCA_ARKA, DIZ_ARKA, BILEK_ARKA = (152, 212), (155, 262), (160, 330)
GOVDE_PIVOT = (130, 212)

def maske(poly):
    m = Image.new('L', KES.size, 0); ImageDraw.Draw(m).polygon(poly, fill=255); return m
def kesit(m):
    o = Image.new('RGBA', KES.size); o.paste(KES, mask=m); return o

def kiris_sil(im):
    """Yaydaki eski kirişi sil: (41,15)-(62,208) doğrusuna 1,6 px'ten yakın, açık renkli pikseller (y 15-205)."""
    p = im.load(); (x0, y0), (x1, y1) = TIP_UST, TIP_ALT; n = 0
    for y in range(15, 206):
        cx = x0 + (x1 - x0) * (y - y0) / (y1 - y0)
        for x in range(int(cx) - 3, int(cx) + 4):
            if 0 <= x < im.width and p[x, y][3] and abs(x - cx) <= 1.8 and L(p[x, y]) > 55: p[x, y] = (0, 0, 0, 0); n += 1
    return n

def parcalar():
    kullan = Image.new('L', KES.size, 0); out = {}; yay_m = maske(PARCA['yay'])
    for ad in ('yay', 'on_kol', 'ust_kol', 'alt_kol', 'on_baldir', 'arka_baldir', 'on_uyluk', 'arka_uyluk'):
        m = maske(PARCA[ad])
        if ad == 'on_kol': m.paste(0, mask=yay_m)                     # ön kol yayın aldığını almaz
        if ad in ('on_uyluk', 'arka_uyluk'):                          # peştamal (v11'de mavimsi) ve kara etek gövdede kalır
            mp = m.load(); kp = KES.load(); vp = V11.load()
            for y in range(KES.height):
                for x in range(KES.width):
                    if mp[x, y] and y < 266 and (L(kp[x, y]) < 28 or PESTAMAL(vp[x, y])): mp[x, y] = 0
        sm = maske(SIL[ad]); sm.paste(0, mask=ImageChops.subtract(maske(PARCA[ad]), m)) if ad in ('on_uyluk', 'arka_uyluk') else None
        out[ad] = kesit(m); kullan.paste(255, mask=sm)
    kiris_sil(out['yay']); kiris_sil(out['on_kol'])
    g = KES.copy(); g.paste((0, 0, 0, 0), mask=kullan); out['govde'] = g
    return out

# ---- geometri (ekran: y aşağı; açı derece, saat yönünün tersi pozitif) ----
def aci(v): return math.degrees(math.atan2(-v[1], v[0]))
def dondur(v, a):
    r = math.radians(a); return (v[0] * math.cos(r) + v[1] * math.sin(r), -v[0] * math.sin(r) + v[1] * math.cos(r))
def fark(a, b): return (b[0] - a[0], b[1] - a[1])
def topla(a, b): return (a[0] + b[0], a[1] + b[1])
def yerlestir(t, parca, pivot, a, hedef):
    """parca'yı (kesik) pivot çevresinde a derece döndür, pivotu tuvalde hedef'e koy."""
    r = math.radians(-a); c, s = math.cos(r), math.sin(r)
    # kaynak = R(-a)(q - hedef) + pivot ; R(a) v = (vx c' + vy s', -vx s' + vy c')
    A, B, C = c, s, pivot[0] - c * hedef[0] - s * hedef[1]
    D, E, F = -s, c, pivot[1] + s * hedef[0] - c * hedef[1]
    katman = parca.transform(TUVAL, Image.AFFINE, (A, B, C, D, E, F), Image.NEAREST)
    t.alpha_composite(katman)
def nokta(p, pivot, a, hedef): return topla(hedef, dondur(fark(pivot, p), a))
def ik(S, H, l1, l2, tercih):
    """İki kemik: S'den H'ye; dirsek/diz tercih(nokta) en küçük olan yanda."""
    dx, dy = H[0] - S[0], H[1] - S[1]; d = max(1e-6, min(math.hypot(dx, dy), l1 + l2 - .5))
    f = math.atan2(dy, dx); k = math.acos(max(-1, min(1, (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d))))
    adaylar = [(S[0] + l1 * math.cos(f + s * k), S[1] + l1 * math.sin(f + s * k)) for s in (1, -1)]
    E = min(adaylar, key=tercih)
    Hn = (E[0] + l2 * (H[0] - E[0]) / max(1e-6, math.hypot(H[0] - E[0], H[1] - E[1])), E[1] + l2 * (H[1] - E[1]) / max(1e-6, math.hypot(H[0] - E[0], H[1] - E[1])))
    return E, Hn
def t_(p): return (p[0] + KX, p[1] + KY)                     # kesik -> tuval (ayakta yerinde)

KIRIS, OK_GOVDE_ESKI, OK_UC, OK_TUY = (128, 134, 142, 255), (92, 88, 80, 255), (150, 156, 164, 255), (196, 200, 204, 255)
OK_GOVDE = (58, 54, 50, 255)
def ok_ciz(d, kuyruk, uc):
    """Ok: kuyruktan uca 2 px gövde, uçta 7 px yaprak uç, kuyrukta 9 px tüy."""
    vx, vy = uc[0] - kuyruk[0], uc[1] - kuyruk[1]; n = math.hypot(vx, vy); ux, uy = vx / n, vy / n; nx, ny = -uy, ux
    d.line([kuyruk, uc], fill=OK_GOVDE, width=2)
    d.polygon([topla(uc, (ux * 6, uy * 6)), topla(uc, (nx * 2.5, ny * 2.5)), topla(uc, (-ux * 3, -uy * 3)), topla(uc, (-nx * 2.5, -ny * 2.5))], fill=OK_UC, outline=(30, 32, 36, 255))
    for k in (0, 3, 6): d.line([topla(kuyruk, (ux * k, uy * k)), topla(kuyruk, (ux * k - nx * 3 - ux * 3, uy * k - ny * 3 - uy * 3))], fill=OK_TUY, width=1); \
        d.line([topla(kuyruk, (ux * k, uy * k)), topla(kuyruk, (ux * k + nx * 3 - ux * 3, uy * k + ny * 3 - uy * 3))], fill=OK_TUY, width=1)

def kur(poz, PR):
    t = Image.new('RGBA', TUVAL); d = ImageDraw.Draw(t)
    dy, ga = poz.get('govde_dy', 0), poz.get('govde_aci', 0)
    G = lambda p: nokta(p, GOVDE_PIVOT, ga, t_(topla(GOVDE_PIVOT, (0, dy))))
    # bacaklar
    bacak = {}
    for yan, (KA, DZ, BL, uy, ba) in {'arka': (KALCA_ARKA, DIZ_ARKA, BILEK_ARKA, 'arka_uyluk', 'arka_baldir'), 'on': (KALCA_ON, DIZ_ON, BILEK_ON, 'on_uyluk', 'on_baldir')}.items():
        kalca = G(KA); hedef = poz[yan + '_bilek']
        l1, l2 = math.dist(KA, DZ), math.dist(DZ, BL)
        if poz.get(yan + '_diz'):                                 # diz yerde: dizi ver, baldır yönünü ver
            diz = poz[yan + '_diz']; e = topla(diz, dondur((l2, 0), poz.get(yan + '_baldir_aci', 0)))
        else:
            diz, e = ik(kalca, hedef, l1, l2, poz.get('diz_tercih', lambda q: q[0]))       # diz öne (sola)
        bacak[yan] = (kalca, diz, e, uy, ba, KA, DZ, BL)
    for yan in ('arka', 'on'):
        kalca, diz, e, uy, ba, KA, DZ, BL = bacak[yan]
        yerlestir(t, PR[ba], DZ, aci(fark(diz, e)) - aci(fark(DZ, BL)), diz)
        yerlestir(t, PR[uy], KA, aci(fark(kalca, diz)) - aci(fark(KA, DZ)), kalca)
    # gövde (baş, sadak, peştamal birlikte)
    govde = PR['govde_' + poz.get('sadak', 'tam')]
    yerlestir(t, govde, GOVDE_PIVOT, ga, t_(topla(GOVDE_PIVOT, (0, dy))))
    # ön kol ve yay
    so = G(OMUZ_ON); kol_l = math.dist(OMUZ_ON, BILEK)
    kol_a = aci(fark(OMUZ_ON, BILEK)) + poz['on_kol_aci']
    bilek = topla(so, dondur(fark(OMUZ_ON, BILEK), poz['on_kol_aci']))
    yerlestir(t, PR['on_kol'], OMUZ_ON, poz['on_kol_aci'], so)
    yay_a = poz['on_kol_aci'] + poz.get('yay_aci', 0)
    yerlestir(t, PR['yay'], BILEK, yay_a, bilek)
    tu, ta = nokta(TIP_UST, BILEK, yay_a, bilek), nokta(TIP_ALT, BILEK, yay_a, bilek)
    olcu = {}
    # arka kol
    sa = G(OMUZ_ARKA); l1, l2 = math.dist(OMUZ_ARKA, DIRSEK), math.dist(DIRSEK, YUMRUK)
    if poz.get('el') == 'kiris':                                  # çekiş: el kirişin ortasından geri
        el = poz['el_yer']
    elif poz.get('el') == 'yerlestir':                            # ok koyma: el kirişin ortasında
        el = ((tu[0] + ta[0]) / 2 + 3, (tu[1] + ta[1]) / 2)
    else:
        el = poz['el_yer']
    dirsek, el2 = ik(sa, el, l1, l2, poz.get('dirsek_tercih', lambda q: q[1]))
    # kiriş ve ok
    if poz.get('el') == 'kiris':
        d.line([tu, el2, ta], fill=KIRIS, width=1)
    else:
        d.line([tu, ta], fill=KIRIS, width=1)
    if poz.get('ok') == 'yayda':                                  # kuyruk elde, uç yayın tutamağının ötesinde
        v = fark(el2, bilek); n = math.hypot(*v); uc = topla(bilek, (v[0] / n * 16, v[1] / n * 16))
        ok_ciz(d, el2, uc); olcu['ok_cikis_y'] = round(bilek[1], 1); olcu['ok_egim_derece'] = round(aci(v), 1)
    yerlestir(t, PR['ust_kol'], OMUZ_ARKA, aci(fark(sa, dirsek)) - aci(fark(OMUZ_ARKA, DIRSEK)), sa)
    yerlestir(t, PR['alt_kol'], DIRSEK, aci(fark(dirsek, el2)) - aci(fark(DIRSEK, YUMRUK)), dirsek)
    if poz.get('ok') == 'sadaktan':                               # sadaktan çekilen ok: elin üstünden çıkar
        ok_ciz(ImageDraw.Draw(t), topla(el2, (-10, 26)), topla(el2, (10, -22)))
    t.paste((0, 0, 0, 0), (0, ZEMIN, TUVAL[0], TUVAL[1]))          # zeminin altı boş
    isik = None
    if poz.get('goz'):
        isik = Image.new('RGBA', TUVAL); ik_k = ISIK.crop((KX, KY, KX + KES.width, KY + KES.height))
        yerlestir(isik, ik_k, GOVDE_PIVOT, ga, t_(topla(GOVDE_PIVOT, (0, dy))))
    bb = t.getbbox(); olcu.update(kutu=bb, boy=ZEMIN - bb[1], en=bb[2] - bb[0])
    if 'ok_cikis_y' in olcu: olcu['ok_cikis_birim'] = round((ZEMIN - olcu['ok_cikis_y']) / 8, 2); olcu['ok_cikis_px'] = round(ZEMIN - olcu['ok_cikis_y'], 1)
    return t, isik, olcu

D_ON_KOL, D_YAY, D_EL = 25, -45, (378, 196)       # ceza: kol aşağı-öne, yay alt ucu yerde; el omzun arkasında
DIZ_DY = 85                                       # diz çökünce kalça 85 px iner (arka uyluk 50 px, diz yerde)
def zemin_k(y): return y + ZEMIN - 1 - 346 - KY   # kesik y'nin tuvaldeki karşılığı için yardımcı değil; tuval y doğrudan verilir
POZLAR = {
    'a_ok_alma': dict(govde_dy=0, on_bilek=t_(BILEK_ON), arka_bilek=t_(BILEK_ARKA), on_kol_aci=58, yay_aci=-48,
                      el='serbest', el_yer=t_((194, 52)), dirsek_tercih=lambda q: q[1], ok='sadaktan', sadak='eksik'),
    'b_oku_koyma': dict(govde_dy=0, on_bilek=t_(BILEK_ON), arka_bilek=t_(BILEK_ARKA), on_kol_aci=40, yay_aci=-95,
                        el='yerlestir', dirsek_tercih=lambda q: -q[1], ok='yayda', sadak='eksik', goz=True),   # göz oku koyarken yanar
    'c_diz_gerili': dict(govde_dy=DIZ_DY, on_bilek=t_((86, 330)), arka_bilek=None, arka_diz=t_((125, 326)), arka_baldir_aci=-6,
                         on_kol_aci=-22, yay_aci=6, el='kiris', el_yer=t_((112, 190)), dirsek_tercih=lambda q: q[1], ok='yayda', sadak='eksik', goz=True),
    # d: atıştan sonra. Yay belirgin iner (alt ucu yere yakın, üst ucu öne yatık); çeken el omzun arkasına savrulmuş, açık (açık el
    # parçalarda yok: yumruk yerinde, istem açık el ister); gövde geri teper. Gerili duruştan (c) gölgesi ayrılsın diye.
    'd_ceza': dict(govde_dy=DIZ_DY + 2, govde_aci=-8, on_bilek=t_((86, 330)), arka_bilek=None, arka_diz=t_((125, 326)), arka_baldir_aci=-6,
                   on_kol_aci=D_ON_KOL, yay_aci=D_YAY, el='serbest', el_yer=D_EL, dirsek_tercih=lambda q: -q[1], sadak='eksik'),   # göz söner
    'e_adim': dict(govde_dy=4, on_bilek=t_((82, 330)), arka_bilek=t_((178, 318)), on_kol_aci=64, yay_aci=56,
                   el='serbest', el_yer=t_((186, 210)), dirsek_tercih=lambda q: -q[0]),
}

if __name__ == '__main__':
    os.makedirs(P, exist_ok=True)
    PR = parcalar()
    g = PR['govde']; PR['govde_tam'] = g
    e = g.copy(); m = Image.new('L', KES.size, 0); ImageDraw.Draw(m).polygon(OK_B, fill=255); e.paste((0, 0, 0, 0), mask=m); PR['govde_eksik'] = e
    # ayakta denetim: parçalar yerinde birleşince kesikle aynı mı (kiriş hariç)
    t0, _, _ = kur(dict(govde_dy=0, on_bilek=t_(BILEK_ON), arka_bilek=t_(BILEK_ARKA), on_kol_aci=0, yay_aci=0, el='serbest', el_yer=t_(YUMRUK),
                         dirsek_tercih=lambda q: abs(q[0] - t_(DIRSEK)[0]) + abs(q[1] - t_(DIRSEK)[1]),
                         diz_tercih=lambda q: min(math.dist(q, t_(DIZ_ON)), math.dist(q, t_(DIZ_ARKA)))), PR)
    ref = Image.new('RGBA', TUVAL); ref.alpha_composite(KES, (KX, KY))
    fark_px = sum(1 for a, b in zip(t0.getchannel('A').getdata(), ref.getchannel('A').getdata()) if (a > 0) != (b > 0))
    t0.save(P + '0_ayakta_parcadan.png')
    olc = {'ayakta_parcadan_golge_farki_px': fark_px}
    for ad, poz in POZLAR.items():
        if poz.get('arka_diz'): poz['arka_bilek'] = poz['arka_diz']
        t, isik, o = kur(poz, PR); t.save(P + ad + '.png'); olc[ad] = o
        if isik: isik.save(P + ad + '_isik.png')
    json.dump(olc, open(P + 'poz_olcu.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1, default=list)
    print(json.dumps(olc, ensure_ascii=False, default=list))
