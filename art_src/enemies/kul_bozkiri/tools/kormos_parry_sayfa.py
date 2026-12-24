"""Körmös'ün parry tepkisi: karşılaştırma GIF'leri ve sayfa. kormos_parry_taslak.py çağırır; kare/ dolu olmalı.
Geri itilme oyundaki sayılardan: 22 birim, sürtünme 480 (data/player_parry_hard.tres, data/enemies/kormos.tres)."""
import json
from kormos_parry_ortak import *
from duzeltme import font
ZEM, YERR, KOYU = (188, 200, 200), (120, 130, 132), (40, 46, 50)
DONMA, SERSEM, V0, SUR = 180, 1900, 149.3, 480.
def oku(): return json.load(open(PT + 'kormos_parry_taslak.json', encoding='utf-8'))
def kar(ad): return ac(f'{PT}kare/{ad}.png')
def darbe(i): return tuval(ac(f'{AN}darbe_kare_v1/{i:02d}.png'), BX, BY)
def isikli(i): o = vurus(i); o.alpha_composite(tuval(ac(f'{AN}vurus_goz_isik/{i:02d}.png'), SOL, 0)); return o
def itilme(ms): t = min(max(ms, 0) / 1000, V0 / SUR); return 8 * (V0 * t - SUR / 2 * t * t)
def bul(L, t, don=False):
    """L: [(ad, süre)], t ms. Döngüde başa sarar."""
    if don: t %= sum(m for _, m in L)
    for ad, m in L:
        if t < m: return ad
        t -= m
    return L[-1][0]
def yeni(J, t, vur=()):
    """Donma bittikten t ms sonra görünen kare. vur: isabet anları; irkilme yalnız sersemlik döngüsünde oynar."""
    A = [(k['kare'], k['sure_ms']) for s in ('savrulma', 'tutunma') for k in J[s]]; D, R, I = ([(k['kare'], k['sure_ms']) for k in J[s]] for s in ('sersem', 'toparlanma', 'irkilme'))
    a, r, ir = (sum(m for _, m in L) for L in (A, R, I))
    if t < a: return bul(A, t)
    if t >= SERSEM: return 'durus'
    if t >= SERSEM - r: return bul(R, t - SERSEM + r)
    son = [v for v in vur if a <= v <= t]
    if son and t - son[-1] < ir: return bul(I, t - son[-1])
    return bul(D, t - son[-1] - ir + sum(m for _, m in D[:5]) if son else t - a, True)   # irkilmeden sonra sığ soluktan sürer
def eski(t, vur=()):
    b = max([0] + [v for v in vur if v <= t]); t0 = t - b; ek = SERSEM - b - 300
    if t >= SERSEM: return 'durus'
    return 'h0' if t0 < 60 else 'h1' if t0 < 180 + ek else 'h2' if t0 < 240 + ek else 'h3'
def _gif(cik, vur, bas):
    J = oku(); C = {'durus': durus(), 'c4': isikli(4), 'c5': isikli(5), 'clash': vurus(1), **{f'h{i}': darbe(i) for i in range(4)}}
    for s in ('savrulma', 'tutunma', 'sersem', 'irkilme', 'toparlanma'): C.update({k['kare']: kar(k['kare']) for k in J[s]})
    faz = {k['kare']: s for s in ('savrulma', 'tutunma', 'sersem', 'irkilme', 'toparlanma') for k in J[s]}
    BG, UY, AY, BAS_ = 960, 300, 820, 46; hazir = {}
    def beyaz(im, k):
        if not k: return im
        o = Image.blend(im.convert('RGB'), Image.new('RGB', im.size, (255, 255, 255)), k).convert('RGBA'); o.putalpha(im.getchannel('A')); return o
    def boy(ad, k, b):
        if (ad, k, b) not in hazir:
            r = beyaz(C[ad], k); hazir[ad, k, b] = r.convert('RGBa').resize((W // 2, H // 2), Image.BOX).convert('RGBA') if b == .5 else r.convert('RGBa').resize((W // 2, H // 2), Image.BOX).convert('RGBA').resize((W // 2 * 3, H // 2 * 3), 0)
        return hazir[ad, k, b]
    F, M, AD, BASLA = [], [], [], -DONMA - 240
    for t in range(BASLA, SERSEM + 600, 20):
        v = [x for x in vur if x <= t]; k = 0
        if -DONMA <= t < -DONMA + 34: k = .75
        elif v and t - v[-1] < 120: k = round(1 - (t - v[-1]) / 120, 2)
        if t < -DONMA: ad = ['c4' if t < -DONMA - 150 else 'c5'] * 2
        elif t < 0: ad = ['clash'] * 2
        else: ad = [eski(t, vur), yeni(J, t, vur)]
        x = itilme(t); f = 'saldırı hazırlığı' if t < -DONMA else 'silahlar değdi (0,18 sn donma)' if t < 0 else 'duruş' if t >= SERSEM else {'savrulma': 'savrulma', 'tutunma': 'tutunma', 'sersem': 'sersem, soluk', 'irkilme': 'irkilme', 'toparlanma': 'toparlanma'}[faz[ad[1]]]
        im = Image.new('RGB', (BG * 2, BAS_ + UY + AY), ZEM); d = ImageDraw.Draw(im)
        for j in (0, 1):
            X0 = j * BG; zy = BAS_ + UY - 22; d.rectangle((X0, zy, X0 + BG, BAS_ + UY - 1), fill=YERR)
            for q in range(0, BG, 32): d.line((X0 + q, zy, X0 + q, zy + 5), fill=(90, 98, 100))
            r = boy(ad[j], k, .5); im.paste(r, (X0 + BG // 2 - 260 + round(x / 2), zy - YER // 2), r)
            ky = BAS_ + UY; zy = ky + AY - 40; d.rectangle((X0, ky, X0 + BG, zy), fill=ZEM); d.rectangle((X0, zy, X0 + BG, ky + AY), fill=YERR)
            for q in range(-1, 12): u = X0 + q * 96 - round(x * 1.5) % 96; (X0 <= u < X0 + BG) and d.line((u, zy, u, zy + 12), fill=(90, 98, 100), width=3)
            r = boy(ad[j], k, 1.5); s = Image.new('RGBA', (BG, AY)); s.paste(r, (BG // 2 - round(KX * 1.5) - 4, AY - 40 - YER * 3 // 2)); im.paste(s, (X0, ky), s)
        d.rectangle((0, 0, BG * 2, BAS_), fill=KOYU); d.line((BG, 0, BG, im.height), fill=KOYU, width=4); d.line((0, BAS_ + UY, BG * 2, BAS_ + UY), fill=KOYU, width=2)
        d.text((14, 7), 'BUGÜN', font=font(24, True), fill=(240, 240, 235)); d.text((BG + 14, 7), f'YENİ TASLAK: {f}', font=font(24, True), fill=(240, 240, 235)); d.text((BG - 330, 10), bas, font=font(19), fill=(200, 205, 200))
        key = (ad[0], ad[1], k, round(x), f)
        if AD and AD[-1] == key: M[-1] += 20
        else: AD.append(key); F.append(im); M.append(20)
    L = list(C.values()); P = Image.new('RGB', (W * 4, H // 2 * 7), ZEM)                # palet: bütün kareler; az yer tutan kuşak laciverdi ve göz ışığı elle çoğaltılır
    for i, r in enumerate(L): q = r.resize((W // 2, H // 2), Image.BOX); P.paste(q, (i % 8 * W // 2, i // 8 * H // 2), q)
    bel, goz = C['durus'].crop((KX - 45, 430, KX + 40, 460)).convert('RGB'), C['c5'].crop((400, 315, 440, 345)).convert('RGB')
    for i in range(24): P.paste(bel, (i * 90, H // 2 * 5))
    for i in range(24): P.paste(goz, (i * 45, H // 2 * 6))
    ek = [ZEM, YERR, KOYU, (90, 98, 100), (240, 240, 235), (200, 205, 200), (255, 255, 255)]; pal = P.quantize(200, method=0, kmeans=1, dither=0).getpalette()[:600]; P = Image.new('P', (1, 1)); P.putpalette(pal + [v for c in ek for v in c]); F = [f.quantize(palette=P, dither=0) for f in F]
    F[0].save(PT + cik, save_all=True, append_images=F[1:], duration=M, loop=0, disposal=1, optimize=False); print(cik, len(F), 'kare', sum(M), 'ms')
def gif(): gif1(); gif2()
def gif1(): _gif('kormos_parry_taslak.gif', (), 'üstte oyun boyu, altta 3 kat')
def gif2(): _gif('kormos_parry_taslak_vurulurken.gif', (160, 480, 880, 1420), 'dört vuruş yerken (örnek anlar)')
def govde(r): return [1 if v else 0 for v in r.getchannel('A').get_flattened_data()]
def ortusme(a, b): x, y = govde(a), govde(b); return sum(p & q for p, q in zip(x, y)) / sum(p | q for p, q in zip(x, y))
def sayfa():
    J = oku(); w, h = 300, 262; SU = 11; s = Image.new('RGB', (w * SU, 60 + 5 * (h + 62) + 420), (200, 210, 208)); d = ImageDraw.Draw(s); y = 0
    def baslik(t, y, b=44): d.rectangle((0, y, s.width, y + b), fill=KOYU); d.text((12, y + 5), t, font=font(26, True), fill=(240, 240, 235))
    def koy(r, x, y, yazi, alt=''):
        q = r.crop((40, 90, 740, 640)); k = w / q.width; q = q.convert('RGBa').resize((w, round(q.height * k)), Image.BOX).convert('RGBA'); d.line((x + 4, y + round((YER - 90) * k), x + w - 4, y + round((YER - 90) * k)), fill=(140, 150, 150), width=2); s.paste(q, (x, y), q); d.text((x + 8, y + 4), yazi, font=font(20, True), fill=KOYU); d.text((x + 8, y + 28), alt, font=font(17), fill=(90, 98, 100))
    baslik('Körmös, parry tepkisi: kredisiz taslak. Önce 0,18 sn çarpma donması (bugünkü kare), sonra 1,9 sn', 0, 52); y = 60
    def satir(ad, L, y): baslik(ad, y); [koy(r, i * w, y + 48, a, b) for i, (r, a, b) in enumerate(L)]; return y + h + 62
    K_ = lambda *S: [(kar(k['kare']), f"{k['kare']}: {k['sure_ms']} ms", k['ne']) for q in S for k in J[q]]
    top = lambda q: sum(k['sure_ms'] for k in J[q])
    y = satir(f"1. Savrulma {top('savrulma')} ms (s) ve 2. tutunma {top('tutunma')} ms (t)", [(vurus(1), 'donma: 180 ms', 'bugünkü, değişmez')] + K_('savrulma', 'tutunma'), y)
    y = satir(f"3. Sersemlik: {top('sersem')} ms'lik döngü, bir derin bir sığ soluk; kalan süre kadar döner", K_('sersem'), y)
    y = satir(f"Vurulunca irkilme {top('irkilme')} ms (i)     4. Toparlanma {top('toparlanma')} ms (r)", K_('irkilme', 'toparlanma') + [(durus(), 'duruş', '')], y)
    y = satir("BUGÜN: 1. kare 1,72 sn donuk kalıyor", [(darbe(0), 'h0: 60 ms', ''), (darbe(1), 'h1: 1.720 ms', 'donuk'), (darbe(2), 'h2: 60 ms', ''), (darbe(3), 'h3: 60 ms', '')], y)
    baslik('Siyah gölge, tam oyun boyu (1080p). Solda yeni tepki; ortada saldırı hazırlığı ve saplı balta; sağda bugünkü donuk kare', y); y += 48
    G = [(kar(a), a) for a in ('s0', 's1', 's2', 't1', 't2', 't4', 't6', 'd3')] + [None] + [(vurus(i), t) for i, t in ((2, 'hazırlık 2'), (3, 'hazırlık 3'), (4, 'hazırlık 4'), (5, 'hazırlık 5'), (8, 'saplı 8'))] + [None, (darbe(1), 'bugün h1')]
    x = 0
    for g in G:
        if g is None: d.line((x + 14, y, x + 14, y + 330), fill=KOYU, width=4); x += 28; continue
        r, t = g; b = r.getbbox(); q = r.crop((b[0], 60, b[2], 640)).resize(((b[2] - b[0]) // 2, 290), Image.BOX); a = q.getchannel('A').point(lambda v: 255 if v > 127 else 0); s.paste((0, 0, 0), (x + 12, y + 10), a); d.text((x + 12, y + 300), t, font=font(18, True), fill=KOYU); x += max(q.width, 90) + 24
    s = s.crop((0, 0, s.width, y + 340)); s.save(PT + 'kormos_parry_sayfa.png'); print('sayfa', s.size, 'son x', x)
def olc():
    J = oku(); V = [vurus(i) for i in range(14)]; L = [(k['kare'], k['sure_ms'], kar(k['kare'])) for q in ('savrulma', 'tutunma', 'sersem', 'irkilme', 'toparlanma') for k in J[q]]
    for a, m, r in L:
        o = [ortusme(r, v) for v in V[:6]]; i = o.index(max(o)); print(a, m, 'ms | hazırlığa en benzer kare', i, '%%%d' % (100 * o[i]), '| saplıya %%%d' % (100 * ortusme(r, V[8])), '| kutu köke göre (birim)', [round((v - z) / 8, 1) for v, z in zip(r.getbbox(), (KX, YER, KX, YER))])
