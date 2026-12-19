"""Yürüme döngüsü: 24 karelik tur (50–73), içinden 16 kare; adım ölçümü, kare şeridi, GIF'ler. Kareler olduğu gibi; yalnız bütün hâlinde yerleştirilir.
Çıktı: kormos/anim/kormos_yurume_{serit.png,45.gif,36.gif}, dongu.json"""
import json, sys
from PIL import Image, ImageDraw
from duzeltme import font, ZEMIN, KOYU, YAZI
AN = 'kormos/anim/'; D = AN + 'yurume_kare/'; A0, TUR = 50, 24; W, H = 539, 411
SEC = [A0 + k // 2 * 3 + k % 2 for k in range(16)]; SEC[13] = 70      # 0,1,3,4,6,7…: ortalama 1,5 kare ara; 69'un çizmesi bulanık, yerine 70
oku = lambda n: Image.open(f'{D}{n:03d}.png')
def kay(a, b, x0, x1, y0, y1):
    """Çizme parçasının bir karedeki kayması (px): en az fark."""
    p, q = oku(a).load(), oku(b).load(); iy = None
    for dy in range(-6, 4):
        for dx in range(-4, 24):
            t = 0
            for y in range(y0, y1):
                for x in range(x0, x1):
                    c = p[x, y]; e = q[x + dx, y + dy] if 0 <= x + dx < W and 0 <= y + dy < H else (0, 0, 0, 0)
                    t += 300 if bool(c[3]) != bool(e[3]) else abs(c[0] - e[0]) + abs(c[1] - e[1]) + abs(c[2] - e[2]) if c[3] else 0
            if iy is None or t < iy[0]: iy = (t, dx, dy)
    return iy[1:]
def izle(n0, n1, kutu):
    x0, x1, y0, y1 = kutu; o = []
    for n in range(n0, n1):
        dx, dy = kay(n, n + 1, x0, x1, y0, y1); o.append((dx, dy)); x0 += dx; x1 += dx; y0 += dy; y1 += dy
    return o
YOL = 10.2 * TUR            # bir turda yerdeki ayağın geri gidişi: uzak 9,25, yakın 11,1 px/kare; ortalaması (kaynak px)
ZY = 388                    # zemin çizgisi: uzak ayak 383–376, yakın ayak 396–382 arasında basıyor
def gif(hiz, ad, tur=4):
    sure = YOL / (hiz * 8); cir = Image.open('../../character/player_demirci/hedef_294.png').convert('RGBA'); cir = cir.crop(cir.getbbox()); w, h = 1560, 470; F = []
    for t in range(round(sure * tur * 50)):
        s = Image.new('RGB', (w, h), ZEMIN); d = ImageDraw.Draw(s); g = 430; d.rectangle((0, g, w, h), fill=KOYU)
        for x in range(0, w, 128): d.line((x, g, x, g + 12), fill=(150, 155, 160), width=3)           # 16 birimlik çentik
        s.paste(cir, (30, g - cir.height), cir); z = t / 50; f = z / sure % 1 * TUR; k = max(i for i in range(16) if SEC[i] - A0 <= f + 1e-6); r = oku(SEC[k])
        s.paste(r, (round(w - 400 - z * hiz * 8), g - ZY), r); d.text((20, 12), f'{hiz} birim/sn, tur {sure:.2f} sn'.replace('.', ','), font=font(34, True), fill=YAZI); F.append(s)
    P = F[len(F) // 2].quantize(128, method=0, dither=0); F = [x.quantize(palette=P, dither=0) for x in F]
    F[0].save(AN + ad, save_all=True, append_images=F[1:], duration=20, loop=0, disposal=1); print(ad, round(sure, 3), len(F))
def serit():
    w, h = 2800, 2010; s = Image.new('RGB', (w, h), (238, 240, 239)); d = ImageDraw.Draw(s); K = (176, 52, 40)
    d.text((30, 16), 'Körmös yürüyüşü: videodan 16 kare', font=font(46, True), fill=YAZI)
    for i, n in enumerate(SEC):
        X, Y = i % 8 * 345 + 20, 90 + i // 8 * 400; d.rectangle((X, Y, X + 335, Y + 390), fill=ZEMIN); d.line((X, Y + ZY - 12, X + 335, Y + ZY - 12), fill=KOYU, width=2); r = oku(n); s.paste(r.crop((42, 20, 388, 402)), (X - 2, Y + 8), r.crop((42, 20, 388, 402))); d.text((X + 8, Y + 4), f'{i}', font=font(28, True), fill=K)
    Y = 910; d.text((30, Y), 'Yüz değişti', font=font(38, True), fill=K); v6 = Image.open('kormos/kormos_v6_birlesik.png').convert('RGBA')
    def yuz(r, x, ad):
        b = r.getbbox(); c = r.load(); tx = next(x for x in range(W) if c[x, b[1]][3]); q = r.crop((tx - 45, b[1] - 4, tx + 55, b[1] + 96)).resize((500, 500), 0); d.rectangle((x, Y + 100, x + 500, Y + 600), fill=ZEMIN); s.paste(q, (x, Y + 100), q); d.text((x, Y + 56), ad, font=font(30, True), fill=YAZI)
    yuz(v6, 30, 'Kabul edilen v6'); yuz(oku(62), 560, 'Videodan')
    d.text((1120, Y), 'İki adım eşit değil', font=font(38, True), fill=K)
    for j, (n, a, b, ad) in enumerate(((60, 156, 316, 'uzak ayak önde: 20 birim'), (72, 187, 264, 'yakın ayak önde: 10 birim'))):
        X = 1120 + j * 420; d.rectangle((X, Y + 100, X + 400, Y + 600), fill=ZEMIN); r = oku(n); s.paste(r, (X - 30, Y + 130), r); d.text((X, Y + 56), ad, font=font(30, True), fill=YAZI); y = Y + 560
        d.line((X - 30 + a, y, X - 30 + b, y), fill=K, width=6); [d.line((X - 30 + q, y - 12, X - 30 + q, y + 12), fill=K, width=6) for q in (a, b)]
    d.text((1990, Y), 'Duruş ve yürüyüş', font=font(38, True), fill=YAZI)
    for j, (r, ad) in enumerate(((v6, 'v6 duruş'), (oku(62), 'yürüyüş'))):
        X = 1990 + j * 400; d.rectangle((X, Y + 100, X + 385, Y + 600), fill=ZEMIN); s.paste(r, (X - 40 + (0 if j else -20), Y + 130), r); d.text((X, Y + 56), ad, font=font(30, True), fill=YAZI)
    Y = 1560; d.text((30, Y), 'Oyundaki boy', font=font(38, True), fill=YAZI)
    for k, z in enumerate((ZEMIN, (62, 68, 75))):
        X = 30 + k * 1380; d.rectangle((X, Y + 60, X + 1350, Y + 420), fill=z)
        for i in range(0, 16, 2):
            r = oku(SEC[i]).convert('RGBa').resize((W // 2, H // 2), Image.BOX).convert('RGBA'); q = r.getchannel('A').point(lambda v: 255 if v > 127 else 0); s.paste(r.convert('RGB'), (X - 20 + i // 2 * 167, Y + 200), q)
    s.save(AN + 'kormos_yurume_serit.png')
if __name__ == '__main__':
    json.dump({'tur': [A0, A0 + TUR - 1], 'kareler': SEC, 'sure_payi': [(b - a) for a, b in zip(SEC, SEC[1:] + [A0 + TUR])], 'tur_yolu_px': YOL, 'zemin_y': ZY}, open(AN + 'dongu.json', 'w'), indent=1)
    if 0: serit(); gif(45, 'kormos_yurume_45.gif'); gif(36, 'kormos_yurume_36.gif')      # v1 çıktıları durur; v2 için kormos_yurume_v2_sayfa.py
