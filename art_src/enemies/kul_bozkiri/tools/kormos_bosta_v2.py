"""Körmös boşta durma v2: v1'in aynı nefesi (tek nefes, 1,8 sn), ama görünür. Kredisiz, v6 katmanlarından; figür tek parça eğilir.
Göğüs açılır ve omuz kalkar, sonra ağır ağır çöker; balta ve önlük biraz geç gelir. Ayak sabit, baş dönmez. v1'e yazmaz.
Çalıştırma (kul_bozkiri klasöründe): python tools/kormos_bosta_v2.py"""
import json, os
from PIL import Image, ImageDraw
from kormos_bosta_darbe import AN, GOZ, H, ISIK, W, ZEMIN, ac, kay, v6_eg, yum
# omuz (aşağı +), baş, göğsün açılması, baltanın ek inişi, önlüğün gecikmesi (kaynak px; ekranda yarısı). İlk ve son kare duruşun aynısı
NEFES = [(0, 0, 0, 0, 0), (-2, -2, 2, 0, 0), (-4, -2, 4, -1, -1), (-3, -2, 4, -2, -1), (1, 0, 2, -1, 0), (5, 4, 1, 2, 1),
         (8, 6, 0, 5, 3), (10, 8, 0, 8, 4), (9, 8, 0, 9, 4), (6, 6, 0, 7, 3), (3, 2, 0, 3, 1), (0, 0, 0, 0, 0)]
MS = 150


def bosta(i):
    omuz, bas, gogus, balta, onluk = NEFES[i]
    def alan(x, y):
        dx = gogus * max(-1, min(1, (x - 262) / 45)) * yum(240, 190, y) * yum(105, 135, y)
        dx += .4 * omuz * yum(352, 150, y) + onluk * yum(235, 292, y) * (232 < x < 283 and y < 296)
        return dx, omuz * yum(352, 150, y) + balta * yum(215, 95, x) * (y < 262)
    k = (0, bas)
    return v6_eg(alan, k), k


if __name__ == '__main__':
    K1, K2 = AN + 'bosta_kare_v2/', AN + 'bosta_goz_isik_v2/'
    [os.makedirs(k, exist_ok=True) for k in (K1, K2)]
    L, F = [], []
    for i in range(len(NEFES)):
        o, k = bosta(i)
        F.append(o); o.save(f'{K1}{i:02d}.png'); kay(ISIK, k).save(f'{K2}{i:02d}.png')
        L.append({'kare': i, 'sure_ms': MS, 'bas': list(k), 'gozler': [[x, y + k[1]] for x, y in GOZ]})
    assert F[0].tobytes() == F[-1].tobytes() == ac('kormos/kormos_v6_birlesik.png').tobytes(), 'uç kareler duruş değil'
    json.dump({'tuval': [W, H], 'zemin_y': ZEMIN, 'toplam_ms': MS * len(L), 'dongu': True, 'not': 'bas: v6 başının kayması, açı yok; gozler: uzak, yakın. İlk ve son kare duruşun aynısı', 'kareler': L},
              open(AN + 'bosta_v2.json', 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
    # yan yana, oyun boyunun 2 katı: solda v1, sağda v2
    E = json.load(open(AN + 'bosta_v1.json', encoding='utf-8'))['kareler']; eski = [ac(f'{AN}bosta_kare_v1/{k["kare"]:02d}.png') for k in E]; R = []
    for t in range(0, 1800, 50):
        u, n = t, 0
        while u >= E[n]['sure_ms']: u -= E[n]['sure_ms']; n += 1
        z = Image.new('RGB', (760, 360), (188, 200, 200)); ImageDraw.Draw(z).rectangle((0, ZEMIN - 30, 760, 360), fill=(90, 98, 102))
        for x, f in ((0, eski[n]), (380, F[t // MS])): q = f.crop((70, 30, 450, 390)); z.paste(q, (x, 0), q)
        R.append(z)
    R = [r.quantize(64, dither=0) for r in R]
    R[0].save(AN + 'kormos_bosta_v2_yan_yana.gif', save_all=True, append_images=R[1:], duration=50, loop=0)
    s = Image.new('RGB', (6 * 380, 2 * 360), (188, 200, 200))
    for i, f in enumerate(F): q = f.crop((70, 30, 450, 390)); s.paste(q, (i % 6 * 380, i // 6 * 360), q)
    s.save(AN + 'kormos_bosta_v2_sayfa.png')
    for i, f in enumerate(F): print(i, f.getbbox(), 'ayak farkı', sum(f.crop((0, 353, W, H)).tobytes()[j] != F[0].crop((0, 353, W, H)).tobytes()[j] for j in range(0, (H - 353) * W * 4, 4)) if i in (2, 7) else '')
