"""Okçu Körmös v11 hazırlığı: v10b'nin (dik sivri börk, koyu sargı) üretimden önce temizlenmesi ve referansın kurulması (kredisiz, yerel).
Temizlenen kusurlar (model kopyalar):
 1. sargı ile kulaklık arasındaki açık şerit: kulaklık parçasında kalan v4 teni (açık pikseller) atılır
 2. ön omzun kırık sol üst çizgisi: omuz parçası üstte yuvarlak bir elipsle kırpılıp yeniden çizilir
 3. börkteki yatay gerilme izleri: koni satır satır değil iki yönlü eşlenir, kaynak satır uçları yumuşatılır
 4. alın şeridindeki dikey çizgiler: gözün önü ve arkasındaki şeritte her satır kendi ortalama tonuna iner
 5. kelepçenin köşeli kesik ucu: yuvarlak uç
 6. okların eski giriş yerlerindeki çentikler: arka kolun sağ kenarı (v4 y 360-440 ve 480-610) yumuşatılır
Gözler sönük. Referans: düz yeşil zemin, tamsayı büyütme, dört yanda boşluk, yazısız."""
import math
from PIL import Image, ImageDraw, ImageChops
import okcu_kormos_v10 as M
import okcu_kormos_v7_taslak as T
import okcu_kormos_v9_baslar as B9
from okcu_kormos_v8_baslar import Q, boya, cizgi, kontur, katman, sil, kirp, t, CIZ, OX, OY, TW, TH
O = M.O
L = lambda c: .3 * c[0] + .59 * c[1] + .11 * c[2]
def kulaklik():
    k = M.kulaklik(); a = k.load()
    for y in range(TH):
        for x in range(OX + 420, OX + 520):
            if a[x, y][3] and L(a[x, y]) > 95: a[x, y] = (40, 41, 47, 255)          # v4 teni: keçenin koyu tonu
    return k
def on_omuz():
    k = M.on_omuz(); m = Image.new('L', (TW, TH), 0); d = ImageDraw.Draw(m)
    d.ellipse((OX + 246, OY + 338, OX + 360, OY + 500), fill=255); d.rectangle((OX + 200, OY + 440, OX + 420, OY + 640), fill=255); d.rectangle((OX + 300, OY + 300, OX + 420, OY + 640), fill=255)
    k.putalpha(ImageChops.multiply(k.getchannel('A'), m)); ic = katman(); ic.alpha_composite(k)
    a = ic.getchannel('A').point(lambda v: 255 if v else 0); ic.putalpha(a)
    return kontur(kirp(ic, [(240,330),(420,330),(420,640),(240,640)]), 3)
def bork_koni(ust=22, alt=164, cx=392, hw_alt=76, hw_ust=13, us=0.85):
    a = M.DONOR.load(); src_ust, src_alt = 4, 162; uc = {}
    for ys in range(src_ust, src_alt + 1):
        xs = [x for x in range(262, 560) if a[x + OX, ys + OY][3] > 60]
        if xs: uc[ys] = (xs[0], xs[-1])
    ys_l = sorted(uc); yum = {}
    for ys in ys_l:
        w = [uc[q] for q in ys_l if abs(q - ys) <= 6]; yum[ys] = (sum(p[0] for p in w) / len(w), sum(p[1] for p in w) / len(w))
    k = katman(); kp = k.load()
    for yt in range(ust, alt + 1):
        u = (alt - yt) / (alt - ust); ys = min(ys_l, key=lambda q: abs(q - (src_alt - u * (src_alt - src_ust))))
        hw = hw_ust + (hw_alt - hw_ust) * (1 - u) ** us
        if yt - ust < 6: hw *= 0.55 + 0.45 * math.sqrt((yt - ust) / 6)
        x0, x1 = round(cx - hw), round(cx + hw); l, r = yum[ys]
        for x in range(x0, x1 + 1):
            s = (x - x0) / max(1, x1 - x0); xs = round(l + s * (r - l)); c = a[xs + OX, ys + OY]; j = 1
            while c[3] < 60 and j < 40: c = a[xs + OX + (j if s < .5 else -j), ys + OY]; j += 1
            kp[x + OX, yt + OY] = c[:3] + (255,)
    return kontur(k, 3)
def alin_duzle(h):
    """Gözün önündeki ve arkasındaki alın-şakak şeridi: dikey çizgiler silinir, her satır kendi ortalama tonunda kalır (kayık başta)."""
    p = h.load()
    for x0, x1, y0, y1 in ((296, 319, 204, 246), (368, 428, 204, 244)):
        for y in range(y0, y1):
            row = [(x + OX + M.DX, y + OY) for x in range(x0, x1)]
            c = [p[q] for q in row if p[q][3] > 200 and L(p[q]) > 40]
            if not c: continue
            m = [sum(v[i] for v in c) / len(c) for i in range(3)]
            for q in row:
                if p[q][3] > 200 and L(p[q]) > 40:
                    f = 1 - 0.35 * max(0, (q[0] - OX - M.DX - 368) / 60) if x0 > 300 else 1   # şakak, kulaklığa doğru gölgeye iner
                    p[q] = tuple(round(v * f) for v in m) + (255,)
    return h
def bas(ramp, tohum):
    h = katman(); boya(h, M.KAFA10, t(7))
    h.alpha_composite(M.parca(M.YUZ))
    kb = katman(); B9.bez(kb, ramp, tohum); sil(kb, [(506,100),(720,100),(720,460),(506,460)]); h.alpha_composite(kontur(kb, 3))
    h.alpha_composite(M.kuyruk(ramp)); h.alpha_composite(kulaklik())
    h.alpha_composite(bork_koni()); h.alpha_composite(M.kenar())
    return alin_duzle(M.tasi(h, M.DX))
def kenar_yumusat(o, y0, y1, xmin, pen=7):
    """Sağ kenar: satır satır en sağ dolu piksel, ±pen satırlık ortalamaya çekilir; taşan silinir, eksik komşu renkle dolar, 3 px çizgi."""
    p = o.load(); sag = {}
    for y in range(y0 - pen, y1 + pen):
        xs = [x for x in range(OX + xmin, OX + xmin + 220) if p[x, y + OY][3] > 60]
        if xs: sag[y] = xs[-1]
    for y in range(y0, y1):
        w = [sag[q] for q in range(y - pen, y + pen + 1) if q in sag]; s = round(sum(w) / len(w)); r = sag[y]; Y = y + OY
        for x in range(s + 1, r + 1): p[x, Y] = (0, 0, 0, 0)
        for x in range(r + 1, s + 1): p[x, Y] = p[r - 5, Y]
        for x in range(s - 2, s + 1): p[x, Y] = CIZ
    return o
def kelepce_uc(o):
    """Arka bilekteki kelepçenin sağ ucu: köşeli kesik yerine yuvarlak uç."""
    d = ImageDraw.Draw(o); x0, y0, y1 = 752, 642, 702; c = o.getpixel((OX + 740, OY + 671))
    d.rectangle((OX + x0, OY + y0, OX + 800, OY + y1), fill=(0, 0, 0, 0))
    d.ellipse((OX + x0 - 14, OY + y0, OX + x0 + 16, OY + y1), fill=CIZ)
    d.ellipse((OX + x0 - 11, OY + y0 + 3, OX + x0 + 13, OY + y1 - 3), fill=c)
    d.line((OX + x0 - 6, OY + y0 + 12, OX + x0 + 6, OY + y0 + 14), fill=(70, 74, 80, 255), width=3)   # ucun ışığı
    return o
def kur11():
    ust = M.govde_ust(); sil(ust, M.BAS_SIL); M.gogus_ustu(ust)
    h = bas(M.BEZ['b'], 15)
    s = T.SADAK_B; o = katman(); kay = lambda x, y: T.P(x, y, 1)
    o.alpha_composite(T.sadak(kay(*s['m']), kay(*s['b']), s['oklar']))
    govde = katman(); govde.alpha_composite(T.ALT); govde.alpha_composite(on_omuz()); govde.alpha_composite(M.boyun()); govde.alpha_composite(ust)
    kenar_yumusat(govde, 360, 440, 640); kenar_yumusat(govde, 480, 612, 660); kelepce_uc(govde)
    o.alpha_composite(govde); o.alpha_composite(T.kayis([kay(x, y) for x, y in s['kayis']])); o.alpha_composite(h)
    o.alpha_composite(T.YAY); o.alpha_composite(T.tuval(T.YUMRUK4))
    return o, govde, h
def referans(o, k=2, pay=120, zemin=(0, 177, 64)):
    """Düz yeşil zemin, tamsayı kat (en yakın piksel), dört yanda boşluk, kare tuval (1:1)."""
    b = o.getbbox(); c = o.crop(b); c = c.resize((c.width * k, c.height * k), Image.NEAREST)
    n = max(c.size) + 2 * pay; r = Image.new('RGB', (n, n), zemin); r.paste(c, ((n - c.width) // 2, (n - c.height) // 2), c); return r
if __name__ == '__main__':
    o, g, h = kur11(); r = M.V.indir(o)
    r.save(O + 'okcu_v11_hazir_339tuval.png'); M.isik(r).save(O + 'okcu_v11_hazir_339tuval_isik.png'); M.V.indir(h).save(O + 'okcu_v11_hazir_bas339.png')
    o.save(O + 'okcu_v11_hazir_tam.png')
    ref = referans(o); ref.save(O + 'uretim_ref_v11.png')
    print('ölçü', {k: round(v, 1) for k, v in M.olc(r, M.V.indir(h)).items()}, 'delik', M.delik(r, M.V.indir(h)), 'referans', ref.size)
