# Nesneleri yan yana büyütüp gösterir: python bak.py <çıktı> <büyütme> ad ad ...
import sys
from PIL import Image
cik, z, ads = sys.argv[1], int(sys.argv[2]), sys.argv[3:]; L = [Image.open(f"../katman/{a}.png").convert("RGBA") for a in ads]
o = Image.new("RGB", (sum(i.width * z + 12 for i in L), max(i.height for i in L) * z), (150, 146, 122)); x = 0
for i in L: q = i.resize((i.width * z, i.height * z), 0); o.paste(q, (x, o.height - q.height), q); x += q.width + 12
o.save(cik); print(o.size)
