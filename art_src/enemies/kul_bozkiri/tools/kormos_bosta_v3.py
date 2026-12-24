"""Körmös boşta durma v3: sakin nefes (kredisiz). v2'nin aynı eğme yöntemi; figür tek parça eğilir, ayak ve balta yeri sabit.
Bir nefes 4,05 sn: dipte duruş 0,8 · alış 1,3 · tepede duruş 0,3 · veriş 1,65 (hepsi 50 ms'nin katı, GIF'te birebir).
  A, yavaş: v2'nin hareket miktarı (baş 10 kaynak px).  B, yavaş ve az: baş yarıdan az (~4,5 px), omuz ve göğüs başa göre daha belirgin.
Kareler 50 ms'lik ızgarada örneklenir; bir bileşen 1 kaynak px (ekranda yarım px) değişmedikçe yeni kare açılmaz, süre uzar.
İlk kare duruşa (v6) denk gelen an: alışın ortası; balta ve önlük 0,2 sn geç gelir. Oyundaki dosyalara yazmaz.
Çalıştırma (kul_bozkiri klasöründe): python tools/kormos_bosta_v3.py"""
import json, math, os
from PIL import Image, ImageDraw
from kormos_bosta_darbe import AN, GOZ, H, ISIK, W, ZEMIN, ac, kay, v6_eg, yum
DIP, ALIS, TEPE, VERIS = 800, 1300, 300, 1650
DONGU = DIP + ALIS + TEPE + VERIS                                   # 4050 ms
GEC = 200                                                           # balta ve önlüğün gecikmesi (ms)
# bileşenler: omuz (aşağı +), baş, göğsün açılması, baltanın ek inişi, önlüğün gecikmesi (kaynak px). Dip: verişin sonu, tepe: alışın sonu
DIP_P = (10, 8, 0, 9, 4); TEPE_P = (-4, -2, 4, -1, -1); ORTA_U = 0.7  # duruş (hepsi 0) bu u'da
OLCEK = {'a': (1, 1, 1, 1, 1), 'b': (0.6, 0.45, 0.8, 0.5, 0.5)}
def u_t(t):
    """Nefes evresi: 0 dip (verilmiş), 1 tepe (alınmış). Duruşlarda donmasın diye çok az kayar."""
    t %= DONGU
    if t < DIP: return 0.03 * t / DIP
    t -= DIP
    if t < ALIS: s = t / ALIS; return 0.03 + 0.97 * (0.5 - 0.5 * math.cos(math.pi * s))
    t -= ALIS
    if t < TEPE: return 1 - 0.02 * t / TEPE
    s = (t - TEPE) / VERIS; return 0.98 * (1 - (0.5 - 0.5 * math.cos(math.pi * s ** 0.85)))
def egri(u, a, b, ORTA_U=ORTA_U):
    """(0,a) (ORTA_U,0) (1,b) üç noktasından geçen, tek yönlü, kırıksız eğri (PCHIP)."""
    xs, ys = (0, ORTA_U, 1), (a, 0, b); h = (ORTA_U, 1 - ORTA_U); d0, d1 = (ys[1] - ys[0]) / h[0], (ys[2] - ys[1]) / h[1]
    sg = lambda v: (v > 0) - (v < 0)
    m1 = 0 if d0 * d1 <= 0 else (3 * h[0] + 3 * h[1]) / ((2 * h[1] + h[0]) / d0 + (h[1] + 2 * h[0]) / d1)
    def uc(dn, dd, hn, hd):
        m = ((2 * hn + hd) * dn - hn * dd) / (hn + hd)
        if sg(m) != sg(dn): return 0
        return 3 * dn if sg(dn) != sg(dd) and abs(m) > 3 * abs(dn) else m
    m = (uc(d0, d1, h[0], h[1]), m1, uc(d1, d0, h[1], h[0]))
    i = 0 if u < ORTA_U else 1; x = (u - xs[i]) / h[i]
    h00, h10, h01, h11 = 2 * x ** 3 - 3 * x ** 2 + 1, x ** 3 - 2 * x ** 2 + x, -2 * x ** 3 + 3 * x ** 2, x ** 3 - x ** 2
    return h00 * ys[i] + h10 * h[i] * m[i] + h01 * ys[i + 1] + h11 * h[i] * m[i + 1]
# döngünün başı: alışta u = ORTA_U olan an
def _bas_ani():
    lo, hi = DIP, DIP + ALIS
    for _ in range(60):
        mid = (lo + hi) / 2; lo, hi = (mid, hi) if u_t(mid) < ORTA_U else (lo, mid)
    return lo
T0 = _bas_ani(); UG0 = u_t(T0 - GEC)
def poz(t, tur):
    u, ug = u_t(t + T0), u_t(t + T0 - GEC)       # geciken bileşenlerin duruşu kendi evrelerinde: ilk kare tam v6 olsun
    return tuple(OLCEK[tur][j] * (egri(ug, DIP_P[j], TEPE_P[j], UG0) if j >= 3 else egri(u, DIP_P[j], TEPE_P[j])) for j in range(5))
def ciz(p):
    omuz, bas, gogus, balta, onluk = p
    def alan(x, y):
        dx = gogus * max(-1, min(1, (x - 262) / 45)) * yum(240, 190, y) * yum(105, 135, y)
        dx += .4 * omuz * yum(352, 150, y) + onluk * yum(235, 292, y) * (232 < x < 283 and y < 296)
        return dx, omuz * yum(352, 150, y) + balta * yum(215, 95, x) * (y < 262)
    k = (0, round(bas)); return v6_eg(alan, k), k
def zaman_cizelgesi(tur, adim=50, esik=1.0):
    """50 ms ızgara; son açılan kareden bir bileşen 1 px uzaklaşınca yeni kare. Kare, aralığının ortasındaki poz ile çizilir."""
    acilis = [0]; son = poz(0, tur)
    for t in range(adim, DONGU, adim):
        p = poz(t, tur)
        if max(abs(a - b) for a, b in zip(p, son)) >= esik or round(p[1]) != round(son[1]): acilis.append(t); son = p
    sure = [b - a for a, b in zip(acilis, acilis[1:] + [DONGU])]
    return [(a, s, poz(a + s / 2, tur) if a else poz(0, tur)) for a, s in zip(acilis, sure)]
def uret(tur):
    K1, K2 = AN + f'bosta_kare_v3{tur}/', AN + f'bosta_goz_isik_v3{tur}/'; [os.makedirs(k, exist_ok=True) for k in (K1, K2)]
    C = zaman_cizelgesi(tur); L = []
    for i, (t, ms, p) in enumerate(C):
        o, k = ciz(p); o.save(f'{K1}{i:02d}.png'); kay(ISIK, k).save(f'{K2}{i:02d}.png')
        L.append({'kare': i, 'sure_ms': ms, 'bas': list(k), 'gozler': [[x, y + k[1]] for x, y in GOZ], 'poz': [round(v, 2) for v in p]})
    sn = [m / 1000 for m in (e['sure_ms'] for e in L)]
    json.dump({'tuval': [W, H], 'zemin_y': ZEMIN, 'toplam_ms': DONGU, 'dongu': True,
               'not': f'v3{tur}: bir nefes {DONGU} ms (dip {DIP}, alış {ALIS}, tepe {TEPE}, veriş {VERIS}); ilk kare duruş (v6), alışın ortası. '
                      'poz: omuz, baş, göğüs, balta, önlük (kaynak px). bas: v6 başının kayması; gozler: uzak, yakın',
               'timedclip_durations': 'PackedFloat32Array(' + ', '.join(f'{v:g}' for v in sn) + ')', 'kareler': L},
              open(AN + f'bosta_v3{tur}.json', 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
    return L
if __name__ == '__main__':
    for tur in 'ab':
        L = uret(tur); P = [e['poz'] for e in L]; B = [e['bas'][1] for e in L]
        print(tur, len(L), 'kare', sum(e['sure_ms'] for e in L), 'ms | baş', min(B), max(B), '| omuz', round(min(p[0] for p in P), 1), round(max(p[0] for p in P), 1),
              '| göğüs', round(max(p[2] for p in P), 1), '| süreler', [e['sure_ms'] for e in L])
