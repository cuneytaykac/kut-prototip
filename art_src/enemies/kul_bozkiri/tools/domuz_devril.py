"""Parry sonrası devrilmenin KABA hâli (kredisiz deneme): koşunun 78. karesi gövdenin ortası çevresinde tek parça döner.
Şahlanır (sahlan 0) -> geriye takla -> sırtüstü, dikenleri toprakta -> kalkar. Kendi tuvali: takla öbür kliplerden yüksek.
Çıktı: domuz/klip_devril/<ad>/NN.png, klip.json; deneme: domuz/domuz_devril.gif. Beğenilirse yerini videodan gelen kareler alır."""
import json
import os
from PIL import Image, ImageDraw
import domuz_sayfa as D
from domuz_video_kare import K
from domuz_klip import V, klipler
from domuz_video_kare import KOK as KOK0

W, H = 560, 544
KOK = (278, 535)                                     # ayak tabanı; y - 359 kadar üstte pay
# açı, gövdenin ortasının x'i, yerden yükseklik (kaynak px; eksi: dikenler toprağa girer), ms
DEVRIL = [(52, 318, 10, 45), (88, 312, 34, 45), (122, 306, 30, 45), (152, 302, 6, 45), (183, 300, -16, 70), (174, 300, 6, 60), (180, 300, -12, 60)]
YERDE = [(180, 300, -12, 110), (183, 300, -12, 110), (180, 300, -12, 110), (176, 300, -12, 110)]
KALK = [(168, 300, -6, 50), (130, 300, 8, 50), (80, 302, 12, 50), (35, 304, 2, 60), (8, 300, 0, 70)]


def dondur(kare, aci, x, y):
    k = kare.getbbox()
    g = kare.crop(k)
    b = Image.new('RGBA', (1800, 1800))
    b.paste(g.resize((g.width * 3, g.height * 3), 0), (900 - g.width * 3 // 2, 900 - g.height * 3 // 2))
    b = b.rotate(-aci, 0).resize((600, 600), 0)
    alt = b.getbbox()[3]
    son = Image.new('RGBA', (W, H))
    son.paste(b, (x - 300, KOK[1] + 1 - y - alt), b)
    yer = Image.new('RGBA', (W, H - KOK[1] - 1))     # toprağa giren kısım görünmez
    son.paste(yer, (0, KOK[1] + 1))
    return son


if __name__ == '__main__':
    kare = V(78)[0]
    kl = {a: ([dondur(kare, *s[:3]) for s in L], [s[3] for s in L]) for a, L in (('devril', DEVRIL), ('yerde', YERDE), ('kalk', KALK))}
    for a, (f, _) in kl.items():
        os.makedirs(f'{K}klip_devril/{a}', exist_ok=True)
        for i, m in enumerate(f):
            b = m.getbbox()
            assert b[0] > 0 and b[1] > 0 and b[2] < W, (a, i, b)
            m.save(f'{K}klip_devril/{a}/{i:02d}.png')
    json.dump({'tuval': [W, H], 'kok': KOK, 'bakis': 'sol', 'klip': {a: {'kare': len(f), 'sure_ms': s} for a, (f, s) in kl.items()}},
              open(K + 'klip_devril/klip.json', 'w'), indent=1)
    s = Image.new('RGB', (8 * 280, 3 * 280), D.ZEMIN)
    for r, (f, _) in enumerate(kl.values()):
        for i, m in enumerate(f):
            q = m.resize((280, 272), Image.BOX)
            s.paste(q, (i * 280, r * 280), q)
    s.save(K + 'domuz_devril_kareler.png')
    eski, film = klipler(), []
    def ekle(f, ms, kok, dx=0.0):
        z = Image.new('RGB', (760, 340), (172, 180, 180))
        ImageDraw.Draw(z).rectangle((0, 300, 760, 340), fill=D.KOYU)
        q = f.resize((f.width // 2, f.height // 2), Image.BOX)
        z.paste(q, (round(300 + dx * 4) - kok[0] // 2, 301 - kok[1] // 2), q)
        film.append((z, ms))
    for i in range(8):
        ekle(eski['kosu'][0][i], 30, KOK0, (7 - i) * 11.4)
    ekle(eski['sahlan'][0][0], 180, KOK0)
    n = 0
    for f, ms in zip(*kl['devril']):
        n += 1
        ekle(f, ms, KOK, min(22, n * 5))
    for _ in range(3):
        for f, ms in zip(*kl['yerde']):
            ekle(f, ms, KOK, 22)
    for f, ms in zip(*kl['kalk']):
        ekle(f, ms, KOK, 22)
    for f in eski['bosta'][0][:4]:
        ekle(f, 225, KOK0, 22)
    pal = film[12][0].quantize(96, dither=0)
    g = [f.quantize(palette=pal, dither=0) for f, _ in film]
    g[0].save(K + 'domuz_devril.gif', save_all=True, append_images=g[1:], duration=[ms for _, ms in film], loop=0)
    print(len(film), sum(ms for _, ms in film), {a: sum(s) for a, (_, s) in kl.items()})
