# kullanım: demirci_contact.py <kare_klasoru> <cikti.png> <ilk> <son> <adim> <sutun>   (video karelerinin toplu görünümü)
import sys
from PIL import Image, ImageDraw
f, o, a, b, s, n = sys.argv[1], sys.argv[2], *map(int, sys.argv[3:7]); K = list(range(a, b, s)); w, h = 300, 330
t = Image.new("RGB", (n * w, -(-len(K) // n) * h)); d = ImageDraw.Draw(t)
for i, k in enumerate(K):
    q = Image.open(f"{f}/{k:03d}.png").convert("RGB").crop((130, 100, 830, 870)).resize((w, h)); p = (i % n * w, i // n * h); t.paste(q, p); d.text((p[0] + 4, p[1] + 2), str(k), fill=(255, 255, 0))
t.save(o)
