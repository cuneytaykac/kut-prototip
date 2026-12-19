"""Yürüyüşten duruşa geçiş (74–88), yürüyüş v4 ile aynı çizim: yarı keskin gövde, dönmeyen v6 başı, uçan sağ zincir ucu silinir. Çıktı gecis_kare_v2/, gecis_goz_isik_v2/, gecis_v2.json"""
import json, os, sys
from multiprocessing import Pool
from PIL import Image
import kormos_yurume_v3 as V
import kormos_yurume_kare as K
from kormos_yurume_v3 import AN, H, W, Z
GEC = [74, 76, 78, 80, 82, 84, 86, 88]; C2, G2 = AN + 'gecis_kare_v2/', AN + 'gecis_goz_isik_v2/'
# uçan zincir: kutu + korunan topuz (bkz. kormos_yuz.zincir)
Z.ZIN.update({76: ((340, 238, 362, 246), (364, 224, 11)), 78: ((367, 204, 382, 238), (364, 219, 11)), 80: ((368, 202, 392, 234), (366, 224, 11)), 82: ((369, 200, 400, 230), (370, 233, 10)), 84: ((369, 200, 400, 230), (371, 238, 10))})
def yol():
    Y = json.load(open(AN + 'gecis_bas_yeri.json')); P = [Y[str(n)][1:3] for n in GEC]; N = len(P); o = []
    for i in range(N):                                        # 1-2-1 yumuşatma, çift piksel
        a, b, c = P[max(0, i - 1)], P[i], P[min(N - 1, i + 1)]; o.append(tuple(2 * round((a[j] + 2 * b[j] + c[j]) / 8) for j in (0, 1)))
    o[-1] = (44, -10); return P, o
ZEM = [383, 381, 379, 377, 375, 373, 372, 371]; YOL = [18, 36, 20, 36, 18, 21, 0, 0]; SURE = 56      # yürüyüşle aynı hız: 2 video karesi
def gif():
    import kormos_yurume_v4 as V4; from PIL import ImageDraw; from duzeltme import font, ZEMIN, KOYU, YAZI
    Y = [V.yarim(Image.open(f'{V4.V4}{n:03d}.png').convert('RGBA')) for n in V.T]; G = [V.yarim(Image.open(f'{C2}{n:03d}.png').convert('RGBA')) for n in GEC]; v6 = V.yarim(Image.open('kormos/kormos_v6_birlesik.png').convert('RGBA')); F = []
    w, h = 900, 222; U = 30.5 * 8 * 45 / 45; bas = 2 * U
    def yer(t, gec):                                            # t ms -> kare, x (kaynak px), zemin
        tur = 30.5 / 45 * 1000; T0 = 2 * tur
        if t < T0: return Y[int(t / tur * 24) % 24], t / tur * U, 383
        t -= T0
        if not gec: return v6, bas, 371
        i = int(t / SURE)
        return (G[i], bas + sum(YOL[:i]), ZEM[i]) if i < 8 else (v6, bas + sum(YOL), 371)
    for k in range(150):
        s = Image.new('RGB', (w, h * 2), ZEMIN); d = ImageDraw.Draw(s)
        for j, (ad, g) in enumerate((('Geçişsiz: yürüyüşten duruşa atlar', 0), ('Geçiş kareleriyle', 1))):
            y = h * j + 206; d.rectangle((0, y, w, h * j + h), fill=KOYU); [d.line((x, y, x, y + 6), fill=(150, 155, 160), width=2) for x in range(0, w, 64)]
            r, x, z = yer(k * 20, g); s.paste(r, (round(560 - x / 2), y - z // 2), r); d.text((10, h * j + 6), ad, font=font(22, True), fill=YAZI)
        F.append(s)
    P = F[90].quantize(160, method=0, dither=0); F = [x.quantize(palette=P, dither=0) for x in F]; F[0].save(AN + 'kormos_gecis_v2.gif', save_all=True, append_images=F[1:], duration=20, loop=0, disposal=1)
def bir(a):
    n, (dx, dy), (hx, hy) = a; y = Image.open(f'{AN}yurume_kare/{n:03d}.png').convert('RGBA'); k = Image.open(f'{AN}yurume_kare_keskin/{n:03d}.png').convert('RGBA')
    m = Image.blend(k.convert('RGB'), y.convert('RGB'), .5); m = Image.composite(m, k.convert('RGB'), Image.composite(y.getchannel('A'), Image.new('L', (W, H)), k.getchannel('A'))); m.putalpha(k.getchannel('A'))
    Z.BAS = V.baslik(V.BAS0, hx - dx, hy - dy, 0); o = Z.bas_koy(m, dx, dy); s = Z.zincir(o, n)
    p = o.load()
    for g in K.parcalar(bytearray(1 if t[3] else 0 for t in o.get_flattened_data()), W, H)[1:]:
        for q in g: p[q % W, q // W] = (0, 0, 0, 0)
    o.save(f'{C2}{n:03d}.png'); g = Image.new('RGBA', (W, H)); g.paste(V.GOZ, (Z.KX + hx, Z.KY + hy)); g.save(f'{G2}{n:03d}.png'); return n, s, o.getbbox()
if __name__ == '__main__' and sys.argv[1:] == ['gif']: gif()
elif __name__ == '__main__':        # dikkat: kareleri baştan yazar; ardından kormos_kusak.py yaz gerekir (yedeği de yenile)
    [os.makedirs(d, exist_ok=True) for d in (C2, G2)]; P, o = yol(); print('ölçülen', P, '\nbaş', o)
    with Pool(6) as po: [print(*r) for r in po.map(bir, list(zip(GEC, P, o)))]
    json.dump({'tuval': [W, H], 'not': 'zemin_y: oyunda yere oturan satır (yürüyüş 383, duruş 371); yol_px: kareden sonrakine geçerken gövdenin dünyada ilerlemesi (kaynak px, 8 = 1 birim), basan ayak kaymasın diye',
               'kareler': [{'kare': n, 'bas': [Z.KX + h[0], Z.KY + h[1]], 'gozler': [[round(x + Z.KX + h[0], 1), round(y + Z.KY + h[1], 1)] for x, y in ((243.7, 93.0), (257.5, 91.5))], 'zemin_y': z, 'yol_px': yo, 'sure_ms': SURE} for n, h, z, yo in zip(GEC, o, ZEM, YOL)]}, open(AN + 'gecis_v2.json', 'w', encoding='utf-8'), indent=1, ensure_ascii=False)
    gif()
    s = Image.new('RGB', (8 * 300, 2 * 300 + 400), (200, 210, 208))
    for i, n in enumerate(GEC):
        for j, d in enumerate(('gecis_kare/', 'gecis_kare_v2/')): r = Image.open(f'{AN}{d}{n:03d}.png').crop((325, 175, 400, 250)).resize((300, 300), 0); s.paste(r, (i * 300, j * 300), r)
        r = Image.open(f'{C2}{n:03d}.png').crop((160, 35, 310, 195)).resize((300, 320), 0); s.paste(r, (i * 300, 620), r)
    s.save('C:/Users/User/AppData/Local/Temp/claude/s/970872726185/scratchpad/gec.png')
