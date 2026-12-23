# Oyundaki gerçek kareleri sayfa için düz şeritlere birleştirir (kaynaklar değişmez).
import re, json, math, sys
from PIL import Image
OUT = sys.argv[1]
B = 'assets/character/player_demirci/'
S = 0.49  # 300 px kaynak -> 147 px ekran
def tres(p): return open(p, encoding='utf-8').read()
def ints(s): return [int(v) for v in re.findall(r'-?\d+', s)]
def skin(layer):
    t = tres(B + f'base/{layer}.tres'); tex = dict(re.findall(r'path="res://([^"]+)" id="(t_[^"]+)"', t))
    tex = {v: k for k, v in tex.items()}; out = {}
    for m in re.finditer(r'clip_name = &"(\w+)"\ntexture = ExtResource\("(\w+)"\)\ncolumns = (\d+)\ncell = Rect2i\(([^)]*)\)', t):
        out[m[1]] = (tex[m[2]], int(m[3]), ints(m[4]))
    return out
LAYERS = 'arm_far scabbard boots trousers head face shirt apron sword blade sash ember arm'.split()
SK = {l: skin(l) for l in LAYERS}
meta = {}
for clip in 'idle run run_stop attack_1 attack_1_rec death dash'.split():
    t = tres(B + f'clips/{clip}.tres')
    ms = ints(re.search(r'frame_ms = PackedInt32Array\(([^)]*)\)', t)[1])
    fc = re.search(r'frame_cells = PackedInt32Array\(([^)]*)\)', t); cells = ints(fc[1]) if fc else list(range(len(ms)))
    bx, by, bw, bh = ints(re.search(r'bounds = Rect2i\(([^)]*)\)', t)[1])
    order = re.findall(r'"(\w+)"', re.search(r'draw_orders = Array\[PackedStringArray\]\(\[PackedStringArray\(([^)]*)\)', t)[1])
    uniq = sorted(set(cells)); W, H = math.ceil(bw * S) + 2, math.ceil(bh * S) + 2
    for ad, kat in [('', order), ('_kilic', ['sword', 'blade'])]:
     strip = Image.new('RGBA', (W * len(uniq), H))
     for i, c in enumerate(uniq):
        fr = Image.new('RGBA', (bw, bh))
        for l in kat:
            if clip not in SK[l]: continue
            path, cols, (x, y, w, h) = SK[l][clip]; sh = Image.open(path).convert('RGBA')
            part = sh.crop((c % cols * w, c // cols * h, c % cols * w + w, c // cols * h + h))
            fr.alpha_composite(part, (x - bx, y - by))
        fr = fr.resize((max(1, round(bw * S)), max(1, round(bh * S))), Image.LANCZOS)
        strip.alpha_composite(fr, (i * W + 1, 1))
     if ad and not strip.getbbox(): continue
     strip.save(f'{OUT}/cirak_{clip}{ad}.png')
    meta[clip] = dict(w=W, h=H, ox=1 - bx * S, oy=1 - by * S, ms=ms, kare=[uniq.index(c) for c in cells])
# Körmös: yürüyüş ve göz ışığı, oyundaki 0.125 dünya ölçeği x4 = 0.5
K = 'assets/character/kormos/'
for n in ['walk', 'walk_eye_glow']:
    im = Image.open(K + n + '.png').convert('RGBA'); cw, ch = 344, 368; fr = []
    for i in range(24):
        fr.append(im.crop((i % 6 * cw, i // 6 * ch, i % 6 * cw + cw, i // 6 * ch + ch)).resize((172, 184), Image.LANCZOS))
    strip = Image.new('RGBA', (172 * 24, 184))
    for i, f in enumerate(fr): strip.alpha_composite(f, (i * 172, 0))
    strip.save(f'{OUT}/kormos_{n}.png')
meta['kormos'] = dict(w=172, h=184, ox=187 / 2, oy=344 / 2, n=24, adim=30.5 * 4)
json.dump(meta, open(f'{OUT}/kareler.json', 'w'), separators=(',', ':'))
for k, v in meta.items(): print(k, v.get('w'), v.get('h'), len(v.get('kare', [])) or v.get('n'))
