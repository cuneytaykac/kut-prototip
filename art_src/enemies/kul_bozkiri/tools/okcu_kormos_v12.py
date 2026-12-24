"""Okçu Körmös v12: v11 üretiminin (okcu_v11_uretim_339.png) son temizliği. Beden, oran, duruş değişmez.
- ense kapağının sağındaki açık şerit koyu keçeye, en dıştaki piksel çizgiye döner;
- göz çukurlarının çevresindeki açık halka koyulur (baltalınınki gibi boş, koyu çukur); uzak göz de koyu çukur olur;
- renkler 48'e iner ve baltalının soğuk gri oranını alır (baltalının paletine eşlemek peştamalın mavisini yuttu); tek başına kalan piksel komşularının rengini alır;
- göz ışığı ayrı katman (baltalının renkleri: 26bec4 öz, befffa parıltı, 105c64 hale %67).
Tuval ve kök Körmös v6 ile aynı: 539 x 411, zemin satırı 371 (ayak altı 370), duruş kökü x 266 = bel kuşağının ortası.
Kredisiz, yerel. Çıktı: okcu_v12_339.png (tuval), okcu_v12_170.png (tuval yarısı), okcu_v12_isik.png (ışık katmanı, tuval),
okcu_v12_339_kesik.png, okcu_v12_yanik.png (denetim için)."""
from PIL import Image
O = 'okcu_kormos/'
TUVAL, ZEMIN, KOK_X = (539, 411), 371, 266
BEL = (168, 184)                      # v11 339'da bel kuşağı satırları
CIZ = (12, 13, 17)
CEKIRDEK, PARILTI, HALE = (0x26, 0xbe, 0xc4, 255), (0xbe, 0xff, 0xfa, 255), (0x10, 0x5c, 0x64, 170)

def L(c): return (c[0] * 299 + c[1] * 587 + c[2] * 114) // 1000

def ense(im):
    p = im.load()
    for y in range(55, 70):
        xs = [x for x in range(148, 160) if p[x, y][3]]
        if not xs: continue
        sag = max(xs)
        for x in range(150, sag + 1):
            if L(p[x, y]) > 90: p[x, y] = (46, 49, 55, 255)       # kapağın keçe tonu (solundaki 60-67)
        if L(p[sag, y]) > 30: p[sag, y] = CIZ + (255,)

def gozler(im):
    """Yakın göz: x 106-116, y 59-68 içindeki kara çukur. Uzak göz: yüzün önünde x 100-101. Halka koyulur."""
    p = im.load()
    for y in range(58, 70):
        for x in range(99, 121):
            r, g, b, a = p[x, y]
            if not a: continue
            l = L((r, g, b))
            if l > 85:
                k = (48 + (l - 85) * 0.30) / l
                p[x, y] = (round(r * k * .95), round(g * k), round(b * k * 1.08), 255)
    for y in range(61, 66):
        for x in (100, 101): p[x, y] = (8, 9, 12, 255)
    yakin = [(x, y) for y in range(59, 69) for x in range(107, 118) if p[x, y][3] and L(p[x, y]) < 16]
    # yalnız (110,64)'e bağlı olanlar
    kume, yig, set_ = [], [(110, 64)], set(yakin)
    while yig:
        q = yig.pop()
        if q in set_ and q not in kume:
            kume.append(q); yig += [(q[0] + 1, q[1]), (q[0] - 1, q[1]), (q[0], q[1] + 1), (q[0], q[1] - 1)]
    uzak = [(x, y) for y in range(61, 66) for x in (100, 101)]
    return kume, uzak

def isik_katmani(boyut, kume, uzak):
    k = Image.new('RGBA', boyut); p = k.load()
    for grup in (kume, uzak):
        s = set(grup)
        for q in grup: p[q] = CEKIRDEK
        for (x, y) in grup:
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    n = (x + dx, y + dy)
                    if n not in s and p[n][3] == 0: p[n] = HALE
        cx = sum(q[0] for q in grup) / len(grup); cy = sum(q[1] for q in grup) / len(grup)
        oz = sorted(grup, key=lambda q: (q[0] - cx + .3) ** 2 + (q[1] - cy + .6) ** 2)[:max(1, len(grup) // 12)]
        for q in oz: p[q] = PARILTI
    return k

def soguk(c):
    """Baltalının gri tonlarının oranı: koyuda r x0,93, b x1,13; açıkta r x0,97, b x1,05 (aradakiler doğrusal). Rengin kendi mavisi korunur."""
    r, g, b = c; l = max(1, L(c)); t = min(1, l / 180)
    kr, kb = .93 + .04 * t, 1.13 - .08 * t
    return (min(255, round(r * kr)), min(255, round(g * 1.01)), min(255, round(b * kb)))

def esle(im, n=48):
    """Okçunun kendi renkleri 48'e iner (baltalının paletine eşlemek peştamalın mavisini yuttu), sonra baltalının soğuk tonu."""
    a = im.getchannel('A'); rgb = Image.new('RGB', im.size, (11, 13, 17)); rgb.paste(im.convert('RGB'), mask=a)
    q = rgb.quantize(n, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    pal = q.getpalette()[:n * 3]; q.putpalette([v for i in range(n) for v in soguk(tuple(pal[i * 3:i * 3 + 3]))])
    o = q.convert('RGB').convert('RGBA'); o.putalpha(a); return o

def kirpinti(im, korunan=()):
    """Dört komşusundan farklı, komşularından en az üçü aynı renkte olan tek piksel o rengi alır (çizgi bozulmaz)."""
    src = im.copy(); s = src.load(); p = im.load(); w, h = im.size; n = 0; kor = set(korunan)
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            c = s[x, y]
            if not c[3] or (x, y) in kor: continue
            kom = [s[x + 1, y], s[x - 1, y], s[x, y + 1], s[x, y - 1]]
            if any(k[3] == 0 for k in kom) or c in kom: continue
            for k in kom:
                if kom.count(k) >= 3 and abs(L(k) - L(c)) < 40: p[x, y] = k; n += 1; break
    return n

def kur():
    im = Image.open(O + 'okcu_v11_uretim_339.png').convert('RGBA')
    ense(im); kume, uzak = gozler(im)
    im = esle(im)
    n = kirpinti(im, kume + uzak)
    a = im.getchannel('A').load()
    sol = [min(x for x in range(im.width) if a[x, y]) for y in range(*BEL)]
    sag = []
    for y in range(*BEL):                                          # bel: 95'ten başlayan kesintisiz aralığın sağ ucu
        x = 100
        while a[x + 1, y]: x += 1
        sag.append(x)
    bel = (sorted(max(95, l) for l in sol)[len(sol) // 2] + sorted(sag)[len(sag) // 2]) / 2
    dx = round(KOK_X - bel); dy = ZEMIN - 1 - (im.getbbox()[3] - 1)
    t = Image.new('RGBA', TUVAL); t.alpha_composite(im, (dx, dy))
    isik = Image.new('RGBA', TUVAL); isik.alpha_composite(isik_katmani(im.size, kume, uzak), (dx, dy))
    return t, isik, dict(bel=bel, dx=dx, dy=dy, kirpinti=n, goz=len(kume))

def yarim(t):
    r = t.resize((t.width // 2 + t.width % 2, t.height // 2 + t.height % 2), Image.BOX)
    r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return r

if __name__ == '__main__':
    t, isik, bilgi = kur()
    t.save(O + 'okcu_v12_339.png'); isik.save(O + 'okcu_v12_isik.png'); yarim(t).save(O + 'okcu_v12_170.png')
    t.crop(t.getbbox()).save(O + 'okcu_v12_339_kesik.png')
    y = t.copy(); y.alpha_composite(isik); y.save(O + 'okcu_v12_yanik.png')
    from collections import Counter
    print(bilgi, 'kutu', t.getbbox(), 'renk', len(Counter(px for px in t.getdata() if px[3])))
