"""Okçu v5 referansı: v4 ham resminden yalnız baş (börk, yüz, bıyık, ense keçesi), 1432 yeşil tuvale. Aynı kod sandbox'ta da koşar."""
import sys, hashlib
from PIL import Image, ImageDraw, ImageChops
def kur(ham, cikti):
    i = Image.open(ham).convert('RGB'); w, h = i.size; d = i.tobytes()
    fig = Image.frombytes('L', (w, h), bytes(0 if d[k + 1] - max(d[k], d[k + 2]) > 14 else 255 for k in range(0, len(d), 3)))
    m = Image.new('L', (w, h), 0)
    ImageDraw.Draw(m).polygon([(990,0),(1500,0),(1500,555),(1478,555),(1478,640),(1440,690),(1380,712),(1300,690),(1180,668),(1040,645),(990,610)], fill=255)
    o = i.convert('RGBA'); o.putalpha(ImageChops.multiply(fig, m)); o = o.crop(o.getbbox())
    k = 315 / o.height; r = o.resize((round(o.width * k), 315), Image.NEAREST)
    c = Image.new('RGB', (1432, 1432), (40, 190, 80)); c.paste(r, ((1432 - r.width) // 2, 60), r); c.save(cikti)
    print(hashlib.md5(c.tobytes()).hexdigest())
if __name__ == '__main__': kur(sys.argv[1], sys.argv[2])
