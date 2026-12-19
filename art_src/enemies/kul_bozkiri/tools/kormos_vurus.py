"""Balta vuruşu hazırlığı (yerel, kredisiz): duruş/geçiş kareleri, video başlangıç kareleri, KABA anahtar duruşlar.
Kaba duruşlar yalnız hareketi anlatır; oyuna girmez, videoya verilmez. Kullanım: python tools/kormos_vurus.py gecis | bas | kaba"""
import json, math, os, sys
from multiprocessing import Pool
from PIL import Image, ImageDraw
import kormos_yurume as Yu
import kormos_yuz as Z
from kormos_yurume_kare import parcalar as Z_parca
AN = 'kormos/anim/'; GEC = [2, 74, 76, 78, 80, 82, 84, 86, 88]; GD = AN + 'gecis_kare/'
N = 640; OX, OY = 345 - 270, 616 - 371          # tuval: 640 kaynak px kare; gövde ortası x=345, zemin y=616
oku = lambda k: Image.open(f'kormos/kormos_v6_{k}.png').convert('RGBA')
def gecis():
    """Yürüyüşün sonundaki duruşa geçiş kareleri (74–88) ve 2. kare: keskin hâl + v6 başı."""
    os.makedirs(GD, exist_ok=True)
    with Pool(6) as po: po.map(Z.keskin, GEC); R = dict(po.map(Z.kayit, GEC[1:]))
    R[2] = (0, 44, -10, 0); J = {}
    for n in GEC:
        o = Z.bas_koy(Image.open(f'{AN}yurume_kare_keskin/{n:03d}.png').convert('RGBA'), *R[n][1:3]); o.save(f'{GD}{n:03d}.png'); J[n] = R[n]; print(n, R[n], o.getbbox())
    json.dump(J, open(AN + 'gecis_bas_yeri.json', 'w'))
def yuz_belirgin(im):
    """Yalnız video girdisi için: kafatasını andıran parlak göz halkası, yanak oyuğu ve ağız çizgisi ten tonuna çekilir; bıyık ve göz gölgesi kalır."""
    o = im.copy(); p = o.load(); m = Image.new('L', o.size); ImageDraw.Draw(m).polygon([(250, 86), (269, 86), (271, 112), (263, 115), (261, 117), (250, 117), (249, 112), (244, 100), (244, 96), (250, 96)], fill=255); mp = m.load(); biy = [(246, 99), (258, 99), (265, 106), (266, 115), (261, 115), (258, 108), (248, 109), (246, 115), (243, 115), (243, 104)]
    b = Image.new('L', o.size); ImageDraw.Draw(b).polygon(biy, fill=255); bp = b.load()
    for y in range(84, 122):
        for x in range(240, 274):
            if not p[x, y][3]: continue
            r, g, c, _ = p[x, y]; s = (r + g + c) // 3
            if bp[x, y]: p[x, y] = p[x, y] if s < 60 else (30, 33, 38, 255)
            elif mp[x, y]:
                if 252 <= x <= 264 and y <= 91: continue                                  # göz: siperin altında gölge
                v = 118 + (s - 118) * .35 if s > 45 or y < 98 else 96; p[x, y] = (round(v * .97), round(v), round(v), 255)
    return o
def kare(f, ad):
    """1280x1280 düz yeşil, 2 kat (en yakın piksel); figür v6 hizasında."""
    s = Image.new('RGB', (N, N), Yu.YESIL); s.paste(f, (OX, OY), f); s.resize((N * 2, N * 2), 0).save(AN + ad); return ad
def bas():
    v = oku('birlesik'); print(kare(yuz_belirgin(v), 'kormos_vurus_bas.png'), kare(v, 'kormos_vurus_bas_a.png'), kare(Image.open(GD + '002.png'), 'kormos_vurus_bas_b.png'))
# --- kaba duruşlar
def dondur(im, p0, p1, ac):
    c, s = math.cos(ac), math.sin(ac); x, y = p1[0] + OX, p1[1] + OY
    return im.transform((N, N), Image.AFFINE, (c, s, p0[0] - c * x - s * y, -s, c, p0[1] + s * x - c * y), Image.NEAREST)
TEN, TENK, KON, SAR = (150, 157, 157, 255), (112, 119, 122, 255), (14, 16, 20, 255), (34, 37, 42, 255)
KALCA = (270, 205); DIP, GOB = (368, 231), (140, 118)         # sapın ucu, balta başının göbeği (v6)
def kol(o, om, el, yon):
    d = ImageDraw.Draw(o); t = lambda p: (p[0] + OX, p[1] + OY); m = math.dist(om, el); L = max(52, m / 2 * 1.06); u = math.atan2(el[1] - om[1], el[0] - om[0]); a = math.acos(min(1, m / 2 / L)) * yon
    k = (om[0] + m / 2 / max(math.cos(a), .01) * math.cos(u + a), om[1] + m / 2 / max(math.cos(a), .01) * math.sin(u + a)); w0 = lambda q, z: (q[0] + (z[0] - q[0]) * .35, q[1] + (z[1] - q[1]) * .35)
    def cub(p, q, r0, r1, f, kn=3):
        for e, c in ((kn, KON), (0, f)):
            for i in range(41):
                z = i / 40; x, y, r = p[0] + (q[0] - p[0]) * z + OX, p[1] + (q[1] - p[1]) * z + OY, r0 + (r1 - r0) * z + e; d.ellipse((x - r, y - r, x + r, y + r), fill=c)
    cub(om, k, 21, 17, TEN); cub(k, el, 17, 11, TENK); cub(w0(k, el), w0(el, k), 15, 13, SAR)
def poz(egim, dip, yon, ac_bacak=None, eller=(26, 72), omuz_kalk=0, ters=False):
    """egim: gövdenin eğimi (° öne +); dip: sapın ucu; yon: sapın yönü (dip→baş)."""
    e = -math.radians(egim); R = lambda p: (KALCA[0] + (p[0] - KALCA[0]) * math.cos(e) - (p[1] - KALCA[1]) * math.sin(e), KALCA[1] + (p[0] - KALCA[0]) * math.sin(e) + (p[1] - KALCA[1]) * math.cos(e))
    g = lambda im: dondur(im, KALCA, KALCA, e); o = Image.new('RGBA', (N, N)); beden, giyim, bas_, silah, elim = (oku(k) for k in ('beden', 'giyim', 'bas', 'silah', 'eller'))
    if ac_bacak:
        b = Image.new('RGBA', Yu.TUV); b.alpha_composite(Yu.bacak('uzak', *ac_bacak[0])); b.alpha_composite(Yu.leyen); b.alpha_composite(Yu.bacak('yakin', *ac_bacak[1])); o.alpha_composite(b, (OX, OY))
    else:
        b = beden.copy(); ImageDraw.Draw(b).rectangle((0, 0, 539, 215), fill=(0, 0, 0, 0)); ImageDraw.Draw(b).polygon([(318, 200), (400, 200), (400, 255), (330, 255), (318, 232)], fill=(0, 0, 0, 0)); o.alpha_composite(b, (OX, OY)); o.alpha_composite(Yu.sargi, (OX, OY))
    o.alpha_composite(Yu.pest, (OX, OY)); gov = Yu.poli(beden, [(240, 100), (285, 88), (326, 100), (330, 150), (306, 158), (300, 190), (312, 224), (232, 224), (240, 190), (238, 152), (222, 146), (222, 114)])
    ust = Yu.poli(giyim, [(280, 80), (360, 80), (360, 145), (320, 145), (318, 226), (222, 226), (222, 188), (236, 186), (270, 150), (280, 120)])
    a0 = math.atan2(GOB[1] - DIP[1], GOB[0] - DIP[0]); a1 = math.atan2(yon[1], yon[0]); r = a1 - a0; nokta = lambda t: (dip[0] + t * math.cos(a1), dip[1] + t * math.sin(a1)); E1, E2 = nokta(eller[0]), nokta(eller[1])
    bal = dondur(silah, DIP, dip, r); om1, om2 = R((322, 128 - omuz_kalk)), R((236, 134 - omuz_kalk)); arka = omuz_kalk > 0
    el = lambda kut, mr, p: dondur(Yu.poli(elim, kut), mr, p, r); h1 = el([(320, 205), (370, 205), (370, 250), (320, 250)], (343, 219), E1); h2 = el([(160, 115), (205, 115), (205, 172), (160, 172)], (183, 139), E2)
    if arka: o.alpha_composite(bal); kol(o, om2, E2, 1); kol(o, om1, E1, -1); o.alpha_composite(h1); o.alpha_composite(h2); o.alpha_composite(g(gov)); o.alpha_composite(g(ust)); o.alpha_composite(g(bas_))
    else: o.alpha_composite(g(gov)); kol(o, om1, E1, -1); o.alpha_composite(g(ust)); o.alpha_composite(g(bas_)); o.alpha_composite(bal); kol(o, om2, E2, -1); o.alpha_composite(h1); o.alpha_composite(h2)
    p = o.load()
    for s in Z_parca(bytearray(1 if q[3] else 0 for q in o.get_flattened_data()), N, N)[1:]:
        for n in s: p[n % N, n // N] = (0, 0, 0, 0)
    return o
def bosta():
    o = Image.new('RGBA', (N, N)); o.alpha_composite(oku('birlesik'), (OX, OY)); return o
B_ = lambda ux, yx: (((240, 232), (ux, 345), 0), ((298, 232), (yx, 350), 0))
POZ = {'bas': bosta, 'ust': lambda: poz(-9, (240, 42), (.84, -.54), omuz_kalk=12), 'isabet': lambda: poz(15, (262, 196), (-.985, -.17), B_(196, 338)), 'sapli': lambda: poz(27, (222, 196), (-.80, .60), B_(190, 338)), 'sok': lambda: poz(12, (282, 218), (-.96, .28), B_(200, 338), eller=(26, 120))}
def kaba():
    s = Image.new('RGB', (N * 5, N), (200, 210, 208))
    for i, (k, f) in enumerate(POZ.items()): r = f(); r.save(f'{AN}kormos_vurus_kaba_{i + 1}_{k}.png'); b = r.getbbox(); print(k, b, 'erişim', 345 - b[0]); s.paste(r, (i * N, 0), r); ImageDraw.Draw(s).line((i * N, 616, i * N + N, 616), fill=(60, 64, 70)); ImageDraw.Draw(s).rectangle((i * N, 0, i * N + N - 1, N - 1), outline=(120, 120, 120)); ImageDraw.Draw(s).line((i * N + 25, 560, i * N + 25, 616), fill=(200, 40, 40), width=3)
    if len(sys.argv) > 2: s.save(sys.argv[2])
if __name__ == '__main__': {'gecis': gecis, 'bas': bas, 'kaba': kaba}[sys.argv[1]]()
