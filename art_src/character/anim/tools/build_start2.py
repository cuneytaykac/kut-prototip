# Başlangıç karesi, yeni kalkan: onaylı run_start.png + savunma videosunun 30. karesindeki kalkan.
# kullanım: python build_start2.py <run_start.png> <block_kare30.png> <cikti.png>
import sys,math
from PIL import Image, ImageDraw, ImageFilter
src,fr,out=sys.argv[1:4]
a=Image.open(src).convert("RGB"); BG=a.getpixel((340,400)); INK=(20,14,18)
T=Image.open(fr).convert("RGB").crop((612,256,743,489)).filter(ImageFilter.MedianFilter(3)); t=T.load()
back=[(464,296),(466,316),(467,322),(468,348),(464,354),(461,364),(459,380),(457,400),(455,418),(452,434),(449,448),(448,505)]
m=Image.new("L",a.size,0); ImageDraw.Draw(m).polygon([(370,296)]+back+[(370,505)],fill=255); mp=m.load()
p=a.load(); CX,CY,A,B,TH=434,404,97,42,math.radians(12); ca,sa=math.cos(TH),math.sin(TH)
for y in range(296,506):
    for x in range(370,470):
        if not mp[x,y]: continue
        if 314<=y<=486: p[x,y]=BG
        X=x//2*2+1-CX; Y=y//2*2+1-CY; u=(X*ca+Y*sa)/B; v=(-X*sa+Y*ca)/A; r=math.hypot(u,v)   # 2 px'lik pikseller
        if r<=1: p[x,y]=INK if r>1-(3.4/B if abs(u)>abs(v) else 3.4/A) else t[int((u*.985+1)/2*130),int((v*.985+1)/2*232)]
d=ImageDraw.Draw(a); d.line(back[3:],fill=INK,width=3)
d.rectangle((594,524,609,546),fill=BG); d.polygon([(598,519),(605,519),(607,524),(598,524)],fill=BG); d.rectangle((567,524,577,542),fill=BG)
d.polygon([(560,497),(569,495),(574,531),(565,534)],fill=INK)
d.polygon([(563,500),(567,499),(571,528),(567,530)],fill=(122,112,100)); d.line([(564,501),(567,528)],fill=(176,168,152),width=1)
F=set()
for y in range(715,772):
    for x in range(455,534):
        if min(p[x,y])>172: p[x,y]=(52,37,33); F.add((x,y))
for _ in range(3):
    for x,y in list(F):
        for i in(-1,0,1):
            for j in(-1,0,1):
                c=p[x+i,y+j]
                if (x+i,y+j) not in F and min(c)>70 and max(c)-min(c)<45: p[x+i,y+j]=(52,37,33); F.add((x+i,y+j))
a.save(out)
