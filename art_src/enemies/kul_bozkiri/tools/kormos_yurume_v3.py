"""Robotik yürüyüş denemeleri A–E ve en iyi birleşim (yurume_kare_v3/). kare | gif"""
import json, math, os, sys
from multiprocessing import Pool
from PIL import Image, ImageDraw
import kormos_yuz as Z
import kormos_robot as Rb
from duzeltme import font, ZEMIN, KOYU, YAZI
from kormos_yurume_dongu import AN, W, H, SEC
T = list(range(50, 74)); YER = 383; V3 = AN + 'yurume_kare_v3/'; BAS0 = Z.BAS; GOZ = Image.open('kormos/kormos_v6_goz_isik.png').convert('RGBA')
Z.ZIN.update({52: ((352, 214, 376, 245), (364, 222, 11)), 55: ((349, 191, 384, 232), (358, 217, 11)), 58: ((338, 195, 382, 230), (345, 225, 11)), 61: ((329, 206, 372, 235), (332, 236, 11)), 64: ((330, 206, 362, 246), (331, 233, 11)), 67: ((331, 231, 350, 248), (341, 227, 11)), 69: ((332, 232, 348, 249), (347, 225, 11))})
say = lambda n: T[(n - 50) % 24]
def duz(v):                                                     # döngüsel 1-2-1 yumuşatma
    return {n: (v[say(n - 1)] + 2 * v[n] + v[say(n + 1)]) / 4 for n in T}
def baslik(im, dx, dy, ac):
    """Başı v6 tuvalinde boyun çevresinde ac derece döndürür, kaydırır (tam piksel; açı varsa yumuşak örnekleme)."""
    if abs(ac) < .05: o = Image.new('RGBA', (W, H)); o.paste(im, (dx, dy)); return o
    o = im.convert('RGBa').rotate(ac, Image.BICUBIC, center=(268, 112), translate=(dx, dy)).convert('RGBA'); a = o.getchannel('A').point(lambda v: 255 if v > 127 else 0); o.putalpha(a); return o
def bir(a):
    n, dx, dy, ex, ey, ac, kay, kar = a
    k = Image.open(f'{AN}yurume_kare_keskin/{n:03d}.png').convert('RGBA'); y = Image.open(f'{AN}yurume_kare/{n:03d}.png').convert('RGBA')
    def yap(g, ex, ey, ac):
        Z.BAS = baslik(BAS0, ex, ey, ac); o = Z.bas_koy(g.copy(), dx, dy); Z.zincir(o, n); return o
    C = yap(k, 0, 0, 0); D = yap(k, 0, 0, kar)
    m = Image.blend(k.convert('RGB'), y.convert('RGB'), .5); m = Image.composite(m, k.convert('RGB'), Image.composite(y.getchannel('A'), Image.new('L', (W, H)), k.getchannel('A'))); m.putalpha(k.getchannel('A'))
    E = yap(m, ex, ey, ac); e = Image.new('RGBA', (W, H)); e.paste(E, (0, -kay)); g = Image.new('RGBA', (W, H)); g.paste(baslik(GOZ, ex, ey, ac), (Z.KX + dx, Z.KY + dy - kay))
    for ad, r in (('deneme_c', C), ('deneme_d', D), ('yurume_kare_v3', e), ('yurume_goz_isik_v3', g)): r.save(f'{AN}{ad}/{n:03d}.png')
    return n, C.getbbox(), e.getbbox()
def kare():
    [os.makedirs(AN + a, exist_ok=True) for a in ('deneme_c', 'deneme_d', 'yurume_kare_v3', 'yurume_goz_isik_v3')]
    R = {int(k): v for k, v in json.load(open(AN + 'robot_iz.json'))['bas'].items()}; G = {int(k): v for k, v in json.load(open(AN + 'robot_iz.json'))['gogus'].items()}
    X = duz({n: R[n][1] for n in T}); Yy = duz({n: (R[n][2] + G[n][2]) / 2 for n in T}); taban = {n: Image.open(f'{AN}yurume_kare/{n:03d}.png').getbbox()[3] for n in T}
    A = duz(duz({n: -R[n][3] for n in T})); IS = []; J = []
    for n in T:
        hiz = (Yy[say(n + 1)] - Yy[say(n - 1)]) / 2; dx, dy = round(X[n]), round(Yy[n]); kay = 0          # zemin düzeltmesi yok: denendi, eşit iki dalgayı tek büyük dalgaya çeviriyor
        ey = round(Yy[say(n - 1)] - Yy[n]); ac = max(-2, min(2, hiz * .7))                    # baş bir kare geç iner, inerken öne eğilir (+: öne)
        IS.append((n, dx, dy, 0, ey, ac, kay, A[n])); J.append({'kare': n, 'bas': [Z.KX + dx, Z.KY + dy + ey - kay], 'aci': round(ac, 2), 'kayma': kay, 'ayak_hatasi_px': taban[n] - kay - YER})
        print(n, 'taban', taban[n], 'kayma', kay, 'ayak', taban[n] - kay - YER, 'baş', dy - kay, 'geç', ey, 'açı %.1f' % ac, 'video açısı %.1f' % A[n])
    json.dump({'kareler': J, 'zemin_y': YER, 'tur_birim': 30.5, 'sure_payi': 'esit'}, open(AN + 'yurume_v3.json', 'w'), indent=1)
    with Pool(6) as po: po.map(bir, IS)
# --- GIF: oyundaki boy (yarım ölçek), 20 ms'de bir kare, zeminde ilerler
def yarim(r): q = r.convert('RGBa').resize((r.width // 2, r.height // 2), Image.BOX).convert('RGBA'); q.putalpha(q.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return q
def yukle(k, N): return [yarim(Image.open(f'{AN}{k}/{n:03d}.png').convert('RGBA')) for n in N]
def hamlar():
    O = []
    for n in T: r = Rb.ham(n).convert('RGBA'); r.putalpha(Image.open(f'{AN}yurume_kare/{n:03d}.png').getchannel('A')); O.append(yarim(r))
    return O
YOLA = [1.3875, 2.775] * 4 + [1.15625, 2.3125, 1.15625, 2.3125, 2.3125, 1.15625, 1.15625, 2.3125]; TUR = 30.5
def secenek():
    """ad, hız, yol(birim) -> (kare, zemin satırı yarım ölçekte)"""
    A = yukle('yurume_kare_v2_keskin', SEC); ta = [r.getbbox()[3] for r in A]; C, D, E, B = yukle('deneme_c', T), yukle('deneme_d', T), yukle('yurume_kare_v3', T), hamlar(); tc = [r.getbbox()[3] for r in C]
    def a(y):
        y %= sum(YOLA); i = 0
        while i < 15 and y >= YOLA[i]: y -= YOLA[i]; i += 1
        return A[i], ta[i]
    e = lambda L, z=None: (lambda y: (L[int(y / TUR * 24) % 24], z[int(y / TUR * 24) % 24] if z else YER // 2))
    return {'A': ('A  bugün oyunda', 45, a), 'B': ('B  ham video, kendi hızında', 30.6, e(B)), 'C': ('C  24 kare, eşit süre', 45, e(C, tc)), 'D': ('D  C + videonun inip çıkması ve baş eğimi', 45, e(D)), 'E': ('E  D + baş gecikmesi, az titreme (önerilen)', 45, e(E)), 'F': ('E, daha yavaş: 36 birim/sn', 36, e(E))}
def gif(ad, sec, sure=2.72, w=840):
    S = secenek(); h = 222; cir = [yarim(Image.open(f'{Rb.CD}{n:02d}.png').convert('RGBA')) for n in range(52)]; F = []; tb = [r.getbbox()[3] for r in cir]; tb = max(tb)
    for k in range(round(sure * 50)):
        t = k / 50; s = Image.new('RGB', (w, h * len(sec)), ZEMIN); d = ImageDraw.Draw(s)
        for j, q in enumerate(sec):
            g = h * j + 206; d.rectangle((0, g, w, h * j + h), fill=KOYU)
            for x in range(0, w, 64): d.line((x, g, x, g + 6), fill=(150, 155, 160), width=2)
            if q == 'cirak': i = int(t * 1000 / (48 * 68 / 130)) % 52; s.paste(cir[i], (round((t * 130 * 4) % (w + 160)) - 160, g - tb), cir[i]); yz = 'Çırak, 130 birim/sn koşu'
            else: yz, hz, f = S[q]; r, z = f(t * hz); s.paste(r, (round(w - 235 - t * hz * 4), g - z), r)
            d.text((10, h * j + 6), yz, font=font(20, True), fill=YAZI)
        F.append(s)
    P = F[len(F) // 2].quantize(160, method=0, dither=0); F = [x.quantize(palette=P, dither=0) for x in F]; F[0].save(AN + ad, save_all=True, append_images=F[1:], duration=20, loop=0, disposal=1); print(ad, F[0].size, len(F), os.path.getsize(AN + ad) // 1024, 'KB')
def bob():
    """Baş yüksekliği eğrisi: oyunda, videoda, E."""
    R = {int(k): v for k, v in json.load(open(AN + 'robot_iz.json'))['bas'].items()}; ta = {n: Image.open(f'{AN}yurume_kare_v2_keskin/{n:03d}.png').getbbox()[3] for n in SEC}; J = json.load(open(AN + 'yurume_v3.json'))['kareler']
    L = [('Bugün oyunda', (176, 52, 40), [(n - 50, (n2 - 50), R[n][2] - ta[n] + 388) for n, n2 in zip(SEC, SEC[1:] + [74])]), ('Videoda', (70, 80, 92), [(n - 50, n - 49, R[n][2]) for n in T]), ('E', (0, 130, 130), [(q['kare'] - 50, q['kare'] - 49, q['bas'][1] - 10) for q in J])]
    s = Image.new('RGB', (1500, 900), (238, 240, 239)); d = ImageDraw.Draw(s); d.text((30, 14), 'Başın inip çıkması, iki tur (basamak = bir kare)', font=font(34, True), fill=YAZI)
    for j, (ad, c, P) in enumerate(L):
        y0 = 200 + j * 270; o = sum(p[2] * (p[1] - p[0]) for p in P) / 24; d.line((260, y0, 1470, y0), fill=(200, 204, 206), width=2); d.text((30, y0 - 20), ad, font=font(28, True), fill=c); N = [(260 + (a + 24 * k) * 25, 260 + (b + 24 * k) * 25, y0 + (y - o) * 9) for k in (0, 1) for a, b, y in P]
        pts = [q for a, b, y in N for q in ((a, y), (b, y))]; d.line(pts, fill=c, width=5)
    s.save(AN + 'kormos_robot_bob.png')
if __name__ == '__main__':
    if 'kare' in sys.argv: kare()
    if 'gif' in sys.argv: gif('kormos_robot_karsilastirma.gif', ['A', 'B', 'C', 'D', 'E', 'cirak']); gif('kormos_robot_once_sonra.gif', ['A', 'E', 'F', 'cirak']); bob()
