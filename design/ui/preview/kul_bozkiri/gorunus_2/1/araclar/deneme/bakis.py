"""Zıplama nesnesi kareleri yan yana, 2 kat: python -B bakis.py <çıktı> <ad> ... (ad: ../../tas içindeki 'agac_b_kare')"""
import os, sys
from PIL import Image, ImageDraw
R = os.path.dirname(os.path.abspath(__file__)) + "/../../tas/"; L = sys.argv[2:]; o = Image.new("RGB", (1980, 640 * len(L)), (226, 176, 104)); d = ImageDraw.Draw(o)
for r, t in enumerate(L):
    for i in (1, 2, 3):
        im = Image.open(R + f"{t}_{i}_aksam.png").convert("RGBA"); im.alpha_composite(Image.open(R + f"{t}_{i}_aksam_bez.png").convert("RGBA")); im = im.resize((660, 640), 0); o.paste(im, ((i - 1) * 660, r * 640), im)
        for v in (0, 100, 200): d.line(((i - 1) * 660, r * 640 + (304 - v) * 2, (i - 1) * 660 + 20, r * 640 + (304 - v) * 2), fill=(0, 0, 255))
o.save(sys.argv[1])
