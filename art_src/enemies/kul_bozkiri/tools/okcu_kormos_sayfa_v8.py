"""Okçu Körmös v8 baş denemeleri sayfası: bugünkü baş (v7-1), A, B, C yan yana tam boy; baş ve omuz 4 kat (eli sadakta çizgisi,
gözler yanık küçük kare); oyun boyu ve gölge (baltalı, çırak); altın bozkır sahnesi. Kredisiz, yerel."""
import math
from PIL import Image, ImageDraw, ImageChops
from duzeltme import font
import okcu_kormos_v8_baslar as V
BG, YER, CIZGI, YAZI, ACIK = (41, 46, 61), (107, 110, 115), (140, 144, 150), (225, 228, 232), (200, 204, 210)
AD = ['v7', 'A', 'B', 'C']
BASLIK = {'v7': 'Bugünkü baş (v7-1)', 'A': 'A: kısa börk', 'B': 'B: örgülü saç', 'C': 'C: yüzü sargılı, yatık takke'}
def ac(f): return Image.open(f).convert('RGBA')
TUV = {a: ac(f'okcu_kormos/okcu_v8_{a}_339tuval.png') for a in AD}
ISK = {a: ac(f'okcu_kormos/okcu_v8_{a}_339tuval_isik.png') for a in AD}
def yarim(im):
    r = im.resize((round(im.width / 2), round(im.height / 2)), Image.BOX); r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return r
R170 = {a: yarim(TUV[a]) for a in AD}
for a in AD: R170[a].crop(R170[a].getbbox()).save(f'okcu_kormos/okcu_v8_{a}_170.png'); TUV[a].crop(TUV[a].getbbox()).save(f'okcu_kormos/okcu_v8_{a}_339.png')
BALTA = ac('kormos/kormos_v6_birlesik.png'); bb = BALTA.getbbox(); BALTA = BALTA.crop((bb[0], bb[1], bb[2], 371))
CIRAK = ac('../../character/player_demirci/hedef_294.png'); CIRAK = CIRAK.crop(CIRAK.getbbox())
def golge(im):
    g = Image.new('RGBA', im.size, (0, 0, 0, 255)); g.putalpha(im.getchannel('A')); return g
def buyut(im, k): return im.resize((im.width * k, im.height * k), Image.NEAREST)
K = V.K339
def c339(x, y): return ((x + V.OX) * K, (y + V.OY) * K)       # v4 koordinatı -> 339 tuvali
# ---- eli sadakta: omuzdan dirseğe, dirsekten sadağın ağzına (v7 ile aynı kol boyu) ----
OMUZ, UST, ALT = (598, 372), 200, 215
EL = (690, 250)                                     # sadağın ağzı (v7-1, SADAK_B)
def dirsek():
    d = math.dist(OMUZ, EL); a = math.atan2(EL[1] - OMUZ[1], EL[0] - OMUZ[0]); c = (UST ** 2 + d ** 2 - ALT ** 2) / (2 * UST * d)
    a1 = a + math.acos(max(-1, min(1, c))); return (OMUZ[0] + UST * math.cos(a1), OMUZ[1] + UST * math.sin(a1))
DIRSEK = dirsek()
def cakisma(ad):
    """Kalkan kolun (omuz-dirsek-el, 40 px kalın) başın yeni parçalarıyla (saç, örgü, bez, kulaklık) kesiştiği piksel sayısı."""
    fn = V.BASLAR[ad]
    if fn is None: return None
    ust = V.T.tuval(V.T.sik_bel(V.T.sik(V.T.UST4, *[V.T.KALINLIK[1][k] for k in ('sag', 'on')]), V.T.KALINLIK[1]['bel']))
    on = fn(ust.copy())[1]
    kol = Image.new('L', (V.TW, V.TH), 0); d = ImageDraw.Draw(kol); d.line(V.Q([OMUZ, DIRSEK, EL]), fill=255, width=40, joint='curve')
    bas = on.getchannel('A').point(lambda v: 255 if v else 0)
    # A'da kulaklık v4'ün kendi pikseli: ust katmanındaki kulaklık bölgesi de sayılır
    if ad == 'A':
        m = Image.new('L', (V.TW, V.TH), 0); ImageDraw.Draw(m).polygon(V.Q([(430,195),(560,195),(560,362),(430,362)]), fill=255)
        bas = ImageChops.lighter(bas, ImageChops.multiply(ust.getchannel('A').point(lambda v: 255 if v else 0), m))
    return sum(1 for v in ImageChops.multiply(kol, bas).tobytes() if v)
W = 2400; s = Image.new('RGB', (W, 3300), BG); d = ImageDraw.Draw(s)
d.text((20, 12), 'Okçu Körmös v8: aynı v7-1 gövdesine üç baş (kredisiz, yerel). Gövde, boyun, kollar, bacaklar, yay, sadak ve kelepçe aynen; yalnız boynun üstü değişti.', font=font(25, True), fill=(235, 236, 238))
d.text((20, 46), 'Büyük: 339 ölçeği, 2 kat (piksel piksel). Gövde ölçeği hepsinde aynı; başlık kısalınca toplam boy düşer, gövde büyütülmedi. A ve B\'de bıyık inceltildi (sakal yok), çene uzatıldı.', font=font(18), fill=ACIK)
ZEMIN = 830; x = 40
for a in AD:
    im = TUV[a]; b = im.getbbox(); r = buyut(im.crop(b), 2); s.paste(r, (x, ZEMIN - r.height), r)
    gb = V.indir(V.kur8(V.BASLAR[a])[1]).getbbox()
    d.text((x, ZEMIN + 12), BASLIK[a], font=font(20, True), fill=YAZI)
    d.text((x, ZEMIN + 40), f'börk ucu/baş tepesinden ayağa: {gb[3] - gb[1]} px (339 ölçeğinde)', font=font(16), fill=ACIK)
    x += r.width + 120
# ---- baş ve omuz 4 kat; üstüne eli sadakta çizgisi; altında gözler yanık ----
Y2 = ZEMIN + 100; d.text((20, Y2), 'Baş ve omuz, 4 kat. Turuncu: arka kol sadağa uzanınca (omuz, dirsek, el). Altta küçük kare: gözler yanık (oyundaki turkuaz).', font=font(20, True), fill=YAZI)
KUTU = (95, 16, 235, 133); x = 30; yy = Y2 + 36; CAK = {}
for a in AD:
    cr = TUV[a].crop(KUTU); bg = Image.new('RGBA', cr.size, (200, 208, 210, 255)); bg.alpha_composite(cr); bg = buyut(bg, 4)
    dd = ImageDraw.Draw(bg)
    pts = [((px - KUTU[0]) * 4, (py - KUTU[1]) * 4) for px, py in (c339(*OMUZ), c339(*DIRSEK), c339(*EL))]
    dd.line(pts, fill=(240, 120, 80), width=5, joint='curve')
    for p in pts[:2]: dd.ellipse((p[0] - 6, p[1] - 6, p[0] + 6, p[1] + 6), fill=(240, 120, 80))
    dd.ellipse((pts[2][0] - 14, pts[2][1] - 14, pts[2][0] + 14, pts[2][1] + 14), outline=(255, 214, 120), width=4)
    s.paste(bg, (x, yy)); d.text((x + 8, yy + 6), BASLIK[a], font=font(17, True), fill=(30, 30, 40))
    gz = ISK[a].crop((105, 66, 160, 108)); gbg = Image.new('RGBA', gz.size, (200, 208, 210, 255)); gbg.alpha_composite(gz); gbg = buyut(gbg, 4)
    s.paste(gbg, (x, yy + bg.height + 10))
    CAK[a] = cakisma(a)
    d.text((x + gbg.width + 12, yy + bg.height + 16), 'gözler yanık', font=font(16, True), fill=YAZI)
    if CAK[a] is not None:
        d.text((x + gbg.width + 12, yy + bg.height + 42), f'kol ile yeni baş\nparçası çakışması:\n{CAK[a]} piksel', font=font(15), fill=ACIK)
    x += bg.width + 30
Y3 = yy + 468 + 180 + 300
# ---- oyun boyu ve gölge ----
d.text((20, Y3 - 260), 'Oyun boyu: baltalı, bugünkü, A, B, C (gövde 170 px), çırak (147 px). Altta düz gölge.', font=font(21, True), fill=(235, 236, 238))
d.rectangle((0, Y3, W, Y3 + 40), fill=YER); d.line((0, Y3, W, Y3), fill=CIZGI, width=2)
sira = [yarim(BALTA)] + [R170[a].crop(R170[a].getbbox()) for a in AD] + [yarim(CIRAK)]; x = 60
for im in sira: s.paste(im, (x, Y3 - im.height), im); x += im.width + 70
d.rectangle((0, Y3 + 60, W, Y3 + 270), fill=(200, 208, 210)); x = 60
for im in sira: g = golge(im); s.paste(g, (x, Y3 + 250 - g.height), g); x += im.width + 70
x3 = 1080; d.text((x3, Y3 - 260), 'Oyun boyu, 3 kat: baş ve omuz (baltalı, bugünkü, A, B, C)', font=font(19, True), fill=(235, 236, 238))
for im in sira[:5]:
    r = buyut(im, 3); r = r.crop((round(r.width * .3), 0, r.width, 190)); s.paste(r, (x3, Y3 - 220), r); x3 += r.width + 12
# ---- sahne ----
g = Image.open('../../../design/ui/preview/kul_bozkiri/hareketli/h2_bozkir_v2.gif'); g.seek(0); sah = g.convert('RGB').resize((1920, 1080), Image.NEAREST)
YS = Y3 + 360; sah = sah.crop((0, 520, 1920, 930)); s.paste(sah, (240, YS))
for a, (gx, gy) in zip(('A', 'B', 'C'), ((345, 433), (612, 433), (815, 347))):
    im = R170[a].crop(R170[a].getbbox()); s.paste(im, (240 + gx * 2 - im.width // 2, YS + gy * 2 - 520 - im.height + 2), im)
d.text((20, YS - 40), 'Kül Bozkırı altın sahnesinde oyun boyu (h2_bozkir_v2 ilk karesi, 1080p). Soldan: çırak, A, iki baltalı, B; sağdaki taşta C.', font=font(21, True), fill=(235, 236, 238))
s = s.crop((0, 0, W, YS + 430)); s.save('okcu_kormos/okcu_kormos_v8_baslar.png'); print(s.size, CAK)
