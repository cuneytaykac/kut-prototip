"""Körmös boşta v3 yan yana GIF: solda bugünkü (v2, oyundaki), ortada A, sağda B. Üstte oyun boyu (kaynağın yarısı), altta onun 3 katı.
16,2 sn = v2'nin 9, A ve B'nin 4 tam nefesi: üçü aynı anda başlar, GIF dönünce hepsi dikişsiz sarar. Süreler 50 ms'nin katı: GIF'te yuvarlanmaz.
Çalıştırma (kul_bozkiri klasöründe): python tools/kormos_bosta_v3_gif.py"""
import json
from PIL import Image, ImageDraw
from duzeltme import font
from kormos_bosta_darbe import AN, ZEMIN, ac
KUT = (70, 30, 430, 385); TOPLAM = 16200
def oku(ad, klasor):
    J = json.load(open(AN + ad, encoding='utf-8'))['kareler']; return [ac(f'{AN}{klasor}/{k["kare"]:02d}.png') for k in J], [k['sure_ms'] for k in J]
SET = [('bugünkü (oyunda): 1,8 sn, dakikada 33', *oku('bosta_v2.json', 'bosta_kare_v2')),
       ('A, yavaş: 4,05 sn, dakikada 15', *oku('bosta_v3a.json', 'bosta_kare_v3a')),
       ('B, yavaş ve az: 4,05 sn, dakikada 15', *oku('bosta_v3b.json', 'bosta_kare_v3b'))]
def kare_at(F, M, t):
    t %= sum(M); i = 0
    while t >= M[i]: t -= M[i]; i += 1
    return i
def panel(f):
    z = Image.new('RGB', (360, 355), (188, 200, 200)); ImageDraw.Draw(z).rectangle((0, ZEMIN - 30, 360, 355), fill=(120, 130, 132))
    q = f.crop(KUT); z.paste(q, (0, 0), q); return z.resize((180, 178), Image.BOX)
ONB = [[panel(f) for f in F] for _, F, _ in SET]
PW = 560; W, Hh = PW * 3, 44 + 190 + 534 + 10
def sahne(idx):
    s = Image.new('RGB', (W, Hh), (40, 46, 50)); d = ImageDraw.Draw(s)
    for j, ((ad, _, _), i) in enumerate(zip(SET, idx)):
        x = j * PW + 10; d.text((x, 10), ad, font=font(21, True), fill=(240, 240, 235))
        p = ONB[j][i]; s.paste(p, (x + (540 - 180) // 2, 44)); s.paste(p.resize((540, 534), Image.NEAREST), (x, 44 + 190))
    return s
# değişim anları: üç dizinin kare sınırlarının birleşimi
anlar = sorted({0} | {k for _, _, M in SET for c in range(TOPLAM // sum(M) + 1) for k in (c * sum(M) + sum(M[:i]) for i in range(len(M))) if k < TOPLAM})
R, D = [], []
for a, b in zip(anlar, anlar[1:] + [TOPLAM]):
    R.append(sahne([kare_at(F, M, a) for _, F, M in SET])); D.append(b - a)
pal = Image.new('RGB', (W, Hh * 4)); [pal.paste(R[i], (0, Hh * j)) for j, i in enumerate((0, len(R) // 3, len(R) // 2, 2 * len(R) // 3))]
pal = pal.quantize(96, dither=0)
R = [r.quantize(palette=pal, dither=0) for r in R]
assert all(d % 10 == 0 for d in D)
R[0].save(AN + 'kormos_bosta_v3_yan_yana.gif', save_all=True, append_images=R[1:], duration=D, loop=0, disposal=1)
print(len(R), 'kare', sum(D), 'ms; en kısa', min(D), 'en uzun', max(D))
