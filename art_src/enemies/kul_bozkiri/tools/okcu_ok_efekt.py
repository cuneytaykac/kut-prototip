"""Okçu Körmös ok efektleri: yerel çizim, üretim referansı ve okunurluk denemesi. Kredisiz, yerel.
Ok v12'nin sadağındaki okla aynı: açık gri yaprak uç (koyu çizgili, iki tonlu), koyu ince gövde; tüy v12'de görünmüyor, aynı gri aileden eklendi.
Boy: ok 80 kaynak px = 10 birim; 1080p ekranda 40 px.

Çıktılar (okcu_kormos/ok_efekt/):
  ok_ucan.png, ok_kirik_on.png, ok_kirik_arka.png, ok_sapli.png   yerel piksel çizim, kaynak boyu (oyuna girebilir)
  ok_ince_<ad>.png         aynı parçaların 8 kat ince çizimi küçültülerek (ElevenLabs'in verebileceği ayrıntının üst sınırı, deneme)
  ok_referans_2048.png     Seedream'e verilecek referans: dört parça 12 kat, düz yeşil zemin, 1:1
  ok_efekt_sayfa.png       karşılaştırma ve 1080p okunurluk sayfası"""
import math, os
from PIL import Image, ImageDraw
from duzeltme import font
O = 'okcu_kormos/'; E = O + 'ok_efekt/'
YESIL = (3, 132, 53)
# v12 sadağındaki okun renkleri (okcu_v12_339_kesik.png, x 190-215, y 25-60)
CIZ, GOVDE_K, GOVDE_A = (21, 23, 26), (36, 39, 45), (71, 78, 86)
UC_K, UC_O, UC_A, UC_P = (99, 106, 113), (129, 135, 141), (139, 145, 150), (176, 182, 188)
TUY_K, TUY_A = (89, 97, 106), (119, 125, 131)
BOY = 80                                   # kaynak px
UC_BOY, UC_EN = 13, 7                      # v12'deki yaprak ucun ölçüsü (yaklaşık 13 x 7)
TUY_BOY = 14

def ok_cizgi(k=1, ince=False, kirik=None):
    """Yatay ok, uç solda. k: büyütme (ince çizim için 8). kirik: (x_kirik) -> iki parça döner. Dönüş: RGBA (boy*k+pay)."""
    W, H = (BOY + 4) * k, 11 * k; im = Image.new('RGBA', (W, H)); d = ImageDraw.Draw(im)
    cy = H / 2; x0 = 2 * k                          # ucun sivri ucu
    # gövde
    gx0, gx1 = x0 + (UC_BOY - 3) * k, x0 + BOY * k
    if ince:
        for i in range(-k, k):
            t = (i + k) / (2 * k); c = tuple(round(GOVDE_K[j] + (GOVDE_A[j] - GOVDE_K[j]) * (1 - abs(t - .35) * 1.6)) for j in range(3))
            d.line([(gx0, cy + i), (gx1, cy + i)], fill=c + (255,))
        for x in range(gx0, gx1, 3 * k):            # ağaç damarı
            d.line([(x, cy - k * .4), (x + k * 1.5, cy - k * .4)], fill=GOVDE_K + (255,))
    else:
        d.line([(gx0, cy - .5), (gx1, cy - .5)], fill=GOVDE_A + (255,)); d.line([(gx0, cy + .5), (gx1, cy + .5)], fill=GOVDE_K + (255,))
    # tüy (kuyrukta, üstte ve altta)
    tx1 = x0 + BOY * k - 1 * k; tx0 = tx1 - TUY_BOY * k
    for yon in (-1, 1):
        pts = [(tx0, cy + yon * k), (tx0 + 4 * k, cy + yon * 3.6 * k), (tx1, cy + yon * 3.6 * k), (tx1 - 2 * k, cy + yon * k)]
        d.polygon(pts, fill=(TUY_A if yon < 0 else TUY_K) + (255,)); d.line(pts[1:3], fill=GOVDE_K + (255,), width=k)   # dış kenar koyu
        if ince:
            for j in range(1, 9):                    # tüy telleri
                x = tx0 + j * (tx1 - tx0) / 9; d.line([(x, cy + yon * 1.2 * k), (x - 1.6 * k, cy + yon * 3.4 * k)], fill=(TUY_K if yon < 0 else TUY_A) + (255,))
    # yaprak uç
    ux = x0; L, Wd = UC_BOY * k, UC_EN * k / 2
    leaf = [(ux, cy), (ux + L * .45, cy - Wd), (ux + L, cy - Wd * .35), (ux + L, cy + Wd * .35), (ux + L * .45, cy + Wd)]
    d.polygon(leaf, fill=UC_O + (255,), outline=CIZ + (255,))
    d.polygon([(ux + k, cy), (ux + L * .45, cy - Wd + k), (ux + L - k, cy - Wd * .3)], fill=UC_A + (255,))
    if ince:
        d.line([(ux + k, cy), (ux + L - k, cy)], fill=UC_K + (255,), width=max(1, k // 3))     # orta damar
        d.polygon([(ux + 2 * k, cy - k * .4), (ux + L * .4, cy - Wd + 1.6 * k), (ux + L * .55, cy - Wd + 2.2 * k)], fill=UC_P + (255,))
    else:
        d.point([(ux + 4, cy - 1)], fill=UC_P + (255,)); d.line([(ux + 2, cy + 1), (ux + L - 2, cy + 1)], fill=UC_K + (255,))
    if kirik is None: return im
    kx = x0 + kirik * k                               # kırık yeri: kıymıklı kesik
    on, arka = im.crop((0, 0, kx + 2 * k, H)), im.crop((kx - 2 * k, 0, W, H))
    for parca, sag in ((on, True), (arka, False)):
        dp = ImageDraw.Draw(parca); w = parca.width
        for i, y in enumerate(range(int(cy - 2 * k), int(cy + 2 * k) + 1)):
            u = (2 * k if (i // max(1, k)) % 2 else k * .5)     # kıymık dişleri
            if sag: dp.line([(w - u, y), (w, y)], fill=(0, 0, 0, 0))
            else: dp.line([(0, y), (u, y)], fill=(0, 0, 0, 0))
    return on, arka

def kucult(im, k):
    """İnce çizimi kaynak boyuna indir: BOX, alfa eşiği 110 (yarı saydam kenar yok)."""
    r = im.resize((max(1, round(im.width / k)), max(1, round(im.height / k))), Image.BOX)
    r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 110 else 0)); return r

def dondur(im, a):
    return im.rotate(a, resample=Image.NEAREST, expand=True)

def sapli(ok, k=1):
    """Yere saplı ok: ucu ve gövdenin dörtte biri toprakta görünmez, 38 derece eğik, kuyruk yukarıda-sağda."""
    kes = ok.crop((24 * k, 0, ok.width, ok.height))            # görünen kısım (uç ve 22 px gövde toprakta)
    r = dondur(kes, 38); return r.crop(r.getbbox())          # toprağa giren uç solda-aşağıda, tüy sağda-yukarıda (oku atan sağda)

def parcalar(k=1, ince=False):
    ucan = ok_cizgi(k, ince); on, arka = ok_cizgi(k, ince, kirik=36)
    s = sapli(ok_cizgi(k, ince), k)
    if ince:
        ucan, on, arka, s = (kucult(x, k) for x in (ucan, on, arka, s))
    return {'ucan': ucan, 'kirik_on': dondur(on, 24), 'kirik_arka': dondur(arka, -31), 'sapli': s}

def tasi(im, k): return im.resize((im.width * k, im.height * k), Image.NEAREST)
def kirp(im): return im.crop(im.getbbox())

if __name__ == '__main__':
    os.makedirs(E, exist_ok=True)
    PIK = {a: kirp(v) for a, v in parcalar().items()}; INC = {a: kirp(v) for a, v in parcalar(8, True).items()}
    for a in PIK: PIK[a].save(E + f'ok_{a}.png'); INC[a].save(E + f'ok_ince_{a}.png')
    print({a: PIK[a].size for a in PIK}, {a: INC[a].size for a in INC})
    # --- Seedream referansı: 2048 kare, yeşil, dört parça 12 kat (nearest), aralarında bol boşluk
    R = Image.new('RGB', (2048, 2048), YESIL)
    yer = {'ucan': (538, 300), 'kirik_on': (300, 860), 'kirik_arka': (1150, 820), 'sapli': (730, 1380)}
    for a, (x, y) in yer.items():
        b = tasi(PIK[a], 12); R.paste(b, (x, y), b)
    R.save(E + 'ok_referans_2048.png')
    # --- sayfa
    BG, YAZI, ACIK = (41, 46, 61), (232, 234, 238), (200, 204, 210)
    s = Image.new('RGB', (2400, 1500), BG); d = ImageDraw.Draw(s)
    d.text((20, 12), 'Okçu Körmös ok efektleri: yerel çizim ve okunurluk (kredisiz). Ok 80 kaynak px = 10 birim = 1080p\'de 40 ekran px.', font=font(26, True), fill=YAZI)
    d.text((20, 50), 'Ok v12\'nin sadağındaki ok: açık gri yaprak uç, koyu ince gövde; tüy v12\'de görünmüyor, aynı griden eklendi. Turkuaz yok (soğuk gri; göz ışığı ayrı katman).', font=font(18), fill=ACIK)
    def sira(y, baslik, D, k, zemin=None):
        d.text((20, y), baslik, font=font(20, True), fill=YAZI); x = 20; y += 34; h = 0
        for a in ('ucan', 'kirik_on', 'kirik_arka', 'sapli'):
            b = tasi(D[a], k); kutu = Image.new('RGBA', (b.width + 16, b.height + 16), zemin or (200, 168, 92, 255)); kutu.alpha_composite(b, (8, 8))
            s.paste(kutu, (x, y)); d.text((x, y + kutu.height + 4), {'ucan': 'uçan', 'kirik_on': 'kırık: ön', 'kirik_arka': 'kırık: arka', 'sapli': 'yere saplı'}[a], font=font(15), fill=ACIK)
            x += kutu.width + 30; h = max(h, kutu.height)
        return y + h + 34
    y = sira(100, 'A) Yerel piksel çizim, 6 kat büyütülmüş', PIK, 6)
    y = sira(y + 10, 'B) Aynı parçalar 8 kat ince çizilip küçültüldü (ElevenLabs\'in verebileceği ayrıntının üst sınırı), 6 kat', INC, 6)
    # 1080p: kaynak yarıya iner; sahne karesi üstünde, okçu ve çırakla
    d.text((20, y + 10), 'C) 1080p\'de gerçek boy (büyütme yok, 1 piksel = 1 ekran pikseli), altın sahne: üstte A, altta B. Sağda aynısı 3 kat.', font=font(20, True), fill=YAZI)
    y += 46
    # sahne GIF'i 960 x 540 = 1080p'nin yarısı: 2 kat büyütülünce 1080p (yer çizgisi 1080p'de y 868); sahnedeki çırak ve
    # ilk Körmös'ün üstüne bizimkiler konur
    sahne = Image.open('../../../design/ui/preview/kul_bozkiri/hareketli/h2_bozkir_v2.gif').convert('RGBA').resize((1920, 1080), Image.NEAREST)
    sahne = sahne.crop((300, 588, 940, 888)); zemin = 280
    def yarim(im):
        r = im.resize((max(1, im.width // 2), max(1, im.height // 2)), Image.BOX); r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 110 else 0)); return r
    okcu = Image.open(O + 'v12_poz/c_diz_gerili.png').convert('RGBA'); okcu.alpha_composite(Image.open(O + 'v12_poz/c_diz_gerili_isik.png').convert('RGBA'))
    okcu = kirp(yarim(okcu)); cirak = Image.open('../../character/player_demirci/hedef_294.png').convert('RGBA'); cirak = kirp(cirak); cirak = cirak.resize((cirak.width // 2, cirak.height // 2), Image.BOX)
    for i, D in enumerate((PIK, INC)):
        sc = sahne.copy(); sc.alpha_composite(okcu, (528, zemin - okcu.height)); sc.alpha_composite(cirak, (262, zemin - cirak.height))
        ok_y = zemin - 78                                 # 19,5 birim = 156 kaynak = 78 ekran px
        u = yarim(D['ucan']); sc.alpha_composite(u, (420, ok_y - u.height // 2))
        o, a = yarim(D['kirik_on']), yarim(D['kirik_arka']); sc.alpha_composite(o, (330, ok_y - 34)); sc.alpha_composite(a, (360, ok_y - 14))
        sp = yarim(D['sapli']); sc.alpha_composite(sp, (200, zemin - sp.height + 2))
        s.paste(sc, (20, y + i * 310)); s.paste(tasi(sc.crop((190, 180, 490, 280)), 3), (700, y + i * 310))
    s = s.crop((0, 0, 2400, y + 620)); s.save(E + 'ok_efekt_sayfa.png'); print(s.size)
