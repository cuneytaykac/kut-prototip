"""v6 yüzlü yürüyüş: göz ışığı katmanı, GIF (açık ve koyu zemin), şerit ve yakın plan."""
import json, os
from kormos_yurume_dongu import *
ACIK, KY = ZEMIN, (46, 50, 58); v6 = Image.open('kormos/kormos_v6_birlesik.png').convert('RGBA'); K1, K2, K3 = 'yurume_kare', 'yurume_kare_v2', 'yurume_kare_v2_keskin'
ac = lambda k, n: Image.open(f'{AN}{k}/{n:03d}.png').convert('RGBA'); Y = {int(k): v for k, v in json.load(open(AN + 'bas_yeri.json')).items()}
def goz():
    g = Image.open('kormos/kormos_v6_goz_isik.png').convert('RGBA'); os.makedirs(AN + 'yurume_goz_isik', exist_ok=True); p = g.load(); ob = [(242, 248), (249, 266)]; J = []
    M = [(round(sum(x for x, _ in q) / len(q), 1), round(sum(y for _, y in q) / len(q), 1)) for a, b in ob for q in [[(x, y) for y in range(80, 105) for x in range(a, b) if p[x, y][3]]] if q]
    for i, n in enumerate(SEC):
        kx, ky = -44 + Y[n][1], 10 + Y[n][2]; o = Image.new('RGBA', (W, H)); o.paste(g, (kx, ky)); o.save(f'{AN}yurume_goz_isik/{n:03d}.png'); J.append({'sira': i, 'kare': n, 'bas_kaymasi': [kx, ky], 'gozler': [[round(a + kx, 1), round(b + ky, 1)] for a, b in M]})
    json.dump({'tuval': [W, H], 'not': 'gozler: uzak, yakin goz merkezi (tuval pikseli)', 'kareler': J}, open(AN + 'yurume_goz_yeri.json', 'w'), indent=1); print(M)
def gif2(hiz, ad, kl, tur=4):
    sure = YOL / (hiz * 8); cir = Image.open('../../character/player_demirci/hedef_294.png').convert('RGBA'); cir = cir.crop(cir.getbbox()); w, h = 1560, 430; F = []; R = [ac(kl, n) for n in SEC]
    for t in range(round(sure * tur * 50)):
        s = Image.new('RGB', (w, h * 2)); d = ImageDraw.Draw(s); z = t / 50; f = z / sure % 1 * TUR; k = max(i for i in range(16) if SEC[i] - A0 <= f + 1e-6); r = R[k]
        for j, (zm, yr) in enumerate(((ACIK, KOYU), (KY, (24, 27, 32)))):
            g = h * j + 395; d.rectangle((0, h * j, w, h * j + h), fill=zm); d.rectangle((0, g, w, h * j + h), fill=yr); [d.line((x, g, x, g + 12), fill=(150, 155, 160), width=3) for x in range(0, w, 128)]
            s.paste(cir, (30, g - cir.height), cir); s.paste(r, (round(w - 400 - z * hiz * 8), g - ZY), r)
        d.text((20, 10), f'{hiz} birim/sn', font=font(32, True), fill=YAZI); F.append(s)
    P = F[len(F) // 2].quantize(160, method=0, dither=0); F = [x.quantize(palette=P, dither=0) for x in F]
    F[0].save(AN + ad, save_all=True, append_images=F[1:], duration=20, loop=0, disposal=1); print(ad, len(F))
def kck(r): q = r.convert('RGBa').resize((W // 2, H // 2), Image.BOX).convert('RGBA'); a = q.getchannel('A').point(lambda v: 255 if v > 127 else 0); q.putalpha(a); return q
def sayfa():
    w, h = 2800, 2560; s = Image.new('RGB', (w, h), (238, 240, 239)); d = ImageDraw.Draw(s); yaz = lambda x, y, a, b=30: d.text((x, y), a, font=font(b, True), fill=YAZI)
    yaz(30, 14, 'Körmös yürüyüşü: v6 yüzüyle', 46)
    for i, n in enumerate(SEC):
        X, Y_ = i % 8 * 345 + 20, 90 + i // 8 * 400; d.rectangle((X, Y_, X + 335, Y_ + 390), fill=ZEMIN); d.line((X, Y_ + ZY - 12, X + 335, Y_ + ZY - 12), fill=KOYU, width=2); r = ac(K3, n).crop((42, 20, 388, 402)); s.paste(r, (X - 2, Y_ + 8), r); yaz(X + 8, Y_ + 4, str(i), 28)
    Y0 = 910; yaz(30, Y0, 'Yüz yakından', 38)
    for j, (r, x, y, ad) in enumerate(((v6, 212, 41, 'v6 (onaylı)'), (ac(K1, 62), 168, 51, 'video'), (ac(K2, 62), 168, 51, 'yerleştirilmiş'), (ac(K3, 62), 168, 51, 'yerleştirilmiş, keskin'))):
        X = 30 + j * 690; d.rectangle((X, Y0 + 100, X + 660, Y0 + 760), fill=ZEMIN); q = r.crop((x, y, x + 110, y + 110)).resize((660, 660), 0); s.paste(q, (X, Y0 + 100), q); yaz(X, Y0 + 56, ad)
    Y0 = 1700; yaz(30, Y0, 'Duruştan yürüyüşe: hangisi daha az sırıtıyor', 38)
    for j, (r, ad, k) in enumerate(((v6, 'v6 duruş', 1), (ac(K2, 62), 'yürüyüş, videonun yumuşaklığı', 0), (ac(K3, 62), 'yürüyüş, v6 keskinliği (önerilen)', 0))):
        X = 30 + j * 560; d.rectangle((X, Y0 + 100, X + 540, Y0 + 520), fill=ZEMIN); s.paste(r, (X + 20, Y0 + 125), r); yaz(X, Y0 + 60, ad, 26)
    g = Image.open('kormos/kormos_v6_goz_isik.png').convert('RGBA')
    for k, z in enumerate((ZEMIN, KY)):
        X, Y1 = 1730, Y0 + 100 + k * 215; d.rectangle((X, Y1, X + 1040, Y1 + 205), fill=z)
        for j, n in enumerate((None, 54, 62, 66)):
            r = v6.copy() if n is None else ac(K3, n)
            for t in range(1): q = kck(r); s.paste(q, (X + j * 250, Y1 + 5), q)
    yaz(1730, Y0 + 60, 'oyundaki boy: duruş ve yürüyüş', 26)
    Y0 = 2270; yaz(30, Y0, 'Göz ışığı katmanı, yürüyüş karelerinde', 38)
    for j, n in enumerate(SEC[::2]):
        X = 30 + j * 345; r = ac(K3, n); r.alpha_composite(Image.open(f'{AN}yurume_goz_isik/{n:03d}.png')); kx, ky = -44 + Y[n][1], 10 + Y[n][2]; q = r.crop((232 + kx, 70 + ky, 232 + kx + 84, 70 + ky + 56)).resize((330, 220), 0); d.rectangle((X, Y0 + 60, X + 330, Y0 + 280), fill=KY); s.paste(q, (X, Y0 + 60), q)
    s.save(AN + 'kormos_yurume_v2_serit.png')
if __name__ == '__main__': goz(); sayfa(); gif2(45, 'kormos_yurume_v2_45.gif', K3)
