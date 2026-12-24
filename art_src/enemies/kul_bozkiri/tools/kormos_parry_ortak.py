"""Körmös'ün parry tepkisi: ortak araçlar (tuval, kaynak kareler, tek parça bükme, v6 başını oturtma). Onaylı dosyalara yazmaz.
Tuval 800x640; vuruşun tuvali (640x640) x+40 kaymayla oturur. Kök (KX, YER) = (382, 617): duruşta gövde ortası, zemin."""
import math, os
from PIL import Image, ImageDraw, ImageFilter
import kormos_yurume_kare as K
AN = 'kormos/anim/'; PT = AN + 'parry_tepki/'; ARA = PT + 'ara/'
W, H = 800, 640; SOL = 40; KX, YER = 342 + SOL, 617
KOY = (14, 16, 20, 255); GOLGE = (70, 76, 82, 255)
BAS = Image.open('kormos/kormos_v6_bas.png').convert('RGBA')          # 539x411; duruşta (76+SOL, 246) kaymayla oturur
BX, BY = 76 + SOL, 246
def ac(f): return Image.open(f).convert('RGBA')
def tuval(im, x=0, y=0): o = Image.new('RGBA', (W, H)); o.paste(im, (x, y)); return o
def yum(a, b, v): t = max(0., min(1., (v - a) / (b - a))); return t * t * (3 - 2 * t)
def vurus(i): return tuval(ac(f'{AN}vurus_kare/{i:02d}.png'), SOL, 0)
def durus(): return tuval(ac('kormos/kormos_v6_birlesik.png'), BX, BY)
def yuru(n): return tuval(ac(f'{AN}yurume_kare_v4/{n:03d}.png'), KX - 224, YER - 383)
def video(n):
    """Ham video karesinin onaylı yöntemle inmiş hâli (videonun kendi başıyla). Yeni kareler yalnız kendi klasörümüze yazılır."""
    f = f'{AN}vurus_kare_bassiz/{n:03d}.png'
    if not os.path.exists(f):
        f = f'{ARA}video_{n:03d}.png'
        if not os.path.exists(f):
            import kormos_vurus_kare as V
            os.makedirs(ARA, exist_ok=True); V.D = ARA + 'video_'; V.kare(n)
    if n == 41: f = kusak41()
    return tuval(ac(f), 0, 0) if n == 41 else tuval(ac(f), SOL + 1, 1)
def kusak41():
    """41. karenin kuşağı onaylı lacivert olur (kormos_kusak.py'nin yöntemi, kendi klasörümüzde)."""
    f = ARA + 'kusak_041.png'
    if os.path.exists(f): return f
    import kormos_kusak as KU
    os.makedirs(ARA + 'vurus_kare', exist_ok=True); o = Image.new('RGBA', (640, 640)); o.paste(ac(AN + 'vurus_kare_bassiz/041.png'), (1, 1)); o.save(ARA + 'vurus_kare/05.png'); KU.YE = ARA
    M = KU.maske(('vurus_kare', '05', 41))[0].load(); R = KU.rampa()[0]; p = o.load()
    for y in range(640):
        for x in range(640):
            if M[x, y] and p[x, y][3] and sum(p[x, y][:3]) <= 3 * KU.ACIK: p[x, y] = KU.renk(R, sum(p[x, y][:3]) / 3 * 1.36)
    tuval(o, SOL, 0).save(f); return f
# ---- bükme: figür tek parça; omurga boyunca açı yavaş büyür, taban yerinde kalır
def ornekle(im, ters, kat=3, adim=10):
    """ters(x, y) -> kaynaktaki yer. 3 kat örnekleme, saydamlık eşikli, renkler kaynağın paletine döner."""
    M = []
    dug = {}
    def t(x, y):
        if (x, y) not in dug: dug[x, y] = ters(x, y)
        return dug[x, y]
    for y in range(0, H, adim):
        for x in range(0, W, adim):
            x1, y1 = x + adim, y + adim
            q = t(x, y) + t(x, y1) + t(x1, y1) + t(x1, y)
            M.append(((x * kat, y * kat, x1 * kat, y1 * kat), q))
    b = im.convert('RGBa').transform((W * kat, H * kat), Image.MESH, M, Image.NEAREST).resize((W, H), Image.BOX).convert('RGBA')
    b.putalpha(b.getchannel('A').point(lambda v: 255 if v > 127 else 0))
    r = b.filter(ImageFilter.UnsharpMask(.8, 60, 2)); r.putalpha(b.getchannel('A')); p = r.load()
    for y in range(H):
        for x in range(W):
            if not p[x, y][3]: p[x, y] = (0, 0, 0, 0)
    kontur(r); return r
def kontur(r):
    """Onaylı karelerdeki kesintisiz koyu dış çizgi: eğilince açık renk kalan kenar pikseli koyulur (kormos_vurus_kare.py ile aynı kural)."""
    p = r.load(); s = [(x, y) for y in range(1, r.height - 1) for x in range(1, r.width - 1) if p[x, y][3] and sum(p[x, y][:3]) > 150 and not (p[x + 1, y][3] and p[x - 1, y][3] and p[x, y + 1][3] and p[x, y - 1][3])]
    for q in s: p[q] = KOY
def buk(im, aci, x0=KX, a=30, b=230, dx=0, dy=0, y0=YER):
    """aci derece, + geriye (sağa). a..b yükseklikleri arasında açılır; b'nin üstü katı döner. dx, dy: üst gövdenin ek kayması."""
    N = 640; E = [(0., 0.)]; T = [math.radians(aci) * yum(a, b, h) for h in range(N + 1)]
    for h in range(N): E.append((E[-1][0] + math.sin(T[h]), E[-1][1] + math.cos(T[h])))
    def c(h):
        if h <= 0: return 0., h, 0.
        k = min(int(h), N - 1); f = h - k; return E[k][0] + f * math.sin(T[k]), E[k][1] + f * math.cos(T[k]), T[k]
    def ters(X, Y):
        px, ph = X - x0, y0 - Y; h, u = ph, px
        for _ in range(24):
            s = yum(a, b, h); ox, oh, t = c(h); vx, vh = px - ox - dx * s, ph - oh + dy * s
            h += .7 * (vx * math.sin(t) + vh * math.cos(t)); h = max(-40., min(N - 1., h)); u = vx * math.cos(t) - vh * math.sin(t)
        return x0 + u, y0 - h
    return ornekle(im, ters)
def cevir(im, aci, merkez, kay=(0, 0)):
    """Katı dönme. aci + geriye (saat yönü)."""
    b = im.convert('RGBa').resize((im.width * 3, im.height * 3), 0).rotate(-aci, Image.BICUBIC, center=(merkez[0] * 3, merkez[1] * 3), translate=(kay[0] * 3, kay[1] * 3)).resize(im.size, Image.BOX).convert('RGBA')
    b.putalpha(b.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return b
# ---- baş: her karede v6'nın aynı başı. Eldeki başın yeri silinir, boşluk dışarıdan dolar, v6 başı boynun çevresinde döndürülüp konur
BOYUN = (252, 122)                                  # v6 tuvalinde çene altı; dönme merkezi
def bas_resmi(ex, ey, aci=0):
    b = BAS if not aci else cevir(BAS, aci, BOYUN)
    if aci:                                         # dönünce yumuşayan dış çizgi yeniden koyu
        p = b.load()
        for x, y in [(x, y) for y in range(1, 200) for x in range(150, 350) if p[x, y][3] and sum(p[x, y][:3]) > 150 and not (p[x - 1, y][3] and p[x + 1, y][3] and p[x, y - 1][3])]: p[x, y] = KOY
    return tuval(b, BX + ex, BY + ey)
def bas_koy(o, eski, yeni, onde=(), genis=7, golge=False):
    """eski: silinecek başın kayması. yeni: (ex, ey, açı). onde: başın önünden geçen kolların çokgenleri."""
    o = o.copy(); on = Image.new('L', (W, H)); d = ImageDraw.Draw(on)
    for q in onde: d.polygon(q, fill=255)
    e = bas_resmi(*eski).getchannel('A').filter(ImageFilter.MaxFilter(genis)); y = bas_resmi(*yeni); a = y.getchannel('A')
    kut = e.getbbox(); ep, yp, op, p = e.load(), a.load(), on.load(), o.load()
    bos = {(i, j) for i in range(kut[0], kut[2]) for j in range(kut[1], kut[3]) if ep[i, j] and not yp[i, j] and not op[i, j] and p[i, j][3]}
    ic = {(i, j) for i in range(kut[0] - 20, kut[2] + 20) for j in range(kut[1] - 20, kut[3] + 20) if yp[i, j] and not op[i, j]}; kal = set(bos)
    while kal:
        ad = []
        for i, j in kal:
            c = [p[i + k, j + l] for k in (-1, 0, 1) for l in (-1, 0, 1) if (i + k, j + l) not in kal and (i + k, j + l) not in ic]
            if not c: continue
            s = sorted((q for q in c if q[3]), key=sum); ad.append(((i, j), (0, 0, 0, 0) if len(s) * 2 <= len(c) else s[len(s) // 2]))
        if not ad:
            for q in kal: p[q] = GOLGE               # başla kol arasında sıkışan yer: boyun gölgesi
            break
        for q, c in ad: p[q] = c; kal.discard(q)
    if golge:                                        # çene altı: çapraz dolgu izi yerine düz boyun gölgesi (onaylı vuruşun 6-11. karesindeki gibi)
        cx, cy = BX + yeni[0], BY + yeni[1]; kop = {q: p[q] for q in bos}
        for i, j in bos:
            if not kop[i, j][3]: continue
            if i - cx < 250 and j - cy < 112: continue    # sol omuz ten kalır
            if sum(kop[i, j][:3]) > 135: p[i, j] = GOLGE
            else:
                k = sorted((kop[q] for q in ((i + m, j + n) for m in range(-4, 5) for n in range(-4, 5)) if q in kop and kop[q][3] and sum(kop[q][:3]) <= 135), key=sum); p[i, j] = k[len(k) // 2]
    a = Image.composite(Image.new('L', (W, H)), a, on); y.putalpha(a); o.alpha_composite(y); p = o.load()
    for i, j in bos:
        if p[i, j][3] and sum(p[i, j][:3]) > 150 and any(not p[i + k, j + l][3] for k, l in ((1, 0), (-1, 0), (0, -1))): p[i, j] = KOY
    for g in K.parcalar(bytearray(1 if t[3] else 0 for t in o.get_flattened_data()), W, H)[1:]:
        for q in g: p[q % W, q // W] = (0, 0, 0, 0)
    return o
VB = [(4, -2), (10, -4), (16, -4), (20, -6), (28, -8), (32, -8), (-78, 84), (-78, 84), (-78, 84), (-78, 84), (-74, 80), (-54, 60), (-30, 28), (-8, 4)]   # vurus.json bas_kayma
def _c(q, dx=SOL + 1, dy=1): return [(x + dx, y + dy) for x, y in q]
KOL = {3: [_c([(290, 334), (331, 336), (336, 347), (341, 350), (352, 351), (359, 357), (366, 353), (373, 352), (384, 355), (400, 356), (400, 385), (290, 385)])],
       4: [_c([(330, 260), (405, 260), (405, 365), (378, 365), (374, 345), (371, 318), (370, 297), (358, 295), (349, 303), (345, 306), (330, 300)])],
       41: [[(320, 230), (402, 230), (402, 283), (386, 285), (378, 292), (366, 300), (358, 310), (357, 352), (320, 352)], [(409, 280), (405, 300), (406, 325), (410, 350), (412, 370), (480, 370), (480, 280)]]}
def basli(k, aci=0, ex=0, ey=0):
    """k: vuruş karesi ya da 41 (video). Baş, eski yerine göre (ex, ey) kayar ve aci kadar döner (+ geriye)."""
    if k == 41: return bas_koy(video(41), (2, -2), (2 + ex, -2 + ey, aci), KOL[41], 9)
    b = VB[k]; return bas_koy(vurus(k), b, (b[0] + ex, b[1] + ey, aci), KOL.get(k, ()), 3)
YB = {57: (-40, 4), 58: (-40, 6), 59: (-40, 8), 60: (-42, 10), 61: (-42, 10), 72: (-42, 10)}
def yurubas(n, aci=0, ex=0, ey=0):
    b = (YB[n][0] + 266 - 224, YB[n][1] + 371 - 383); return bas_koy(yuru(n), b, (b[0] + ex, b[1] + ey, aci), (), 3)
# ---- çökük duruş: eller, balta ve ayaklar yerinde; omuz ve sırt iner, kalkar, geriye gider
def cok(im, dx, dy):
    """Vuruşun 9-11. karesi: omuz hizasında tam (dx, dy), ellerde ve dizde sıfır. dy + aşağı."""
    def ters(X, Y):
        s = 1 - yum(425, 560, Y); s *= yum(235, 300, X) if Y > 470 else 1
        return X - dx * s, Y - dy * s
    return ornekle(im, ters)
def buk_nokta(x, y, aci, x0=KX, a=30, b=230, y0=YER):
    """buk() bir noktayı nereye götürür (ölçü için)."""
    E_, F_ = 0., 0.; h = y0 - y
    for k in range(int(h)): t = math.radians(aci) * yum(a, b, k); E_ += math.sin(t); F_ += math.cos(t)
    t = math.radians(aci) * yum(a, b, h); u = x - x0; return x0 + E_ + u * math.cos(t), y0 - F_ + u * math.sin(t)
