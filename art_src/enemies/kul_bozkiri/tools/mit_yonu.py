"""kormos/mit_yonu.png: eldeki birleşik Körmös değişmeden, üç mit yönü yalnız yazı ve okla. Üretim yok, figüre çizim yok."""
import json
from PIL import Image, ImageDraw
from duzeltme import font, ZEMIN, YAZI
from kes import K
from taslak import ok
KL = K + 'kormos/'; SOLUK = (90, 94, 100)
# (başlık, yazı satırları, figürde hedef nokta (çizim px), taraf, satır yüksekliği)
YON = [('1 · Erlik’in Damgalısı (öneri)', 'Yeraltının hanına ait, damgalanmış bir savaşçı. Beğenilen beden aynen okunur.', [
    ('KARA DEMİR SAÇ ÖRGÜSÜ', ['tepeden sırta inen, bilek kalınlığında', 'tek örgü; kel baş gider'], (194, 26), 'sag', 60),
    ('OMUZDA ERLİK’İN DAMGASI', ['yuvarlak kubbe yerine üst üste üç levha;', 'üstünde aşınmış, açık gri kabartma:', 'aşağı bakan yarım ay ve kısa bir çizgi'], (244, 82), 'sag', 230),
    ('KUŞAK VE KEÇE ETEK', ['geniş kuşak, yakın kalçada yumruk', 'kadar demir toka; dize inen yırtmaçlı keçe'], (205, 163), 'sag', 420),
    ('YARIM AY BALTA', ['önde yarım ay ağız, arkada kazma ucu;', 'başın altında kara at kılı püskül'], (30, 50), 'sol', 120),
    ('DEMİR TABAN', ['çıplak kül ayağın üstüne,', 'dize yakın, düz, ağır demir çizme'], (132, 296), 'sol', 480)]),
 ('2 · Demir Börklü', 'Eski bir bozkır ordusundan kalma er. En tarihî duran yön.', [
    ('SİVRİ DEMİR BÖRK', ['koni miğfer, tepesinde kısa at kılı;', 'yüz ve dişler açık kalır'], (182, 8), 'sag', 60),
    ('PUL ZIRH OMUZLUK', ['iri demir pullar, üç sıra;', 'küçük pul ekranda gürültü olur'], (244, 82), 'sag', 220),
    ('PUL ZIRH ETEK', ['kuşaktan dize iki yan parça,', 'ortada keçe'], (205, 190), 'sag', 400),
    ('AYNI BALTA, PÜSKÜLSÜZ', ['düz ağızlı bozkır baltası,', 'arkada kazma ucu'], (30, 50), 'sol', 120),
    ('KEÇE DOLAK VE DEMİR ÇİZME', ['bacakta sargı, altında demir çizme'], (132, 290), 'sol', 480)]),
 ('3 · Destan Devi', 'Yakut destanındaki yeraltı savaşçısı abaası. En yabancı, en çok değişen yön.', [
    ('DAĞINIK DEMİR SAÇ', ['kalın, sert, kırık tutamlar;', 'başın çevresinde dikenli bir yığın'], (184, 10), 'sag', 60),
    ('TEK GÖZ', ['alnın ortasında, donmuş göl gibi', 'mat ve düz bir göz'], (171, 41), 'sag', 220),
    ('BALYOZ KOL', ['yakın önkol ve yumruk bir kat daha iri,', 'demirle kaplı; omuz demiri kalkar'], (262, 150), 'sag', 400),
    ('YARIM AY BALTA', ['Erlik’in baltası, kaba dövülmüş'], (30, 50), 'sol', 120),
    ('DEMİR TABAN', ['ayağın altında kalın demir levha'], (132, 300), 'sol', 480)])]
if __name__ == '__main__':
    j = json.load(open(KL + 'katman/katman.json')); f = Image.new('RGBA', tuple(j['tuval']))
    for a in j['sira_arkadan_one']: f.alpha_composite(Image.open(KL + f'katman/{a}.png').convert('RGBA'))
    f = f.crop(f.getbbox()); F = f.resize((f.width * 2, f.height * 2), 0)
    W, H = 2160, 850; s = Image.new('RGB', (W, 170 + H * 3), (238, 240, 240)); d = ImageDraw.Draw(s)
    d.text((40, 20), 'Körmös: daha mitimsi görünüş için üç yön', font=font(52, True), fill=YAZI)
    d.text((40, 96), 'Üç panelde de aynı, eldeki figür var; hiçbir şey eklenmedi. Yazılar neyin geleceğini söyler. Göğüs ışığı yok, renk soğuk gri.', font=font(27), fill=SOLUK)
    for i, (ad, alt, L) in enumerate(YON):
        u = 170 + i * H; d.text((40, u), ad, font=font(40, True), fill=YAZI); d.text((40, u + 52), alt, font=font(27), fill=SOLUK)
        d.rectangle((0, u + 100, W, u + H - 30), fill=ZEMIN); fx, fy = 760, u + 120; s.paste(F, (fx, fy), F)
        for b, sat, (hx, hy), taraf, y in L:
            x = 40 if taraf == 'sol' else 1530; Y = u + 110 + y
            d.text((x, Y), b, font=font(28, True), fill=(176, 36, 30))
            for k, t in enumerate(sat): d.text((x, Y + 38 + k * 34), t, font=font(27), fill=YAZI)
            en = max(d.textlength(t, font=font(27)) for t in sat); en = max(en, d.textlength(b, font=font(28, True)))
            ok(d, (x + en + 14, Y + 40) if taraf == 'sol' else (x - 14, Y + 40), (fx + hx * 2, fy + hy * 2))
    s.save(KL + 'mit_yonu.png'); print(s.size, f.size)
