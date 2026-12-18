"""Karşılaştırma: eski çırak ve yeni demirci (3 kat ve 147 px)."""
import os
from PIL import Image, ImageDraw, ImageFont
H = os.path.dirname(os.path.abspath(__file__))
a = Image.open(os.path.join(H, "../player_hd/hedef_294.png")).convert("RGBA")
b = Image.open(os.path.join(H, "hedef_294.png")).convert("RGBA")
o = Image.new("RGBA", (1000, 1200))
d = ImageDraw.Draw(o)
F = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 30)
for y in range(1200):
    t = y / 1200
    d.line((0, y, 1000, y), fill=(int(30 + 14 * t), int(34 + 12 * t), int(42 + 8 * t), 255))
for y in (950, 1150):
    d.rectangle((0, y, 1000, y + 2), fill=(70, 62, 58, 255))
for im, cx, t in ((a, 260, "eski"), (b, 730, "yeni")):
    for base, k in ((959, 3), (1152, .5)):
        q = im.resize((int(im.width * k), int(im.height * k)), Image.NEAREST)
        o.alpha_composite(q, (cx - q.width // 2, base - q.height))
    d.text((cx - 30, 8), t, font=F, fill=(235, 225, 200, 255))
o.convert("RGB").save(os.path.join(H, "../concepts/player_demirci_piksel_v4.png"))
