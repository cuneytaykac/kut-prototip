"""Yürüyüş neden robotik: ölçüm ve denemeler (yerel, kredisiz). Adımlar: hazirla | olc | dene"""
import json, math, os, sys
from multiprocessing import Pool
from PIL import Image, ImageChops, ImageDraw, ImageStat
import kormos_yuz as Z
from kormos_yurume_dongu import AN, W, H, SEC
TUM = list(range(26, 74))
def is_(n):
    if not os.path.exists(f'{AN}yurume_kare_keskin/{n:03d}.png'): Z.keskin(n)
    return n
def hazirla():
    with Pool(6) as po: po.map(is_, TUM, 1)
    print(len(TUM))
if __name__ == '__main__' and sys.argv[1:] == ['hazirla']: hazirla()
# --- ölçüm: 62. karedeki parçaları bütün karelerde izler (konum + açı), yumuşak karelerden
PARCA = {'bas': (196, 60, 246, 128), 'gogus': (192, 138, 250, 190), 'omuzluk': (262, 100, 316, 146), 'balta': (66, 146, 132, 228), 'onel': (126, 170, 160, 210), 'arkael': (282, 208, 318, 246), 'kusak': (208, 218, 226, 262)}
def gri(f):
    r = Image.open(f).convert('RGBA'); o = Image.new('RGB', r.size, (200, 60, 200)); o.paste(r, (0, 0), r); return o
def bul(im, par, mer, tah, acilar, R=7):
    """par: kaynak parça; mer: parça merkezi (ref); tah: beklenen kayma. En az farklı (fark, dx, dy, açı)."""
    iy = None; w, h = par.size
    for a in acilar:
        cx, cy = mer[0] + tah[0], mer[1] + tah[1]; D = im if not a else im.rotate(-a, Image.BILINEAR, center=(cx, cy), fillcolor=(200, 60, 200))
        for dy in range(-R, R + 1):
            for dx in range(-R, R + 1):
                x, y = round(cx - w / 2) + dx, round(cy - h / 2) + dy
                if abs(a) > 0 and (abs(dx) > 4 or abs(dy) > 4): continue
                t = sum(ImageStat.Stat(ImageChops.difference(par, D.crop((x, y, x + w, y + h)))).mean)
                if iy is None or t < iy[0] - 1e-9: iy = (t, tah[0] + dx, tah[1] + dy, a)
    return iy
def izle(a):
    ad, klas, sira, ref = a; k = PARCA[ad]; mer = ((k[0] + k[2]) / 2, (k[1] + k[3]) / 2); par = gri(f'{AN}{klas}/{ref:03d}.png').crop(k); O = {ref: (0, 0, 0, 0)}; i0 = sira.index(ref)
    for yon in (1, -1):
        tah = (0, 0); i = i0 + yon
        while 0 <= i < len(sira): r = bul(gri(f'{AN}{klas}/{sira[i]:03d}.png'), par, mer, tah, (0, -1, 1, -2, 2, -3, 3, -5, 5, -7, 7)); O[sira[i]] = [round(v, 2) for v in r]; tah = r[1:3]; i += yon
    return ad, {n: O[n] for n in sira}
def olc():
    with Pool(7) as po: R = dict(po.map(izle, [(a, 'yurume_kare', TUM, 62) for a in PARCA], 1))
    json.dump(R, open(AN + 'robot_iz.json', 'w')); B = {n: Image.open(f'{AN}yurume_kare/{n:03d}.png').getbbox() for n in TUM}
    print('kare   taban ', *[f'{a:>15}' for a in PARCA])
    for n in TUM: print(n, B[n][3], *[f'{v[n][1]:5}{v[n][2]:5}{v[n][3]:4}°' for v in R.values()])
if __name__ == '__main__' and sys.argv[1:] == ['olc']: olc()
# --- titreme, kaskatılık, zamanlama, çırak
CD = '../../character/anim/demirci_run_video_kare/'; CP = {'bas': (150, 34, 212, 90)}      # göğsü kollar örtüyor, izlenemedi
def c_izle(ad):
    k = CP[ad]; mer = ((k[0] + k[2]) / 2, (k[1] + k[3]) / 2); par = gri(CD + '00.png').crop(k); O = []; tah = (0, 0)
    for n in range(52): r = bul(gri(f'{CD}{n:02d}.png'), par, mer, tah, (0, -1, 1, -2, 2, -3, 3, -5, 5, -7, 7, -10, 10), 6); O.append(r); tah = r[1:3]
    return ad, O
def titre(kaynak, kutu, iz, sira):
    """Kutu hareketiyle birlikte izlenir; |kare − iki komşusunun ortalaması| (0–255)."""
    P = [kaynak(n).crop((kutu[0] + iz[n][0], kutu[1] + iz[n][1], kutu[2] + iz[n][0], kutu[3] + iz[n][1])).convert('L') for n in sira]
    return sum(ImageStat.Stat(ImageChops.difference(P[i], Image.blend(P[i - 1], P[i + 1], .5))).mean[0] for i in range(1, len(P) - 1)) / (len(P) - 2)
def ham(n):
    """Ham video karesi, oyun boyuna yalnız küçültülmüş (palet ve keskinlik yok)."""
    S = 640 / 1152 * 2; im = Image.open(f'{AN}kormos_yurume_v1_frames/{n:03d}.png').convert('RGB')
    return im.transform((W, H), Image.AFFINE, (S, 0, 18 * S, 0, S, 109 * S), Image.BICUBIC)
def katilik(F, iz, kutu):
    """Üst gövde, başa göre hizalı: her pikselin ortalama resimden farkı (0–255)."""
    P = [list(f.crop((kutu[0] + a, kutu[1] + b, kutu[2] + a, kutu[3] + b)).convert('L').get_flattened_data()) for f, (a, b) in zip(F, iz)]; O = [sum(c) / len(P) for c in zip(*P)]
    return sum(abs(c - m) for q in P for c, m in zip(q, O)) / len(P) / len(O)
def ozet():
    R = {a: {int(k): v for k, v in b.items()} for a, b in json.load(open(AN + 'robot_iz.json')).items()}; T = list(range(50, 74)); iz = {n: R['gogus'][n][1:3] for n in TUM}; ib = {n: R['bas'][n][1:3] for n in TUM}
    gk, bk = (192, 138, 250, 190), PARCA['bas']; kl = lambda k: (lambda n: gri(f'{AN}{k}/{n:03d}.png'))
    print('titreme gövde: ham %.1f, yumuşak %.1f, keskin %.1f' % tuple(titre(f, gk, iz, T) for f in (ham, kl('yurume_kare'), kl('yurume_kare_keskin'))))
    print('titreme baş:   ham %.1f, yumuşak %.1f, keskin %.1f' % tuple(titre(f, bk, ib, T) for f in (ham, kl('yurume_kare'), kl('yurume_kare_keskin'))))
    taban = {n: Image.open(f'{AN}yurume_kare_v2_keskin/{n:03d}.png').getbbox()[3] for n in SEC}
    print('baş yüksekliği, video  :', [R['bas'][n][2] for n in SEC]); oy = [R['bas'][n][2] - taban[n] + 386 for n in SEC]; print('baş yüksekliği, oyunda :', oy)
    v = [abs((R['bas'][n][1] - R['bas'][62][1]) - (R['gogus'][n][1] - R['gogus'][62][1])) for n in T]; u = [abs(R['bas'][n][2] - R['gogus'][n][2]) for n in T]; print('baş-göğüs ayrışması en çok yatay', max(v), 'dikey', max(u))
    with Pool(3) as po: C = dict(po.map(c_izle, CP))
    for a, o in C.items(): print('çırak', a, 'yatay', [r[1] for r in o[:18]], 'dikey', [r[2] for r in o[:18]], 'açı', [r[3] for r in o[:18]])
    b = C['bas']
    print('çırak baş inip çıkma', max(r[2] for r in b) - min(r[2] for r in b), 'açı', min(r[3] for r in b), max(r[3] for r in b))
    kf = [gri(f'{AN}yurume_kare/{n:03d}.png') for n in T]; print('üst gövde oynaklığı: körmös %.1f' % katilik(kf, [ib[n] for n in T], (50, 125, 360, 225)), 'yalnız ön yarı (balta, ön kol) %.1f' % katilik(kf, [ib[n] for n in T], (50, 125, 200, 225)), 'çırak %.1f' % katilik([gri(f'{CD}{n:02d}.png') for n in range(52)], [r[1:3] for r in b], (80, 88, 250, 180)))
    t = (1.3875, 2.775, 1.15625, 2.3125); print('oyunda kare süreleri ms (45):', [round(x / 45 * 1000) for x in t], '(36):', [round(x / 36 * 1000) for x in t])
if __name__ == '__main__' and sys.argv[1:] == ['ozet']: ozet()
