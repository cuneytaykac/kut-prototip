"""Kopyadaki steppe_dusk resimlerinin projedekinden piksel farkı (dosya baytı değil, renk): python -B fark.py"""
import glob, os
from PIL import Image, ImageChops
G = os.environ.get("KUT_OYUN", "C:/Users/User/AppData/Local/Temp/kut_ses/gorunus_1/").rstrip("/") + "/assets/scenery/steppe_dusk/"; P = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + "/../../../../../../../..") + "/assets/scenery/steppe_dusk/"
ayni = 0
for y in sorted(glob.glob(G + "*.png")):
    a = os.path.basename(y)
    if not os.path.exists(P + a): print("yeni", a); continue
    x, z = Image.open(y).convert("RGBA"), Image.open(P + a).convert("RGBA")
    if x.size != z.size or any(m for _, m in ImageChops.difference(x, z).getextrema()): print("FARKLI", a, x.size, z.size)
    else: ayni += 1
print("aynı", ayni)
