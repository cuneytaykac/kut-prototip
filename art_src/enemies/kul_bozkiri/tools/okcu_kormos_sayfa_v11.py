"""Okçu Körmös v11 sayfası: v10b (temizlenmiş taslak, yüklenen referans), Seedream sonucu ve baltalı büyük, ölçü çizgileriyle;
baş yakın (4 kat, altın zemin; üretimin kaynağı da); oyun boyu, düz gölge, altın bozkır. Kredisiz, yerel."""
from PIL import Image, ImageDraw
from duzeltme import font
import okcu_kormos_v11_olc as M
BG, YER, CIZGI, YAZI, ACIK, ALTIN = (41, 46, 61), (107, 110, 115), (140, 144, 150), (225, 228, 232), (200, 204, 210), (200, 168, 92)
RENK = {'gogus': (255, 150, 60), 'orta': (90, 220, 255), 'arka': (255, 90, 170)}
O = 'okcu_kormos/'
def ac(f): return Image.open(f).convert('RGBA')
def yarim(im):
    r = im.resize((round(im.width / 2), round(im.height / 2)), Image.BOX); r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return r.crop(r.getbbox())
def golge(im):
    g = Image.new('RGBA', im.size, (0, 0, 0, 255)); g.putalpha(im.getchannel('A').point(lambda v: 255 if v else 0)); return g
def buyut(im, k): return im.resize((im.width * k, im.height * k), Image.NEAREST)

T = ac(O + 'okcu_v11_hazir_339tuval.png'); tu = M.bork_ucu(T, 110, 200); OT, _ = M.olc(T, tu[1], M.MERKEZ_X, tu[0])
U = ac(O + 'okcu_v11_uretim_339.png'); U = U.crop(U.getbbox())
UP = Image.new('RGBA', (U.width + 4, U.height + 4)); UP.alpha_composite(U, (2, 2)); U = UP           # aralık yürüyüşü kenara taşmasın
uu = M.bork_ucu(U, round(U.width * .3), round(U.width * .75)); OU, _ = M.olc(U, uu[1], uu[0] + (M.MERKEZ_X - tu[0]), uu[0])
T = T.crop(T.getbbox()); U = U.crop(U.getbbox())
BALTA = ac('kormos/kormos_v6_birlesik.png'); bb = BALTA.getbbox(); BALTA = BALTA.crop((bb[0], bb[1], bb[2], 371))
BALTA_OLCU = dict(gogus=130, yuz=150, arka=260, orta=179.4, yuzde=38, pay=20, omuz=130)      # Şef'in ölçüsü (baş katmanıyla)
CIRAK = ac('../../character/player_demirci/hedef_294.png'); CIRAK = CIRAK.crop(CIRAK.getbbox())
HAM = ac(O + 'okcu_v11_uretim_tam.png')
AD = {'v10b': 'v10b temiz (yüklenen referans)', 'v11': 'v11: Seedream 5 Lite sonucu', 'balta': 'baltalı (karşılaştırma)'}
IM = {'v10b': T, 'v11': U, 'balta': BALTA}; OL = {'v10b': OT, 'v11': OU, 'balta': BALTA_OLCU}

W = 2000; s = Image.new('RGB', (W, 3700), BG); d = ImageDraw.Draw(s)
d.text((20, 12), 'Okçu Körmös v11: v10b temizlendi, yüklendi, Seedream 5 Lite ile tek üretim (108 kredi). Üretim v10b ölçeğine indirildi (börk ucu - ayak 335 px).', font=font(24, True), fill=(235, 236, 238))
d.text((20, 46), 'Çizgiler (339 ölçeği, figür kutusunun solundan): turuncu göğsün önü, mavi baş ortası, pembe arka omuz. Yüz, baş satırlarında gölgeden ölçüldü (iki resimde aynı yol).', font=font(18), fill=ACIK)
ZEMIN = 860; x = 40
for a in ('v10b', 'v11', 'balta'):
    im = IM[a]; r = buyut(im, 2); y0 = ZEMIN - r.height; s.paste(r, (x, y0), r); o = OL[a]
    for key in ('gogus', 'orta', 'arka'):
        xx = x + round(o[key] * 2); d.line((xx, y0 - 30, xx, y0 + 330), fill=RENK[key], width=2)
    d.text((x, ZEMIN + 10), AD[a], font=font(20, True), fill=YAZI)
    d.text((x, ZEMIN + 38), f"göğüs önü {o['gogus']:.0f} · yüz önü {o['yuz']:.0f} · arka omuz {o['arka']:.0f} · omuz eni {o['omuz']:.0f}", font=font(16), fill=ACIK)
    d.text((x, ZEMIN + 60), f"baş ortası %{o['yuzde']:.1f} · yüz göğsün {o['pay']:.0f} px gerisinde" + (' (Şef ölçüsü, baş katmanıyla)' if a == 'balta' else ''), font=font(16), fill=ACIK)
    x += r.width + 90

Y2 = ZEMIN + 120; d.text((20, Y2), 'Baş ve omuz, 4 kat, altın zeminde: v10b temiz (gözler sönük) | v11 (339 ölçeği) | v11 kaynaktan (2560 px resim, aynı boya küçültülmüş, yumuşak)', font=font(20, True), fill=YAZI)
yy = Y2 + 34; x = 20
def yakin(im, ux, uy, k=4, kaynak=None):
    kutu = (ux - 55, uy - 6, ux + 65, uy + 112)
    if kaynak is None:
        cr = im.crop(kutu); bg = Image.new('RGBA', cr.size, ALTIN + (255,)); bg.alpha_composite(cr); return buyut(bg, k)
    return kaynak
tb = M.bork_ucu(T, 60, 170); ub = M.bork_ucu(U, round(U.width * .3), round(U.width * .75))
for b in (yakin(T, *tb), yakin(U, *ub)):
    s.paste(b, (x, yy)); x += b.width + 16
# kaynaktan: ham resimde aynı kutu, ölçek 1/0.14725
sk = 0.14725; hb = M.bork_ucu(HAM, int(HAM.width * .44), int(HAM.width * .73))
kutu = tuple(round(v) for v in (hb[0] - 55 / sk, hb[1] - 6 / sk, hb[0] + 65 / sk, hb[1] + 112 / sk))
cr = HAM.crop(kutu); bg = Image.new('RGBA', cr.size, ALTIN + (255,)); bg.alpha_composite(cr); bg = bg.resize((480, 472), Image.LANCZOS)
s.paste(bg, (x, yy)); yy += bg.height

Y3 = yy + 330
d.text((20, Y3 - 290), 'Oyun boyu: baltalı, v10b temiz, v11 (gövde 170 px), çırak (147 px). Altta düz gölge.', font=font(21, True), fill=(235, 236, 238))
d.rectangle((0, Y3, W, Y3 + 40), fill=YER); d.line((0, Y3, W, Y3), fill=CIZGI, width=2)
sira = [yarim(BALTA), yarim(T), yarim(U), CIRAK.resize((round(CIRAK.width / 2), round(CIRAK.height / 2)), Image.BOX)]; x = 60
for im in sira: s.paste(im, (x, Y3 - im.height), im); x += im.width + 70
d.rectangle((0, Y3 + 60, W, Y3 + 270), fill=(200, 208, 210)); x = 60
for im in sira: g = golge(im); s.paste(g, (x, Y3 + 250 - g.height), g); x += im.width + 70
x3 = 900; d.text((x3, Y3 - 290), 'Oyun boyu, 3 kat: baş ve omuz (baltalı, v10b, v11)', font=font(19, True), fill=(235, 236, 238))
for im in sira[:3]:
    r = buyut(im, 3); r = r.crop((round(r.width * .25), 0, r.width, 230)); bg = Image.new('RGBA', r.size, ALTIN + (255,)); bg.alpha_composite(r); s.paste(bg, (x3, Y3 - 255)); x3 += r.width + 14
g = Image.open('../../../design/ui/preview/kul_bozkiri/hareketli/h2_bozkir_v2.gif'); g.seek(0); sah = g.convert('RGB').resize((1920, 1080), Image.NEAREST)
YS = Y3 + 360; sah = sah.crop((0, 520, 1920, 930)); s.paste(sah, (40, YS))
for im, (gx, gy) in ((sira[1], (345, 433)), (sira[2], (612, 433))):
    s.paste(im, (40 + gx * 2 - im.width // 2, YS + gy * 2 - 520 - im.height + 2), im)
d.text((20, YS - 40), 'Kül Bozkırı altın sahnesinde oyun boyu (h2_bozkir_v2 ilk karesi, 1080p). Soldan: çırak, v10b temiz, iki baltalı, v11.', font=font(21, True), fill=(235, 236, 238))
s = s.crop((0, 0, W, YS + 430)); s.save(O + 'okcu_kormos_v11.png')
print(s.size, 'v10b', {k: round(v, 1) for k, v in OT.items()}, 'v11', {k: round(v, 1) for k, v in OU.items()})
