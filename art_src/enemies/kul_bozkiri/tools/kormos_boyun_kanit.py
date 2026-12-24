"""Boyun düzeltmesinin kanıtı: önce / sonra, oyun boyu ve oyun hızı (sıradan 0,5; sert 0,55), iki yön.
Depo kökünde: python -B art_src/enemies/kul_bozkiri/tools/kormos_boyun_kanit.py <eski klasör> <yeni klasör> <çıktı klasörü>"""
import sys
from PIL import Image, ImageDraw
ESKI, YENI, C = sys.argv[1:4]; KL = dict(idle=(4, 3, 202, 344), walk=(6, 4, 187, 344), settle=(4, 2, 187, 344), attack=(4, 4, 314, 509), hurt=(4, 1, 202, 344), parry_reel=(5, 6, 314, 509))
IDL = [('idle', i, .15) for i in range(12)]; YUR = [('walk', (10 + i) % 24, 30.5 / 60 / 24) for i in range(72)]
VUR = list(zip(['attack'] * 14, range(14), (.09, .09, .09, .09, .09, .15, .05, .05, .1, .35, .15, .067, .067, .066)))
SAV = list(zip(['parry_reel'] * 7, (1, 2, 4, 6, 7, 8, 9), (.0167, .0667, .0167, .0167, .0333, .0333, .0333))) + list(zip(['parry_reel'] * 10, range(10, 20), (.09, .08, .08, .12, .09, .09, .11, .09, .11, .09))) + [('parry_reel', 20, .05), ('parry_reel', 21, .06)] + list(zip(['parry_reel'] * 5, (22, 23, 24, 7, 25), (.0167, .0333, .0833, .0833, .0667)))
VURUL = list(zip(['hurt'] * 4, range(4), (.06, .12, .06, .06)))
AKIS = IDL[:6] + YUR + VUR + IDL[:2] + [('parry_reel', 0, .08)] + SAV + IDL[:2] + VURUL + IDL[6:]
S = {k: {a: Image.open(f'{k}/{a}.png').convert('RGBA') for a in KL} for k in (ESKI, YENI)}; H = {}
def fig(k, ad, i, o, sag):
    if (k, ad, i, o, sag) not in H:
        a, b, x, y = KL[ad]; im = S[k][ad]; w, h = im.width // a, im.height // b; c = im.crop((i % a * w, i // a * h, i % a * w + w, i // a * h + h)).convert('RGBa'); n = (round(w * o), round(h * o))
        z = c.resize(n, Image.BOX if o == .5 else Image.BICUBIC).convert('RGBA'); H[k, ad, i, o, sag] = (z.transpose(0), n[0] - x * o, y * o) if sag else (z, x * o, y * o)
    return H[k, ad, i, o, sag]
W, HH, YER = 300, 290, 262
def zemin():
    g = Image.new('RGB', (W * 2, HH * 2)); d = ImageDraw.Draw(g)
    for y in range(HH): t = min(1, y / YER); c = tuple(round(a + (b - a) * t) for a, b in zip((186, 122, 88), (240, 190, 120))) if y < YER else (74, 50, 44); d.line((0, y, W * 2, y), fill=c); d.line((0, y + HH, W * 2, y + HH), fill=c)
    d.line((W, 0, W, HH * 2), fill=(40, 26, 24)); d.line((0, HH, W * 2, HH), fill=(40, 26, 24)); return g
Z = zemin()
def kare(ad, i, yazi=True):
    g = Z.copy()
    for r, (o, sag) in enumerate(((.5, False), (.55, True))):
        for s, k in enumerate((ESKI, YENI)):
            z, x, y = fig(k, ad, i, o, sag); c = Image.new('RGBA', (W, HH)); c.alpha_composite(z.crop((max(0, round(x - 150)), max(0, round(y - YER)), z.width, z.height)), (max(0, round(150 - x)), max(0, round(YER - y)))); g.paste(c, (s * W, r * HH), c)
            if yazi: ImageDraw.Draw(g).text((s * W + 8, r * HH + 6), ('ONCE' if s == 0 else 'SONRA') + (' / sert, saga donuk' if r else ''), fill=(40, 20, 14))
    return g
if __name__ == '__main__':
    F, T, t, son = [], [], 0., 0
    for ad, i, s in AKIS:
        t += s; n = round(t * 50) - son                      # GIF saati 20 ms: kısa kareler birikir, toplam süre oyununkiyle aynı
        if n <= 0: continue
        son += n; F.append(kare(ad, i)); T.append(n * 20)
    p = Image.new('RGB', (W * 2, HH * 8)); [p.paste(kare(a, i), (0, HH * 2 * j)) for j, (a, i) in enumerate((('idle', 0), ('walk', 6), ('attack', 6), ('parry_reel', 2)))]; pal = p.quantize(255)
    F = [f.quantize(palette=pal, dither=0) for f in F]; F[0].save(f'{C}/boyun_once_sonra.gif', save_all=True, append_images=F[1:], duration=T, loop=0, disposal=1); print(len(F), sum(T) / 1000, 'sn')
    L = [('idle', 0), ('walk', 6), ('attack', 0), ('attack', 4), ('attack', 6), ('parry_reel', 2), ('parry_reel', 13), ('parry_reel', 22), ('hurt', 1)]; o = Image.new('RGB', (190 * len(L), 2 * 262), (205, 150, 98))
    for j, (ad, i) in enumerate(L):
        for r, k in enumerate((ESKI, YENI)): z, x, y = fig(k, ad, i, .5, False); q = z.crop((round(x - 95), round(y - 250), round(x + 95), round(y + 12))); o.paste(q, (190 * j, 262 * r), q)
        ImageDraw.Draw(o).text((190 * j + 4, 3), f'{ad} {i}', fill=(40, 20, 14))
    o.save(f'{C}/boyun_oyun_boyu.png')
