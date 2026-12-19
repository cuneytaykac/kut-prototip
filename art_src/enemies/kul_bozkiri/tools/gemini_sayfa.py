"""kormos/gemini/gemini_degerlendirme.png ve dört GIF."""
from PIL import Image, ImageDraw
from gemini_kare import *
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from taslak import kucuk
SOLUK = (90, 94, 100); KOYUG = ((92, 99, 105), (40, 42, 48)); kirp = lambda o: o.crop(o.getbbox())
BAS = {'01_bosta': 'Boşta', '04_hazirlik': 'Hazırlık', '05_isabet': 'İsabet', '06_toparlanma': 'Toparlanma', '07_darbe': 'Darbe (aynalandı)', '08_sersem': 'Sersemleme', '09_cokus': 'Çöküş', '10_yerde': 'Yerde (×1,10)'}
def gif(ad, dizi, C, cir):
    """Solda oyundaki boyun 3 katı, sağda oyundaki boy; çırak ölçek için durur."""
    kare = []
    for a, ms in dizi:
        w = Image.new('RGBA', (680, 440), (150, 157, 161, 255)); ImageDraw.Draw(w).rectangle((0, AYAK, 680, 440), fill=(84, 88, 95, 255))
        w.paste(cir, (30, AYAK - cir.height), cir); w.alpha_composite(C[a], (155, 0))
        f = w.resize((340, 220), Image.BOX); s = Image.new('RGB', (1380, 660), (238, 240, 240)); s.paste(f.convert('RGB').resize((1020, 660), 0), (0, 0)); s.paste(f.convert('RGB'), (1030, 440))
        d = ImageDraw.Draw(s); d.text((1035, 20), BAS[a].split(' (')[0], font=font(40, True), fill=YAZI); d.text((1035, 75), f'{ms} ms', font=font(30), fill=SOLUK); d.text((1035, 400), 'oyundaki boy', font=font(24), fill=SOLUK)
        kare.append(s)
    top = Image.new('RGB', (1380, 660 * len(kare))); [top.paste(k, (0, i * 660)) for i, k in enumerate(kare)]; P = top.quantize(255, Image.MEDIANCUT)
    q = [k.quantize(palette=P, dither=Image.NONE) for k in kare]; q[0].save(G + f'gif_{ad}.gif', save_all=True, append_images=q[1:], duration=[m for _, m in dizi], loop=0, disposal=1)
def ortusme(a, b):
    A, B = (im.getchannel('A') for im in (a, b)); say = lambda m: m.histogram()[255]; return say(ImageChops.darker(A, B)) / say(ImageChops.lighter(A, B))
if __name__ == '__main__':
    H, S, C, M = hepsi(); cir = kirp(Image.open(K + '../../character/player_demirci/hedef_294.png').convert('RGBA'))
    for a, im in C.items(): im.save(G + f'kormos_g_{a}.png')
    M.save(G + 'migfer_deneme_bosta.png'); B = '01_bosta'
    gif('saldiri', [(B, 500), ('04_hazirlik', 600), ('05_isabet', 100), ('06_toparlanma', 800), (B, 500)], C, cir)
    gif('darbe', [(B, 600), ('07_darbe', 120)], C, cir); gif('sersem', [(B, 500), ('07_darbe', 120), ('08_sersem', 1100)], C, cir)
    gif('olum', [(B, 500), ('07_darbe', 120), ('09_cokus', 400), ('10_yerde', 1200)], C, cir)
    for x, y in (('01_bosta', '04_hazirlik'), ('04_hazirlik', '05_isabet'), ('05_isabet', '06_toparlanma'), ('06_toparlanma', '01_bosta'), ('01_bosta', '07_darbe'), ('07_darbe', '08_sersem'), ('08_sersem', '01_bosta'), ('07_darbe', '09_cokus'), ('09_cokus', '10_yerde')): print(x, y, round(ortusme(C[x], C[y]) * 100))
    W = 3240; s = Image.new('RGB', (W, 3700), (238, 240, 240)); d = ImageDraw.Draw(s); n = 40
    d.text((n, 18), 'Körmös, senin Gemini duruşların: kesildi, piksele indirildi, çırakla dizildi', font=font(54, True), fill=YAZI)
    d.text((n, 94), 'Figür yeniden çizilmedi. Hepsi aynı ölçek ve aynı ayak çizgisinde, kahve tonlar soğutuldu. Yürüme kareleri yok.', font=font(29), fill=SOLUK)
    def serit(y, t, yz, gok=ZEMIN, yr=KOYU): d.rectangle((0, y, W, t + 90), fill=gok); d.rectangle((0, t, W, t + 90), fill=yr); d.text((n, y - 52), yz, font=font(34, True), fill=YAZI)
    for r in range(2):
        t = 620 + r * 510; serit(210 + r * 510 + (0 if r else 0), t, '1. Sekiz duruş, çizim boyunda (Körmös 312, çırak 294 px)' if r == 0 else '')
        koy(s, cir, 60, t)
        for i, a in enumerate(list(C)[r * 4:r * 4 + 4]): s.paste(C[a], (260 + i * 735, t - AYAK), C[a]); d.text((330 + i * 735, t + 46), BAS[a], font=font(28, True), fill=(235, 237, 238))
    t = 2130; serit(1400, t, '2. Pikselleştirme, iki kat büyük: hangisi çırağın diline uyuyor?'); x = n
    c2 = lambda im: im.resize((im.width * 2, im.height * 2), 0); U = [(H[B]['yakin'], 'A. En yakın komşu', 'tırtıklı çizgi, 6.960 renk'), (H[B]['alan'], 'B. Alan ortalaması', 'yumuşak, hafif bulanık, 11.398 renk'), (C[B], 'C. Alan + 56 renk (öneri)', 'soğuk renk, sekiz karede tek palet'), ]
    koy(s, c2(cir), x, t); d.text((x, t + 100), 'Çırak', font=font(30, True), fill=YAZI); d.text((x, t + 140), '57 renk', font=font(26), fill=SOLUK); x += 330
    for im, b, alt in U: koy(s, c2(kirp(im)), x, t); d.text((x, t + 100), b, font=font(30, True), fill=YAZI); d.text((x, t + 140), alt, font=font(26), fill=SOLUK); x += 590
    koy(s, c2(kirp(M)), x + 120, t); d.text((x + 120, t + 100), '3. Miğfer denemesi: boynuz ve tuğ yok', font=font(30, True), fill=(176, 36, 30)); d.text((x + 120, t + 140), 'yalnız bu karede, yerelde, kredisiz', font=font(26), fill=SOLUK)
    for j, (gok, yr) in enumerate(((ZEMIN, KOYU), KOYUG)):
        t = 2640 + j * 290; serit(t - 200, t, '4. Oyundaki boy: çırak 147 px, Körmös 156 px; altta düz gölge' if j == 0 else '', gok, yr); koy(s, kucuk(cir), 60, t)
        for i, a in enumerate(C): q = kucuk(C[a]); s.paste(q, (170 + i * 375, t - AYAK // 2), q)
    t = 3250; serit(3030, t, ''); g = lambda im: (lambda z: (z.putalpha(im.getchannel('A')), z)[1])(Image.new('RGBA', im.size, (24, 25, 29, 255))); koy(s, kucuk(g(cir)), 60, t)
    for i, a in enumerate(C): q = kucuk(g(C[a])); s.paste(q, (170 + i * 375, t - AYAK // 2), q)
    s.crop((0, 0, W, 3350)).save(G + 'gemini_degerlendirme.png')
