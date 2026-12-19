"""Kullanıcının ürettirdiği resimdeki boşta figürünü zeminden ayırır. Renk ve biçim değişmez. Yalnız Pillow."""
from PIL import Image
from kes import K
KAYNAK = K + 'kormos/ornek/kullanici_uretimi_bosta_saldiri.webp'
def bosta():
    im = Image.open(KAYNAK).convert('RGB').crop((150, 120, 665, 705)); w, h = im.size; p = im.load()
    def yakin(x, y):
        c = p[x, y]; z = p[4, min(y, 520)]
        if sum(abs(a - b) for a, b in zip(c, z)) < 26: return True
        return y > 545 and 26 < min(c) and max(c) < 70 and c[2] - c[0] > 12        # yerdeki gölge
    dis = bytearray(w * h); q = [(x, y) for x in range(w) for y in (0, h - 1)] + [(x, y) for y in range(h) for x in (0, w - 1)]
    def akit(q):
        while q:
            x, y = q.pop()
            if not (0 <= x < w and 0 <= y < h) or dis[y * w + x] or not yakin(x, y): continue
            dis[y * w + x] = 1; q += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    akit(q); akit([(85, 345), (82, 350), (88, 338)])
    gor = bytearray(dis)
    for b in range(w * h):                              # içeride kalan, tek parça düz zemin delikleri ve kopuk lekeler
        if gor[b]: continue
        t = yakin(b % w, b // w); r = [b]; gor[b] = 1; k = 0
        while k < len(r):
            i = r[k]; k += 1; x = i % w
            for j in ((i - 1) if x else -1, (i + 1) if x < w - 1 else -1, i - w, i + w):
                if 0 <= j < w * h and not gor[j] and yakin(j % w, j // w) == t: gor[j] = 1; r.append(j)
        if t and len(r) > 120 and not (135 < b % w < 190 and 195 < b // w < 265):   # göğüs kumaşı zemin renginde, kalır
            z = p[4, min(b // w, 520)]
            fark = sum(sum(abs(a - c) for a, c in zip(p[i % w, i // w], z)) for i in r) / len(r)
            if fark < 12:
                for i in r: dis[i] = 1
    gor = bytearray(dis)
    for b in range(w * h):
        if gor[b]: continue
        r = [b]; gor[b] = 1; k = 0
        while k < len(r):
            i = r[k]; k += 1; x = i % w
            for j in ((i - 1) if x else -1, (i + 1) if x < w - 1 else -1, i - w, i + w):
                if 0 <= j < w * h and not gor[j]: gor[j] = 1; r.append(j)
        if len(r) < 3000:
            for i in r: dis[i] = 1
    o = im.convert('RGBA'); o.putalpha(Image.frombytes('L', (w, h), bytes(0 if d else 255 for d in dis))); return o
if __name__ == '__main__':
    import sys
    o = bosta(); print(o.getbbox()); s = Image.new('RGB', o.size, (220, 90, 200)); s.paste(o, (0, 0), o); s.resize((o.width * 2, o.height * 2), 0).save(sys.argv[1] + '/kk.png')
