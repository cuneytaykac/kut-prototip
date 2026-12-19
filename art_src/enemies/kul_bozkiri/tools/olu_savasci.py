"""Kullanıcının örnek resmini yerelde ölü savaşçıya çevirir: zemin kaldırma, soğuk renkler, kül ten, sönük göz, boynuz silme.
Yeni parça çizilmez; miğferin boynuz altındaki kenarı kendi renkleriyle kapatılır. Yalnız Pillow."""
from PIL import Image, ImageDraw, ImageFilter
from kes import K
from kormos_parca import lum, indir
KL = K + 'kormos/'; ORNEK = KL + 'ornek/kullanici_ornek_piksel_savasci.webp'
DELIK = [(400, 560), (520, 830), (365, 820), (395, 470), (340, 640), (630, 510), (628, 490)]   # figürün içinde kalan zemin
def zemin(im):
    w, h = im.size; p = im.load()
    def yakin(x, y):
        c = p[x, y]; e = 15 if y < 880 else 17
        z = abs(c[0] - 57) + abs(c[1] - 71) + abs(c[2] - 80) < e * 2
        g = 885 < y < 950 and c[2] - c[0] > 8 and max(c) < 72 and min(c) > 26           # yerdeki gölge
        return z or g
    dis = bytearray(w * h); q = [(x, y) for x in range(w) for y in (0, h - 1)] + [(x, y) for y in range(h) for x in (0, w - 1)]
    q += [t for t in DELIK if yakin(*t)]
    while q:
        x, y = q.pop()
        if not (0 <= x < w and 0 <= y < h) or dis[y * w + x] or not yakin(x, y): continue
        dis[y * w + x] = 1; q += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    gor = bytearray(dis)
    for b in range(w * h):                          # kopuk küçük artıklar
        if gor[b]: continue
        r = [b]; gor[b] = 1; k = 0
        while k < len(r):
            i = r[k]; k += 1; x = i % w
            for j in ((i - 1) if x else -1, (i + 1) if x < w - 1 else -1, i - w, i + w):
                if 0 <= j < w * h and not gor[j]: gor[j] = 1; r.append(j)
        if len(r) < 6000:
            for i in r: dis[i] = 1
    o = im.convert('RGBA'); o.putalpha(Image.frombytes('L', (w, h), bytes(0 if d else 255 for d in dis))); return o
TEN = [[(472, 254), (541, 250), (541, 300), (530, 352), (485, 352), (470, 300)], [(262, 408), (300, 406), (326, 414), (326, 470), (300, 474), (262, 462)], [(624, 570), (660, 572), (676, 606), (690, 606), (690, 630), (650, 630), (624, 606)]]
def boya(o):
    o = o.copy(); p = o.load(); m = Image.new('L', o.size); d = ImageDraw.Draw(m)
    for k in TEN: d.polygon(k, fill=255)
    T = m.load()
    for y in range(o.height):
        for x in range(o.width):
            R, G, B, a = p[x, y]
            if not a: continue
            L = lum((R, G, B)); s = R - B
            if T[x, y] and L > 46 and max(R, G, B) - min(R, G, B) < 46:     # kül ten: koyu, kuru, kontrastı sert
                v = 36 + (L - 46) * .86; n = (v * .97, v, v * 1.0)
            elif s > 5: v = L * .90; n = (v * .94, v, v * 1.10)              # deri, ahşap, kürk: kara demir ve soğuk gri
            elif B - R > 8: v = L * .95; n = (v * .95, v, v * 1.07)          # kumaşın petrol mavisi griye
            else: v = L * 1.04; n = (v * .96, v, v * 1.05)
            p[x, y] = tuple(int(max(0, min(255, q))) for q in n) + (a,)
    for k in ((478, 258, 490, 267), (511, 257, 528, 267)):                   # göz akı: donuk gri
        for y in range(k[1], k[3]):
            for x in range(k[0], k[2]):
                c = p[x, y]
                if lum(c) > 60: p[x, y] = (70, 76, 80, 255)
    return o
BOYNUZ = [[(436, 150), (460, 150), (461, 192), (469, 199), (474, 199), (474, 212), (469, 226), (461, 228), (436, 228)],
          [(552, 148), (582, 148), (582, 217), (564, 219), (557, 225), (546, 225), (536, 217), (534, 206), (536, 195), (543, 193), (553, 191)]]
KUBBE = [(475, 194), (468, 201), (463, 211), (460, 222), (459, 236), (568, 236), (567, 224), (564, 213), (559, 203), (552, 194), (540, 186)]
def boynuz_sil(o):
    """Boynuz silinir; altında kalan küçük miğfer yüzü, yanındaki demirin kendi tonlarıyla kapatılır."""
    o = o.copy(); p = o.load(); w, h = o.size
    def maske(k): m = Image.new('L', (w, h)); ImageDraw.Draw(m).polygon(k, fill=255); return m
    ic = maske(KUBBE); I = ic.load(); C = ic.filter(ImageFilter.MinFilter(5)).load(); G = ic.filter(ImageFilter.MinFilter(13)).load()
    for k in BOYNUZ:
        B = maske(k).load()
        for y in range(146, 230):
            for x in range(430, 584):
                if not B[x, y]: continue
                X, Y = x // 2 * 2, y // 2 * 2
                if not I[X, Y]: p[x, y] = (0, 0, 0, 0)
                elif not C[X, Y]: p[x, y] = (11, 12, 16, 255)
                elif not G[X, Y]: p[x, y] = (44, 46, 51, 255)
                else: p[x, y] = (57, 59, 65, 255) if X < 546 else (50, 52, 58, 255)
    return o
def hazir():
    ham = zemin(Image.open(ORNEK).convert('RGB')); return ham, boya(ham), boynuz_sil(boya(ham))
if __name__ == '__main__':
    import sys
    h, b, s = hazir(); S = Image.new('RGB', (2500, 1000), (205, 210, 211))
    for i, o in enumerate((h, b, s)): q = o.crop((140, 70, 790, 950)); S.paste(q, (20 + i * 660, 40), q)
    S.save(sys.argv[1] + '/de.png')
    S = Image.new('RGB', (1800, 900), (205, 210, 211))
    for i, o in enumerate((b, s)): q = o.crop((420, 130, 600, 360)).resize((720, 920), 0); S.paste(q, (20 + i * 800, 0), q)
    S.save(sys.argv[1] + '/de2.png')
