"""Okçu Körmös v6 taslak sayfası: A, B, C büyük; yanlarında yalnız çizgiyle "eli sadakta"; oyun boyu, düz gölge, baltalı ve çırak;
Kül Bozkırı sahnesinin (h2_bozkir_v2.gif ilk karesi) önünde oyun boyu. Kredisiz, yerel."""
import math
from PIL import Image, ImageDraw, ImageFilter, ImageChops
from duzeltme import font
import okcu_kormos_v6_taslak as T
BG, YER, CIZGI, YAZI = (41, 46, 61), (107, 110, 115), (140, 144, 150), (225, 228, 232)
def ac(f): return Image.open(f).convert('RGBA')
AD = ['A', 'B', 'C']
NOT = {'A': 'Sadak sırtta dike yakın; bilekte yalnız kelepçe',
       'B': 'Sadak çapraz, ağzı omuz başının ardında; tek kırık halka',
       'C': 'Sadak bel hizasında arkada; kelepçe ve zincir yok'}
CAL = {a: ac(f'okcu_kormos/okcu_v6_taslak_{a}_calisma.png') for a in AD}
R339 = {a: ac(f'okcu_kormos/okcu_v6_taslak_{a}_339.png') for a in AD}
R170 = {a: ac(f'okcu_kormos/okcu_v6_taslak_{a}_170.png') for a in AD}
BALTA = ac('kormos/kormos_v6_birlesik.png'); BALTA = BALTA.crop((BALTA.getbbox()[0], BALTA.getbbox()[1], BALTA.getbbox()[2], 371))
CIRAK = ac('../../character/player_demirci/hedef_294.png'); CIRAK = CIRAK.crop(CIRAK.getbbox())
def yarim(im):
    r = im.resize((round(im.width / 2), round(im.height / 2)), Image.BOX); r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return r
def golge(im):
    g = Image.new('RGBA', im.size, (0, 0, 0, 255)); g.putalpha(im.getchannel('A')); return g
# ---- eli sadakta: yalnız çizgi ----
OMUZ = (598, 372); UST, ALT = 200, 215                  # arka omuz eklemi; üst kol, önkol+el (çalışma ölçeği)
HEDEF = {'A': (618, 232), 'B': (664, 276), 'C': (712, 612)}
def ik(o, h, yukari):
    d = math.dist(o, h); d = min(d, UST + ALT - 1); a = math.atan2(h[1] - o[1], h[0] - o[0])
    c = (UST ** 2 + d ** 2 - ALT ** 2) / (2 * UST * d); b = math.acos(max(-1, min(1, c))); a1 = a - b if yukari else a + b
    return (o[0] + UST * math.cos(a1), o[1] + UST * math.sin(a1))
def cizgi(ad, olcek=0.36):
    o = CAL[ad]; b = o.getbbox(); a = o.getchannel('A').point(lambda v: 255 if v else 0)
    kenar = ImageChops.subtract(a.filter(ImageFilter.MaxFilter(5)), a)
    s = Image.new('RGBA', o.size, (0, 0, 0, 0)); s.paste((150, 156, 166, 255), (0, 0), kenar)
    bas = T.tuval(T.BAS5).getchannel('A').point(lambda v: 255 if v else 0)
    s.paste((95, 100, 110, 255), (0, 0), ImageChops.subtract(bas.filter(ImageFilter.MaxFilter(5)), bas))
    d = ImageDraw.Draw(s); h = HEDEF[ad]; e = ik(OMUZ, h, ad == 'C')     # dirsek geriye ve yukarı (A, B omuz üstünden; C kalçaya)
    d.line([OMUZ, e, h], fill=(240, 120, 80, 255), width=9, joint='curve')
    for p in (OMUZ, e): d.ellipse((p[0] - 9, p[1] - 9, p[0] + 9, p[1] + 9), fill=(240, 120, 80, 255))
    d.ellipse((h[0] - 18, h[1] - 18, h[0] + 18, h[1] + 18), outline=(255, 214, 120, 255), width=6)
    gizli = T.tuval(T.BAS5).getchannel('A').getpixel((int(h[0]), int(h[1]))) > 0
    yet = math.dist(OMUZ, h) <= UST + ALT
    s = s.crop((b[0] - 10, b[1] - 10, b[2] + 160, b[3] + 10))
    return s.resize((round(s.width * olcek), round(s.height * olcek)), Image.LANCZOS), yet, gizli, math.dist(OMUZ, h) / (UST + ALT)
# ---- sayfa ----
W = 2420; s = Image.new('RGB', (W, 2260), BG); d = ImageDraw.Draw(s)
d.text((20, 12), 'Okçu Körmös v6 taslakları (kredisiz, yerel birleştirme): baş, bacaklar ve yay v5; gövde v4\'ten inceltilmiş; sırtta sadak', font=font(26, True), fill=(235, 236, 238))
d.text((20, 48), 'Büyük: çizim boyu 339 px, 2 kat (piksel piksel). Yanında yalnız çizgiyle "eli sadakta": turuncu kol, sarı halka el. Bitmiş resim değil; seçilen taslak sonraki üretimin tam gövde referansı olur.', font=font(19), fill=(200, 204, 210))
x = 30; rapor = {}
for ad in AD:
    r = R339[ad].resize((R339[ad].width * 2, R339[ad].height * 2), Image.NEAREST); y0 = 110
    s.paste(r, (x, y0 + 678 - r.height), r)
    c, yet, gizli, oran = cizgi(ad); s.paste(c, (x + r.width + 20, y0 + 678 - c.height), c)
    d.text((x, y0 + 690), f'{ad}: {NOT[ad]}', font=font(19, True), fill=YAZI)
    d.text((x, y0 + 716), f'El sadağa: {"yetişiyor" if yet else "yetişmiyor"} (kol boyunun %{round(oran * 100)}\'i); el {"başın arkasında kayboluyor" if gizli else "görünür"}', font=font(17), fill=(200, 204, 210))
    rapor[ad] = (yet, gizli, oran); x += r.width + c.width + 90
# oyun boyu, gölge
Y1 = 1060; d.text((20, Y1 - 190), 'Oyun boyu: baltalı, A, B, C (170 px), çırak (147 px). Altta düz gölge.', font=font(21, True), fill=(235, 236, 238))
d.rectangle((0, Y1, W, Y1 + 40), fill=YER); d.line((0, Y1, W, Y1), fill=CIZGI, width=2)
sira = [yarim(BALTA)] + [R170[a] for a in AD] + [yarim(CIRAK)]; x = 60
for im in sira: s.paste(im, (x, Y1 - im.height), im); x += im.width + 70
d.rectangle((0, Y1 + 60, W, Y1 + 270), fill=(200, 208, 210)); x = 60
for im in sira: g = golge(im); s.paste(g, (x, Y1 + 250 - g.height), g); x += im.width + 70
# sahne: Kül Bozkırı, oyun boyu (gif yarım ölçekli: 2 kat büyütülür)
g = Image.open('../../../design/ui/preview/kul_bozkiri/hareketli/h2_bozkir_v2.gif'); g.seek(0); sah = g.convert('RGB').resize((1920, 1080), Image.NEAREST)
YS = 1380; sah = sah.crop((0, 520, 1920, 930)); s.paste(sah, (140, YS))
for a, (gx, gy) in zip(AD, ((345, 433), (612, 433), (815, 347))):
    im = R170[a]; s.paste(im, (140 + gx * 2 - im.width // 2, YS + gy * 2 - 520 - im.height + 2), im)
d.text((20, YS - 40), 'Kül Bozkırı sahnesinde oyun boyu (h2_bozkir_v2 ilk karesi, 1080p). Soldan: çırak, A, iki baltalı, B; sağdaki taşta C.', font=font(21, True), fill=(235, 236, 238))
# 3 kat büyütme satırı sahnenin altına
YB = YS + 430; d.text((20, YB), 'Oyun boyu 3 kat: A, B, C. Sadak ve oklar 170 px\'te okunuyor mu?', font=font(19, True), fill=(235, 236, 238)); x = 40
for a in AD:
    r = R170[a].resize((R170[a].width * 3, R170[a].height * 3), Image.NEAREST).crop((0, 0, R170[a].width * 3, 340))
    s.paste(r, (x, YB + 40), r); x += r.width + 60
s.save('okcu_kormos/okcu_kormos_v6_taslak.png'); print(s.size, rapor)
