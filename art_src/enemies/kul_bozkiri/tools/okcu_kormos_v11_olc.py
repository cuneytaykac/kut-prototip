"""Okçu Körmös v11: Seedream sonucunu (okcu_v11_ham.png) yeşilden ayır, v10b ile aynı ölçeğe indir (börk ucu - ayak altı boyu eşit),
v10'daki satırlardan ölç. Baş katmanı yok: yüz, baş satırlarında baş içinden başlayan kesintisiz dolu aralıkla ölçülür; aynı yol v10b'de de koşulur.
Kredisiz, yerel. Çıktı: okcu_v11_uretim_339.png, okcu_v11_uretim_170.png, okcu_v11_uretim_tam.png (saydam, 2560 kaynak)."""
from PIL import Image
O = 'okcu_kormos/'
K = 0.25037; OX, OY = 170, 120
GOGUS_Y = (round((379 + OY) * K), round((447 + OY) * K))   # v11 hazır tuvalde 125-142
BAS_Y = (round((200 + OY) * K), round((295 + OY) * K))     # 80-104
MERKEZ_X = round((450 + OX) * K)                           # 155

def ayir(im):
    """Yeşil zemini sil; kenardaki yeşil sızıntıyı gri yap; 400 pikselden küçük kırıntıları at."""
    im = im.convert('RGB'); w, h = im.size; src = im.load()
    o = Image.new('RGBA', (w, h)); p = o.load()
    for y in range(h):
        for x in range(w):
            r, g, b = src[x, y]
            if g > max(r, b) + 40: continue
            if g > max(r, b): g = max(r, b)
            p[x, y] = (r, g, b, 255)
    a = o.getchannel('A'); bb = a.getbbox(); return o, bb

def kirinti_at(o, en_az=400):
    a = o.getchannel('A'); w, h = a.size; ap = a.load(); gor = bytearray(w * h); p = o.load()
    for y in range(h):
        for x in range(w):
            if ap[x, y] == 0 or gor[y * w + x]: continue
            yig = [(x, y)]; gor[y * w + x] = 1; parca = []
            while yig:
                cx, cy = yig.pop(); parca.append((cx, cy))
                for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                    if 0 <= nx < w and 0 <= ny < h and ap[nx, ny] and not gor[ny * w + nx]:
                        gor[ny * w + nx] = 1; yig.append((nx, ny))
            if len(parca) < en_az:
                for q in parca: p[q] = (0, 0, 0, 0)
    return o

def bork_ucu(im, x0, x1):
    """x0-x1 sütunlarında en üstteki dolu piksel (yayın ucu ve oklar dışarıda kalsın diye sütun aralığı verilir)."""
    a = im.getchannel('A').load()
    for y in range(im.height):
        for x in range(x0, x1):
            if a[x, y]: return x, y
    return None

def aralik(a, x, y):
    l = r = x
    while a[l - 1, y] > 0: l -= 1
    while a[r + 1, y] > 0: r += 1
    return l, r

def olc(im, ucu, merkez_x, bas_x):
    """im: 339 ölçeğinde figür (saydam), ucu: börk ucunun y'si. Satırlar v10b'deki börk ucuna göre aynı uzaklıkta alınır."""
    L = im.getbbox()[0]; a = im.getchannel('A').load(); kay = ucu - 35          # v11 hazır tuvalde börk ucu y 35
    sol, sag = [], []
    for y in range(GOGUS_Y[0] + kay, GOGUS_Y[1] + kay):
        l, r = aralik(a, merkez_x, y); sol.append(l); sag.append(r)
    sol.sort(); sag.sort(); on, arka = sol[len(sol) // 2] - L, sag[len(sag) // 2] + 1 - L
    yl, yr = [], []
    for y in range(BAS_Y[0] + kay, BAS_Y[1] + kay):
        l, r = aralik(a, bas_x, y); yl.append(l); yr.append(r)
    return dict(gogus=on, yuz=min(yl) - L, arka=arka, orta=(min(yl) + max(yr) + 1) / 2 - L, omuz=arka - on,
                yuzde=100 * ((min(yl) + max(yr) + 1) / 2 - L - on) / (arka - on), pay=min(yl) - L - on), (yl, yr)

if __name__ == '__main__':
    import sys
    ham = Image.open(O + 'okcu_v11_ham.png')
    o, bb = ayir(ham); o = kirinti_at(o); bb = o.getbbox(); o.save(O + 'okcu_v11_uretim_tam.png')
    W = o.width
    ux, uy = bork_ucu(o, int(W * .44), int(W * .73)); ayak = bb[3]
    s = 335 / (ayak - uy)                                         # v10b: börk ucu 35, ayak altı 370
    k = o.resize((round(W * s), round(o.height * s)), Image.BOX)
    k.putalpha(k.getchannel('A').point(lambda v: 255 if v > 127 else 0))
    kb = k.getbbox(); k = k.crop(kb); k.save(O + 'okcu_v11_uretim_339.png')
    y2 = k.resize((round(k.width / 2), round(k.height / 2)), Image.BOX); y2.putalpha(y2.getchannel('A').point(lambda v: 255 if v > 127 else 0))
    y2.crop(y2.getbbox()).save(O + 'okcu_v11_uretim_170.png')
    print('ham kutu', bb, 'börk ucu', (ux, uy), 'börk-ayak', ayak - uy, 'ölçek', round(s, 5), '339 kutu', k.size)
    # v10b (temiz taslak) gölge yoluyla, ve baş katmanıyla
    t = Image.open(O + 'okcu_v11_hazir_339tuval.png').convert('RGBA')
    tu = bork_ucu(t, 110, 200)
    ot, _ = olc(t, tu[1], MERKEZ_X, tu[0])
    print('v10b temiz, börk ucu', tu, {q: round(v, 1) for q, v in ot.items()}, 'boy', t.getbbox()[3] - tu[1], 'kutu boyu', t.getbbox()[3] - t.getbbox()[1])
    ku = bork_ucu(k, round(k.width * .3), round(k.width * .75))
    mx = ku[0] + (MERKEZ_X - tu[0])
    ok, (yl, yr) = olc(k, ku[1], mx, ku[0])
    print('v11 üretim, börk ucu', ku, 'merkez', mx, {q: round(v, 1) for q, v in ok.items()}, 'boy', k.getbbox()[3] - ku[1], 'kutu boyu', k.height, 'en', k.width)
