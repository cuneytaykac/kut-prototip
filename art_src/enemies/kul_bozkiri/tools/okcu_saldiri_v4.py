"""Okçu saldırı v4: sırtından ok çekme (okcu_oksokme_v1 videosu) + v3'ün diz çökme ve germe kareleri. Kredisiz, yerel.
Şef'in 23 Aralık planı A. okcu_kormos klasöründen: python ../tools/okcu_saldiri_v4.py
Girdi: anim/oksokme_v1_339/ (okcu_oksokme_cevir.py) ve anim/saldiri_v3_339/ (YALNIZ OKUNUR; v3 klasörü değişmez).

- Hazırlık yine 800 ms: video 10 (el yaydan ayrılmış), 16, 24 (el sadakta), 46, 52, 58, 64 (ok yayda), sonra v3 26, 29, 32, 35, 40.
  v3 20 ve 23 düşer. Atıştan sonrası (66 … 91) v3'le aynı.
- 64 → 29 doğrudan: börk ucu tek karede 78 px iner (v3'teki en büyük iniş 23 → 26, 46 px). 26 araya girer: 52 + 26 px.
- Göz ışığı 350. ms'de yanar (atıştan 450 ms önce); kare sınırına denk gelsin diye 46, 52, 58 60'ar ms (Şef'in önerisi 50),
  64 ve diz kareleri 50'şer, gerili 40 200 ms.
- Tuval büyür: 46'da kol ve ok başın 126 px üstüne, 58'de ok ucu tuvalin 50 px soluna taşıyor. v4 tuvali 595 × 547:
  eski tuval sola 56, yukarı 136 px büyütüldü; kök x 322, zemin 507. Öteki klipler (bekleme, yürüyüş, darbe) 539 × 411 kalır.
- 26'nın uylukta kalan kahverengi lekesi: lekenin yeri eski videonun 26. karesinden bulunur (kırmızıya çalan koyu pikseller,
  uyluk bölgesi), 339'da o pikseller çevresindeki boyalı piksellerin ortalamasıyla içten dışa doldurulur, v12 rengine indirilir.
  Başka temizlik yok. Ok sadaktan ucu yukarıda çıkıyor (videonun kendisi); düzeltilmedi.
Çıktılar (anim/): saldiri_v4_339/NN.png (klip sırası), okcu_saldiri_v3_v4(_yavas).gif, okcu_saldiri_v4_gecisler.png,
okcu_saldiri_v4_ayrinti.png, okcu_kod_notu_v4.json."""
import json, os
from PIL import Image, ImageDraw
import sys; sys.path.insert(0, '../tools')
from duzeltme import font
from okcu_yurume_video import anahtar, PAL, _renk, TUVAL, ZEMIN, KOK
from okcu_video_cevir import kucult, kalca_x
from okcu_saldiri_v2 import SALDIRI as V3, golge
A = 'anim/'; ALTIN = (200, 168, 92, 255); YER = (90, 70, 40)
PAD = (56, 136); TUVAL4 = (TUVAL[0] + PAD[0], TUVAL[1] + PAD[1]); KOK4 = KOK + PAD[0]; ZEMIN4 = ZEMIN + PAD[1]

# (kaynak, kare, ms, aşama). o = ok çekme videosu (oksokme_v1_339), v = saldırı v3 (saldiri_v3_339)
HAZIRLIK = [('o', 10, 40, 'el yaydan ayrıldı'), ('o', 16, 40, 'sadağa uzanır'), ('o', 24, 90, 'el sadakta'),
            ('o', 46, 60, 'oku çeker'), ('o', 52, 60, 'oku öne getirir'), ('o', 58, 60, 'oku yaya getirir'),
            ('o', 64, 50, 'ok yayda'), ('v', 26, 50, 'diz çöker'), ('v', 29, 50, 'diz'), ('v', 32, 50, 'germe'),
            ('v', 35, 50, 'germe'), ('v', 40, 200, 'gerili')]
SONRA = [('v', i, ms, ad) for i, ms, ad in V3 if i not in (20, 23, 26, 29, 32, 35, 40)]   # 66 atış … 91
KLIP = HAZIRLIK + SONRA
GOZ_YANAR_MS = 800 - 450
# göz ışığının yeri, eski 339 tuvalinde (x, y). 35 ve 40 v3 kod notundan. Ötekiler: gözdeki açık pikselin ortası,
# v3 35'te ölçülenle aynı kaymayla (−7, −3): ışık göz çukurunun ön ucunda.
GOZ = {('o', 64): (236, 94), ('v', 26): (213, 143), ('v', 29): (219, 169), ('v', 32): (228, 167),
       ('v', 35): (241, 159), ('v', 40): (249, 158)}
GOZ_IC, GOZ_DIS = (190, 255, 250, 255), (38, 190, 196, 255)

def buyut(t):
    c = Image.new('RGBA', TUVAL4); c.alpha_composite(t, PAD); return c

def oku(k, i):
    """o: zaten büyük tuvalde (okcu_oksokme_cevir.py); v: v3, eski tuvalde"""
    return Image.open(A + (f'oksokme_v1_339/{i:03d}.png' if k == 'o' else f'saldiri_v3_339/{i:03d}.png')).convert('RGBA')

def buyuk(k, i):
    t = oku(k, i); return t if k == 'o' else buyut(t)

def leke26():
    """eski videonun 26. karesinde uyluktaki kırmızımsı koyu leke -> 339'da piksel kümesi (v3'ün çeviri yolu)"""
    k = json.load(open(A + 'okcu_cevir_olcu.json'))['k_saldiri']
    x0 = kalca_x(kucult(anahtar(Image.open(A + 'saldiri_v1_kare/000.png')), k))
    o = anahtar(Image.open(A + 'saldiri_v1_kare/026.png')); r = kucult(o, k); dx = round(KOK - x0); dy = ZEMIN - r.getbbox()[3]
    p = o.load(); M = Image.new('L', o.size)
    for y in range(o.height):
        for x in range(o.width):
            q = p[x, y]
            if q[3] and q[0] - q[1] > 12 and q[0] >= q[2] + 4 and q[0] - q[2] <= 14: M.putpixel((x, y), 255)
    m = M.resize(r.size, Image.BOX).point(lambda v: 255 if v > 90 else 0)
    T = Image.new('L', TUVAL); T.paste(m, (dx, dy))
    return {(x, y) for y in range(260, 321) for x in range(190, 281) if T.getpixel((x, y))}

def yakin(c):
    return min(_renk, key=lambda r: (r[0] - c[0]) ** 2 + (r[1] - c[1]) ** 2 + (r[2] - c[2]) ** 2)

def leke_temizle(t, maske):
    """leke uyluğun alt kenarında, kirli bir örtü gibi: altındaki doku görünüyor ama koyu. Lekenin dokusu korunur,
    parlaklığı tek bir katsayıyla üstündeki uyluğa yaklaştırılır (katsayı = üstteki 4 satırın ortası / lekenin ortası;
    kirişin açık çizgisi ölçüye girmez), sonra v12'nin en yakın rengi. Yeni çizgi ya da doku eklenmez."""
    t = t.copy(); p = t.load(); M = {q for q in maske if p[q][3]}
    L = lambda c: 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]
    ust = []
    for x in {q[0] for q in M}:
        y0 = min(y for xx, y in M if xx == x)
        ust += [L(p[x, y]) for y in range(y0 - 4, y0) if (x, y) not in M and p[x, y][3] and L(p[x, y]) < 110]
    kat = (sum(ust) / len(ust)) / (sum(L(p[q]) for q in M) / len(M))
    for q in M: p[q] = yakin(tuple(min(255, c * kat) for c in p[q][:3])) + (255,)
    return t, (len(M), round(kat, 2))

def bork(t):
    a = t.load()
    for y in range(t.height):
        xs = [x for x in range(190 + PAD[0], 330 + PAD[0]) if a[x, y][3] and sum(a[x, y][:3]) < 150]
        if xs: return y

def goz_ciz(im, xy, z=1.0, ox=0, oy=0):
    """göz ışığı önizlemesi (oyunda ayrı katman): 3 px parlak çekirdek, çevresi turkuaz"""
    d = ImageDraw.Draw(im); x, y = (xy[0] + PAD[0] - ox) * z, (xy[1] + PAD[1] - oy) * z; r = max(2, 3 * z)
    d.ellipse((x - r * 1.6, y - r * 1.2, x + r * 1.6, y + r * 1.2), fill=GOZ_DIS); d.ellipse((x - r * .7, y - r * .6, x + r * .7, y + r * .6), fill=GOZ_IC)

if __name__ == '__main__':
    os.makedirs(A + 'saldiri_v4_339', exist_ok=True)
    K = {}; rapor = {}
    for k, i, ms, ad in KLIP:
        t = oku(k, i)
        if (k, i) == ('v', 26): t, rapor['leke26_piksel'] = leke_temizle(t, leke26())
        K[(k, i)] = t if k == 'o' else buyut(t)
    for j, (k, i, ms, ad) in enumerate(KLIP): K[(k, i)].save(A + f'saldiri_v4_339/{j:02d}.png')
    V3K = {i: buyut(oku('v', i)) for i, _, _ in V3}

    # --- ölçüler: börk ucunun inişi, geçişlerde siluet örtüşmesi
    def iou(a, b):
        a, b = a.getchannel('A').point(lambda v: v > 0 and 255), b.getchannel('A').point(lambda v: v > 0 and 255)
        from PIL import ImageChops
        i_ = sum(1 for v in ImageChops.multiply(a, b).get_flattened_data() if v); u = sum(1 for v in ImageChops.lighter(a, b).get_flattened_data() if v); return round(i_ / u, 3)
    BAS = V3K[91]
    seri = [('v', 91)] + [(k, i) for k, i, _, _ in HAZIRLIK]
    olcu = []
    for a, b in zip(seri, seri[1:]):
        ta = BAS if a == ('v', 91) else K[a]; tb = K[b]
        kol_ustte = {('o', 16), ('o', 24), ('o', 46), ('o', 52)} & {a, b}      # kol başın üstünde: en üstteki koyu piksel börk değil
        olcu.append(dict(gecis=f'{a[0]}{a[1]}→{b[0]}{b[1]}', iou=iou(ta, tb), bork_inis=None if kol_ustte else bork(tb) - bork(ta)))
    dogrudan = dict(gecis='o64→v29 (26 olmadan)', iou=iou(K[('o', 64)], K[('v', 29)]), bork_inis=bork(K[('v', 29)]) - bork(K[('o', 64)]))
    v3olcu = [dict(gecis=f'v{a}→v{b}', iou=iou(V3K[a], V3K[b]), bork_inis=bork(V3K[b]) - bork(V3K[a])) for a, b in zip((91, 20, 23, 26, 29, 32, 35), (20, 23, 26, 29, 32, 35, 40))]
    rapor.update(gecisler_v4=olcu, dogrudan_64_29=dogrudan, gecisler_v3=v3olcu)
    print(json.dumps(rapor, ensure_ascii=False, indent=0))

    # --- zaman çizelgeleri
    def cizelge(L):
        z = 0; out = []
        for k, i, ms, ad in L: out.append((z, z + ms, (k, i), ms, ad)); z += ms
        return out
    BEKLE = 400
    C4 = [(0, BEKLE, ('v', 91), BEKLE, 'bekleme')] + [(a + BEKLE, b + BEKLE, q, ms, ad) for a, b, q, ms, ad in cizelge(KLIP)]
    C3 = [(0, BEKLE, ('v', 91), BEKLE, 'bekleme')] + [(a + BEKLE, b + BEKLE, q, ms, ad) for a, b, q, ms, ad in cizelge([('v', i, ms, ad) for i, ms, ad in V3])]
    assert C4[-1][1] == C3[-1][1] == BEKLE + 1500
    def yanik(c, q, a): return q in GOZ and BEKLE + GOZ_YANAR_MS <= a < BEKLE + 800

    SOL, SAG = 0, KOK4 + 128; UST = 0; cw, ch = SAG - SOL, TUVAL4[1]
    def panel(t, q, yan, gol):
        c = t.crop((SOL, UST, SAG, UST + ch))
        if gol: a = golge(c)
        else:
            a = Image.new('RGBA', c.size, ALTIN); a.alpha_composite(c)
        ImageDraw.Draw(a).line((0, ZEMIN4 - UST, cw, ZEMIN4 - UST), fill=YER if not gol else (150, 140, 120))
        if yan: goz_ciz(a, GOZ[q], 1.0, SOL, UST)
        return a
    def resim(tt):
        """tt: zaman (ms). 2 × 2: üstte renk v3 | v4, altta siyah gölge"""
        e3 = next(c for c in C3 if c[0] <= tt < c[1]); e4 = next(c for c in C4 if c[0] <= tt < c[1])
        g = Image.new('RGBA', (2 * cw + 30, 2 * ch + 110), (41, 46, 61, 255)); d = ImageDraw.Draw(g)
        for s, (e, ad, T) in enumerate(((e3, 'v3', V3K), (e4, 'v4', None))):
            q = e[2]; t = (V3K[q[1]] if T is not None else (BAS if q == ('v', 91) and e is C4[0] else K[q]))
            x = 10 + s * (cw + 10); yan = yanik(None, q, tt)
            g.paste(panel(t, q, yan, False), (x, 50)); g.paste(panel(t, q, yan, True), (x, 60 + ch + 40))
            kaynak = 'video' if q[0] == 'o' else 'v3'
            d.text((x + 4, 6), f'{ad}  ·  {kaynak} {q[1]}  ·  {e[3]} ms  ·  {e[4]}', font=font(17, True), fill=(235, 220, 160))
            d.text((x + 4, 28), f'{tt - BEKLE:+d} ms' + ('  ·  göz yanık' if yan else ''), font=font(15), fill=(160, 230, 225) if yan else (200, 200, 205))
        d.text((10, 60 + ch + 10), 'siyah gölge (aynı kareler)', font=font(15), fill=(200, 200, 205))
        return g.convert('RGB').quantize(96)
    sinir = sorted({c[0] for c in C3} | {c[0] for c in C4} | {C4[-1][1]})
    for ek, carp in (('', 1), ('_yavas', 4)):
        parca = [(a, b - a) for a, b in zip(sinir, sinir[1:])]
        if carp == 1:                                  # tarayıcılar 20 ms altını 100 ms oynatır: kısa parça bir öncekine katılır
            birles = []
            for a, s in parca:
                if s < 20 and birles: birles[-1] = (birles[-1][0], birles[-1][1] + s)
                else: birles.append((a, s))
            parca = birles
        G = [resim(a) for a, _ in parca]
        G[0].save(A + f'okcu_saldiri_v3_v4{ek}.gif', save_all=True, append_images=G[1:], duration=[s * carp for _, s in parca], loop=0)

    # --- geçiş sayfası: 91'den 40'a bütün kareler, renk ve gölge; 7'şerli iki sıra
    Z = 0.6; pw, ph = round(cw * Z), round(ch * Z)
    zaman = {q: (a - BEKLE) for a, b, q, ms, ad in C4[1:13]}
    L = [(('v', 91), 'bekleme 0 = v3 91', None)] + [((k, i), f'{"video" if k == "o" else "v3"} {i} · {ms} ms', ad) for k, i, ms, ad in HAZIRLIK]
    sira = [L[:7], L[7:]]
    s = Image.new('RGB', (7 * (pw + 8) + 12, 2 * (2 * ph + 110) + 60), (41, 46, 61)); d = ImageDraw.Draw(s)
    d.text((10, 8), 'Saldırı v4 hazırlığı: 91 (bekleme) → 40 (gerili), 800 ms. Turkuaz nokta: göz ışığı (350. ms, kodda ayrı katman).', font=font(18, True), fill=(235, 236, 238))
    for r, satir in enumerate(sira):
        y0 = 44 + r * (2 * ph + 110)
        for j, (q, et, ad) in enumerate(satir):
            t = BAS if q == ('v', 91) else K[q]; yan = q in GOZ and zaman.get(q, -1) >= GOZ_YANAR_MS
            x = 10 + j * (pw + 8)
            for m, gol in enumerate((False, True)):
                a = panel(t, q, yan, gol).resize((pw, ph), Image.BOX)
                s.paste(a.convert('RGB'), (x, y0 + 40 + m * (ph + 6)))
            d.text((x + 2, y0 + 2), et, font=font(14, True), fill=(235, 220, 160))
            ek = f'{zaman[q]}. ms' if q in zaman else 'başlangıç'
            if ad: ek += f' · {ad}'
            d.text((x + 2, y0 + 20), ek, font=font(13), fill=(200, 200, 205))
    s.save(A + 'okcu_saldiri_v4_gecisler.png')

    # --- ayrıntı: el değiştirme, 64 → 26 → 29 (26'sız), 26 lekesi, 32 → 35 elleri (oyun boyu ve 3 kat)
    def bolge(t, kutu, z):
        c = t.crop(kutu); a = Image.new('RGBA', c.size, ALTIN); a.alpha_composite(c); return a.resize((round(c.width * z), round(c.height * z)), Image.NEAREST)
    s = Image.new('RGB', (1900, 1690), (41, 46, 61)); d = ImageDraw.Draw(s); f1, f2 = font(18, True), font(14)
    # 1. el değiştirme
    d.text((10, 8), '1 · El değiştirme: 91 yay soldaki (sargılı) elde → 7–8 el bırakır → 10 el yukarıda, yay kelepçeli elde → 16 sadağa uzanır', font=f1, fill=(235, 236, 238))
    E = [('v', 91, BAS), ('o', 7, buyuk('o', 7)), ('o', 8, buyuk('o', 8)), ('o', 9, buyuk('o', 9)), ('o', 10, K[('o', 10)]), ('o', 16, K[('o', 16)])]
    kutu = (PAD[0] + 90, PAD[1] + 60, PAD[0] + 330, PAD[1] + 330)
    for j, (k, i, t) in enumerate(E):
        x = 10 + j * 312; s.paste(bolge(t, kutu, 1.25).convert('RGB'), (x, 60))
        d.text((x + 4, 36), f'{"video" if k == "o" else "v3"} {i}' + ('  (klipte yok)' if (k, i) in (('o', 7), ('o', 8), ('o', 9)) else ''), font=f2, fill=(235, 220, 160))
    # 2. 64 → 26 → 29, altta 26'sız
    y2 = 420; d.text((10, y2), f'2 · Diz çökme: börk ucu 64→29 doğrudan {dogrudan["bork_inis"]} px iner (v3\'te en çok 46). 26 araya girince '
                     f'{olcu[7]["bork_inis"]} + {olcu[8]["bork_inis"]} px. Yay 64\'te dik, 26–29\'da yatık, 32\'den sonra yine dik.', font=f1, fill=(235, 236, 238))
    kutu = (PAD[0] + 0, PAD[1] + 20, PAD[0] + 400, PAD[1] + 375)
    for j, q in enumerate((('o', 58), ('o', 64), ('v', 26), ('v', 29), ('v', 32))):
        x = 10 + j * 372; s.paste(bolge(K[q], kutu, 0.9).convert('RGB'), (x, y2 + 50))
        d.text((x + 4, y2 + 30), f'{"video" if q[0] == "o" else "v3"} {q[1]} · börk {bork(K[q]) - PAD[1]}', font=f2, fill=(235, 220, 160))
    # 3. 26 lekesi önce / sonra
    y3 = 800; d.text((10, y3), f'3 · v3 26: uyluktaki kahverengi leke ({rapor["leke26_piksel"][0]} piksel) açıldı (dokusu kalır, parlaklık × {rapor["leke26_piksel"][1]}). Solda önce (v3), sağda sonra (v4).', font=f1, fill=(235, 236, 238))
    kutu = (PAD[0] + 170, PAD[1] + 230, PAD[0] + 300, PAD[1] + 330)
    s.paste(bolge(buyut(oku('v', 26)), kutu, 4).convert('RGB'), (10, y3 + 36)); s.paste(bolge(K[('v', 26)], kutu, 4).convert('RGB'), (540, y3 + 36))
    # 4. 32 → 35 elleri: oyun boyu (yarı) ve 3 kat
    y4 = 1250; d.text((10, y4), '4 · v3 32 → 35: yayı tutan el değişir (32 kelepçeli, 35 sargılı). Solda oyun boyu (1080p, yarı ölçek; görünsün diye 2 kat), sağda kaynak 3 kat.', font=f1, fill=(235, 236, 238))
    for j, i in enumerate((32, 35)):
        k = K[('v', i)].crop((PAD[0] + 60, PAD[1] + 100, PAD[0] + 330, PAD[1] + 300)); a = Image.new('RGBA', k.size, ALTIN); a.alpha_composite(k)
        a = a.resize((k.width // 2, k.height // 2), Image.BOX).resize((k.width, k.height), Image.NEAREST)
        s.paste(a.convert('RGB'), (10 + j * 280, y4 + 60)); d.text((10 + j * 280, y4 + 36), f'v3 {i} · oyun boyu', font=f2, fill=(235, 220, 160))
        s.paste(bolge(K[('v', i)], (PAD[0] + 90, PAD[1] + 150, PAD[0] + 230, PAD[1] + 270), 3).convert('RGB'), (600 + j * 430, y4 + 60))
        d.text((600 + j * 430, y4 + 36), f'v3 {i} · 3 kat', font=f2, fill=(235, 220, 160))
    s.save(A + 'okcu_saldiri_v4_ayrinti.png')

    # --- kod notu (sayılar)
    z = 0; kareler = []
    for j, (k, i, ms, ad) in enumerate(KLIP):
        g = GOZ.get((k, i)) if z >= GOZ_YANAR_MS and z < 800 else None
        kareler.append(dict(dosya=f'saldiri_v4_339/{j:02d}.png', kaynak=('ok çekme videosu ' if k == 'o' else 'saldırı v3 ') + str(i), ms=ms, basla_ms=z, asama=ad,
                            goz=None if g is None else dict(tuval_px=[g[0] + PAD[0], g[1] + PAD[1]], koke_gore_px=[g[0] - KOK, g[1] - ZEMIN], birim=[round((KOK - g[0]) / 8, 1), round((ZEMIN - g[1]) / 8, 1)])))
        z += ms
    json.dump(dict(tuval=list(TUVAL4), kok_x=KOK4, zemin_y=ZEMIN4, not_='yalnız saldırı v4 bu tuvalde: eski tuval sola 56, yukarı 136 px büyütüldü. Öteki klipler 539 × 411, kök 266, zemin 371.',
                   hazirlik_ms=800, atis_karesi='saldiri_v4_339/12.png (v3 66)', goz_yanar_ms=GOZ_YANAR_MS, goz_soner='atış karesinde (12)',
                   ok_cikisi_koke_gore_px=[-248, -220], kareler=kareler, olcu=rapor),
              open(A + 'okcu_kod_notu_v4.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
