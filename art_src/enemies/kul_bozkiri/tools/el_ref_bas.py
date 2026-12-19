import sys
from PIL import Image,ImageDraw
i=Image.open(sys.argv[1]).convert('RGB'); G=(0,240,0); w,h=i.size
m=Image.new('L',i.size); d=ImageDraw.Draw(m); d.polygon([(430,60),(720,60),(716,300),(690,322),(632,352),(600,380),(556,384),(548,408),(518,410),(518,530),(484,530),(484,408),(430,408)],fill=255)
p=i.load(); a=m.load()
for y in range(h):
    for x in range(w):
        if a[x,y] and p[x,y][1]-max(p[x,y][0],p[x,y][2])>60: a[x,y]=0
o=i.copy(); o.paste(G,(0,0),m); k=.78; cx,cy=645,372
t=(1/k,0,cx-cx/k,0,1/k,cy-cy/k)
H=i.transform(i.size,Image.AFFINE,t,Image.NEAREST); M=m.transform(i.size,Image.AFFINE,t,Image.NEAREST)
e=ImageDraw.Draw(o); e.polygon([(575,350),(650,330),(650,400),(575,400)],fill=(30,33,38))
o.paste(H,(0,0),M); o.save(sys.argv[2])
