"""Okçu saldırı v3 (yay temizliği yeniden), bekleme v2, darbe v2. Kredisiz, yerel. Şef'in 23 Aralık ikinci düzeltme turu.
okcu_kormos klasöründen: python ../tools/okcu_saldiri_v3.py
Girdi: anim/saldiri_v1_339/ (ham çeviri) ve anim/yurume_v1b_339/.
- Fazladan ok 87, 89, 91'den silinir. Okun yayın üstünden geçtiği satırlarda yay kolu kendi dokusuyla kapatılır:
  kolun dış kenarı (gözle ölçülen eğri) ile okun sağ kenarı arasına, aynı satırda hemen sağdaki kol pikselleri kopyalanır.
- 87: okun üstteki küt parçası silinir; 225–262 satırlarında ok düz çubuk olarak silinir, yanında kalan kırıntı da gider;
  elin ve kolun açık kalan sol kenarına v12'nin koyu dış çizgisi konur (yalnız o piksel).
- Kiriş: yayın iki ucu arasında tek düz çizgi, yürüyüş 56'nın kiriş renkleriyle (2 açık + 1 koyu). Yalnız boş piksele çizilir:
  kol, el, gövde ve yayın arkasında kalan yeri görünmez; gövdeye girdikten sonra öbür yanda yeniden çıkmaz.
- 89 kalır: atılınca 87→91 siluet örtüşmesi 0,36'ya düşüyor (87→89 0,50, 89→91 0,57).
Çıktılar (anim/): saldiri_v3_339/, bekleme_v2_339/, darbe_v2_339/, okcu_yay_temizlik_v2.png, okcu_birlesik_v2(_yavas).gif,
okcu_gecisler_v3.png, okcu_yay_aci.json."""
import json, os
from PIL import Image, ImageDraw
import sys; sys.path.insert(0, '../tools')
from duzeltme import font
from okcu_yurume_video import TUVAL, ZEMIN, KOK
from okcu_saldiri_v2 import SALDIRI, BEKLEME, DARBE, bekleme, darbe, golge, cizgi_uydur
A = 'anim/'; ALTIN = (200, 168, 92, 255)
KIRIS = ((99, 106, 113, 255), (119, 125, 131, 255), (29, 37, 43, 255))   # yürüyüş 56: üstte iki açık, altta bir koyu

def lum(v): return (v[0] + v[1] + v[2]) / 3

# kolun okla örtülen dış kenarı: satır -> x. Okun bandı: sol, sağ (okun sağ koyu kenarı dahil)
YAY = {91: dict(satir=range(188, 198), sol=137, sag=142,
                kenar={188: 138, 189: 140, 190: 141, 191: 143, 192: 144, 193: 145, 194: 146, 195: 147, 196: 147, 197: 149},
                alt=198, kiris=((131, 178), (338, 255))),
       89: dict(satir=range(186, 197), sol=132, sag=138,
                kenar={y: round(132 + (y - 185) * 11 / 12) for y in range(186, 197)},
                alt=197, kiris=((134, 172), (344, 247))),
       87: dict(satir=range(189, 225), sol=122, sag=None,
                kenar={y: round(124 + (y - 188) * 7 / 36) for y in range(189, 225)},
                el=range(225, 263), alt=263, kiris=((123, 166), (188, 268)))}
KOYU = (14, 18, 20, 255)                                                  # v12 dış çizgisi

def cekirdek(p, y, x0, x1):
    """okun açık çekirdeği: [x0, x1] içinde en sağdaki açık piksel (87'de oku satır satır bulmak için)"""
    xs = [x for x in range(x0, x1 + 1) if p[x, y][3] and lum(p[x, y]) >= 60]
    return max(xs) if xs else None

def temizle(t, k):
    t = t.copy(); p = t.load(); sil = dol = 0
    for y in k['satir']:
        sag = k['sag'] if k['sag'] is not None else (cekirdek(p, y, 124, 131) or 129) + 1
        e = k['kenar'][y]
        if e > sag:                                   # kenar okun sağında: aradaki açık tüy pikselleri de gider
            while e < sag + 8 and p[e, y][3] and lum(p[e, y]) >= 80: e += 1
        for x in range(k['sol'], min(e, sag + 1) if e <= sag else e):
            if p[x, y][3]: p[x, y] = (0, 0, 0, 0); sil += 1
        if e <= sag:                                  # kolun okla örtülen yeri: aynı satırda hemen sağdaki kol dokusu
            w = sag - e + 1
            for x in range(e, sag + 1):
                s = p[x + w, y] if p[x + w, y][3] else p[sag + 1, y]
                p[x, y] = s; dol += 1
    for y in k.get('el', ()):                         # 87: kolun ele girdiği yer ve elin yanı. Ok düz bir çubuk: x = 130 - (263 - y) * 0,054
        xc = 130 - (263 - y) * 0.054
        for x in range(round(xc - 2.5), round(xc + 2.5) + 1):
            if p[x, y][3]: p[x, y] = (0, 0, 0, 0); sil += 1
        x = round(xc + 2.5) + 1; r = 0
        while p[x + r, y][3]: r += 1
        if 0 < r <= 3:                                # okun yanında kalan tek başına kırıntı
            for j in range(r): p[x + j, y] = (0, 0, 0, 0); sil += 1
        elif r and lum(p[x, y]) >= 60: p[x, y] = KOYU; dol += 1      # elin ya da kolun açık kalan sol kenarına dış çizgi
    e_, b_ = cizgi_uydur(t.getchannel('A'))           # aşağısı: okun yalnız kaldığı yer, koşu bütün silinir
    for y in range(k['alt'], 372):
        cx = e_ * y + b_; xs = [x for x in range(int(cx) - 12, int(cx) + 14) if p[x, y][3]]; runs = []
        for x in xs:
            if runs and x == runs[-1][-1] + 1: runs[-1].append(x)
            else: runs.append([x])
        r = next((r for r in runs if r[0] <= cx + 3 and r[-1] >= cx - 3), None)
        if r and (len(r) <= 9 or y > 340):
            for x in r: p[x, y] = (0, 0, 0, 0); sil += 1
    bos = t.getchannel('A').load()                     # kiriş yalnız boş piksele
    (x0, y0), (x1, y1) = k['kiris']; n = max(abs(x1 - x0), abs(y1 - y0)); yatay = abs(x1 - x0) >= abs(y1 - y0); ciz = 0
    gorunen = 0                                       # görünür parça bitip kiriş gövdeye girince durur: öbür yanda boşluğa taşmaz
    for s in range(n + 1):
        x = round(x0 + (x1 - x0) * s / n); y = round(y0 + (y1 - y0) * s / n)
        if gorunen >= 15 and bos[x, y]: break
        if not bos[x, y]: gorunen += 1
        for d, renk in zip((-1, 0, 1), KIRIS):
            q = (x, y + d) if yatay else (x - d, y)
            if not bos[q]: p[q] = renk; ciz += 1
    return t, dict(silinen=sil, kol_dolgu=dol, kiris=ciz)

def bolge(t, kutu, Z):
    c = t.crop(kutu); a = Image.new('RGBA', c.size, ALTIN); a.alpha_composite(c); return a.resize((c.width * Z, c.height * Z), Image.NEAREST)

def yay_olcu(t):
    """yayın üst ucu (en soldaki piksel, y<260) ve oradan 60 px sağdaki kol satırı: eğim için"""
    al = t.getchannel('A'); pts = [(x, y) for y in range(120, 260) for x in range(60, 200) if al.getpixel((x, y))]
    ux = min(x for x, _ in pts); uy = min(y for x, y in pts if x == ux)
    return ux - KOK, uy - ZEMIN

if __name__ == '__main__':
    for k in ('saldiri_v3_339', 'bekleme_v2_339', 'darbe_v2_339'): os.makedirs(A + k, exist_ok=True)
    S = {}; rapor = {}
    for i, ms, ad in SALDIRI:
        t = Image.open(A + f'saldiri_v1_339/{i:03d}.png').convert('RGBA')
        if i in YAY: t, rapor[i] = temizle(t, YAY[i])
        S[i] = t; t.save(A + f'saldiri_v3_339/{i:03d}.png')
    print('temizlik', rapor)
    D = S[91]
    B = [bekleme(D, c) for c, _ in BEKLEME]; [b.save(A + f'bekleme_v2_339/{j:02d}.png') for j, b in enumerate(B)]
    R = [darbe(D, dx, dy) for dx, dy, _ in DARBE]; [r.save(A + f'darbe_v2_339/{j:02d}.png') for j, r in enumerate(R)]
    Y = {i: Image.open(A + f'yurume_v1b_339/{i:03d}.png') for i in range(56, 84)}

    # --- yay: önce / sonra, 3 kat; en sağda yürüyüş 56 örnek
    KUTU = (95, 140, 265, 380); Z = 3; cw, ch = (KUTU[2] - KUTU[0]) * Z, (KUTU[3] - KUTU[1]) * Z
    s = Image.new('RGB', (4 * cw + 50, 2 * ch + 90), (41, 46, 61)); d = ImageDraw.Draw(s)
    for j, i in enumerate((87, 89, 91)):
        for m, t in enumerate((Image.open(A + f'saldiri_v1_339/{i:03d}.png'), S[i])):
            x, y = 10 + j * (cw + 10), 30 + m * (ch + 30); s.paste(bolge(t, KUTU, Z).convert('RGB'), (x, y))
            d.text((x + 4, y - 24), f'saldırı {i} · {"önce" if m == 0 else "sonra"}', font=font(18, True), fill=(235, 236, 238))
    x = 10 + 3 * (cw + 10); s.paste(bolge(Y[56], (115, 140, 285, 380), Z).convert('RGB'), (x, 30))
    d.text((x + 4, 6), 'yürüyüş 56 · örnek kiriş', font=font(18, True), fill=(235, 236, 238))
    s.save(A + 'okcu_yay_temizlik_v2.png')

    # --- birleşik v2: bekleme -> 2 adım yürüyüş -> saldırı -> bekleme; yanında siyah gölge
    seri = ([(b, ms, 'bekleme') for b, (_, ms) in zip(B, BEKLEME)] + [(Y[i], 42, 'yürüyüş') for i in range(56, 84)] +
            [(S[i], ms, ad) for i, ms, ad in SALDIRI] + [(b, ms, 'bekleme') for b, (_, ms) in zip(B, BEKLEME)])
    SOL, SAG = KOK - 215, KOK + 125
    def kare(t, ad):
        c = t.crop((SOL, 0, SAG, TUVAL[1])); w, h = c.size
        g = Image.new('RGBA', (2 * w + 10, h + 26), (41, 46, 61, 255))
        a = Image.new('RGBA', c.size, ALTIN); a.alpha_composite(c); ImageDraw.Draw(a).line((0, ZEMIN, w, ZEMIN), fill=(90, 70, 40))
        g.paste(a, (0, 26)); g.paste(golge(c), (w + 10, 26)); ImageDraw.Draw(g).text((6, 4), ad, font=font(16, True), fill=(235, 220, 160))
        return g.convert('RGB').quantize(64)
    G = [kare(t, ad) for t, ms, ad in seri]
    for ek, c in (('', 1), ('_yavas', 4)):
        G[0].save(A + f'okcu_birlesik_v2{ek}.gif', save_all=True, append_images=G[1:], duration=[ms * c for _, ms, _ in seri], loop=0)

    # --- yay açısı: beklemedeki üst uç ile yürüyüş karelerindeki üst uç (köke göre)
    bu = yay_olcu(B[7]); yu = {i: yay_olcu(Y[i]) for i in range(56, 84)}
    en = min(yu, key=lambda i: (yu[i][0] - bu[0]) ** 2 + (yu[i][1] - bu[1]) ** 2)
    json.dump(dict(bekleme_ust_uc=bu, yurume_ust_uc=yu, en_yakin=en), open(A + 'okcu_yay_aci.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    print('üst uç: bekleme', bu, 'yürüyüş 56', yu[56], 'en yakın', en, yu[en])

    # --- geçişler
    cw = SAG - SOL
    satirlar = [('bekleme → yürüyüş', [B[7], Y[56], Y[57], Y[en]], ['bekleme 7', 'yürüyüş 56', '57', f'yürüyüş {en} (uç en yakın)']),
                ('yürüyüş → saldırı', [Y[81], Y[82], Y[83], S[20], S[23]], ['yürüyüş 81', '82', '83', 'saldırı 20', '23']),
                ('saldırı → bekleme', [S[81], S[87], S[89], S[91], B[3]], ['saldırı 81', '87', '89', '91 = bekleme 0', 'bekleme 3']),
                ('darbe', [B[0], R[0], R[1], R[2], R[3]], ['duruş', 'darbe 0 · 60', '1 · 120 (ölüm)', '2 · 60', '3 · 60'])]
    s = Image.new('RGB', (5 * cw + 20, len(satirlar) * (TUVAL[1] + 40)), (41, 46, 61)); d = ImageDraw.Draw(s)
    for r, (bas, L, et) in enumerate(satirlar):
        y0 = r * (TUVAL[1] + 40); d.text((10, y0 + 6), bas, font=font(18, True), fill=(235, 236, 238))
        for j, (t, e) in enumerate(zip(L, et)):
            c = t.crop((SOL, 0, SAG, TUVAL[1])); a = Image.new('RGBA', c.size, ALTIN); a.alpha_composite(c)
            ImageDraw.Draw(a).line((0, ZEMIN, cw, ZEMIN), fill=(90, 70, 40)); ImageDraw.Draw(a).text((4, 4), e, font=font(13), fill=(0, 0, 0))
            s.paste(a.convert('RGB'), (10 + j * cw, y0 + 34))
    s.save(A + 'okcu_gecisler_v3.png')
