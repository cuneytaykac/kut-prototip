"""Okçu yürüyüş videosu (okcu_yurume_v1.mp4, 97 kare, 640 x 640): yeşili siler, her karede boy, kök ve ayakları ölçer,
döngü için en çok benzeyen kare çiftini bulur; 339 ölçeğe indirip temas sayfası ve GIF yapar. Kareler v12'nin 48 renklik paletine eşlenir. Kredisiz, yerel.
okcu_kormos klasöründen: python ../tools/okcu_yurume_video.py
Çıktılar (anim/): okcu_yurume_v1_temas.png, okcu_yurume_v1_aday.gif (video hızı), okcu_yurume_v1_aday_yavas.gif (4 kat yavaş),
okcu_yurume_v1_olcu.json, yurume_v1_339/NNN.png (339 ölçek, tuval 539 x 411, zemin 371, kök x 266)."""
import glob, json, os
from PIL import Image, ImageDraw, ImageChops
import sys; sys.path.insert(0, '../tools')
from duzeltme import font
A = 'anim/'; K = A + 'yurume_v1_kare/'
TUVAL, ZEMIN, KOK = (539, 411), 371, 266
V12 = Image.open('okcu_v12_339_kesik.png').convert('RGBA')        # boy 347 (yay ucu dahil)
_renk = sorted({p[:3] for p in V12.get_flattened_data() if p[3]})                    # v12 ortak paleti (48 renk)
PAL = Image.new('P', (1, 1)); PAL.putpalette([c for p in _renk for c in p] + [0] * (768 - 3 * len(_renk)))

def anahtar(im):
    """Yeşil zemin: g, r ve b'nin büyüğünden 28'den fazla yüksekse zemin. Kenarda yeşil sızıntısı yarı yarıya grilenir."""
    im = im.convert('RGB'); px = im.load(); w, h = im.size
    a = Image.new('L', im.size, 0); ap = a.load(); o = Image.new('RGBA', im.size); op = o.load()
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]
            if g - max(r, b) > 28: continue
            if g > max(r, b) + 8: g = (max(r, b) + g) // 2               # yeşil saçak
            op[x, y] = (r, g, b, 255)
    return o

def olc(o):
    bb = o.getbbox(); al = o.getchannel('A')
    # ayak tabanı: en alt satır; kök: kalça hizasında (boyun %58'i) gövde ortası
    y_kalca = int(bb[1] + (bb[3] - bb[1]) * .58)
    satir = [x for x in range(bb[0], bb[2]) if al.getpixel((x, y_kalca))]
    return dict(kutu=bb, boy=bb[3] - bb[1], kalca_x=(min(satir) + max(satir)) / 2 if satir else None)

if __name__ == '__main__':
    fs = sorted(glob.glob(K + '*.png')); n = len(fs)
    O = [anahtar(Image.open(f)) for f in fs]; M = [olc(o) for o in O]
    # ölçek: 0. kare v12 başlangıç karesidir -> boyu v12'nin boyuna eşitle
    k = V12.height / M[0]['boy']
    print('olcek', round(k, 4), 'kare0 boy', M[0]['boy'], [m['boy'] for m in M[::8]])
    # 339 ölçek: zemin 371, kök x 266 (0. karenin kalça ortası köke)
    kx0 = M[0]['kalca_x']; zemin_v = max(m['kutu'][3] for m in M[:3])
    os.makedirs(A + 'yurume_v1_339', exist_ok=True); K339 = []
    for i, o in enumerate(O):
        w = round(o.width * k); r = o.resize((w, w), Image.BOX); r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0))
        al = r.getchannel('A'); r = r.convert('RGB').quantize(palette=PAL, dither=Image.Dither.NONE).convert('RGBA'); r.putalpha(al)   # v12'nin 48 rengine (yeşil saçak gider)
        t = Image.new('RGBA', TUVAL); t.alpha_composite(r, (round(KOK - M[i]['kalca_x'] * k), ZEMIN - r.getbbox()[3]))   # her kare kendi kalça ortasıyla köke, en alt çizmesiyle zemine (yürüyüşte bir ayak hep yerde)
        t.save(A + f'yurume_v1_339/{i:03d}.png'); K339.append(t)
    # döngü: i ile i+p arası gölge farkı (yalnız yürüyüş bölgesi 12..86)
    def fark(a, b):
        x = a.getchannel('A').point(lambda v: 255 if v else 0); y = b.getchannel('A').point(lambda v: 255 if v else 0)
        return sum(1 for v in ImageChops.difference(x, y).getdata() if v)
    adaylar = []
    for p in range(24, 36):
        for i in range(12, 87 - p):
            adaylar.append((fark(K339[i], K339[i + p]), i, p))
    adaylar.sort(); en = adaylar[:6]; print('en iyi (fark, bas, periyot)', en)
    _, b0, p = en[0]
    boylar = [ZEMIN - K339[i].getbbox()[1] for i in range(n)]
    kayma = [round((m['kalca_x'] - kx0) * k, 1) for m in M]; taban = [round((m['kutu'][3] - zemin_v) * k, 1) for m in M]
    print('kalca kaymasi 339 px', kayma[::6]); print('taban', taban[::6])
    json.dump(dict(kalca_kaymasi_339=kayma, taban_339=taban, olcek=k, boy_kare0=M[0]['boy'], boy_339=boylar, dongu=dict(bas=b0, periyot=p, fark_px=en[0][0]), adaylar=en),
              open(A + 'okcu_yurume_v1_olcu.json', 'w'), indent=1, default=list)
    # temas sayfası: bütün kareler 339 ölçekte yarıya (oyun boyu), döngü kareleri çerçeveli; altta v12
    k2 = 0.5; cols = 13; cw, ch = 140, 215
    s = Image.new('RGB', (cols * cw + 20, ((n + cols - 1) // cols) * (ch + 18) + 80), (41, 46, 61)); d = ImageDraw.Draw(s)
    d.text((10, 8), f'Okçu yürüyüş v1: 97 kare, 339 ölçekte, ekranda oyun boyu (yarı). Sarı çerçeve: seçilen döngü {b0}–{b0 + p - 1} ({p} kare).', font=font(18, True), fill=(235, 236, 238))
    for i, t in enumerate(K339):
        c = t.crop((60, 0, 480, 411)).resize((210, 206), Image.BOX); c.putalpha(c.getchannel('A').point(lambda v: 255 if v > 127 else 0))
        x, y = 10 + (i % cols) * cw, 44 + (i // cols) * (ch + 18)
        kutu = Image.new('RGBA', (cw - 6, ch - 6), (200, 168, 92, 255)); kutu.alpha_composite(c.crop((35, 0, 35 + cw - 6, 206)), (0, ch - 6 - 206))
        s.paste(kutu, (x, y + 18)); d.text((x, y), str(i), font=font(14, True), fill=(255, 230, 90) if b0 <= i < b0 + p else (200, 204, 210))
        if b0 <= i < b0 + p: d.rectangle((x - 2, y + 16, x + cw - 4, y + ch + 13), outline=(255, 210, 60), width=2)
    s.save(A + 'okcu_yurume_v1_temas.png')
    # GIF: döngü, 339 ölçek, altın zemin, video hızı (42 ms) ve 4 kat yavaş
    def gif(ad, ms):
        kar = []
        for i in range(b0, b0 + p):
            g = Image.new('RGBA', TUVAL, (200, 168, 92, 255)); g.alpha_composite(K339[i]); ImageDraw.Draw(g).line((0, ZEMIN, 539, ZEMIN), fill=(90, 70, 40))
            kar.append(g.convert('RGB').quantize(128))
        kar[0].save(A + ad, save_all=True, append_images=kar[1:], duration=ms, loop=0)
    gif('okcu_yurume_v1_aday.gif', 42); gif('okcu_yurume_v1_aday_yavas.gif', 168)
    print('boy 339 (min, max)', min(boylar[10:88]), max(boylar[10:88]))
