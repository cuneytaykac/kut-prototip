"""Körmös: boşta durma (bosta_kare_v1) ve darbe (darbe_kare_v1). Kredisiz: v6 katmanları ve onaylı vuruşun 13. karesi.
Figür tek parça, yumuşak bir alanla eğilir: parça kopmaz, altta boşluk açılmaz. Baş eğilmez; her karede v6'nın aynı başı.
  kare | sayfa | gif   (hiçbiri onaylı dosyaya yazmaz)"""
import json, math, sys, os
from PIL import Image, ImageDraw
V = 'kormos/kormos_v6_'; AN = 'kormos/anim/'; W, H = 539, 411; ZEMIN = 371; GOZ = [(243.7, 93.0), (257.5, 91.5)]
def ac(f): return Image.open(f).convert('RGBA')
def yum(a, b, v): t = max(0, min(1, (v - a) / (b - a))); return t * t * (3 - 2 * t)
def eg(im, alan):
    """alan(x, y) -> o noktaya gelen pikselin kaynağa uzaklığı. En yakın piksel: renk karışmaz, kontur bulanmaz."""
    o = Image.new('RGBA', im.size); p, q = im.load(), o.load()
    for y in range(im.height):
        for x in range(im.width):
            dx, dy = alan(x, y); a, b = round(x - dx), round(y - dy)
            if 0 <= a < im.width and 0 <= b < im.height and p[a, b][3]: q[x, y] = p[a, b]
    return o
def kay(im, k): o = Image.new('RGBA', im.size); o.paste(im, k); return o
BAS = ac(V + 'bas.png'); ISIK = ac(V + 'goz_isik.png'); DURUS = ac(V + 'birlesik.png')
def kat(*L): o = Image.new('RGBA', (W, H)); [o.alpha_composite(ac(V + n + '.png')) for n in L]; return o
GOVDE = kat('beden', 'giyim'); ON = kat('silah', 'eller')
def v6_eg(alan, bk): o = eg(GOVDE, alan); o.alpha_composite(kay(BAS, bk)); o.alpha_composite(eg(ON, alan)); return o

# boşta: a çöküş (0-1), b baltanın gecikmeli inişi, c önlüğün gecikmesi, baş kayması, süre. İlk ve son kare bugünkü duruş
BOSTA = [(0, 0, 0, (0, 0), 200), (.35, .1, 0, (0, 0), 220), (.8, .5, .5, (0, 2), 220), (1, .9, 1, (0, 2), 240), (1, 1, 1, (0, 2), 240), (.65, .8, .4, (0, 2), 240), (.25, .35, 0, (0, 0), 240), (0, 0, 0, (0, 0), 200)]
def bosta(i):
    a, b, c, bk, ms = BOSTA[i]
    def alan(x, y):
        u = yum(352, 150, y); return 2 * a * u + 3 * c * yum(235, 292, y) * (232 < x < 283 and y < 296), 4 * a * u + 5 * b * yum(215, 95, x) * (y < 262)
    return v6_eg(alan, bk), bk, ms

# darbe: (kaynak, omzun geriye kayması, çöküş, balta başının inişi, süre). 13: onaylı vuruşun 13. karesi, baltası zaten inmiş
DARBE = [('v6', 16, 2, 10, 60), ('13', 42, 8, 30, 120), ('13', 20, 4, 12, 60), ('v6', 4, 2, 6, 60)]
def darbe(i):
    k, dx, dy, bal, ms = DARBE[i]; b0 = (0, 0) if k == 'v6' else (-8, 4)
    alan = lambda x, y: (dx * yum(345, 122, y), dy * yum(352, 150, y) + bal * yum(210, 70, x) * (y < 300)); bk = (b0[0] + dx, b0[1] + dy)
    if k == 'v6': return v6_eg(alan, bk), bk, ms
    g = ac(AN + 'vurus_kare/13.png').crop((76, 246, 76 + W, 246 + H)); p = g.load()
    for _ in range(4):                                            # miğferin sağındaki ince çıkıntı (video başından artık)
        for c in [(x, y) for x in range(284, 298) for y in range(80, 98) if p[x, y][3] and sum(p[x + i, y + j][3] > 0 for i in (-1, 0, 1) for j in (-1, 0, 1)) <= 4]: p[c] = (0, 0, 0, 0)
    o = eg(g, alan); o.alpha_composite(kay(BAS, bk)); return o, bk, ms
SET = {'bosta': (bosta, len(BOSTA)), 'darbe': (darbe, len(DARBE))}
EK = {'bosta': {'dongu': True, 'not': 'bas: v6 başının kayması, açı yok; gozler: uzak, yakın. İlk ve son kare duruşun aynısı; iki uçta art arda gelir, 400 ms dinlenme eder'},
      'darbe': {'dongu': False, 'irkilme_karesi': 0, 'bekletme_karesi': 1, 'not': 'bas: v6 başının kayması, açı yok; gozler: uzak, yakın. 0: irkilmede tek başına; 1: en açık kare, uzun sersemlemede bekletilir; 3 duruşa çok yakın, ardından duruş'}}
def kare():
    for ad, (f, n) in SET.items():
        K1, K2 = f'{AN}{ad}_kare_v1/', f'{AN}{ad}_goz_isik_v1/'; [os.makedirs(k, exist_ok=True) for k in (K1, K2)]; L = []
        for i in range(n):
            o, bk, ms = f(i); o.save(f'{K1}{i:02d}.png'); kay(ISIK, bk).save(f'{K2}{i:02d}.png')
            L.append({'kare': i, 'sure_ms': ms, 'bas': list(bk), 'gozler': [[x + bk[0], y + bk[1]] for x, y in GOZ]})
        json.dump({'tuval': [W, H], 'zemin_y': ZEMIN, 'toplam_ms': sum(k['sure_ms'] for k in L), **EK[ad], 'kareler': L}, open(f'{AN}{ad}_v1.json', 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
def oku(ad): J = json.load(open(f'{AN}{ad}_v1.json', encoding='utf-8')); return [ac(f'{AN}{ad}_kare_v1/{k["kare"]:02d}.png') for k in J['kareler']], [k['sure_ms'] for k in J['kareler']]
def gif():
    KUT = (70, 30, 430, 385)
    for ad in SET:
        F, M = oku(ad)
        if ad == 'darbe': F, M = [DURUS] + F + [DURUS], [500] + M + [700]
        for ek, b in (('', .5), ('_3kat', 1.5)):
            R = []
            for r in F:
                z = Image.new('RGB', (360, 355), (188, 200, 200)); ImageDraw.Draw(z).rectangle((0, ZEMIN - 30, 360, 355), fill=(120, 130, 132)); q = r.crop(KUT); z.paste(q, (0, 0), q); z = z.resize((180, 178), Image.BOX); R.append(z if b == .5 else z.resize((540, 534), 0))
            R[0].save(f'{AN}kormos_{ad}_v1{ek}.gif', save_all=True, append_images=R[1:], duration=[round(m, -1) for m in M], loop=0, disposal=1)
def sayfa():
    from duzeltme import font
    w, h = 330, 400; s = Image.new('RGB', (w * 8, (h + 44) * 2), (200, 210, 208)); d = ImageDraw.Draw(s)
    for j, (ad, t) in enumerate((('bosta', 'Boşta durma'), ('darbe', 'Darbe'))):
        F, M = oku(ad); y0 = j * (h + 44); d.rectangle((0, y0, s.width, y0 + 40), fill=(40, 46, 50)); d.text((10, y0 + 6), f'{t}: {len(F)} kare, {sum(M)} ms. Kırmızı çizgi bugünkü duruşun siluet kenarı', font=font(24, True), fill=(240, 240, 235))
        A = DURUS.getchannel('A').load(); ken = [(x, y) for x in range(1, W - 1) for y in range(1, H - 1) if A[x, y] and not (A[x + 1, y] and A[x - 1, y] and A[x, y + 1] and A[x, y - 1])]
        for i, (r, m) in enumerate(zip(F, M)):
            r = r.copy(); q = r.load()
            for c in ken: q[c] = (205, 60, 30, 255)
            r = r.crop((75, 20, 75 + w, 20 + h)); s.paste(r, (i * w, y0 + 44), r); d.text((i * w + 8, y0 + 48), f'{i}: {m} ms', font=font(22, True), fill=(40, 46, 50))
    s.save(AN + 'kormos_bosta_darbe_v1_sayfa.png')
def fark():
    from PIL import ImageChops
    for ad in SET:
        for i, r in enumerate(oku(ad)[0]):
            a, b = r.load(), DURUS.load(); n = [(x, y) for y in range(H) for x in range(W) if a[x, y] != b[x, y] and (a[x, y][3] or b[x, y][3])]; print(ad, i, 'duruştan farklı piksel', len(n), '| ayakta (y>=352)', sum(y >= 352 for x, y in n), '| kutu', r.getbbox(), '| yarı saydam', sum(0 < v < 255 for v in r.getchannel('A').get_flattened_data()))
if __name__ == '__main__':
    for k in sys.argv[1:]: {'kare': kare, 'gif': gif, 'sayfa': sayfa, 'fark': fark}[k]()
