"""Okçu Körmös v12 sayfası: solda v11 ve v12 baş yakın (v12 sönük ve yanık), ortada beş kaba poz 2 kat,
altta oyun boyunda altın zeminde baltalı ve çırakla, en altta siyah gölge satırı. Gölge ayrımı ve ok yüksekliği ölçülür. Kredisiz, yerel."""
import json
from PIL import Image, ImageDraw
from duzeltme import font
O = 'okcu_kormos/'; P = O + 'v12_poz/'
BG, YAZI, ACIK, ALTIN, YER = (41, 46, 61), (225, 228, 232), (200, 204, 210), (200, 168, 92), (107, 110, 115)
ZEMIN, KOK = 371, 266
def ac(f): return Image.open(f).convert('RGBA')
def buyut(im, k): return im.resize((im.width * k, im.height * k), Image.NEAREST)
def yarim(im):
    r = im.resize((im.width // 2 + im.width % 2, im.height // 2 + im.height % 2), Image.BOX); r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return r
def golge(im):
    g = Image.new('RGBA', im.size, (0, 0, 0, 255)); g.putalpha(im.getchannel('A').point(lambda v: 255 if v else 0)); return g
def altin(im):
    b = Image.new('RGBA', im.size, ALTIN + (255,)); b.alpha_composite(im); return b
def ortusme(a, b):
    """İki tuvalin (aynı kök, aynı zemin) gölgelerinin kesişim / birleşim oranı."""
    x, y = a.getchannel('A').point(lambda v: 255 if v else 0), b.getchannel('A').point(lambda v: 255 if v else 0)
    k = sum(1 for p, q in zip(x.getdata(), y.getdata()) if p and q); bi = sum(1 for p, q in zip(x.getdata(), y.getdata()) if p or q)
    return k / bi

V12 = ac(O + 'okcu_v12_339.png'); ISIK = ac(O + 'okcu_v12_isik.png'); YAN = V12.copy(); YAN.alpha_composite(ISIK)
V11 = Image.new('RGBA', V12.size); V11.alpha_composite(ac(O + 'okcu_v11_uretim_339.png'), (140, 24))
BALTA = ac('kormos/kormos_v6_birlesik.png')                                   # aynı tuval, aynı kök
CIRAK = ac('../../character/player_demirci/hedef_294.png'); CIRAK = CIRAK.crop(CIRAK.getbbox())
POZ = [('a_ok_alma', 'a) sadaktan ok alma'), ('b_oku_koyma', 'b) oku yaya koyma (göz yanar)'), ('c_diz_gerili', 'c) diz çökük, gerili (göz yanık)'),
       ('d_ceza', 'd) ceza: yay iner, el geride, göz söner'), ('e_adim', 'e) yürüyüşten bir adım, yay aşağıda')]
IM = {}
for ad, _ in POZ:
    im = ac(P + ad + '.png')
    try: im.alpha_composite(ac(P + ad + '_isik.png'))
    except FileNotFoundError: pass
    IM[ad] = im
OLC = json.load(open(P + 'poz_olcu.json', encoding='utf-8'))
ORT = {'c/ayakta': ortusme(IM['c_diz_gerili'], V12), 'c/baltalı': ortusme(IM['c_diz_gerili'], BALTA), 'ayakta/baltalı': ortusme(V12, BALTA),
       'd/c': ortusme(IM['d_ceza'], IM['c_diz_gerili'])}
bork_c = IM['c_diz_gerili'].crop((240, 0, 300, 411)).getbbox()[1]          # börk ucu: baş sütunlarında en üst piksel
bork_c_birim = (ZEMIN - bork_c) / 8

W = 3200; s = Image.new('RGB', (W, 2000), BG); d = ImageDraw.Draw(s)
d.text((20, 12), 'Okçu Körmös v12: v11 üretiminin son temizliği ve beş kaba poz (kredisiz, yerel). Pozlar v12\'nin kendi parçalarından; yalnız poz ve gölge için, oyuna girmez.', font=font(26, True), fill=(235, 236, 238))
d.text((20, 50), 'Temizlik: ense kapağının sağındaki açık şerit kapandı; göz çukurlarının çevresi koyuldu, uzak göz de koyu çukur; renkler 48\'e indi ve baltalının soğuk gri oranını aldı; 214 tek piksel kırpıntı silindi. Tuval 539 x 411, zemin 371, kök x 266 (Körmös v6 ile aynı).', font=font(18), fill=ACIK)
# sol: baş yakın, 3 kat, 2 x 2
Y0 = 100; d.text((20, Y0), 'Baş, 3 kat: v11 | v12 sönük / v12 yanık | baltalı', font=font(20, True), fill=YAZI)
KUTU = (220, 30, 330, 150)
for i, (im, kutu) in enumerate(((V11, KUTU), (V12, KUTU), (YAN, KUTU), (BALTA, (200, 40, 310, 160)))):
    b = buyut(altin(im.crop(kutu)), 3); s.paste(b, (20 + (i % 2) * (b.width + 12), Y0 + 34 + (i // 2) * (b.height + 12)))
# orta: beş poz 2 kat, ortak zemin
X0 = 740; d.text((X0, Y0), 'Beş kaba poz, 2 kat (gri çizgi zemin; c\'de mavi çizgi okun çıkış yüksekliği)', font=font(20, True), fill=YAZI)
UST = min(IM[a].getbbox()[1] for a, _ in POZ) - 6; ZY = Y0 + 40 + (ZEMIN - UST) * 2; x = X0
for ad, et in POZ:
    bb = IM[ad].getbbox(); cr = IM[ad].crop((bb[0] - 6, UST, bb[2] + 6, ZEMIN + 4)); b = buyut(cr, 2)
    kutu = Image.new('RGBA', b.size, (52, 58, 75, 255)); kutu.alpha_composite(b); s.paste(kutu, (x, Y0 + 40))
    d.line((x, ZY, x + b.width, ZY), fill=(150, 150, 150), width=2)
    if ad == 'c_diz_gerili':
        yy2 = ZY - round(OLC[ad]['ok_cikis_px'] * 2); d.line((x, yy2, x + b.width, yy2), fill=(90, 220, 255), width=1)
    d.text((x, Y0 + 40 + b.height + 8), et, font=font(18, True), fill=YAZI)
    alt = f"boy {OLC[ad]['boy']} px" + (f" · ok yerden {OLC[ad]['ok_cikis_px']:.0f} px = {OLC[ad]['ok_cikis_birim']:.1f} birim" if ad == 'c_diz_gerili' else '')
    d.text((x, Y0 + 40 + b.height + 32), alt, font=font(15), fill=ACIK)
    x += b.width + 18
YB = Y0 + 40 + (ZEMIN + 4 - UST) * 2 + 90 + 300
# oyun boyu
d.text((20, YB - 300), 'Oyun boyu (yarı), altın zeminde: baltalı, okçu v12 ayakta, a-e, çırak. Mavi çizgi: c\'nin ok çıkışı, çırağın beli hizası.', font=font(21, True), fill=(235, 236, 238))
d.rectangle((0, YB - 270, W, YB + 40), fill=ALTIN); d.rectangle((0, YB, W, YB + 40), fill=YER)
sira = [yarim(BALTA), yarim(V12)] + [yarim(IM[a]) for a, _ in POZ]
x = 40; konum = []
for im in sira:
    c = im.crop(im.getbbox()); bb = im.getbbox(); s.paste(c, (x, YB - (ZEMIN // 2 + 1 - bb[1]) ), c); konum.append(x); x += c.width + 60
c = CIRAK.resize((round(CIRAK.width / 2), round(CIRAK.height / 2)), Image.BOX); s.paste(c, (x, YB - c.height), c)
oky = YB - round(OLC['c_diz_gerili']['ok_cikis_px'] / 2); d.line((0, oky, W, oky), fill=(90, 220, 255), width=1)
d.text((x + c.width + 20, oky - 22), f"ok: yerden {OLC['c_diz_gerili']['ok_cikis_birim']:.1f} birim", font=font(16, True), fill=(20, 60, 70))
# gölge
YG = YB + 60; d.rectangle((0, YG, W, YG + 230), fill=(200, 208, 210)); x = 40
for im in sira:
    g = golge(im.crop(im.getbbox())); bb = im.getbbox(); s.paste(g, (x, YG + 210 - (ZEMIN // 2 + 1 - bb[1])), g); x += g.width + 60
g = golge(c); s.paste(g, (x, YG + 210 - g.height), g)
d.text((20, YG + 240), f"Gölge örtüşmesi (aynı kök, kesişim/birleşim): c ile ayakta %{ORT['c/ayakta']*100:.0f}, c ile baltalı %{ORT['c/baltalı']*100:.0f}, ayakta ile baltalı %{ORT['ayakta/baltalı']*100:.0f}, d ile c %{ORT['d/c']*100:.0f}. c'de börk ucu yerden {bork_c_birim:.1f} birim (ayakta 41,9).",
       font=font(18), fill=ACIK)
s = s.crop((0, 0, W, YG + 280)); s.save(O + 'okcu_kormos_v12.png')
print(s.size, {k: round(v, 3) for k, v in ORT.items()}, 'bork_c', bork_c, round(bork_c_birim, 2))
