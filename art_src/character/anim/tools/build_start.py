# Onaylı run_start.png üzerinde davulu onaylı kalkanla, bıçak balçağını demir kılıç balçağıyla değiştirir (kredisiz).
# kullanım: python build_start.py <run_start.png> <kalkan_katmani.png> <cikti.png>
import sys
from PIL import Image, ImageDraw
src,lay,out=sys.argv[1:4]
a=Image.open(src).convert("RGB"); BG=a.getpixel((340,400)); INK=(20,14,18)
# gövdenin sırt çizgisi: solundaki davul ve tokmak silinir
back=[(467,318),(468,348),(464,354),(461,364),(459,380),(457,400),(455,418),(452,434),(449,448),(448,486)]
m=Image.new("L",a.size,0); ImageDraw.Draw(m).polygon([(386,316)]+back+[(386,486)],fill=255)
k=Image.open(lay).convert("RGBA"); k=k.crop(k.getbbox()); print("kalkan katmani",k.size)
q=k.load(); st=[(x,y) for x in range(k.width) for y in range(k.height) if not q[x,y][3] or x in(0,k.width-1) or y in(0,k.height-1)]; seen=set(st)
while st:                                     # kenardaki koyu (davuldan kalan) dolgu atılır
    x,y=st.pop()
    if q[x,y][3] and sum(q[x,y][:3])>=170: continue
    q[x,y]=(0,0,0,0)
    for n in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
        if n not in seen and 0<=n[0]<k.width and 0<=n[1]<k.height: seen.add(n); st.append(n)
k=k.crop(k.getbbox()); k=k.resize((68,158),Image.NEAREST); al=k.getchannel("A").point(lambda v:255 if v>127 else 0)
layer=Image.new("RGB",a.size,BG); X,Y=402,324
for dx in range(-3,4):
    for dy in range(-3,4):
        if abs(dx)+abs(dy)<=4: layer.paste(INK,(X+dx,Y+dy),al)
layer.paste(k.convert("RGB"),(X,Y),al)
a.paste(layer,(0,0),m)
d=ImageDraw.Draw(a); d.line(back[1:],fill=INK,width=3)
# kılıç: sarkan ip ve açık renkli balçak gider, demir balçak gelir
d.rectangle((594,524,609,546),fill=BG); d.polygon([(598,519),(605,519),(607,524),(598,524)],fill=BG); d.rectangle((567,524,577,542),fill=BG)
d.polygon([(560,497),(569,495),(574,531),(565,534)],fill=INK)
d.polygon([(563,500),(567,499),(571,528),(567,530)],fill=(122,112,100)); d.line([(564,501),(567,528)],fill=(176,168,152),width=1)
d.polygon([(424,480),(437,477),(448,466),(447,486),(424,488)],fill=BG); d.line([(424,479),(436,476),(449,464)],fill=INK,width=3)  # kalkanın alt çıkıntısı
p=a.load(); F=set()
for y in range(715,772):                      # çizme üstündeki beyaz boşluk -> koyu pantolon
    for x in range(455,534):
        if min(p[x,y])>172: p[x,y]=(52,37,33); F.add((x,y))
for _ in range(3):                           # boşluğun gri kenar yumuşatması
    for x,y in list(F):
        for i in(-1,0,1):
            for j in(-1,0,1):
                c=p[x+i,y+j]
                if (x+i,y+j) not in F and min(c)>70 and max(c)-min(c)<45: p[x+i,y+j]=(52,37,33); F.add((x+i,y+j))
a.save(out)
