"""Önce/sonra yakın plan: kormos_vurus_v1_duzeltme.png"""
import json
from PIL import Image, ImageDraw
from duzeltme import font
AN = 'kormos/anim/'; YE = AN + 'yedek_duzeltme_oncesi/'; W, H = 360, 300; s = Image.new('RGB', (W * 6, 2280), (200, 210, 208)); d = ImageDraw.Draw(s); y = 0
def bas(t):
    global y; d.rectangle((0, y, s.width, y + 40), fill=(40, 46, 50)); d.text((12, y + 6), t, font=font(24, True), fill=(240, 240, 235)); y += 40
def sira(L, ad):
    global y
    for i, (f, k) in enumerate(L): r = Image.open(f).convert('RGBA').crop(k).resize((W - 4, H - 4), 0); s.paste(r, (i * W, y), r); d.text((i * W + 6, y + 4), ad if i == 0 else '', font=font(22, True), fill=(180, 30, 20))
    y += H
v = 'vurus_kare/'; bas('Balta ağzı: 6., 7., 8., 9., 10., 11. kare'); A = [(f'{v}{i:02d}.png', (30, 530, 150, 630) if i < 11 else (50, 530, 170, 630)) for i in range(6, 12)]; sira([(YE + f, k) for f, k in A], 'Önce'); sira([(AN + f, k) for f, k in A], 'Sonra')
bas('Boyun ve kürk: 6., 7., 8., 9., 10., 11. kare'); A = [(f'{v}{i:02d}.png', (x, yy, x + 168, yy + 140)) for i, x, yy in ((6, 198, 360), (7, 198, 360), (8, 198, 360), (9, 198, 360), (10, 202, 356), (11, 222, 336))]; sira([(YE + f, k) for f, k in A], 'Önce'); sira([(AN + f, k) for f, k in A], 'Sonra')
bas('Kuşak: v6 | yürüyüş 50, 62 | geçiş 82 | vuruş 3, 9'); A = [('yurume_kare_v4/050.png', (190, 160, 310, 260)), ('yurume_kare_v4/062.png', (180, 160, 300, 260)), ('gecis_kare_v2/082.png', (205, 165, 325, 265)), (v + '03.png', (295, 420, 415, 520)), (v + '09.png', (300, 440, 420, 540))]; v6 = ('kormos/kormos_v6_birlesik.png', (215, 165, 335, 265)); sira([v6] + [(YE + f, k) for f, k in A], 'v6 / Önce'); sira([v6] + [(AN + f, k) for f, k in A], 'v6 / Sonra')
bas('Önerilen balta izi: tepeden (5. kare) yere (6. kare), kesen kenarın yolu'); J = json.load(open(AN + 'vurus.json', encoding='utf-8'))['balta_izi']['agiz']; t = Image.new('RGBA', (640, 640))
for i, o in ((5, 90), (6, 255)): r = Image.open(f'{AN}{v}{i:02d}.png').convert('RGBA'); r.putalpha(r.getchannel('A').point(lambda q: q * o // 255)); t.alpha_composite(r)
q = ImageDraw.Draw(t); q.line([tuple(p) for p in J], fill=(205, 60, 30, 255), width=3); [q.ellipse((a - 5, b - 5, a + 5, b + 5), fill=(205, 60, 30, 255)) for a, b in J]
t = t.crop((0, 130, 640, 640)).resize((418, 333)); s.paste(t, (20, y + 4), t); [d.text((470 + i // 4 * 300, y + 30 + i % 4 * 44), f'{i + 1}.  {a}, {b}', font=font(28, True), fill=(40, 46, 50)) for i, (a, b) in enumerate(J)]
s.crop((0, 0, s.width, y + 345)).save(AN + 'kormos_vurus_v1_duzeltme.png')
