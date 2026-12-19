"""Vuruşun gösterimi: gif | serit | bas | olc"""
import json, sys
from PIL import Image, ImageDraw
import kormos_yurume_v3 as V
from duzeltme import font, ZEMIN, KOYU, YAZI
AN = 'kormos/anim/'; J = json.load(open(AN + 'vurus.json', encoding='utf-8')); KK = J['kareler']; ORTA, YER = J['govde_orta_x'], J['zemin_y']
kare = lambda i: Image.open(f'{AN}vurus_kare/{i:02d}.png').convert('RGBA')
def govde(i, isik): r = kare(i); r.alpha_composite(Image.open(f'{AN}vurus_goz_isik/{i:02d}.png').convert('RGBA')) if isik else None; return r
def sahne(g, w, h, kf, t, ad, cir, tb, yz):
    """kf: vuruş karesi ya da None (duruş). Gövde ortası x=400; çırak 40 birim önde (160 ekran pikseli), yüzü Körmös'e."""
    s = Image.new('RGB', (w, h), ZEMIN); d = ImageDraw.Draw(s); d.rectangle((0, g, w, h), fill=KOYU); X = 400
    for b in range(0, 100, 10):
        x = X - b * 4
        if x > 0: d.line((x, g, x, g + (14 if b == 40 else 6)), fill=(230, 190, 60) if b == 40 else (150, 155, 160), width=2)
    for y in range(40, g, 12): d.line((X - 160, y, X - 160, y + 5), fill=(190, 140, 30), width=2)
    d.text((X - 176, g + 15), '40 birim', font=font(15, True), fill=(230, 190, 60)); i = int(t / 80) % len(cir); s.paste(cir[i], (X - 160 - 72, g - tb), cir[i])
    r = DUR if kf is None else GV[kf]; s.paste(r, (X - ORTA // 2, g - YER // 2), r); d.text((10, 6), ad, font=font(22, True), fill=YAZI); d.text((10, 34), yz, font=font(18, False), fill=YAZI); return s
def gif():
    global GV, DUR
    GV = [V.yarim(govde(k['kare'], k['goz_isigi'])) for k in KK]; v = Image.new('RGBA', (640, 640)); v.paste(Image.open('kormos/kormos_v6_birlesik.png').convert('RGBA'), tuple(J['v6_kayma'])); DUR = V.yarim(v)
    cir = cirak(); tb = max(c.getbbox()[3] for c in cir); w, h, g = 620, 366, 322; Z = [(None, 500)] + [(k['kare'], k['sure_ms']) for k in KK] + [(None, 500)]; F = []
    top = sum(z for _, z in Z)
    def an(t):
        for k, z in Z:
            if t < z: return k
            t -= z
        return None
    for f in range(0, 2 * top, 20):
        a = an(f % top); b = an(f / 2); ad = lambda k: 'duruş' if k is None else 'kaldırış' if k < 6 else 'İSABET' if k < 8 else 'saplı, açık' if k < 11 else 'toparlanma'
        s = Image.new('RGB', (w * 2, h)); s.paste(sahne(g, w, h, a, f, 'Oyun hızı', cir, tb, ad(a)), (0, 0)); s.paste(sahne(g, w, h, b, f / 2, 'Yarı hız', cir, tb, ad(b)), (w, 0)); F.append(s)
    pk = Image.new('RGB', (w * 2, h * 2)); pk.paste(F[20], (0, 0)); pk.paste(F[60], (0, h)); P = pk.quantize(200, method=0, dither=0); F = [x.quantize(palette=P, dither=0) for x in F]
    F[0].save(AN + 'kormos_vurus_v1.gif', save_all=True, append_images=F[1:], duration=20, loop=0, disposal=1); print('gif', F[0].size, len(F) * 20, 'ms')
def cirak():
    """Çırak (duruş), sola bakan düşmana dönük: sağa bakar."""
    K = '../../character/anim/demirci_idle_katman/'; q = json.load(open(K + 'klip.json', encoding='utf-8')); return [V.yarim(Image.open(f'{K}birlikte/{n:02d}.png').convert('RGBA')) for n in q['dizi']]
def serit():
    w, h = 400, 330; s = Image.new('RGB', (w * 7, (h * 2 + 46) * 2), (30, 34, 36)); d = ImageDraw.Draw(s)
    for i, k in enumerate(KK):
        x, y = i % 7 * w, i // 7 * (h * 2 + 46); d.text((x + 8, y + 8), f"{i}  video {k['video']}  {k['sure_ms']} ms" + ('  İSABET' if i == 6 else ''), font=font(22, True), fill=(240, 240, 235)); kt = (0, 110, 640, 638)
        a = Image.open(f"{AN}kormos_vurus_v1_frames/{k['video']:03d}.png").convert('RGB').crop(kt).resize((w - 4, h - 4), Image.LANCZOS); r = kare(i); z = Image.new('RGB', r.size, (200, 210, 208)); z.paste(r, (0, 0), r); z = z.crop((1, 111, 641, 639)).resize((w - 4, h - 4), Image.LANCZOS); s.paste(a, (x, y + 44)); s.paste(z, (x, y + 44 + h))
    s.save(AN + 'kormos_vurus_v1_serit.png')
def bas():
    s = Image.new('RGB', (7 * 330, 2 * 330), (200, 210, 208)); d = ImageDraw.Draw(s)
    for i, k in enumerate(KK): cx, cy = 342 + k['bas_kayma'][0], 335 + k['bas_kayma'][1]; r = kare(i).crop((cx - 55, cy - 60, cx + 55, cy + 50)).resize((330, 330), 0); x, y = i % 7 * 330, i // 7 * 330; s.paste(r, (x, y), r); d.text((x + 4, y + 2), str(i), font=font(24, True), fill=(180, 0, 0))
    s.save(AN + 'kormos_vurus_v1_bas.png')
if __name__ == '__main__': [f() for a, f in (('gif', gif), ('serit', serit), ('bas', bas)) if a in sys.argv]
