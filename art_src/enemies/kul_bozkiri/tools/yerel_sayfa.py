"""kormos/yerel_ornek_v1.png: yerel taslak sayfası."""
from yerel_ornek import *
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from taslak import kucuk
kirp = lambda o: o.crop(o.getbbox()); ac = lambda n: Image.open(KL + n).convert('RGBA'); R = {k: ac(f'yerel_ornek_{k}.png') for k in set(SA + SB)}
A, B = ust(R, SA), ust(R, SB); e = Image.new('RGBA', TUV)
for k in ('govde', 'cizme_uzak', 'cizme_yakin', 'silah', 'eller', 'omuz_demiri'): e.alpha_composite(ac(f'katman/{k}.png'))
F = [('TAŞ DEV (eski)', kirp(e)), ('ÇIRAK', kirp(Image.open(K + '../../character/player_demirci/hedef_294.png').convert('RGBA'))), ('A: çıplak gövdeli ölü savaşçı', kirp(A)), ('B: kürk yaka ve dikenli omuzluk', kirp(B))]
W = 60 + sum(im.width * 2 + 60 for _, im in F); s = Image.new('RGB', (W, 2240), (238, 240, 240)); d = ImageDraw.Draw(s); T = 930
d.text((40, 18), 'Körmös: yerel taslak', font=font(50, True), fill=YAZI); d.text((40, 84), 'Eldeki resimlerden kesilip elle düzeltildi. Yeni üretim yok, oyuna alınmaz.', font=font(27), fill=(90, 94, 100))
d.rectangle((0, 190, W, T), fill=ZEMIN); d.rectangle((0, T, W, T + 12), fill=KOYU); x = 40
for ad, im in F: d.text((x, 142), ad, font=font(31, True), fill=YAZI); koy(s, im.resize((im.width * 2, im.height * 2), 0), x, T); x += im.width * 2 + 60
d.text((40, 970), 'Yakından (çizim boyunun dört katı): A yüz, A gövde, B üst beden', font=font(31, True), fill=YAZI); x = 40
for im, k in ((A, (228, 36, 318, 166)), (A, (214, 130, 364, 260)), (B, (214, 36, 364, 166))):
    q = im.crop(k); q = q.resize((q.width * 4, q.height * 4), 0); d.rectangle((x, 1020, x + q.width, 1020 + q.height), fill=ZEMIN); s.paste(q, (x, 1020), q); x += q.width + 30
d.text((40, 1575), 'Oyundaki boy ve düz gölge, aynı sırayla', font=font(31, True), fill=YAZI); P = W // 2 - 50
for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((92, 99, 105), (40, 42, 48)))):
    x0 = 40 + j * (P + 20)
    for r in (0, 1):
        t = 1630 + r * 300; d.rectangle((x0, t, x0 + P, t + 270), fill=gok); d.rectangle((x0, t + 262, x0 + P, t + 280), fill=yr); X = x0 + 30
        for _, im in F:
            g = Image.new('RGBA', im.size, (24, 25, 29, 255)); g.putalpha(im.getchannel('A')); q = kucuk(g if r else im); koy(s, q, X, t + 262); X += q.width + 40
s.save(KL + 'yerel_ornek_v1.png'); print(s.size)
