"""kormos/el_govde_v1.png ve el_govde_karsilastirma.png. Figür yeniden çizilmez; balta yapıştırılmaz.
Kullanım: python tools/el_govde.py KUBBE_Y AYAK_Y (ham resimde kubbe tepesi, sivri uç hariç, ve taban)"""
import sys
from gemini_kare import *
import gemini_kes
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from taslak import kucuk
kirp = lambda o: o.crop(o.getbbox()); SOLUK = (90, 94, 100)
def ham():
    r, g, b = Image.open(K + 'kormos/el_govde_v1_ham.png').convert('RGB').split(); m = ImageChops.lighter(r, b); f = ImageChops.subtract(g, m); t = f.getpixel((20, 20))
    a = f.point(lambda v: 255 if v < 24 else (0 if v > t * .85 else int(255 * (t * .85 - v) / (t * .85 - 24)))); g = ImageChops.darker(g, m)
    return Image.merge('RGBa', [ImageChops.darker(c, a) for c in (r, g, b)] + [a])
if __name__ == '__main__':
    ust, alt = map(int, sys.argv[1:3]); T = ham(); k = 312 / (alt - ust)
    q = T.resize((round(T.width * k), round(T.height * k)), Image.BOX); a = q.getchannel('a').point(lambda v: 255 if v > 127 else 0); q = q.convert('RGBA'); q.putalpha(a); q = kirp(lekeler(q, 40))
    H, S, C, M = hepsi(); P = palet(S.values(), 56); biz = paletle(kontrast(soguk(q)), P); biz.save(K + 'kormos/el_govde_v1.png')
    gem = kirp(M); cir = kirp(Image.open(K + '../../character/player_demirci/hedef_294.png').convert('RGBA')); print(gem.size, biz.size, sayi(biz), round(fark(biz), 1))
    W = 2700; s = Image.new('RGB', (W, 1700), (238, 240, 240)); d = ImageDraw.Draw(s); Tb = 1290
    d.text((40, 18), 'Körmös gövdesi: ElevenLabs, senin Gemini resmin referansla', font=font(54, True), fill=YAZI)
    d.text((40, 94), 'Aynı ölçek ve ayak çizgisi. Gövde bilerek silahsız: balta ayrı üretilecek. Ham resim en sağda.', font=font(29), fill=SOLUK)
    d.rectangle((0, 215, W, Tb), fill=ZEMIN); d.rectangle((0, Tb, W, Tb + 16), fill=KOYU); R = T.convert('RGBA'); R = R.crop(R.getchannel('A').point(lambda v: 255 if v > 127 else 0).getbbox()); R = R.resize((round(R.width * k * 3), round(R.height * k * 3)), Image.LANCZOS)
    for im, x, ad, z in ((gem, 30, 'GEMİNİ, miğferi sade', 3), (cir, 900, 'ÇIRAK', 3), (biz, 1260, 'YENİ GÖVDE, piksele indirilmiş', 3), (R, 2080, 'YENİ GÖVDE, ham', 1)):
        d.text((x + 10, 160), ad, font=font(34, True), fill=YAZI); koy(s, im.resize((im.width * z, im.height * z), 0), x, Tb)
    d.text((40, 1335), 'Oyundaki boy (çırak 147 px, Körmös 156 px): sırayla Gemini, çırak, yeni gövde; yanda düz gölge', font=font(32, True), fill=YAZI)
    for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((92, 99, 105), (40, 42, 48)))):
        x0 = 40 + j * 1320; t = 1395; d.rectangle((x0, t, x0 + 1290, t + 230), fill=gok); d.rectangle((x0, t + 230, x0 + 1290, t + 255), fill=yr)
        for i, im in enumerate((gem, cir, biz)):
            g = Image.new('RGBA', im.size, (24, 25, 29, 255)); g.putalpha(im.getchannel('A')); X = (0, 180, 270)[i]; koy(s, kucuk(im), x0 + 50 + X, t + 230); koy(s, kucuk(g), x0 + 690 + X, t + 230)
    s.crop((0, 0, W, 1690)).save(K + 'kormos/el_govde_karsilastirma.png')
