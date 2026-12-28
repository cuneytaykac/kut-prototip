# Miğferin yerini eşleyip göz yarığını bulur, yarığı kor rengiyle doldurur (ayrı katman). python -X utf8 -B goz_bul.py <kaynak klasör> <kare> ... ; çıktı goz_isigi/<klasör>_<kare>.png (1280x800)
import sys
from PIL import Image,ImageFilter as F,ImageChops as C
R=4; KX,KY,KW,KH=528,136,84,112; GX,GY=581,193            # örnek: parry2_kare/110
T0=Image.open("parry2_kare/110.png").convert("L").crop((KX-20,KY-20,KX+KW+20,KY+KH+20))
def sab(a): 
    t=T0.rotate(-a,Image.BICUBIC).crop((20,20,20+KW,20+KH)).resize((KW//R,KH//R),Image.BOX); w=t.size[0]; return [(i%w,i//w,v) for i,v in enumerate(t.tobytes()) if (i%w-w/2)**2/(w/2)**2+(i//w-t.size[1]/2)**2/(t.size[1]/2)**2<.8]
def bul(f):
    g=f.convert("L").resize((1280//R,720//R),Image.BOX); W=g.size[0]; p=g.tobytes(); en=None
    for a in ACI or {"yuruyus_kare":(0,),"kosu_kare":(0,)}.get(KL,(0,-12,12,-24,24,36)):
        t=sab(a)[::3]
        for y in range(*((4,95) if ACI else (28,75))):
            for x in range(*((70,205) if ACI else (105,175))):
                s=0; o=y*W+x
                for i,j,v in t:
                    s+=abs(p[o+j*W+i]-v)
                    if en and s>=en[0]: break
                else: en=(s,x*R,y*R,a)
    return en
KL=sys.argv[1]; ACI=None                                                # klasör:-36,-48 -> yalnız bu açılar, geniş arama
if ':' in KL: KL,q_=KL.split(':'); ACI=tuple(map(int,q_.split(',')))
import math
for n in map(int,sys.argv[2:]):
    f=Image.open(f"{KL}/{n:03d}.png").convert("RGB"); s,x,y,a=bul(f); q=math.radians(a); dx,dy=GX-KX-KW/2,GY-KY-KH/2; ex=x+KW/2+dx*math.cos(q)-dy*math.sin(q); ey=y+KH/2+dx*math.sin(q)+dy*math.cos(q)
    b=(int(ex-20),int(ey-13),int(ex+20),int(ey+13)); c=f.crop(b); m=C.lighter(C.lighter(*c.split()[:2]),c.split()[2]).point(lambda v:255 if v<30 else 0); w,h=m.size; px=m.load()
    iyi=set()                                                         # ortaya en yakın koyu leke
    bas=min(((i,j) for i in range(w) for j in range(h) if px[i,j]),key=lambda p:(p[0]-w/2)**2+(p[1]-h/2)**2,default=None); yg=[bas] if bas else []
    while yg:
        i,j=yg.pop()
        if (i,j) in iyi or not(0<=i<w and 0<=j<h) or not px[i,j]: continue
        iyi.add((i,j)); yg+=[(i+1,j),(i-1,j),(i,j+1),(i,j-1)]
    k=Image.new("L",(1280,800),0)
    for i,j in iyi: k.putpixel((b[0]+i,b[1]+j+80),255)
    k.save(f"goz_isigi/{KL}_{n:03d}.png"); print(KL,n,"fark",s,"açı",a,"göz",round(ex),round(ey),"yarık px",len(iyi))
