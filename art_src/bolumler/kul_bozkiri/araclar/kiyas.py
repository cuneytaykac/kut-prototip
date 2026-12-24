"""Koddaki arka plan ile üretilen resmi aynı odada yan yana koyar ve karakterlerin ne kadar seçildiğini ölçer.

python araclar/kiyas.py <resim.png ya da katman klasörü> <çıktı adı> ["sağdaki başlık"] [ufuk]
Ufuk: ekranda ufkun pikseli. 600 = oyundaki deneme odası (kendiliğinden), 684 = onaylı h2_bozkir sahnesi.
Çıktı: kiyas/<ad>.png (iki kare, altında yakından), kiyas/<ad>_denetim.png (480 piksel ve gri), kiyas/<ad>_olcum.txt

İki yanda da aynı: zemin, çırak, iki Körmös, uçan kül (onaylı h2_bozkir katmanları) ve kodun bulutu ile kül perdesi.
Yalnız gök, dağ ve ova değişir. Resmin ölçüsü: tamamı oyunda 2133x1200 piksel, ufku 824.
"""
import json, math, os, sys
from functools import lru_cache
from PIL import Image, ImageDraw, ImageFilter, ImageFont

BURA = os.path.dirname(os.path.abspath(__file__))
KOK = os.path.abspath(os.path.join(BURA, '../../../..'))
ON = os.path.join(KOK, 'design/ui/preview/kul_bozkiri')
KOD, DURAK, KARE = (os.path.join(ON, k) for k in ('oyun_katman', 'katmanlar_durak', 'araclar/kare'))
W, H, DAG_X = 1920, 1080, 1226                       # dağın ekrandaki yeri
UFUK = int(sys.argv[4]) if len(sys.argv) > 4 else 600   # data/scenery/steppe_look.tres: 150 birim
RW, RH, RUF, RDAG = 2133, 1200, 824, 1280            # üretilen resmin oyundaki ölçüsü
OL = json.load(open(os.path.join(KOD, 'olculer.json'), encoding='utf8'))
ac = lambda *p: Image.open(os.path.join(*p)).convert('RGBA')


def serit(t, ad, dosya=None, x=0):
    """Kodun dönen katmanını ufka oturtur."""
    o = OL[ad]; k = ac(KOD, dosya or o['dosya']); y = UFUK - o['ufuk_y']
    t.alpha_composite(k.crop((x, max(0, -y), x + W, k.height)), (0, max(0, y)))


def hava(t):
    for ad in ('bulut_ust', 'bulut_ufuk', 'kul_perdesi'): serit(t, ad)


def kod_arka():
    t = Image.new('RGBA', (W, H)); serit(t, 'gok')
    g = OL['gunes']; k = ac(KOD, g['dosya']); x, y = DAG_X + g['dag_merkezine_gore_x'] - g['merkez'][0], UFUK - g['ufuk_y']
    t.alpha_composite(k.crop((0, 0, min(k.width, W - x), k.height)), (x, max(0, y)), (0, max(0, -y))); hava(t)
    o = OL['dag']; yer = (DAG_X - o['merkez_x'], UFUK - o['ufuk_y'])
    for f in ('dosya', 'isik'): t.alpha_composite(ac(KOD, o[f]), yer)
    serit(t, 'tepeler'); serit(t, 'uzak_ova'); serit(t, 'orta_ova'); serit(t, 'orta_ova', OL['orta_ova']['ot'])
    return t


def resim_arka(yol):
    """Tek resim: gök resimden, bulut kodla, dağ ve ova yine resimden (bulut dağın arkasında kalsın)."""
    kay = (RDAG - DAG_X, RUF - UFUK)
    if os.path.isdir(yol):                            # katman_ayir.py'nin klasörü
        t = Image.new('RGBA', (W, H))
        for ad in ('gok', 'gunes', None, 'dag', 'yarik_isigi', 'uzak_ova'):
            if ad is None: hava(t); continue
            k = ac(yol, ad + '.png'); t.alpha_composite(k.crop((kay[0], kay[1], kay[0] + W, k.height)))
        return t
    k = ac(yol).resize((RW, RH), Image.LANCZOS).crop((kay[0], kay[1], kay[0] + W, RH))
    t = Image.new('RGBA', (W, H)); t.paste(k.crop((0, k.height - 1, W, k.height)).resize((W, H))); t.paste(k); return t


# ---- ölçüm (CIELAB açıklığı, 0-100); bes_bolge_renk/araclar/diz.py ile aynı yöntem, üçte bir boyda
@lru_cache(None)
def lab(c):
    r, g, b = [(v / 255 / 12.92 if v / 255 <= .04045 else ((v / 255 + .055) / 1.055) ** 2.4) for v in c]
    f = lambda t: t ** (1 / 3) if t > .008856 else 7.787 * t + 16 / 116
    x, y, z = f((.4124 * r + .3576 * g + .1805 * b) / .95047), f(.2126 * r + .7152 * g + .0722 * b), f((.0193 * r + .1192 * g + .9505 * b) / 1.08883)
    return 116 * y - 16, 500 * (x - y), 200 * (y - z)


def kareler():
    j = json.load(open(os.path.join(KARE, 'kareler.json'), encoding='utf8')); c = j['idle']
    a = ac(KARE, 'cirak_idle.png').crop((0, 0, c['w'], c['h'])); k = ac(KARE, 'kormos_idle.png').crop((4 * 172, 0, 5 * 172, 184))
    return [('çırak', a, c['ox'], c['oy']), ('Körmös', k, 93.5, 172)]


def olc(arka, zemin, xler):
    A = arka.convert('RGB').resize((W // 3, H // 3), Image.BOX).load(); sonuc = {}
    for ad, im, ox, oy in kareler():
        s = im.resize((im.width // 3, im.height // 3), Image.BOX); w, h = s.size; P = s.load()
        m = Image.new('L', (w + 16, h + 16)); m.paste(s.getchannel('A').point(lambda v: 255 if v > 127 else 0), (8, 8)); M = m.load(); G = m.filter(ImageFilter.MaxFilter(13)).load()
        fig = [lab(P[x, y][:3])[0] for y in range(h) for x in range(w) if M[x + 8, y + 8]]; L = sum(fig) / len(fig); R = []
        for fx in xler:
            X, Y = round((fx - ox) / 3) - 8, round((zemin - oy) / 3) - 8; ar = []; kn = []
            for y in range(h + 8):
                for x in range(w + 16):
                    if G[x, y] and not M[x, y]: ar.append(lab(A[X + x, Y + y])[0])
                    elif M[x, y]:
                        for dx, dy in ((1, 0), (-1, 0), (0, -1)):
                            if not M[x + dx, y + dy]:
                                i, j = (x - dx - 8, y - dy - 8) if M[x - dx, y - dy] else (x - 8, y - 8)
                                p, q = lab(P[i, j][:3]), lab(A[X + x + 2 * dx, Y + y + 2 * dy]); kn.append(math.dist(p, q) > 15)
            R.append((sum(ar) / len(ar), 100 * sum(kn) / len(kn), fx))
        farklar = [abs(L - r[0]) for r in R]; en = min(range(len(R)), key=lambda i: farklar[i])
        sonuc[ad] = (L, sum(r[0] for r in R) / len(R), sum(farklar) / len(R), farklar[en], R[en][2], sum(r[1] for r in R) / len(R))
    return sonuc


def main():
    yol, ad = sys.argv[1], sys.argv[2]; baslik = sys.argv[3] if len(sys.argv) > 3 else 'ElevenLabs'
    cik = os.path.join(BURA, '..', 'kiyas'); os.makedirs(cik, exist_ok=True)
    ust = [ac(DURAK, 'h2_bozkir_5_zemin.png'), ac(DURAK, 'h2_bozkir_6_karakter_on.png')]
    arka = [kod_arka(), resim_arka(yol)]; kare = []
    for a in arka:
        k = a.copy(); [k.alpha_composite(u) for u in ust]; kare.append(k.convert('RGB'))
    f = lambda n: ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', n)
    ar, bs = 24, 90; o = Image.new('RGB', (2 * W + 3 * ar, bs + H + ar + 660 + ar), (24, 23, 28)); d = ImageDraw.Draw(o)
    for i, (k, b) in enumerate(zip(kare, ('Kodla (bugünkü)', baslik))):
        x = ar + i * (W + ar); d.text((x + W // 2, bs // 2), b, font=f(56), fill=(236, 230, 220), anchor='mm'); o.paste(k, (x, bs))
        o.paste(k.crop((820, UFUK - 244, 1460, UFUK + 196)).resize((W // 2 - ar // 2, 660), 0), (x, bs + H + ar))
        o.paste(k.crop((480, 640, 1120, 1080)).resize((W // 2 - ar // 2, 660), 0), (x + W // 2 + ar // 2, bs + H + ar))
    o.save(os.path.join(cik, ad + '.png'))
    o = Image.new('RGB', (2 * 960 + 36, 2 * 540 + 36), (24, 23, 28))
    for i, k in enumerate(kare):
        q = k.resize((480, 270), Image.LANCZOS).resize((960, 540), 0)
        for j, r in enumerate((q, q.convert('L').convert('RGB'))): o.paste(r, (12 + i * 972, 12 + j * 552))
    o.save(os.path.join(cik, ad + '_denetim.png'))
    S = [f'ufuk ekranda {UFUK}', 'açıklık farkı 0-100; büyük olan iyi. "en az": 12 yerin en kötüsü ve x yeri. kenar: silüet kenarının arkadan ayrılan payı']
    for zemin, yer in ((704, 'yüksek zemin (176 birim), arkası ufuk'), (868, 'onaylı sahnenin zemini'), (960, 'alçak zemin (240 birim), arkası ova')):
        S.append(yer)
        for i, b in enumerate(('kod', 'yeni')):
            for kim, (L, A, F, E, X, K) in olc(arka[i], zemin, range(120, 1900, 154)).items(): S.append(f'  {b:5}{kim:7} figür {L:3.0f}  arkası {A:3.0f}  fark {F:3.0f}  en az {E:3.0f} (x {X})  kenar %{K:.0f}')
    t = '\n'.join(S); print(t); open(os.path.join(cik, ad + '_olcum.txt'), 'w', encoding='utf8').write(t + '\n')


main()
