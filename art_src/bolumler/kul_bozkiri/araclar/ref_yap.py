"""Referans resmi: gök, demir dağ, kuru bozkır.  python araclar/ref_yap.py  ->  deneme_ref.png (2560x1440), deneme_ref_kucuk.png (1280x720)
İşaretli parça ElevenLabs sandbox'ında aynen çalışır: oraya resim değil, bu çizim ve küçük dağ (dag_ref.webp) gider; piksel md5'i iki yerde aynı olmalı.
Hızlı kalmalı: sandbox saniyesine göre kredi yazar. Ölçü: 1 piksel = 1080p'de 5/3 piksel, ufuk 494, dağ x 768."""
import os, sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)))); DAG, CIK = 'dag_ref.webp', '../deneme_ref.png'
#>>>
import math, hashlib
from PIL import Image
W, H, U, D = 1280, 720, 494, 768
C = lambda s: [tuple(int(q[i:i + 2], 16) for i in (0, 2, 4)) for q in s.split()]
mix = lambda a, b, t: tuple(int(p + (q - p) * t + .5) for p, q in zip(a, b))
cl = lambda v, a, b: a if v < a else b if v > b else v
S = 7
def r():
    global S
    S = S * 16807 % 2147483647
    return S / 2147483647
T = [r() for _ in range(8192)]
def sat(sx, yv, s, o):
    A = [0.] * 395; w = 0; a = 1
    for k in range(o):
        f = 2 ** k; v = yv * f; j = int(v); v -= j; v *= v * (3 - 2 * v); h = s * 1013 + k * 577 + j * 1337; g = 4 / sx * f
        L = [T[(i * 1619 + h) & 4095] * (1 - v) + T[(i * 1619 + h + 1337) & 4095] * v for i in range(int(395 * g) + 3)]
        for i in range(395):
            q = i * g; b = int(q); q -= b; A[i] += a * (L[b] + (L[b + 1] - L[b]) * q * q * (3 - 2 * q))
        w += a; a *= .5
    A = [q / w for q in A]
    for i in range(75):
        t = (i + 1) / 75; A[320 + i] = .5 + ((A[320 + i] - .5) * (1 - t) + (A[i] - .5) * t) / math.hypot(1 - t, t)
    return A[75:]
def leke(x, y, s):
    i, j = int(x), int(y); u, v = x - i, y - j; u *= u * (3 - 2 * u); v *= v * (3 - 2 * v); h = i * 1619 + j * 1337 + s * 1013
    a, b, c, d = T[h & 4095], T[h + 1619 & 4095], T[h + 1337 & 4095], T[h + 2956 & 4095]
    return (a + (b - a) * u) * (1 - v) + (c + (d - c) * u) * v
# gök: ince basamaklı temiz geçiş, güneşin çevresinde yumuşak hale
dy = (-140, 0, 170, 320, 455, 570, 690, 800); dc = C('40566b 4f677a 6b828b 969a81 bda979 d8bc7f ebd293 f6e2a8'); TB = []
for i in range(92):
    y = -140 + 940 * i / 91; k = 0
    while k < 6 and y > dy[k + 1]: k += 1
    TB.append(bytes(mix(dc[k], dc[k + 1], cl((y - dy[k]) / (dy[k + 1] - dy[k]), 0, 1))))
TB += [TB[-1]] * 9; gx, gy = D + 3, U - 102
E1 = [15 * math.exp(-((x - gx) / 212) ** 2) for x in range(W)]; E2 = [4 * math.exp(-((x - gx) / 400) ** 2) for x in range(W)]
B = [[2 * math.sin(6.28319 * x / W + 1) * .5 - 1.5 + ((x + p) % 2 - .5) * .5 for x in range(W)] for p in (0, 1)]; R = []
for y in range(U + 6):
    a = y / U * 75 + 3; g, h = math.exp(-((y - gy) / 141) ** 2), math.exp(-((y - gy) / 230) ** 2)
    R.append(b''.join([TB[int(a + b + g * c + h * d)] for b, c, d in zip(B[y & 1], E1, E2)]))
# ova tabanı: kuru toprak ile ot dönüşümlü
PUS = C('e2cb90')[0]; OT = C('b18b47 bf994e caa559 ab9a74 b6a57e c0b089')
def pus(y): q = 1 - (y - U) / (H - U) / .62; return round(q ** 1.8 * 9) / 10 if q > 0 else 0
for y in range(U + 6, H):
    p = (y - U) / (H - U); q = pus(y); c = [bytes(mix(k, PUS, q)) for k in OT]; o = int(T[y // 2] * 3000)
    a = sat(40 + 150 * p, y / (9 + 46 * p), 3, 3); b = sat(26 + 120 * p, y / (7 + 34 * p), 17, 3); G = [v for v in T[o:o + 640] for _ in (0, 1)]; K = []
    for i in range(320):
        u, v = a[i] * 6 - 1.5, b[i] - .06
        for g in G[i * 4:i * 4 + 4]: K.append(c[cl(int(u + g * 1.1 - .55), 0, 2) + (3 if v + g * .12 > .575 else 0)])
    R.append(b''.join(K))
im = Image.frombytes('RGB', (W, H), b''.join(R)); P = im.load()
for j in range(-38, 39):
    for i in range(-38, 39):
        e = math.hypot(i, j)
        if e < 34: P[gx + i, gy + j] = (255, 246, 214) if e > 32 else (253, 240, 196)
        elif e < 38: P[gx + i, gy + j] = mix(P[gx + i, gy + j], (248, 230, 172), .5)
def tepe(L, m, kenar, s, taban):
    for x in range(W):
        h = taban + 4 * (leke(x / 1280 * 9 % 9, s, 1) - .5) * min(1, x / 90, (W - x) / 90)
        for c, g, b in L:
            q = ((x - c + 640) % W - 640) / g
            if abs(q) < 1: h += b * math.cos(q * 1.5708) ** 1.4
        y0 = math.ceil(U + 5 - h)
        for y in range(y0, U + 7): v = (y - y0) / max(4, h) + (leke(x / 17, y / 2.6 % 60, 6) - .5) * .5; P[x, y] = mix(m[2], kenar, .4) if y == y0 and h > 5 else m[cl(int(v * 3), 0, 2)]
tepe(((420, 250, 21), (1090, 220, 25)), C('b3aa80 c3b382 d3bf85'), C('f3e0a4')[0], 5, 5)
dag = Image.open(DAG).convert('RGBA'); im.paste(dag, (622, 361), dag)
tepe(((180, 220, 22), (610, 170, 7), (800, 190, 4), (960, 150, 10), (1220, 170, 15)), C('929479 a9a07a c1b07e'), C('ecd592')[0], 9, 4)
for y in range(U - 10, U + 7):
    for x in range(D - 270, D + 270):
        q = round(cl(1 - abs(y - U) / 10 + (leke(x / 40, y / 2.4, 4) - .5) * .7, 0, 1) * cl(1.6 - abs(x - D) / 170, 0, 1) * 4) / 4 * .55
        if q > 0: P[x, y] = mix(P[x, y], (224, 202, 144), q)
# silik toprak yol: iki teker izi, ortasında ot
YL = C('b39a6b bfa676 c9b182 9c8559')
def yol(y): z = 1 / ((y - U) / (H - U) * .92 + .055); return D - 34 + (-250 + 250 * math.sin(math.log(z) * 2.55 + 5.35) * math.sqrt(z)) / z, 62 / z + 1.2
for y in range(U + 6, H):
    m, g = yol(y); q = pus(y)
    for x in range(int(m - g * 1.2), int(m + g * 1.2) + 1):
        u = abs((x - m) / g + (leke(x / 9, y / 4, 31) - .5) * .34)
        if u < 1 and not (u < .2 and leke(x / 7, y / 5, 33) > .38): P[x, y] = mix(YL[3 if abs(u - .56) < .13 and y > U + 16 else cl(int(leke(x / 13, y / 4, 35) * 4 - .5), 0, 2)], PUS, q)
# kül birikintileri: alçak, kenarı dağılan
KL = C('a59b81 b4aa90 c4bb9f d9d0b2')
for X, p, w in ((88, .30, 44), (222, .43, 66), (292, .31, 45), (440, .12, 22), (586, .20, 24), (690, .22, 36), (764, .12, 30), (985, .11, 26), (916, .51, 44), (932, .74, 86), (1142, .30, 32), (1156, .47, 60), (1096, .09, 24), (118, .57, 30), (52, .14, 26), (424, .43, 34)):
    Y = int(U + p * (H - U)); q = pus(Y); K = [mix(c, PUS, q) for c in KL]
    for i in range(-w, w + 1):
        u = i / w; k = 1 - u * u; h = w * .17 * k * (.35 + 1.1 * leke((i + w) / (w * .33), X, 5)); alt = w * .15 * k * (.4 + leke((i + w) / (w * .2), X, 6))
        for j in range(-int(h + .5), int(alt) + 1):
            v = (j + h) / max(2, h + alt); e = max(abs(u), v)
            if e < .5 or leke((X + i + 99) / 2.6, (Y + j) / 1.7, 44) > (e - .5) * 1.8: P[(X + i) % W, Y + j] = K[3 if j < 1.1 - h and abs(u) < .7 else cl(int(2.6 - v * 2.2 - u * .4 + (leke((i + 200) / 9, j / 2.4 + 90, 8) - .5) * 1.5 + (T[(X + i) * 7 + (Y + j) * 131 & 4095] - .5) * 1.1), 0, 2)]
for X, p, w in ((300, .30, 7), (322, .33, 4), (985, .24, 6), (1120, .47, 10), (1143, .50, 5), (120, .56, 11), (560, .20, 4), (905, .62, 9), (700, .43, 5)):
    Y = int(U + p * (H - U)); q = pus(Y); K = [mix(c, PUS, q) for c in C('d6c79c 77766a 969382 85836f')]
    for i in range(-w, w + 1):
        h = w * .8 * math.sqrt(1 - (i / (w + .5)) ** 2) * (.8 + .4 * leke((i + 20) / 3, X, 3))
        for j in range(-int(h + .5), 2): P[X + i, Y + j] = K[0 if j < 1.3 - h else 1 if i > w * .25 else 2 if j < -h * .45 else 3]
# dik ot öbekleri, uzaktan yakına
TN = C('846a3a b88f42 d4a950 f0d384'); Q = im.copy().load(); y = U + 6.
while y < H + 10:
    p = (y - U) / (H - U); q = max(0, 1 - p / .62); q = round(q * q * 9) / 10; c = [mix(k, PUS, q) for k in TN]; by = 1.7 + 17 * p; x = r() * by
    while x < W:
        X, Y = int(x), int(y + (r() - .5) * (2.4 + by * .5)); a = Q[X, cl(Y, U + 6, H - 1)]; h = by * (.55 + .75 * r()); k = leke(X / 80, y / (6 + 40 * p), 3)
        if a[0] - a[2] >= 88 - 6 * q and k + r() * .5 > .47 + .17 * p:
            n = max(2, int(h * .8)); ac = r() < .25 + .5 * k
            for i in range(n):
                u = 2 * i / (n - 1) - 1; b = max(1, int(h * (1 - .45 * u * u) * (.6 + .5 * r()))); yy = Y - int(u * u * h * .22 + .3 * (i % 2)); uc = b - max(1, h * .22)
                for j in range(b):
                    e = j / h
                    if U + 6 <= yy - j < H: P[(X + int(u * h * .62 * (.42 + .75 * e) + e * e * h * .45 + 99.5) - 99) % W, yy - j] = c[0 if j < h * .24 and u * u < .5 else 3 if ac and j >= uc else 2 if e > .5 else 1]
        x += h * (.75 + .7 * r())
    y += 1.3 + 6.5 * p
b = im.resize((W * 2, H * 2), 0); b.save(CIK, compress_level=1); print(hashlib.md5(b.tobytes()).hexdigest())
#<<<
im.save('../deneme_ref_kucuk.png', optimize=True)
