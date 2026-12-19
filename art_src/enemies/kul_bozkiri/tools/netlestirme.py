"""tasarim_netlestirme.png: v2'nin ayrıntıları aynen, üç gri tonda. Yalnız renk ve ışık; Pillow, üretim yok."""
import math
from concurrent.futures import ProcessPoolExecutor
from statistics import median
from PIL import Image, ImageDraw
from kes import K
from duzeltme import hazir, duzelt, lum, yer, font, koy, ZEMIN, KOYU, YAZI

def v1_grisi(im):
    """v1 domuzunun kabuğundaki orta tonların rengi (kanal / parlaklık)."""
    c = [p[:3] for p in im.get_flattened_data() if p[3] and 100 < lum(p) < 190 and 0 <= p[0] - p[2] < 45]
    return tuple(median(q[i] / lum(q) for q in c) for i in range(3))

def ton(ad, ham, t, isik=1):
    im = duzelt(ad, ham); p = im.load(); o = ham.load(); k = 294 / 1001
    if ad == 'domuz_v2':   # toynakların yanındaki zemin gölgesi kırıntıları
        a = im.getchannel('A').load()
        for x in range(im.width):
            y = im.height - 32
            while y < im.height:
                if a[x, y]:
                    b = y
                    while b < im.height and a[x, b]: b += 1
                    if b - y <= 5 and (y == 0 or not a[x, y - 1]):
                        for j in range(y, b): p[x, j] = (0, 0, 0, 0)
                    y = b
                y += 1
    gx, gy = yer(ad, 1039, 585) if ad == 'kormos_v2' else (-999, -999)
    for y in range(im.height):
        for x in range(im.width):
            R, G, B, al = p[x, y]
            if not al: continue
            aci = math.atan2(y - gy, x - gx); u = math.hypot(x - gx, y - gy) / k
            kenar = 1 + .16 * math.sin(3 * aci + 1) + .11 * math.sin(7 * aci + 2)
            if u < 62:   # ışık: düzgün halka yerine kırık kenarlı koyu oyuk, dibinde sönük nokta
                v = u / kenar
                if isik == 2:   # v2'deki boyda ama mat ve soluk
                    n = (172, 186, 189) if u < 24 else (140, 153, 157) if u < 40 else (107, 117, 122) if u < 54 else (74, 80, 86)
                    p[x, y] = n + (al,)
                elif v < 23 and isik == 0: p[x, y] = (33, 35, 41, al)   # ışıksız: ışık ayrı katman
                elif v < 12: p[x, y] = (150, 170, 175, al)
                elif v < 23: p[x, y] = (84, 97, 103, al)
                elif v < 52: p[x, y] = (33, 35, 41, al)
                else:
                    L = 96; p[x, y] = tuple(int(L * m) for m in t) + (al,)
                continue
            L = lum((R, G, B))
            if R - B > 4 or L < 58 or u < 62: continue   # kemik ve kara demir üç tonda da aynı
            g = min(1, (L - 58) / 30)                     # koyudan açığa yumuşak geçiş
            p[x, y] = tuple(int(min(255, L * (1 + (m - 1) * g))) for m in t) + (al,)
    return im

def oyun(s, ims, x, u, en):
    """Aynı figürler oyundaki boyda, açık ve koyu zeminde."""
    d = ImageDraw.Draw(s)
    for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((92, 99, 105), (40, 42, 48)))):
        t = u + j * 270; d.rectangle((x, t, x + en, t + 210), fill=gok); d.rectangle((x, t + 210, x + en, t + 236), fill=yr)
        for ox, im in ims:
            q = im.convert('RGBa').resize((im.width // 2, im.height // 2), Image.BOX).convert('RGBA')
            q.putalpha(im.getchannel('A').resize(q.size, Image.BOX).point(lambda z: 255 if z > 127 else 0)); koy(s, q, x + ox, t + 210)

if __name__ == '__main__':
    with ProcessPoolExecutor(5) as e: cir, kor, dom, v1k, v1d = e.map(hazir, ('cirak_v2', 'kormos_v2', 'domuz_v2', 'kormos_v1', 'domuz_v1'))
    v = v1_grisi(v1d); A = (.985, 1, 1.03)
    T = [('v2, olduğu gibi', None, 'ayrıntılar beğenildi, mavi olmayacak'), ('A · Kül grisi', A, 'soğuk, çimento gibi'),
         ('B · Biraz sıcak gri', (1.025, 1, .965), 'eski taş gibi'), ("C · v1'in grisi", v, 'ilk resmin kül rengi, pembeye yakın')]
    kat2 = lambda im: im.resize((im.width * 2, im.height * 2), 0)
    en, kenar = 720, 40; W = kenar * 2 + en * 4; soluk = (90, 94, 100)
    s = Image.new('RGB', (W, 3080), (238, 240, 240)); d = ImageDraw.Draw(s)
    d.text((kenar, 20), 'Körmös ve Kül Domuzu: heybetli, savaşçı, külden', font=font(52, True), fill=YAZI)
    d.text((kenar, 90), '19 Aralık 2026 · kredisiz · temel ikinci resim (v2) · yalnız renk ve ışık değişti · çırak ölçü için', font=font(27), fill=soluk)
    d.text((kenar, 138), '1. Hangi gri?', font=font(40, True), fill=YAZI)
    t1, t2 = 960, 1570
    for a, b in ((t1, 670), (t2, 570)):
        d.rectangle((0, a - b, W, a), fill=ZEMIN); d.rectangle((0, a, W, a + 26), fill=KOYU)
    for i, (bas, t, alt) in enumerate(T):
        x = kenar + i * en
        K2, D2 = (kor, dom) if t is None else (ton('kormos_v2', kor, t), ton('domuz_v2', dom, t))
        d.text((x, 200), bas, font=font(36, True), fill=YAZI); d.text((x, 245), alt, font=font(25), fill=soluk)
        koy(s, kat2(cir), x, t1); koy(s, kat2(K2), x + 250, t1); koy(s, kat2(D2), x + 20, t2)
        oyun(s, ((50, cir), (200, K2), (430, D2)), x, 1690, en - 30)
        if i == 1: gA, dA = K2, D2
    d.text((kenar, 1622), 'Aynıları oyundaki boyda, açık ve koyu zeminde', font=font(36, True), fill=YAZI)
    y = 2240; d.text((kenar, y), '2. Göğüs ışığı ne kadar?', font=font(40, True), fill=YAZI)
    gB = ton('kormos_v2', kor, A, 2)
    for i, (bas, alt, im) in enumerate((('1 · Küçük ve sönük', 'kırık oyuğun dibinde; saldırıda turkuaz parlar', gA), ('2 · Büyük ama mat', 'v2 boyunda, parlamaz; uzaktan seçilir', gB))):
        x = kenar + i * 1080
        d.text((x, y + 60), bas, font=font(36, True), fill=YAZI); d.text((x, y + 105), alt, font=font(25), fill=soluk)
        c = im.crop((0, 0, 191, 160)); d.rectangle((x, y + 150, x + 573, y + 630), fill=ZEMIN); b = c.resize((573, 480), 0); s.paste(b, (x, y + 150), b)
        oyun(s, ((30, cir), (180, im)), x + 600, y + 150, 420)
    x = kenar + 2180; d.text((x, y + 60), 'Geçersiz yön (v1)', font=font(36, True), fill=(164, 42, 36)); d.text((x, y + 105), 'kambur ve ezik; kullanılmayacak', font=font(25), fill=soluk)
    d.rectangle((x, y + 150, x + 420, y + 450), fill=ZEMIN); koy(s, v1k, x + 120, y + 450); d.line((x, y + 150, x + 420, y + 450), fill=(164, 42, 36), width=6)
    s.crop((0, 0, W, y + 680)).save(K + 'tasarim_netlestirme.png')
    print('v1 grisi', v)
