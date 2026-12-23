# Hareketli deneme için oyundaki gerçek kareler: çırak (bekleme, koşu, duruş/kalkış, dash) ve Körmös (bekleme + göz ışığı).
# Kaynaklar salt okunur. Çalıştır (proje kökünde): python design/ui/preview/kul_bozkiri/araclar/paketle_hareket.py
import re, json, math, os
from PIL import Image
OUT = 'design/ui/preview/kul_bozkiri/araclar/kare_hareket'; os.makedirs(OUT, exist_ok=True)
B = 'assets/character/player_demirci/'; S = 0.5  # oyunda 0,125 dünya ölçeği x 4
def tres(p): return open(p, encoding='utf-8').read()
def ints(s): return [int(v) for v in re.findall(r'-?\d+', s)]
def skin(layer):
    t = tres(B + f'base/{layer}.tres'); tex = {i: p for p, i in re.findall(r'path="res://([^"]+)" id="(t_[^"]+)"', t)}
    return {m[1]: (tex[m[2]], int(m[3]), ints(m[4])) for m in re.finditer(r'clip_name = &"(\w+)"\ntexture = ExtResource\("(\w+)"\)\ncolumns = (\d+)\ncell = Rect2i\(([^)]*)\)', t)}
meta = {}; SK = {}
for clip in 'idle run run_start dash'.split():
    t = tres(B + f'clips/{clip}.tres'); ms = ints(re.search(r'frame_ms = PackedInt32Array\(([^)]*)\)', t)[1])
    fc = re.search(r'frame_cells = PackedInt32Array\(([^)]*)\)', t); cells = ints(fc[1]) if fc else list(range(len(ms)))
    bx, by, bw, bh = ints(re.search(r'bounds = Rect2i\(([^)]*)\)', t)[1])
    order = re.findall(r'"(\w+)"', re.search(r'draw_orders = Array\[PackedStringArray\]\(\[PackedStringArray\(([^)]*)\)', t)[1])
    # çift sayıya hizala: küçültme ızgarası her klipte aynı kalsın
    x0, y0 = bx - bx % 2 - 2, by - by % 2 - 2; W, H = math.ceil((bx + bw - x0 + 2) / 2), math.ceil((by + bh - y0 + 2) / 2)
    uniq = sorted(set(cells)); strip = Image.new('RGBA', (W * len(uniq), H))
    for i, c in enumerate(uniq):
        fr = Image.new('RGBA', (W * 2, H * 2))
        for l in order:
            SK.setdefault(l, skin(l))
            if clip not in SK[l]: continue
            path, cols, (x, y, w, h) = SK[l][clip]; sh = Image.open(path).convert('RGBA')
            fr.alpha_composite(sh.crop((c % cols * w, c // cols * h, c % cols * w + w, c // cols * h + h)), (x - x0, y - y0))
        strip.paste(fr.resize((W, H), Image.LANCZOS), (i * W, 0))
    strip.save(f'{OUT}/cirak_{clip}.png'); meta[clip] = dict(w=W, h=H, ox=-x0 / 2, oy=-y0 / 2, ms=ms, kare=[uniq.index(c) for c in cells])
# Körmös bekleme: oyundaki sayfa; göz ışığı aynı hareketin kaynak karelerinden
K = 'assets/character/kormos/'; A = 'art_src/enemies/kul_bozkiri/kormos/anim/'; D = json.load(open(A + 'bosta_v2.json', encoding='utf-8'))
SX = int(re.search(r'STANCE_X, WALK_X = (\d+)', tres('tools/pack_kormos_anim.py'))[1]); L, T = SX - 202, D['zemin_y'] - 344
im = Image.open(K + 'idle.png').convert('RGBA'); a = Image.new('RGBA', (172 * 12, 184)); b = a.copy()
for i in range(12):
    a.paste(im.crop((i % 4 * 344, i // 4 * 368, i % 4 * 344 + 344, i // 4 * 368 + 368)).resize((172, 184), Image.LANCZOS), (i * 172, 0))
    b.paste(Image.open(A + f'bosta_goz_isik_v2/{i:02d}.png').convert('RGBA').crop((L, T, L + 344, T + 368)).resize((172, 184), Image.LANCZOS), (i * 172, 0))
a.save(f'{OUT}/kormos_idle.png'); b.save(f'{OUT}/kormos_idle_goz.png')
meta['kormos'] = dict(w=172, h=184, ox=101, oy=172, ms=[k['sure_ms'] for k in D['kareler']], kare=list(range(12)))
json.dump(meta, open(f'{OUT}/kareler.json', 'w'), separators=(',', ':'))
for k, v in meta.items(): print(k, v['w'], v['h'], v['ox'], v['oy'], len(v['kare']), sum(v['ms']))
