"""Körmös'ün boynundaki beyaz kayma (24 Aralık 2026): yüz boyası yalnız yüze iner.
Neden: karakter_al.py yüzü 52x42'lik bir elipsle kemik rengine boyuyordu; elips çenenin altındaki boynu ve omzu da beyazlatıyor,
yeri 4 piksellik adımla arandığı için baştan ayrı kayıyordu. Burada elips başın kendi resmine bağlıdır: her karede aynı yüz, başın dışına taşmaz.
Kaynak: boyasız kareler (git e857604) ve parry_tepki/kare. Saydamlık, ölçü, kare sayısı değişmez; yalnız renk.
Depo kökünde: python -B art_src/enemies/kul_bozkiri/tools/kormos_boyun.py <çıktı klasörü> [klip ...]   (oyuna yazmaz; kopyalama ayrı adım)"""
import io, os, subprocess, sys
from PIL import Image, ImageChops, ImageDraw
CIKTI = os.path.abspath(sys.argv[1]) + '/'; KOK = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../../..') + '/'; OYUN = KOK + 'assets/character/kormos/'
sys.dont_write_bytecode = True; sys.path.insert(0, KOK + 'art_src/enemies/kul_bozkiri/tools'); os.chdir(KOK + 'art_src/enemies/kul_bozkiri')
from kormos_savunma_kanit import DUS, YUZ, rampa
import kormos_parry_taslak as T
import kormos_parry_ortak as O
KLIP = dict(idle=(4, 3), walk=(6, 4), settle=(4, 2), attack=(4, 4), hurt=(4, 1), parry_reel=(5, 6))
BAS = Image.open('kormos/kormos_v6_bas.png').convert('RGBA'); KB = BAS.getbbox(); bp = BAS.load()
P = [(x - KB[0], y - KB[1], bp[x, y][:3]) for y in range(KB[1], KB[3]) for x in range(KB[0], KB[2]) if bp[x, y][3] > 127]
ELIPS = Image.new('L', BAS.size); ImageDraw.Draw(ELIPS).ellipse((230, 87, 282, 129), fill=255); YUZU = ImageChops.multiply(ELIPS, BAS.getchannel('A')); yz = YUZU.load()
YP = {(x, y) for x, y, _ in P if yz[x + KB[0], y + KB[1]]}
SIRA = ['s0', 's1', 's2', 't0', 't1', 't2', 't3', 't4', 't5', 't6'] + [f'd{i}' for i in range(10)] + ['i0', 'i1', 'r0', 'r1', 'r2', 'r3']


def gri(ad):
    if ad != 'parry_reel': return Image.open(io.BytesIO(subprocess.run(['git', '-C', KOK, 'show', f'e857604:assets/character/kormos/{ad}.png'], capture_output=True, check=True).stdout)).convert('RGBA')
    o = Image.new('RGBA', (5 * 616, 6 * 528))
    for i, n in enumerate(SIRA):
        q = Image.open(f'kormos/anim/parry_tepki/kare/{n}.png').convert('RGBA').crop((68, 108, 684, 636)); q.paste((0, 0, 0, 0), (0, 509, 616, 528)); o.paste(q, (i % 5 * 616, i // 5 * 528))
    return o
def bul(g):
    """Başın v6'daki aynı resmi karede nerede (piksel piksel eşitlik); kolun örttüğü yer maskeye girmez"""
    p = g.load(); w, h = g.size; en = (1e9, 0, 0); b = g.getbbox(); orn = P[::23]
    for oy in range(max(0, b[1] - 5), min(h - 78, b[1] + 260)):
        for ox in range(b[0], min(w - 62, b[2])):
            e = 0
            for x, y, c in orn:
                q = p[ox + x, oy + y]; e += abs(q[0] - c[0]) + abs(q[1] - c[1]) + abs(q[2] - c[2]) if q[3] else 400
                if e >= en[0]: break
            else: en = (e, ox, oy)
    m = Image.new('L', g.size); q = m.load(); _, ox, oy = en; n = 0
    for x, y, c in P:
        if p[ox + x, oy + y][:3] == c: n += 1; q[ox + x, oy + y] = 255 if (x, y) in YP else 0
    assert n > 1200, f'baş bulunamadı: {en} {n}'
    return m, (ox, oy, n)
def reel_maske(n):
    """kormos_parry_taslak.py'nin tarifi, başın yerine yalnız yüzün maskesi konarak"""
    def basli(k, aci=0, ex=0, ey=0):
        b, onde = ((2, -2), O.KOL[41]) if k == 41 else (O.VB[k], O.KOL.get(k, ())); return koyu((b[0] + ex, b[1] + ey, aci), onde)
    def koyu(yeni, onde=()):
        b = Image.new('RGBA', BAS.size, (255, 255, 255, 0)); b.putalpha(YUZU); b = O.cevir(b, yeni[2], O.BOYUN) if yeni[2] else b
        o = O.tuval(b, O.BX + yeni[0], O.BY + yeni[1]); a = o.getchannel('A'); d = ImageDraw.Draw(a)
        for q in onde: d.polygon(q, fill=0)
        o.putalpha(a); return o
    def cokuk(dx, dy, aci, by=0, k=10): b = O.VB[k]; return koyu((b[0] + dx, b[1] + dy + by, aci))
    eski = T.basli, T.cokuk, T.vurus; T.basli, T.cokuk, T.vurus = basli, cokuk, lambda k: koyu((*O.VB[k], 0))
    try: o = next(q for s in T.SET.values() for q in s if q[0] == n)[2]()
    finally: T.basli, T.cokuk, T.vurus = eski
    return o.getchannel('A').point(lambda v: 255 if v > 127 else 0).crop((68, 108, 684, 636))


def yap(ad):
    a, b = KLIP[ad]; G = gri(ad); w, h = G.width // a, G.height // b; M = Image.new('L', G.size); s = []
    for i in range(a * b):
        k = (i % a * w, i // a * h, i % a * w + w, i // a * h + h); g = G.crop(k)
        if not g.getbbox(): continue
        if ad == 'parry_reel': m = reel_maske(SIRA[i])
        else: m, yer = bul(g); s.append(yer)
        M.paste(m, k[:2])
    y = Image.composite(rampa(G, YUZ), rampa(G, DUS), M); e = Image.open(OYUN + ad + '.png').convert('RGBA')
    assert y.size == e.size and ImageChops.difference(y.getchannel('A'), e.getchannel('A')).getbbox() is None, ad
    y.save(CIKTI + ad + '.png'); G.save(CIKTI + 'gri_' + ad + '.png'); M.save(CIKTI + 'maske_' + ad + '.png'); f = ImageChops.difference(y.convert('RGB'), e.convert('RGB')).convert('L').point(lambda v: 255 if v else 0)
    return f'{ad}: değişen piksel {f.histogram()[255]} / {e.getchannel("A").histogram()[255]} ' + (str(s) if s else '')


if __name__ == '__main__':
    os.makedirs(CIKTI, exist_ok=True)
    for r in map(yap, sys.argv[2:] or KLIP): print(r, flush=True)
