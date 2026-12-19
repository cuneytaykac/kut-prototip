"""Körmös'ün üç parçasını ayrı katman olarak kaydeder ve önizleme sayfasını kurar.
Yalnız kesme, hizalama, ölçekleme, döndürme ve gri A renk düzeltmesi; yeniden çizim yok."""
import json, math
from PIL import Image, ImageDraw
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from kormos_parca import *
R, P = 2.5, 400                                   # 1024'lük ölçüden tam çözünürlüğe; soldaki silah payı
TUVAL = (2560 + 2 * P, 2560)
N = lambda x, y: (P + x * R, y * R)
UZAK_EL, YAKIN_EL = (297, 362), (705, 572)        # yumrukların ortası
def griA(c, x=0, y=0):
    """Parlaklık aynı, renk gri A; açık ve sıcak pikseller soluk kemik kalır."""
    L = lum(c); m = (1.0, .975, .91) if c[0] - c[2] > 18 and L > 120 else (.985, 1, 1.03)
    return tuple(int(min(255, L * q)) for q in m) + (c[3],)
def kaydir(o, dx=0, dy=0):
    h = Image.new('RGBA', TUVAL); h.paste(o, (P + int(dx * R), int(dy * R))); return h
def silah_yeri(w, olcek=.85, pay=60):
    a = math.degrees(math.atan2(YAKIN_EL[1] - UZAK_EL[1], YAKIN_EL[0] - UZAK_EL[0])); u = math.radians(a)
    return bindir(TUVAL, w, (872 * R, 858 * R), N(YAKIN_EL[0] + math.cos(u) * pay, YAKIN_EL[1] + math.sin(u) * pay), olcek, 43.1 - a)
def eller(g):
    """Sapın önüne gelen yumruklar: gövdenin kendi pikselleri, ayrı katman."""
    m = Image.new('L', TUVAL); d = ImageDraw.Draw(m)
    for k in ((240, 296, 346, 392), (650, 522, 756, 620)): d.rectangle((*N(k[0], k[1]), *N(k[2], k[3])), fill=255)
    o = Image.new('RGBA', TUVAL); o.paste(g, (0, 0), m); return o
KUBBE = [(606, 160), (652, 160), (656, 184), (720, 196), (755, 250), (770, 296), (768, 336), (652, 368), (604, 347), (580, 324), (568, 290), (568, 225), (580, 185)]
def omuz_demiri(z):
    """Resimde omuz demiri iki parça çıktı (bilezik + kubbe); yalnız kubbe kesilir."""
    m = Image.new('L', z.size); ImageDraw.Draw(m).polygon([(x * R, y * R) for x, y in KUBBE], fill=255)
    o = Image.new('RGBA', z.size); o.paste(z, (0, 0), m); return o
def agiz_ac(o, x, y, rx, ry):
    """Çizme ağzının koyu boşluğu kesilir; bacak çizmenin içine girer."""
    m = Image.new('L', o.size, 255); ImageDraw.Draw(m).ellipse((*[(x - rx) * R, (y - ry) * R], *[(x + rx) * R, (y + ry) * R]), fill=0)
    a = o.getchannel('A'); a.paste(0, (0, 0), m.point(lambda v: 255 - v)); o = o.copy(); o.putalpha(a); return o
def katmanlar():
    """Arkadan öne: (ad, tam çözünürlükte katman)."""
    g = kaydir(kes_yesil('govde_v1_ham.png')[0]); w = kes_yesil('silah_v1_ham.png')[0]; zs = kes_yesil('zirh_v1_ham.png')
    merkez = lambda o: ((o.getbbox()[0] + o.getbbox()[2]) / 2, (o.getbbox()[1] + o.getbbox()[3]) / 2)
    omuz = next(o for o in zs if merkez(o)[1] < 1250); sol = next(o for o in zs if merkez(o)[1] > 1250 and merkez(o)[0] < 1200); sag = next(o for o in zs if merkez(o)[1] > 1250 and merkez(o)[0] > 1200)
    return [('govde', g), ('cizme_uzak', bindir(TUVAL, agiz_ac(sol, 388, 574, 64, 17), (390 * R, 865 * R), N(400, 925), .66, 0)), ('cizme_yakin', bindir(TUVAL, agiz_ac(sag, 664, 598, 64, 20), (675 * R, 915 * R), N(676, 926), .68, 9)),
            ('silah', silah_yeri(w)), ('eller', eller(g)), ('omuz_demiri', bindir(TUVAL, omuz_demiri(omuz), (665 * R, 262 * R), N(650, 318), .80, 0))]
def ust(ks):
    o = Image.new('RGBA', ks[0].size)
    for k in ks: o.alpha_composite(k)
    return o
def kucuk(im):
    q = im.convert('RGBa').resize((im.width // 2, im.height // 2), Image.BOX).convert('RGBA')
    q.putalpha(im.getchannel('A').resize(q.size, Image.BOX).point(lambda z: 255 if z > 127 else 0)); return q

if __name__ == '__main__':
    ham = dict(katmanlar()); sira = list(ham); C = {a: indir(o, OLCEK, griA) for a, o in ham.items()}
    zirh = ust([C['cizme_uzak'], C['cizme_yakin'], C['omuz_demiri']])
    for ad, im in (('govde_v1', C['govde']), ('silah_v1', C['silah']), ('zirh_v1', zirh)): im.save(KL + ad + '.png')
    for a, im in C.items(): im.save(KL + 'katman/' + a + '.png')
    json.dump({'sira_arkadan_one': sira, 'tuval': C['govde'].size, 'gri': 'A', 'cizim_boyu_px': 312}, open(KL + 'katman/katman.json', 'w'), indent=1)
    cir = Image.open(K + '../../character/player_demirci/hedef_294.png').convert('RGBA'); cir = cir.crop(cir.getbbox())
    kes = lambda im: im.crop(im.getbbox())
    tam = kes(ust([C[a] for a in sira])); soyun = kes(C['govde'])
    W = 2300; s = Image.new('RGB', (W, 2010), (238, 240, 240)); d = ImageDraw.Draw(s); SOLUK = (90, 94, 100)
    d.text((40, 20), 'Körmös, C yolu: üç ayrı parça ve birleşik önizleme', font=font(48, True), fill=YAZI)
    d.text((40, 86), '19 Aralık 2026 · 3 resim, Seedream 5 Lite · parçalar yeniden çizilmedi; yalnız kesildi, hizalandı, gri A yapıldı', font=font(25), fill=SOLUK)
    for i, (ad, b) in enumerate((('govde_v1_ham.png', '1. Gövde, geldiği gibi'), ('silah_v1_ham.png', '2. Silah, geldiği gibi'), ('zirh_v1_ham.png', '3. Zırh, geldiği gibi'))):
        x = 40 + i * 750; s.paste(Image.open(KL + ad).convert('RGB').resize((720, 720), Image.BOX), (x, 180)); d.text((x, 138), b, font=font(28, True), fill=YAZI)
    d.text((40, 930), '4. Çırakla yan yana, çizim boyunun iki katı: zırhsız gövde ve birleşik hâl', font=font(34, True), fill=YAZI)
    T = 1640; d.rectangle((0, 985, W, T), fill=ZEMIN); d.rectangle((0, T, W, T + 20), fill=KOYU); x = 60
    for im in (cir, soyun, tam): q = im.resize((im.width * 2, im.height * 2), 0); koy(s, q, x, T); x += q.width + 110
    for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((92, 99, 105), (40, 42, 48)))):
        x0 = 40 + j * 1130; t = 1720; d.rectangle((x0, t, x0 + 1090, t + 220), fill=gok); d.rectangle((x0, t + 220, x0 + 1090, t + 245), fill=yr); x = x0 + 40
        for im in (cir, soyun, tam): q = kucuk(im); koy(s, q, x, t + 220); x += q.width + 60
        g = Image.new('RGBA', tam.size, (24, 25, 29, 255)); g.putalpha(tam.getchannel('A')); koy(s, kucuk(g), x, t + 220)
    d.text((40, 1675), '5. Oyundaki boy (çırak 147 px): açık ve koyu zemin, en sağda düz gölge', font=font(30, True), fill=YAZI)
    s.save(KL + 'kormos_birlesik_onizleme.png'); print({a: im.getbbox() for a, im in C.items()}, tam.size)
