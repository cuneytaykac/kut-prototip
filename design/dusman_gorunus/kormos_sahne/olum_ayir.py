# Ölüm karelerini yeşilden ayırır; bütün parçalar kalır (kıvılcım ve kor dahil), yalnız toz benek atılır. python -X utf8 -B olum_ayir.py 6 8 ...
import sys
from PIL import Image, ImageChops as C, ImageFilter as F
for n in map(int,sys.argv[1:]):
    f=Image.open(f"olum_kare/{n:03d}.png").convert("RGB"); r,g,b=f.split(); m=C.lighter(r,b); fark=C.subtract(g,m)
    a=fark.point(lambda v:255 if v<=8 else 0 if v>=26 else int(255*(26-v)/18))
    dolu=a.point(lambda v:255 if v>110 else 0); komsu=dolu.filter(F.BoxBlur(2)).point(lambda v:255 if v>60 else 0); sicak=C.subtract(r,b).point(lambda v:255 if v>60 else 0)
    a=C.multiply(a,C.lighter(komsu,sicak)); k=Image.merge("RGB",(r,C.darker(g,m),b)).convert("RGBA"); k.putalpha(a); o=Image.new("RGBA",(1280,800),(0,0,0,0)); o.paste(k,(0,80)); o.save(f"olum_katman/{n:03d}.png")
