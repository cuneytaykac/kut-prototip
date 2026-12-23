"""Domuzun bütün klipleri tek tuvalde (560x368, kök domuz_video_kare.KOK) ve oyun hızında deneme GIF'i.
Yürüme ve koşu gidilen yolla oynar (ms değil): kare başına yol, yerdeki ayağın kaymasından ölçülür. Sola bakar."""
import glob
import json
import os
from PIL import Image, ImageDraw
import domuz_sayfa as D
from domuz_video_kare import C, H, K, KOK, W

TOZ = {                                              # toynağa yapışık kalan toz: kare kare silinen yer
    63: [(472, 351), (474, 345), (484, 344), (491, 331), (530, 318), (530, 367), (470, 367)],
    77: [(411, 338), (430, 338), (452, 345), (452, 367), (402, 367), (405, 356), (411, 350)],
    78: [(430, 362), (446, 358), (458, 350), (468, 341), (470, 330), (520, 325), (520, 367), (430, 367)],
    79: [(483, 341), (488, 338), (495, 337), (498, 330), (545, 318), (545, 367), (470, 367), (478, 345)],
}


def V(*n):
    son = []
    for i in n:
        m = Image.open(f'{C}/{i:03d}.png').convert('RGBA')
        if i in TOZ:
            s = Image.new('L', m.size)
            ImageDraw.Draw(s).polygon(TOZ[i], fill=255)
            m.paste((0, 0, 0, 0), (0, 0), s)
        son.append(m)
    return son


def sahlan(kare, aci, kay=(0, 0), arka=(446, 356)):
    """Karşılanınca şahlanma: ön ayakları havada olan koşu karesi arka toynağın çevresinde TEK PARÇA döner; renk karışmaz.
    3 kat büyütülüp döndürülür, hücre ortası okunur: çizgiler kırılmasın."""
    b = kare.resize((W * 3, H * 3), 0).rotate(-aci, 0, center=(arka[0] * 3, arka[1] * 3), translate=(kay[0] * 3, kay[1] * 3))
    return b.resize((W, H), 0)


def yerel(ad):
    son = []
    for i in range(json.load(open(f'{K}{ad}_katman/klip.json'))['kare']):
        b = Image.new('RGBA', (W, H))
        for f in ('uzak_bacak', 'kuyruk', 'govde', 'yele', 'diken', 'tasma', 'bas', 'demir', 'dis'):
            b.alpha_composite(Image.open(f'{K}{ad}_katman/{f}/{i:02d}.png'), (64, 48))
        son.append(b)
    return son


def klipler():
    return {
        'bosta': (yerel('bosta'), [225] * 8),
        'yurume': ([Image.open(f).convert('RGBA') for f in sorted(glob.glob(K + 'yurume_kare/*.png'))], None),
        'hazirlik': (V(25, 27, 28, 30, 32, 35, 38, 40), [60, 60, 60, 70, 70, 70, 80, 80]),
        'bekle': (V(40), [150]),
        'firlama': (V(60, 62, 63), [35, 35, 35]),
        'kosu': (V(72, 73, 74, 75, 76, 77, 78, 79), None),
        'durus': (V(60, 25), [160, 90]),
        'soluk': (yerel('soluk'), [80] * 6),
        'darbe': (yerel('darbe'), [60, 80, 80, 80]),
        'sahlan': ([sahlan(V(78)[0], 25, (-24, 0)), sahlan(V(78)[0], 15, (-14, 0)), sahlan(V(78)[0], 6, (-6, 0))], [90, 70, 70]),
        'sersem': (yerel('sersem'), [87] * 8),
    }


YOL = {'yurume': 16.0, 'kosu': 96.0}                 # bir döngünün yolu (dünya birimi; 1 birim = 8 kaynak px). Yürümede ayak 13'te hiç kaymaz, 16 adımı biraz sakinleştirir


def sahne(kl):
    """Oyundaki sıra ve süreler (data/enemies/boar.tres): boşta, geri yürü, hazırlık, donma, koşu, duruş, soluk"""
    x, film = 0.0, []
    def ekle(ad, ms, hiz=0.0, hizson=None):
        nonlocal x
        kare, sure = kl[ad]
        yol = 0.0
        for i in range(round(ms / 33)):
            t = i * 33
            h = hiz if hizson is None else hiz + (hizson - hiz) * t / ms
            x += h * .033
            yol += h * .033
            if sure:
                u = t % sum(sure) if ad in ('bosta', 'soluk', 'sersem') else min(t, sum(sure) - 1)
                n = 0
                while u >= sure[n]:
                    u -= sure[n]
                    n += 1
            else:
                n = int(yol / YOL[ad] * len(kare)) % len(kare)
            film.append((kare[n], x, ad))
    ekle('bosta', 900)
    ekle('yurume', 1700, 35)                          # geri çekilme: kareler tersten (yol eksi)
    ekle('hazirlik', 550)
    ekle('bekle', 150)
    ekle('firlama', 105, -380)
    ekle('kosu', 560, -380)
    ekle('durus', 250, -300, 0)
    ekle('soluk', 1100)
    return film


if __name__ == '__main__':
    kl = klipler()
    # geri yürürken kareler tersten oynar
    ters = dict(kl)
    ters['yurume'] = (kl['yurume'][0][::-1], None)
    for ad, (kare, sure) in kl.items():
        os.makedirs(f'{K}klip/{ad}', exist_ok=True)
        for i, f in enumerate(kare):
            f.save(f'{K}klip/{ad}/{i:02d}.png')
    json.dump({'tuval': [W, H], 'kok': KOK, 'bakis': 'sol', 'klip': {a: {'kare': len(k), 'sure_ms': s, 'yol_birim': YOL.get(a)} for a, (k, s) in kl.items()}},
              open(K + 'klip/klip.json', 'w'), indent=1)
    s = Image.new('RGB', (8 * 280, 4 * 190), D.ZEMIN)
    for r, ad in enumerate(('hazirlik', 'kosu', 'firlama', 'durus')):
        for i, f in enumerate(kl[ad][0]):
            q = f.resize((280, 184), Image.BOX)
            s.paste(q, (i * 280, r * 190), q)
    s.save(K + 'domuz_klip_kareler.png')
    film = []
    for im, x, ad in sahne(ters):                      # ekran boyu: kaynağın yarısı, 1 birim = 4 px
        f = Image.new('RGB', (1500, 300), (172, 180, 180))
        d = ImageDraw.Draw(f)
        d.rectangle((0, 250, 1500, 300), fill=D.KOYU)
        for k in range(0, 1500, 64):
            d.line((k, 250, k, 258), fill=(110, 114, 120))
        q = im.resize((W // 2, H // 2), Image.BOX)
        f.paste(q, (round(1140 + x * 4) - KOK[0] // 2, 251 - KOK[1] // 2), q)
        film.append(f)
    pal = film[5].quantize(96, dither=0)
    film = [f.quantize(palette=pal, dither=0) for f in film]
    film[0].save(K + 'domuz_hareket_sahne.gif', save_all=True, append_images=film[1:], duration=30, loop=0)
    print(len(film), {a: len(k) for a, (k, _) in kl.items()})
