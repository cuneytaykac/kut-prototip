"""Demirci videolarının karelerini oyun boyuna sadık indirir: arka plan ve Kor'un ışık halesi silinir, renkler yalnız ortak palete oturur.

Figürün tamamı videodandır; koyultma, doku, kontur ekleme, duruştan parça yok. İki hareket aynı ölçekte (2,4) ve aynı paletle çıkar.
Çıktı: demirci_run_video_kare/NN.png, demirci_idle_video_kare/NN.png (tuval 320x330, ayak (158,320)), klip.json
Çalıştır (anim klasöründe):  python tools/demirci_video_kare.py
"""
import json, math, os
from collections import deque
from multiprocessing import Pool
from PIL import Image, ImageFilter
S = 2.4; W, H = 320, 330; X0, Y0 = 480 - 160 * S, 850 - 320 * S; RENK = 96
KLIP = {"run": ("demirci_run_v2_frames", list(range(42, 97))), "gecis": ("demirci_run_v2_frames", [5, 6]), "idle": ("demirci_idle_v1_frames", list(range(30, 64)))}
_A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
_r = [(184, 123), (184, 122), (184, 122), (184, 122), (184, 126), (184, 127), (184, 129), (184, 128), (186, 122), (187, 122), (187, 122), (187, 122), (185, 126), (185, 128), (184, 128), (184, 127), (184, 123)]
_g = {5: (181.5, 122), 6: (183, 127)}                  # durmadan koşuya kalkış
KOR = {"run": {**{k: (X0 + x * S, Y0 + y * S) for k, (x, y) in _g.items()}, **{k: (X0 + 185.5 * S, Y0 + 124.5 * S) for k in range(59, 97)}, **{42 + i: (X0 + x * S, Y0 + y * S) for i, (x, y) in enumerate(_r)}}, "idl": dict(enumerate(json.load(open(f"{_A}/demirci_idle_v1_iz.json"))["kor"]))}   # Kor'un videodaki yaklaşık yeri
N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))
def gri(c): return max(c) - min(c) < 22 and 330 < sum(c) < 560
def indir(a):
    src, k = a; im = Image.open(f"{src}/{k:03d}.png").convert("RGB"); w, h = im.size; p = im.load()
    kx, ky = KOR[src.split("demirci_")[1][:3]][k]
    for yc in (34, 16):                                 # yaklaşık yerin çevresindeki en parlak noktaların ortası
        kor = [(x, y) for y in range(int(ky) - yc, int(ky) + yc) for x in range(int(kx) - yc, int(kx) + yc) if p[x, y][0] > 240 and p[x, y][1] > 150 and p[x, y][0] - p[x, y][2] > 60]
        if kor: kx, ky = sum(x for x, _ in kor) / len(kor), sum(y for _, y in kor) / len(kor)
    # hale: Kor'un çevresinde arka plana bağlı, açık ve mavisi yüksek turuncumsu gri
    acik = lambda x, y: gri(p[x, y]) or (14 < math.hypot(x - kx, y - ky) < (44 if "run" in src else 75) and p[x, y][2] > 88 and sum(p[x, y]) > 335)
    m = bytearray(w * h); d = deque([(x, y) for x in range(w) for y in (0, h - 1)] + [(x, y) for y in range(h) for x in (0, w - 1)])
    while d:
        x, y = d.popleft()
        if not (0 <= x < w and 0 <= y < h) or m[y * w + x] or not acik(x, y): continue
        m[y * w + x] = 255; d += [(x + a, y + b) for a, b in N4]
    gor = bytearray(w * h)                              # kol ve bacak arasında kapalı kalan arka plan: yeterince büyük, düz gri alan
    for y0 in range(h):
        for x0 in range(w):
            if m[y0 * w + x0] or gor[y0 * w + x0] or not gri(p[x0, y0]): continue
            g = [(x0, y0)]; gor[y0 * w + x0] = 1
            for x, y in g:
                for a, b in N4:
                    n = (y + b) * w + x + a
                    if not m[n] and not gor[n] and gri(p[x + a, y + b]): gor[n] = 1; g.append((x + a, y + b))
            if len(g) > 60 and sum(sum(p[n]) for n in g) / len(g) > 400:
                for x, y in g: m[y * w + x] = 255
    z = Image.frombytes("L", (w, h), bytes(m)).filter(ImageFilter.MedianFilter(3)).load(); o = Image.new("RGBA", (W, H)); q = o.load()
    for y in range(H):
        for x in range(W):
            v = []; n = 0
            for j in range(int(Y0 + y * S), math.ceil(Y0 + (y + 1) * S)):
                for e in range(int(X0 + x * S), math.ceil(X0 + (x + 1) * S)):
                    if 0 <= e < w and 0 <= j < h:
                        n += 1
                        if not z[e, j]: v.append(p[e, j])
            if not n or len(v) < .5 * n: continue
            dk = [c for c in v if sum(c) < 130]; u = dk if len(dk) >= .5 * len(v) else [c for c in v if sum(c) >= 130] or v
            q[x, y] = tuple(sorted(c[t] for c in u)[len(u) // 2] for t in range(3)) + (255,)
    gor = set()                                         # gövdeden kopuk leke (hareket izi, toz)
    for y in range(H):
        for x in range(W):
            if q[x, y][3] and (x, y) not in gor:
                g = [(x, y)]; gor.add((x, y))
                for a, b in g:
                    for e in (-1, 0, 1):
                        for f in (-1, 0, 1):
                            t = (a + e, b + f)
                            if t not in gor and 0 <= t[0] < W and 0 <= t[1] < H and q[t][3]: gor.add(t); g.append(t)
                if len(g) < 300:
                    for t in g: q[t] = (0, 0, 0, 0)
    gx, gy = (kx - X0) / S, (ky - Y0) / S                # Kor'un dışına taşan pembe hale: boşluktan içeri doğru silinir
    yak = lambda n: math.hypot(n[0] - gx, n[1] - gy) < 13
    while True:
        sil = [(x, y) for y in range(int(gy) - 13, int(gy) + 14) for x in range(int(gx) - 13, int(gx) + 14) if q[x, y][3] and yak((x, y)) and q[x, y][0] > 165 and q[x, y][2] > 95 and any(not q[x + a, y + b][3] for a, b in N4)]
        if not sil: break
        for n in sil: q[n] = (0, 0, 0, 0)
    return o, (gx, gy)
if __name__ == "__main__":
    A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); is_ = [(t, k) for t, (_, K) in KLIP.items() for k in K]
    with Pool(8) as po: R = po.map(indir, [(os.path.join(A, KLIP[t][0]), k) for t, k in is_])
    ESKI = [r for n, r in zip(is_, R) if n[0] == "run" and n[1] < 59 or n[0] == "idle" and 37 <= n[1] < 60]      # palet beğenilen karelerden: renkler değişmez
    px = [c for o, _ in ESKI for c in o.get_flattened_data() if c[3]]; st = Image.new("RGB", (1000, -(-len(px) // 1000))); st.putdata([c[:3] for c in px])
    kucuk = [c for c in px if c[0] > 235 and c[1] > 90 or (c[0] > 150 and c[1] < 70)]            # Kor ve kuşak az yer kaplar, paletten düşmesin
    s2 = Image.new("RGB", (1000, st.height + 60)); s2.paste(st, (0, 0)); s2.paste(Image.new("RGB", (1000, 60), (40, 30, 28)), (0, st.height)); s2.putdata([c[:3] for c in px] + [kucuk[i % len(kucuk)][:3] for i in range(s2.width * s2.height - len(px))])
    pal = s2.quantize(RENK, method=Image.MEDIANCUT, kmeans=4); son = {}
    korda = lambda n, c, g: math.hypot(n[0] - g[0], n[1] - g[1]) < 9 and c[3] and c[0] > 130 and c[0] > 1.5 * c[2] and c[0] - c[2] > 80    # Kor'un kendi 12 tonu, yine videodan
    kp = [o.getpixel((x, y))[:3] for o, g in ESKI for y in range(int(g[1]) - 9, int(g[1]) + 10) for x in range(int(g[0]) - 9, int(g[0]) + 10) if math.hypot(x - g[0], y - g[1]) < 6.5 and o.getpixel((x, y))[3] and o.getpixel((x, y))[0] > 130]
    kim = Image.new("RGB", (len(kp), 1)); kim.putdata(kp); kpal = kim.quantize(12, method=Image.MEDIANCUT, kmeans=4)
    for (t, k), (o, kor) in zip(is_, R):
        os.makedirs(f"{A}/demirci_{t}_video_kare", exist_ok=True); q = o.convert("RGB").quantize(palette=pal, dither=Image.Dither.NONE).convert("RGBA"); q.putalpha(o.getchannel("A")); kq = o.convert("RGB").quantize(palette=kpal, dither=Image.Dither.NONE).convert("RGB"); [q.putpixel((x, y), kq.getpixel((x, y)) + (255,)) for y in range(int(kor[1]) - 9, int(kor[1]) + 10) for x in range(int(kor[0]) - 9, int(kor[0]) + 10) if o.getpixel((x, y))[3] and (math.hypot(x - kor[0], y - kor[1]) < 5 and o.getpixel((x, y))[0] > 130 or korda((x, y), o.getpixel((x, y)), kor) and o.getpixel((x, y))[0] > 190)]; q = Image.composite(q, Image.new("RGBA", q.size), q.getchannel("A"))
        son.setdefault(t, []).append({"video": k, "kor": [round(v, 1) for v in kor], "kutu": o.getbbox()}); q.save(f"{A}/demirci_{t}_video_kare/{len(son[t]) - 1:02d}.png")
    for t, v in son.items(): json.dump(v, open(f"{A}/demirci_{t}_video_kare/klip.json", "w")); print(t, *v, sep="\n ")
