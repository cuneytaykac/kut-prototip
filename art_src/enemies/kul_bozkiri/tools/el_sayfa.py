"""kormos/el_govde_denemeler.png: Gemini (sade miğfer) | çırak | v1 | v2 | ... aynı ölçek ve ayak çizgisi, altında 6 maddelik işaret."""
import os
from PIL import Image, ImageDraw
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from taslak import kucuk
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'kormos') + os.sep
MADDE = ['tam yandan', 'sade miğfer', 'eller boş', 'soğuk renk', 'ince piksel', 'heybetli duruş']
# v (tuttu), k (kısmen), x (tutmadı)
PUAN = {1: 'xxxxxx'}
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'el_puan.py'), encoding='utf-8').read())
RENK = {'v': (38, 122, 74), 'k': (176, 120, 20), 'x': (178, 48, 44)}; SOZ = {'v': 'tuttu', 'k': 'kısmen', 'x': 'tutmadı'}
kirp = lambda o: o.crop(o.getbbox())
F = [('GEMİNİ, sade miğfer', kirp(Image.open(K + 'gemini/migfer_deneme_bosta.png')), None), ('ÇIRAK', kirp(Image.open(K + '../../../character/player_demirci/hedef_294.png').convert('RGBA')), None)]
F += [(f'DENEME {n}', Image.open(K + f'el_govde_v{n}.png'), p) for n, p in PUAN.items()]
GEN = [max(im.width * 2, 330) + 50 for _, im, _ in F]; W = sum(GEN) + 60; TB = 890
s = Image.new('RGB', (W, 1610), (238, 240, 240)); d = ImageDraw.Draw(s)
d.text((40, 18), 'Körmös gövdesi: ElevenLabs denemeleri', font=font(50, True), fill=YAZI)
d.rectangle((0, 150, W, TB), fill=ZEMIN); d.rectangle((0, TB, W, TB + 12), fill=KOYU); x = 40
for (ad, im, p), g in zip(F, GEN):
    d.text((x, 98), ad, font=font(32, True), fill=YAZI); koy(s, im.resize((im.width * 2, im.height * 2), 0), x, TB)
    if p:
        for i, (m, c) in enumerate(zip(MADDE, p)): d.text((x, TB + 24 + i * 36), f'{i + 1}. {m}: ', font=font(25), fill=YAZI); d.text((x + d.textlength(f'{i + 1}. {m}: ', font=font(25)), TB + 24 + i * 36), SOZ[c], font=font(25, True), fill=RENK[c])
    x += g
d.text((40, 1150), 'Oyundaki boy, aynı sırayla; yanında düz gölge', font=font(30, True), fill=YAZI)
P = W // 2 - 50
for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((92, 99, 105), (40, 42, 48)))):
    x0 = 40 + j * (P + 20)
    for r in (0, 1):
        t = 1200 + r * 200; d.rectangle((x0, t, x0 + P, t + 185), fill=gok); d.rectangle((x0, t + 180, x0 + P, t + 192), fill=yr); X = x0 + 30
        for _, im, _ in F:
            g = Image.new('RGBA', im.size, (24, 25, 29, 255)); g.putalpha(im.getchannel('A')); q = kucuk(g if r else im); koy(s, q, X, t + 180); X += q.width + 40
s.save(K + 'el_govde_denemeler.png'); print(s.size)
