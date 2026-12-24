# python maske_kurali.py <çıktı.png> : Körmös maskeleri kuralla çıkar mı?
# Kuşak: yalnız renk. Peştamal: renk + yer (kuşağın altı, koyu). Miğfer, omuzluk, balta, boya: elle çizilen ilk maskeyi kareden kareye izler (yama eşleme, yalnız kaydırma).
import sys, time
from PIL import Image, ImageDraw
import sahne as G, karakter as C
SAY = {"idle": ("idle", 4, 3, (-202, -344)), "walk": ("walk", 6, 4, (-187, -344)), "settle": ("settle", 4, 2, (-202, -344)), "attack": ("attack", 4, 4, (-314, -509)), "hurt": ("hurt", 4, 1, (-202, -344))}
# yürüyüş için tek ek maske: yalnız balta (walk 0)
C.MASKE[("walk", 0)] = dict(demir=[[(33, 50), (22, 60), (7, 61), (7, 65), (18, 67), (10, 77), (1, 74), (3, 82), (13, 90), (30, 93), (45, 85), (33, 80), (31, 71), (41, 71), (41, 65), (31, 62)]], boya=[], bez=[])
def kare(h, i): d, s, t, k = SAY[h]; return G.kare(f"assets/character/kormos/{d}.png", s, t, i, k, False)
def hazir(f):
    im = f[0]; g = im.convert("RGB").convert("L"); b = Image.new("L", im.size, 128); b.paste(g, (0, 0), im.getchannel("A")); k = b.resize((im.width // 2, im.height // 2), Image.BOX); return k, (f[1][0] / 2, f[1][1] / 2)
def yama(k, kok, kutu):   # kutu: köke göre, yarım boy
    x0, y0, x1, y1 = kutu; o = []
    for y in range(y0, y1):
        for x in range(x0, x1): X, Y = round(kok[0] + x), round(kok[1] + y); o.append(k.getpixel((X, Y)) if 0 <= X < k.width and 0 <= Y < k.height else 128)
    return o
def izle(k, kok, kutu, sablon, m, ara=7):
    en = None; W = kutu[2] - kutu[0]; ix = [i for i in range(0, len(m), 2) if m[i]]
    P = {}; w, h = k.size; px = k.load(); ox, oy = kok[0] + kutu[0], kok[1] + kutu[1]
    for dy in range(-ara, ara + 1):
        for dx in range(-ara, ara + 1):
            t = 0
            for i in ix:
                X, Y = round(ox + i % W + dx), round(oy + i // W + dy); t += abs((px[X, Y] if 0 <= X < w and 0 <= Y < h else 128) - sablon[i])
                if en and t > en[0]: break
            else:
                if en is None or t < en[0]: en = (t, dx, dy)
    return en[0] / len(ix), en[1], en[2]
def dene(h, ilk, n):
    f0 = kare(*ilk); im, kok = f0; bx = im.getbbox(); M = C.MASKE[ilk]; k0, kk0 = hazir(f0); par = []
    for ad, L in (("demir", M["demir"]), ("boya", M["boya"])):
        for q in L:
            P = [((x + bx[0] - kok[0]) / 2, (y + bx[1] - kok[1]) / 2) for x, y in q]; xs, ys = [p[0] for p in P], [p[1] for p in P]; pay = 0 if ad == "demir" else 4
            ku = (int(min(xs)) - pay, int(min(ys)) - pay, int(max(xs)) + 1 + pay, int(max(ys)) + 1 + pay); m = Image.new("L", (ku[2] - ku[0], ku[3] - ku[1])); ImageDraw.Draw(m).polygon([(x - ku[0], y - ku[1]) for x, y in P], fill=255); m = [1] * (m.width * m.height) if pay else list(m.get_flattened_data())
            par.append([ad, P, ku, yama(k0, kk0, ku), m])
    o = []
    for i in range(n):
        f = kare(h, i)
        if f[0].getbbox() is None: continue
        k, kk = hazir(f); S = []; R = []
        for p in par:
            hata, dx, dy = izle(k, kk, p[2], p[3], p[4]); p[1] = [(x + dx, y + dy) for x, y in p[1]]; p[2] = (p[2][0] + dx, p[2][1] + dy, p[2][2] + dx, p[2][3] + dy); S.append((p[0], [(x * 2 + f[1][0], y * 2 + f[1][1]) for x, y in p[1]])); R.append(round(hata))
            p[3] = [round(a * .5 + b * .5) for a, b in zip(p[3], yama(k, kk, p[2]))]
        o.append((h, i, f, S, R))
    return o
M0 = C.MASKE[("idle", 0)]["demir"]; BALTA = min(range(len(M0)), key=lambda j: min(x for x, _ in M0[j]))   # en soldaki demir parça balta
def boya(f, S):
    im, kok = f; bx = im.getbbox(); px = im.load(); mavi = C.yumusak(im, lambda p: 128 + (p[2] - p[1]) * 9, 2.4); cl = C.yumusak(im, C.lum, 2.6); w, h = im.size
    ku = [(n % w, n // w) for n, (m, c) in enumerate(zip(mavi, cl)) if m > 212 and c < 84 and px[n % w, n // w][3] > 200]; bez = []
    if ku:
        ys = sorted(y for _, y in ku); a = ys[len(ys) * 9 // 10]; xs = sorted(x for x, _ in ku); ox = xs[len(xs) // 2]; bez = [[(ox - 12, a - 6), (ox + 13, a - 6), (ox + 13, a + 40), (ox - 12, a + 40)]]
    C.MASKE["gecici"] = dict(demir=[[(x - bx[0], y - bx[1]) for x, y in q] for a, q in S if a == "demir"], boya=[[(x - bx[0], y - bx[1]) for x, y in q] for a, q in S if a == "boya"], bez=[[(x - bx[0], y - bx[1]) for x, y in q] for q in bez]); return C.dusman(f, maske="gecici")[0]
if __name__ == "__main__":
    z = time.time(); s = Image.new("RGB", (1920, 1080), (224, 208, 150)); d = ImageDraw.Draw(s); x = y = 0
    for h, ilk, n in (("idle", ("idle", 0), 12), ("settle", ("idle", 0), 8), ("walk", ("idle", 0), 24), ("attack", ("attack", 5), 16)):
        if h == "attack": T = dene("attack", ilk, 16)
        else: T = dene(h, ilk, n)
        if h in ("walk", "settle"):
            B = dene(h, ("walk", 0), n); print("  balta, tek ek maskeyle:", [max(b[4]) for b in B])
            T = [(a[0], a[1], a[2], a[3][:0] + [q for j, q in enumerate(a[3]) if j != BALTA] + b[3], b[4]) for a, b in zip(T, B)]
        print(h, len(T), "kare; en kötü yama hatası (0-255):", [max(r[4]) for r in T], round(time.time() - z), "sn", flush=True)
        for r in T[::2 if h != "attack" else 1]:
            q = boya(r[2], r[3]); q = q.crop(q.getbbox()); 
            if x + q.width > 1915: x = 0; y += 178
            if y + 170 > 1080: break
            s.paste(q, (x, y), q); d.text((x + 2, y + 2), f"{h} {r[1]}  {max(r[4])}", fill=(0, 0, 0)); x += q.width + 6
    s.save(sys.argv[1])
