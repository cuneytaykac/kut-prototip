"""Okçu saldırı v2, bekleme v1, darbe v1 ve birleşik gösterim. Kredisiz, yerel. Şef'in 23 Aralık düzeltme turu.
okcu_kormos klasöründen: python ../tools/okcu_saldiri_v2.py
Girdi: anim/saldiri_v1_339/ ve anim/yurume_v1b_339/ (tools/okcu_video_cevir.py).
- saldiri_v2: 3–17 atıldı (yay öbür elde). 83–84 atıldı. 87, 89, 91'den fazladan ok silindi; yerine yalnız kiriş:
  yayın üst ucundan ele tek ince çizgi, v12'nin kiriş renkleriyle (açık çekirdek + koyu kenar). Başka çizim yok.
- bekleme_v1: temizlenmiş 91'den tek parça yumuşak eğilme, 8 kare, 1.800 ms; omuz 3 px, börk 2 px iner; ayak sabit.
- darbe_v1: Körmös yöntemi (tools/kormos_bosta_darbe.py), temizlenmiş 91 geriye eğilir; 4 kare, 300 ms. 1 en açık kare (ölüm buna).
Çıktılar (anim/): saldiri_v2_339/, bekleme_v1_339/, darbe_v1_339/, *.json, okcu_birlesik_v1(_yavas).gif,
okcu_ok_temizlik.png, okcu_gecisler_v2.png, okcu_kod_notu.json."""
import json, os, math
from PIL import Image, ImageDraw
import sys; sys.path.insert(0, '../tools')
from duzeltme import font
from okcu_yurume_video import TUVAL, ZEMIN, KOK
A = 'anim/'; ALTIN = (200, 168, 92, 255)
KIRIS_ACIK, KIRIS_KOYU = (89, 97, 106, 255), (14, 18, 20, 255)          # v12'nin kirişi

# --- saldırı v2: (video karesi, ms, aşama). Hazırlık 800 = 420 + 380; atış 60; ceza 290; kalkış 350
SALDIRI = ([(i, 70, 'koyma, diz, germe') for i in (20, 23, 26, 29, 32, 35)] + [(40, 380, 'gerili')] +
           [(66, 60, 'atış'), (68, 60, 'ceza'), (70, 60, 'ceza'), (72, 60, 'ceza'), (76, 110, 'ceza')] +
           [(79, 70, 'kalkış'), (81, 70, 'kalkış'), (87, 70, 'kalkış'), (89, 70, 'kalkış'), (91, 70, 'kalkış')])
GOZ_YANAR_MS = 800 - 450                                                   # atıştan 450 ms önce
# fazladan ok: (silmenin başladığı satır, kirişin yay ucu ve el noktası) — gözle ölçüldü
TEMIZ = {87: dict(ust=241, uc=None, el=None),                    # 87'de çizginin üstü yayın içinde ele dek iner (kiriş gibi): yalnız elden aşağısı silinir
         89: dict(ust=184, uc=(123, 176), el=(172, 250)),
         91: dict(ust=187, uc=(128, 184), el=(190, 251))}

def cizgi_uydur(a):
    """275–371 satırlarında soldaki ilk koşunun ortası: x = e*y + b"""
    P = []
    for y in range(275, 372):
        xs = [x for x in range(90, 150) if a.getpixel((x, y))]
        if not xs: continue
        r = [xs[0]]
        for x in xs[1:]:
            if x == r[-1] + 1: r.append(x)
            else: break
        P.append((y, sum(r) / len(r)))
    n = len(P); sy = sum(p[0] for p in P); sx = sum(p[1] for p in P); syy = sum(p[0] ** 2 for p in P); sxy = sum(p[0] * p[1] for p in P)
    e = (n * sxy - sy * sx) / (n * syy - sy * sy); return e, (sx - e * sy) / n

def temizle(t, k):
    t = t.copy(); a = t.getchannel('A'); p = t.load(); e, b = cizgi_uydur(a); sil = 0
    for y in range(k['ust'], 372):                                              # çizgiyi içeren koşu: dar ise bütün, yaya değiyorsa yalnız çizgi payı
        cx = e * y + b; xs = [x for x in range(int(cx) - 12, int(cx) + 60) if p[x, y][3]]; runs = []
        for x in xs:
            if runs and x == runs[-1][-1] + 1: runs[-1].append(x)
            else: runs.append([x])
        r = next((r for r in runs if r[0] <= cx + 3 and r[-1] >= cx - 3), None)
        if not r: continue
        L = r if len(r) <= 10 or y > 340 else [x for x in r if x <= cx + 3]
        for x in L: p[x, y] = (0, 0, 0, 0); sil += 1
    if k['uc']:                                                                 # kiriş: uçtan ele, 1 px açık + 1 px koyu
        (x0, y0), (x1, y1) = k['uc'], k['el']; n = max(abs(x1 - x0), abs(y1 - y0))
        for s in range(n + 1):
            x = round(x0 + (x1 - x0) * s / n); y = round(y0 + (y1 - y0) * s / n)
            if not p[x, y][3] or p[x, y][:3] in (KIRIS_ACIK[:3], KIRIS_KOYU[:3]): p[x, y] = KIRIS_ACIK
            if not p[x + 1, y][3]: p[x + 1, y] = KIRIS_KOYU
    return t, sil

def yum(a, b, v): t = max(0, min(1, (v - a) / (b - a))); return t * t * (3 - 2 * t)
def eg(im, alan):
    o = Image.new('RGBA', im.size); p, q = im.load(), o.load()
    for y in range(im.height):
        for x in range(im.width):
            dx, dy = alan(x, y); a, b = round(x - dx), round(y - dy)
            if 0 <= a < im.width and 0 <= b < im.height and p[a, b][3]: q[x, y] = p[a, b]
    return o

# bekleme: (çöküş 0–1, ms). Omuz 3 px, börk 2 px; dizden aşağısı sabit. İlk ve son kare duruşun aynısı
BEKLEME = [(0, 200), (.35, 220), (.8, 220), (1, 240), (1, 240), (.65, 240), (.25, 240), (0, 200)]
def bekleme(D, c):
    return eg(D, lambda x, y: (0, c * (3 * yum(ZEMIN - 60, 190, y) - 1 * yum(150, 90, y))))
# darbe: (omzun geriye kayması, çöküş, ms). Körmös'le aynı sayılar
DARBE = [(16, 2, 60), (42, 8, 120), (20, 4, 60), (4, 2, 60)]
def darbe(D, dx, dy): return eg(D, lambda x, y: (dx * yum(ZEMIN - 26, 122, y), dy * yum(ZEMIN - 19, 150, y)))

def kok_kutu(t): return t.getbbox()
def golge(t, zemin=(232, 226, 210, 255)):
    s = Image.new('RGBA', t.size, zemin); s.paste(Image.new('RGBA', t.size, (0, 0, 0, 255)), (0, 0), t.getchannel('A')); return s

if __name__ == '__main__':
    for k in ('saldiri_v2_339', 'bekleme_v1_339', 'darbe_v1_339'): os.makedirs(A + k, exist_ok=True)
    S = {}; rapor = {}
    for i, ms, ad in SALDIRI:
        t = Image.open(A + f'saldiri_v1_339/{i:03d}.png').convert('RGBA')
        if i in TEMIZ: t, n = temizle(t, TEMIZ[i]); rapor[i] = n
        S[i] = t; t.save(A + f'saldiri_v2_339/{i:03d}.png')
    print('silinen piksel', rapor)
    D = S[91]
    B = [bekleme(D, c) for c, _ in BEKLEME]; [b.save(A + f'bekleme_v1_339/{j:02d}.png') for j, b in enumerate(B)]
    R = [darbe(D, dx, dy) for dx, dy, _ in DARBE]; [r.save(A + f'darbe_v1_339/{j:02d}.png') for j, r in enumerate(R)]

    # --- ok temizliği: önce / sonra, 4 kat
    s = Image.new('RGB', (6 * 170 * 2, 300 * 2), ALTIN[:3]); d = ImageDraw.Draw(s); f2 = font(13)
    for j, i in enumerate((87, 89, 91)):
        for m, t in enumerate((Image.open(A + f'saldiri_v1_339/{i:03d}.png'), S[i])):
            c = t.crop((95, 120, 265, 375)).resize((340, 510), Image.NEAREST); x = (2 * j + m) * 340; s.paste(c, (x, 40), c)
            d.text((x + 4, 4), f'{i} {"önce" if m == 0 else "sonra"}', font=font(16, True), fill=(0, 0, 0))
    s.save(A + 'okcu_ok_temizlik.png')

    # --- birleşik: bekleme -> 2 adım yürüyüş (yarım döngü + yarım) -> saldırı -> bekleme; yanında siyah gölge
    Y = {i: Image.open(A + f'yurume_v1b_339/{i:03d}.png') for i in range(56, 84)}
    seri = ([(b, ms, 'bekleme') for b, (_, ms) in zip(B, BEKLEME)] +
            [(Y[i], 42, 'yürüyüş') for i in list(range(56, 84))] +
            [(S[i], ms, ad) for i, ms, ad in SALDIRI] +
            [(b, ms, 'bekleme') for b, (_, ms) in zip(B, BEKLEME)])
    SOL, SAG = KOK - 215, KOK + 125
    def kare(t, ad, gmax):
        c = t.crop((SOL, 0, SAG, TUVAL[1])); w, h = c.size
        g = Image.new('RGBA', (2 * w + 10, h + 26), (41, 46, 61, 255))
        a = Image.new('RGBA', c.size, ALTIN); a.alpha_composite(c); ImageDraw.Draw(a).line((0, ZEMIN, w, ZEMIN), fill=(90, 70, 40))
        g.paste(a, (0, 26)); g.paste(golge(c), (w + 10, 26)); ImageDraw.Draw(g).text((6, 4), ad, font=font(16, True), fill=(235, 220, 160))
        return g.convert('RGB').quantize(64)
    for ek, c in (('', 1), ('_yavas', 4)):
        G = [kare(t, ad, 0) for t, ms, ad in seri]
        G[0].save(A + f'okcu_birlesik_v1{ek}.gif', save_all=True, append_images=G[1:], duration=[ms * c for _, ms, _ in seri], loop=0)

    # --- geçişler yan yana
    satirlar = [('bekleme → yürüyüş', [B[7], Y[56], Y[57], Y[58]], ['bekleme 7', 'yürüyüş 56', '57', '58']),
                ('yürüyüş → saldırı', [Y[81], Y[82], Y[83], S[20], S[23]], ['yürüyüş 81', '82', '83', 'saldırı 20', '23']),
                ('saldırı → bekleme', [S[87], S[89], S[91], B[0], B[3]], ['saldırı 87', '89', '91', 'bekleme 0', 'bekleme 3']),
                ('darbe', [B[0], R[0], R[1], R[2], R[3]], ['duruş', 'darbe 0 · 60', '1 · 120 (ölüm)', '2 · 60', '3 · 60'])]
    cw = SAG - SOL; s = Image.new('RGB', (5 * cw + 20, len(satirlar) * (TUVAL[1] + 40)), (41, 46, 61)); d = ImageDraw.Draw(s)
    for r, (bas, L, et) in enumerate(satirlar):
        y0 = r * (TUVAL[1] + 40); d.text((10, y0 + 6), bas, font=font(18, True), fill=(235, 236, 238))
        for j, (t, e) in enumerate(zip(L, et)):
            c = t.crop((SOL, 0, SAG, TUVAL[1])); a = Image.new('RGBA', c.size, ALTIN); a.alpha_composite(c)
            ImageDraw.Draw(a).line((0, ZEMIN, cw, ZEMIN), fill=(90, 70, 40)); ImageDraw.Draw(a).text((4, 4), e, font=f2, fill=(0, 0, 0))
            s.paste(a.convert('RGB'), (10 + j * cw, y0 + 34))
    s.save(A + 'okcu_gecisler_v2.png')

    # --- kod notu
    def govde(t):
        bb = t.getbbox(); al = t.getchannel('A')
        tepe = next(y for y in range(ZEMIN) if any(al.getpixel((x, y)) for x in range(KOK - 70, KOK + 80)))
        return dict(boy_borkten=ZEMIN - tepe, kutu=list(bb))
    # ok çıkışı: gerili karede (40) okun ucu ve oku taşıyan satır, köke göre
    g = S[40]; al = g.getchannel('A')
    ok_y = None
    for y in range(150, 300):
        xs = [x for x in range(0, KOK) if al.getpixel((x, y))]
        if xs and min(xs) == min(min([x for x in range(0, KOK) if al.getpixel((x, yy))] or [999]) for yy in range(150, 300)): ok_y = y; ok_x = min(xs); break
    J = dict(tuval=list(TUVAL), zemin_y=ZEMIN, kok_x=KOK, olcek='339 kaynak; oyunda yarı (1080p). 1 birim = 8 kaynak px',
             ayakta=govde(D), diz_cokuk=govde(S[40]),
             ok_cikisi=dict(kaynak_px_koke_gore=[ok_x - KOK, ok_y - ZEMIN], birim=[round((ok_x - KOK) / 8, 1), round((ZEMIN - ok_y) / 8, 1)],
                            not_='gerili karede (40) ok ucunun yeri: x köke göre (eksi = önde), y zemine göre (eksi = yukarı)'),
             saldiri=dict(kareler=[dict(kare=i, ms=ms, asama=ad) for i, ms, ad in SALDIRI], toplam_ms=sum(ms for _, ms, _ in SALDIRI),
                          hazirlik_ms=800, atis_karesi=66, goz_yanar_ms=GOZ_YANAR_MS, goz_soner='atış (66)', dongu=False),
             yurume=dict(kareler=list(range(56, 84)), kare_ms=42, toplam_ms=28 * 42, dongu=True, not_='bir döngü iki adım; kök her karede kalça ortası'),
             bekleme=dict(kareler=len(BEKLEME), ms=[m for _, m in BEKLEME], toplam_ms=sum(m for _, m in BEKLEME), dongu=True, not_='0 ve 7 saldırının 91. karesiyle (temizlenmiş) aynı'),
             darbe=dict(kareler=len(DARBE), ms=[m for _, _, m in DARBE], toplam_ms=sum(m for _, _, m in DARBE), irkilme_karesi=0, bekletme_karesi=1, olum_karesi=1, olum='AshDissolve'),
             temizlik=dict(kareler=rapor, not_='87, 89, 91: fazladan ok silindi; 89 ve 91: yayın üst ucundan ele kiriş çizildi (v12 kiriş renkleri)'))
    json.dump(J, open(A + 'okcu_kod_notu.json', 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
    print(json.dumps({k: J[k] for k in ('ayakta', 'diz_cokuk', 'ok_cikisi')}, ensure_ascii=False))
    print('saldiri', J['saldiri']['toplam_ms'], 'bekleme', J['bekleme']['toplam_ms'], 'darbe', J['darbe']['toplam_ms'])
