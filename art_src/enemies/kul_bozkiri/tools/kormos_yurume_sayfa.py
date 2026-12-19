"""kormos_yurume_hazirlik.png: kaba anahtar duruşlar, çırak, adım cetveli, kare çizgisi."""
from PIL import Image, ImageDraw
from duzeltme import font, ZEMIN, KOYU, YAZI
from kormos_yurume import *
cir = Image.open('../../character/player_demirci/hedef_294.png').convert('RGBA'); cir = cir.crop(cir.getbbox())
W, H = 2200, 1250; s = Image.new('RGB', (W, H), (238, 240, 239)); d = ImageDraw.Draw(s); KIRMIZI = (176, 52, 40); MAVI = (70, 92, 150)
d.text((40, 24), 'Körmös yürüyüşü: hazırlık', font=font(48, True), fill=YAZI)
d.text((40, 88), 'Kaba duruşlar: eldeki parçalar döndürüldü. Oyuna girmez; gerçek kareler videodan gelecek.', font=font(28), fill=YAZI)
T = 640; d.rectangle((0, 190, W, T), fill=ZEMIN); d.rectangle((0, T, W, T + 10), fill=KOYU)
R = [ciz(x) for x in DURUS]; AD = ('Temas', 'Geçiş', 'Temas, öteki ayak', 'Geçiş'); KARE = ('kare 0', 'kare 4', 'kare 8', 'kare 12')
for i, r in enumerate(R):
    X = 10 + i * 440; s.paste(r, (X - 40, T - 371), r); d.text((X + 130, 142), AD[i], font=font(30, True), fill=YAZI)
    d.text((X + 190, T + 18), KARE[i], font=font(26), fill=YAZI)
s.paste(cir, (1920, T - cir.height), cir); d.text((1930, 142), 'Çırak', font=font(30, True), fill=YAZI)
for i in (0, 2):     # adım boyu oku
    c = 10 + i * 440 - 40 + M; y = T + 66
    d.line((c - h, y, c + h, y), fill=KIRMIZI, width=5)
    for x in (c - h, c + h): d.line((x, y - 12, x, y + 12), fill=KIRMIZI, width=5)
    d.text((c - 118, y + 14), 'bir adım 18 birim', font=font(28, True), fill=KIRMIZI)
# zaman çizgisi
Y = 830; d.text((40, Y - 58), 'Bir döngü: 16 kare, 0,80 sn, 36 birim yol (hız 45 birim/sn)', font=font(32, True), fill=YAZI)
g = (W - 80) / 16
for k in range(16):
    x = 40 + k * g; f = k % 8; renk = KIRMIZI if f == 0 else (214, 160, 92) if f in (1, 2) else MAVI if f == 4 else (170, 178, 182)
    d.rectangle((x + 2, Y, x + g - 3, Y + 70), fill=renk); d.text((x + g / 2, Y + 35), str(k), font=font(28, True), fill=(255, 255, 255) if f in (0, 4) else YAZI, anchor='mm')
for i, (c, t) in enumerate(((KIRMIZI, 'temas: topuk basar'), ((214, 160, 92), 'ağırlık çöker, gövde en alçak'), (MAVI, 'geçiş: gövde en yüksek'), ((170, 178, 182), 'ara kareler'))):
    x = 40 + i * 540; d.rectangle((x, Y + 92, x + 28, Y + 120), fill=c); d.text((x + 40, Y + 86), t, font=font(26), fill=YAZI)
# hız seçeneği
Y = 1010; d.text((40, Y), 'Aynı video, iki hız (adım boyu aynı, ayak kaymaz)', font=font(32, True), fill=YAZI)
for i, (v, c, t) in enumerate(((45, .80, 'bugünkü tarif, çevik yürüyüş'), (36, 1.0, 'daha ağır ve heybetli'))):
    y = Y + 62 + i * 74; d.rectangle((40, y, 40 + 1000 * c, y + 44), fill=(MAVI, KOYU)[i]); d.text((56, y + 3), f'{v} birim/sn: döngü {c:.2f} sn'.replace('.', ','), font=font(28, True), fill=(255, 255, 255)); d.text((1070, y + 3), t, font=font(28), fill=YAZI)
s.save(AN + 'kormos_yurume_hazirlik.png')
