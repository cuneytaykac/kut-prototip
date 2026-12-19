"""Balta vuruşu hazırlık sayfası ve yürüyüşten duruşa geçiş GIF'i."""
import sys
from PIL import Image, ImageDraw
from duzeltme import font, ZEMIN, KOYU, YAZI
import kormos_vurus as V
import kormos_yurume_dongu as D
AN = 'kormos/anim/'; K = (176, 52, 40); TRK = (0, 130, 130); cir = Image.open('../../character/player_demirci/hedef_294.png').convert('RGBA'); cir = cir.crop(cir.getbbox())
def sayfa():
    w, h = 3000, 2330; s = Image.new('RGB', (w, h), (238, 240, 239)); d = ImageDraw.Draw(s); yaz = lambda x, y, a, b=30, c=YAZI: d.text((x, y), a, font=font(b, True), fill=c)
    yaz(40, 18, 'Körmös balta vuruşu: hazırlık (video üretilmedi)', 48); yaz(40, 84, 'Kaba çizim yalnız hareketi anlatır. Kareyi ve kolları video verecek.', 28, K)
    A = (('bas', 'Başlangıç', 0), ('ust', 'En üst, donar', 45), ('isabet', 'İsabet', 60), ('sapli', 'Saplı', 65), ('sok', 'Söker', 130)); P = 584; Y = 140
    for i, (k, ad, _) in enumerate(A):
        X = 40 + i * P; d.rectangle((X, Y, X + P - 10, Y + 660), fill=ZEMIN); g = Y + 616; d.rectangle((X, g, X + P - 10, Y + 660), fill=KOYU); r = Image.open(f'{AN}kormos_vurus_kaba_{i + 1}_{k}.png'); q = r.crop((10, 0, 584, 640))
        if i in (2, 3): d.rectangle((X + 15, g - 360, X + 335, g - 1), fill=(236, 205, 198), outline=K, width=3); s.paste(cir, (X + 15 - cir.width // 2 + 60, g - cir.height), cir.point(lambda v: v)) if i == 2 else 0
        s.paste(q, (X, Y), q); yaz(X + 12, Y + 8, f'{i + 1}. {ad}', 34)
        if i in (2, 3): d.line((X + 15, g + 18, X + 335, g + 18), fill=(255, 255, 255), width=4); [d.line((x, g + 8, x, g + 28), fill=(255, 255, 255), width=4) for x in (X + 15, X + 335)]; yaz(X + 345, g + 2, '40 birim', 26, (255, 255, 255))
    Y = 850; yaz(40, Y, 'Süre', 40); x0, px = 40, 1.94; z = 0
    for ms, ad, c in ((450, 'Kaldırır 450 ms', (93, 108, 124)), (150, 'Donar 150', TRK), (100, 'İner 100', K), (600, 'Saplı 600 ms (açık)', (126, 132, 138)), (200, 'Söker 200', (93, 108, 124))):
        a, b = x0 + z * px, x0 + (z + ms) * px; d.rectangle((a, Y + 60, b - 4, Y + 130), fill=c); yaz(a + 10, Y + 76, ad, 26 if ms > 100 else 24, (255, 255, 255)); z += ms
    for t in KARE_BAS: d.line((x0 + t * px, Y + 134, x0 + t * px, Y + 158), fill=YAZI, width=4)
    d.rectangle((x0, Y + 166, x0 + 700 * px, Y + 176), fill=(40, 200, 200)); yaz(40, Y + 182, 'Çizgiler: 14 karenin başladığı anlar. Turkuaz şerit: gözler yanar.', 26)
    Y = 1110; yaz(40, Y, 'Başlangıç karesi: duruş iki seçenekte aynı, fark çizimde', 40)
    for j, (f, ad) in enumerate((('bas_a', '(a) v6 duruşu'), ('bas_b', '(b) yürüyüş videosunun 2. karesi'), ('bas', 'Önerilen: (a), yüzü belirgin'))):
        X = 40 + j * 985; im = Image.open(f'{AN}kormos_vurus_{f}.png'); s.paste(im.crop((300, 540, 940, 1260)).resize((480, 540), 1), (X, Y + 110)); s.paste(im.crop((616, 556, 766, 706 + 30)).resize((450, 540), 0), (X + 490, Y + 110)); yaz(X, Y + 62, ad, 32)
    Y = 1790; yaz(40, Y, 'Balta atlaması: duruşa geçiş kareleri videoda zaten var (kredisiz)', 40)
    for j, n in enumerate((74, 76, 78, 80, 82, 84, 86, 88, None)):
        X = 40 + j * 325; r = V.oku('birlesik') if n is None else Image.open(f'{V.GD}{n:03d}.png'); d.rectangle((X, Y + 60, X + 315, Y + 470), fill=ZEMIN); r = r.crop((45, 20, 400, 411)); r = r.resize((315, 347), 1); s.paste(r, (X, Y + 110), r); yaz(X + 8, Y + 66, 'v6 duruş' if n is None else f'kare {n}', 24)
    s.save(AN + 'kormos_vurus_hazirlik.png')
KARE_BAS = [0, 90, 180, 270, 360, 450, 600, 650, 700, 800, 1150, 1300, 1367, 1433]
def gecis_gif():
    v6 = V.oku('birlesik'); ac = lambda n: Image.open(f'{AN}yurume_kare_v2_keskin/{n:03d}.png'); w, h = 1100, 430; F = []; hz = 245 / .68
    def an(ms, gecisli):
        """kare ve gidilen yol: bir tur yürür, durur."""
        T = 680; x = min(ms, T) * hz / 1000
        if ms < T: f = ms / T * 24; return ac([n for n in D.SEC if n - 50 <= f + 1e-6][-1]), x
        if not gecisli: return v6, x
        f = 74 + (ms - T) / 1000 * 35.3
        if f >= 90: return v6, x + 80
        return Image.open(f'{V.GD}{min(88, int(f) // 2 * 2):03d}.png'), x + min(80, (f - 74) * 10.2)
    for k in range(95):
        s = Image.new('RGB', (w, h * 2), ZEMIN); d = ImageDraw.Draw(s)
        for j in (0, 1): g = h * j + 395; d.rectangle((0, g, w, h * j + h), fill=KOYU); r, x = an(k * 20, j); s.paste(r, (round(520 - x), g - min(388, r.getbbox()[3]) if k >= 34 else g - 388), r); d.text((20, h * j + 10), ('Doğrudan duruşa: balta atlar', 'Videodaki geçiş kareleriyle')[j], font=font(30, True), fill=YAZI)
        F.append(s)
    P = F[40].quantize(128, method=0, dither=0); F = [x.quantize(palette=P, dither=0) for x in F]; F[0].save(AN + 'kormos_gecis_deneme.gif', save_all=True, append_images=F[1:], duration=20, loop=0, disposal=1)
if __name__ == '__main__': sayfa(); gecis_gif()
