# Bekler (4-19, 1600 ms döngü), atar (1. diziliş; başına ve sonuna atış GIF'inin kendi adım karesi 1 eklenir), beklemeye döner (0-3, sonra 4-19).
import sys
from PIL import Image, ImageDraw, ImageFont, ImageChops
DON=[("b",k,100) for k in range(4,20)]
GER=[("a",k,t) for k,t in [(1,60),(2,40),(3,60),(4,60),(5,60),(6,60),(7,60),(8,60),(9,50),(10,50),(11,50),(12,50),(13,50),(14,90)]]
SON=[("a",k,t) for k,t in [(15,60),(16,60),(17,60)]+[(k,50) for k in range(18,27)]+[(28,30),(1,40)]]
assert sum(t for *_,t in GER)==800 and sum(t for *_,t in SON)==700
def oku(p,o,atis):
    im=Image.open(p); L=[]
    for k in range(im.n_frames):
        im.seek(k); f=im.convert("RGB")
        if atis and k==15: f.paste(f.getpixel((15,15)),(450,0,640,360))
        r,g,b=f.split(); m=ImageChops.multiply(ImageChops.subtract(g,r).point(lambda v:255 if v>18 else 0),ImageChops.subtract(g,b).point(lambda v:255 if v>12 else 0)).point(lambda v:255-v)
        q=f.convert("RGBA"); q.putalpha(m); q=q.crop((140,0,560,360)); q=q.resize((round(420*o),round(360*o)),Image.BOX); q.putalpha(q.getchannel("A").point(lambda v:255 if v>90 else 0)); L.append(q.resize((q.width*3,q.height*3),Image.NEAREST))
    return L
K={"a":oku("kaynak/yeni_okcu_atis_v1.gif",170/307.5,1),"b":oku("kaynak/yeni_okcu_bekleme_v1.gif",170/311,0)}
alt={h:max(k.getbbox()[3] for k in L) for h,L in K.items()}
Z=DON+DON+GER+SON+[("b",k,100) for k in range(4)]; ac=[(h,k) for h,k,t in Z for _ in range(t//10)]; at=(3200+800)//10
W,H=760,660; F=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",24); out=[]
for z in range(0,len(ac),4):
    h,k=ac[z]; p=Image.new("RGB",(W,H),(226,170,82)); d=ImageDraw.Draw(p); d.rectangle((0,590,W,H),fill=(92,62,44)); d.rectangle((0,590,W,599),fill=(150,112,62)); q=K[h][k]; p.paste(q,(20,599-alt[h]),q)
    if 0<=z-at<16: x=450+(z-at)*22; y=599-alt["a"]+round(124*170/307.5*3); d.rectangle((x,y-2,x+110,y),fill=(74,48,36)); d.polygon([(x+110,y-6),(x+128,y-1),(x+110,y+4)],fill=(170,176,190))
    d.rectangle((0,0,W,42),fill=(28,20,20)); d.text((12,5),"Bekler" if h=="b" else "Atar",font=F,fill=(250,235,205)); out.append(p)
q=out[0].quantize(200); g=[o.quantize(palette=q,dither=0) for o in out]; g[0].save("yeni_okcu_bekler_ve_atar.gif",save_all=True,append_images=g[1:],duration=40,loop=0,disposal=1); print(len(g))
s=Image.new("RGB",(6*320,2*278)); 
for n,i in enumerate((38,76,79,81,83,98,100,102,114,116,118,120)): s.paste(out[i].resize((320,278),Image.LANCZOS),((n%6)*320,(n//6)*278))
s.save(sys.argv[1]+"/bag.png")
