"""kormos/karsilastirma_v1.png: kullanıcının ürettirdiği Körmös, çırak, bizim ürettiğimiz (ham ve soğuk renk)."""
from PIL import Image, ImageDraw
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from kormos_parca import *
from kullanici_kes import bosta
from taslak import kucuk
SOLUK = (90, 94, 100)
def soguk(c, x=0, y=0):
    """Yalnız renk tonu: pembe ten kül griye, mavi demir mavimsi kara demire. Biçim aynı."""
    R, G, B, a = c; L = lum(c)
    if B - R > 8: v = L * .92; n = (v * .95, v, v * 1.10)
    elif R - B > 4 and L > 95: v = L * .90; n = (v * .985, v, v * .985)
    else: n = (L * .97, L, L * 1.04)
    return tuple(int(max(0, min(255, q))) for q in n) + (a,)
kirp = lambda o: o.crop(o.getbbox())
if __name__ == '__main__':
    o = kes_yesil('olu_savasci_v1_ham.png', 400); b = Image.new('RGBA', o[0].size)
    for q in o: b.alpha_composite(q)
    ham = kirp(indir(b, 312 / 1812)); biz = kirp(indir(b, 312 / 1812, soguk)); biz.save(KL + 'olu_savasci_v1.png')
    kul = kirp(indir(bosta(), 312 / 538)); cir = kirp(Image.open(K + '../../character/player_demirci/hedef_294.png').convert('RGBA'))
    W = 2960; s = Image.new('RGB', (W, 1870), (238, 240, 240)); d = ImageDraw.Draw(s)
    d.text((40, 18), 'Körmös karşılaştırması: seninki ve bizimki', font=font(54, True), fill=YAZI)
    d.text((40, 94), 'Hepsi aynı ölçekte. Seninkinin yalnız zemini kaldırıldı. Bizimkinde yalnız renk soğutuldu; ham hâli en sağda.', font=font(29), fill=SOLUK)
    T = 1290; d.rectangle((0, 215, W, T), fill=ZEMIN); d.rectangle((0, T, W, T + 16), fill=KOYU)
    for im, x, ad in ((kul, 30, 'SENİN ÜRETTİRDİĞİN'), (cir, 940, 'ÇIRAK'), (biz, 1330, 'BİZİMKİ (Seedream 5 Lite)'), (ham, 2180, 'BİZİMKİ, ham renk')):
        d.text((x + 10, 160), ad, font=font(34, True), fill=YAZI); q = im.resize((im.width * 3, im.height * 3), 0); koy(s, q, x, T)
    d.text((40, 1335), 'Oyundaki boy (çırak 147 px, Körmös 156 px): açık ve koyu zemin, düz gölge · sırayla seninki, çırak, bizimki', font=font(32, True), fill=YAZI)
    for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((92, 99, 105), (40, 42, 48)))):
        x0 = 40 + j * 1450; t = 1395; d.rectangle((x0, t, x0 + 1410, t + 230), fill=gok); d.rectangle((x0, t + 230, x0 + 1410, t + 255), fill=yr)
        for i, im in enumerate((kul, cir, biz)):
            koy(s, kucuk(im), x0 + 40 + (0, 190, 280)[i], t + 230); g = Image.new('RGBA', im.size, (24, 25, 29, 255)); g.putalpha(im.getchannel('A')); koy(s, kucuk(g), x0 + 760 + (0, 190, 280)[i], t + 230)
    s.crop((0, 0, W, 1690)).save(KL + 'karsilastirma_v1.png'); print(kul.size, biz.size, cir.size, b.getbbox())
