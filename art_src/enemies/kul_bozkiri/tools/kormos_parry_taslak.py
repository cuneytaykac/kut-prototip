"""Körmös'ün parry tepkisi, kredisiz taslak. Kaynak: onaylı vuruş kareleri, vuruş videosunun 41. karesi, v6 başı.
  kare | gif | sayfa | olc      Çıktı yalnız kormos/anim/parry_tepki/. Oyundaki hiçbir dosyaya yazmaz."""
import json, os, sys
from multiprocessing import Pool
from kormos_parry_ortak import *
def cokuk(dx, dy, aci, by=0, k=10):
    """Çökük duruş: önce gövde eğilir, sonra v6 başı konur (baş eğilmez, yalnız döner)."""
    b = VB[k]; e = (b[0] + dx, b[1] + dy); return bas_koy(cok(vurus(k), dx, dy), e, (e[0], e[1] + by, aci), (), 7, True)
# ad: (süre ms, kare tarifi, ne)
SAVRUL = [('s0', 33, lambda: buk(basli(3, 4), 13), 'balta yukarı fırlar'), ('s1', 33, lambda: buk(basli(4, 6), 18), 'gövde geriye açılır'), ('s2', 84, lambda: buk(basli(41, 10), 27), 'en açık: ön ayak havada')]
TUTUN = [('t0', 33, lambda: buk(basli(4, 6), 24), 'ayak geri basar'), ('t1', 33, lambda: buk(basli(2, 8), 23), 'balta öne döner'), ('t2', 50, lambda: buk(basli(1, 5), 20), 'balta düşmeye başlar'), ('t3', 33, lambda: buk(basli(13, 0), 14), 'ağırlık arkada'), ('t4', 33, lambda: buk(basli(12, -8), 8), 'balta çeker'), ('t5', 33, lambda: basli(11, -10, 4, 2), 'balta yere iner'), ('t6', 34, lambda: cokuk(4, 22, -14), 'çöker')]
# dx geriye, dy aşağı, başın açısı (- öne düşer), süre: bir derin, bir sığ soluk
SOLUK = [(6, 16, -14, 90), (6, 6, -11, 80), (5, -5, -7, 80), (4, -11, -4, 120), (5, -5, -6, 90), (6, 6, -10, 90), (7, 14, -14, 110), (9, 8, -12, 90), (10, 3, -10, 110), (8, 10, -13, 90)]
DONGU = [(f'd{i}', q[3], (lambda q=q: cokuk(q[0], q[1], q[2])), '') for i, q in enumerate(SOLUK)]
IRKIL = [('i0', 50, lambda: cokuk(20, -4, 9), 'irkilme'), ('i1', 60, lambda: cokuk(13, 8, -4), 'geri çöker')]
TOPAR = [('r0', 90, lambda: cokuk(4, -8, 5, -5), 'başını kaldırır'), ('r1', 70, lambda: basli(11, 2), 'baltayı söker'), ('r2', 70, lambda: basli(12), 'doğrulur'), ('r3', 70, lambda: vurus(13), 'duruşa döner')]
SET = {'savrulma': SAVRUL, 'tutunma': TUTUN, 'sersem': DONGU, 'irkilme': IRKIL, 'toparlanma': TOPAR}
def _y(a): s, i = a; ad, ms, f, n = SET[s][i]; f().save(f'{PT}kare/{ad}.png'); return ad
def kare():
    os.makedirs(PT + 'kare', exist_ok=True); video(41)
    with Pool(6) as po: print(po.map(_y, [(s, i) for s in SET for i in range(len(SET[s]))], 1))
    J = {'tuval': [W, H], 'kok': [KX, YER], 'cizim': 'kaynak sola bakar; ekran = kaynak x 0,5', 'goz_isigi': False}
    for s in SET: J[s] = [{'kare': ad, 'sure_ms': ms, 'ne': n} for ad, ms, f, n in SET[s]]
    json.dump(J, open(PT + 'kormos_parry_taslak.json', 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
if __name__ == '__main__':
    import kormos_parry_sayfa as P
    for k in sys.argv[1:]: {'kare': kare, 'gif': P.gif, 'gif1': P.gif1, 'gif2': P.gif2, 'sayfa': P.sayfa, 'olc': P.olc}[k]()
