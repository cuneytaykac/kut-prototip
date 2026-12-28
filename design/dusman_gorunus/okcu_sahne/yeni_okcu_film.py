# Yeni okçunun bütün hareketleri arka arkaya, oyun hızında. Kamera okçuyla gider. 1 oyun birimi = 4 piksel; film 2 kat büyük. Uçan ok ve kılıç izi temsilî.
import sys
from PIL import Image, ImageDraw, ImageFont, ImageChops
Z=2
def kes(f,o,cx,taban,a,b,z=Z):
    r,g,c=f.split(); m=ImageChops.multiply(ImageChops.subtract(g,r).point(lambda v:255 if v>a else 0),ImageChops.subtract(g,c).point(lambda v:255 if v>b else 0)).point(lambda v:255-v)
    bx=m.point(lambda v:v).crop((0,0,f.width,taban)).getbbox(); f=f.crop((bx[0],bx[1],bx[2],taban)); m=m.crop((bx[0],bx[1],bx[2],taban)); q=f.convert("RGBA"); q.putalpha(m)
    q=q.resize((max(1,round(q.width*o)),max(1,round(q.height*o))),Image.BOX); q.putalpha(q.getchannel("A").point(lambda v:255 if v>95 else 0)); return q.resize((q.width*z,q.height*z),Image.NEAREST),round((cx-bx[0])*o*z)
def gif(p,o,taban,ks,z=Z):
    im=Image.open(p); L={}
    for k in ks:
        im.seek(k); f=im.convert("RGB"); d=f.getpixel((15,15))
        for kutu in ((0,0,60,360),(470,0,640,360)): f.paste(d,kutu)
        L[k]=kes(f,o,300,taban,18,12,z)
    return L
VUR=[("v",4,30),("v",7,90),("v",10,50),("v",13,50),("v",16,40),("a",1,40)]; assert sum(t for *_,t in VUR)==300
GER=[("a",k,t) for k,t in [(1,60),(2,40),(3,60),(4,60),(5,60),(6,60),(7,60),(8,60),(9,50),(10,50),(11,50),(12,50),(13,50),(14,90)]]
SON=[("a",k,t) for k,t in [(15,60),(16,60),(17,60)]+[(k,50) for k in range(18,27)]+[(28,30),(1,40)]]
SAK=[("b",k,180) for k in (0,1,2,3,3,2,1,0)]
F=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",22)
def cal(ad,D,W,H,X,K,dosya,ms,z):
    # D: (liste, yazı, hız birim/sn)
    ac=[]; yol=0.0
    for L,yazi,hiz in D:
        t0=0
        for h,k,t in L:
            for _ in range(t//10): yol+=hiz*4*z/100; ac.append((h,k,yazi,yol,t0)); t0+=10
    out=[]; y0=H-46
    for i in range(0,len(ac),ms//10):
        h,k,yazi,yo,t0=ac[i]; p=Image.new("RGB",(W,H),(226,170,82)); d=ImageDraw.Draw(p)
        for j in range(-1,W//220+2): x=j*220-(yo*.4%220); d.polygon([(x,y0),(x+70,y0-60),(x+150,y0)],fill=(214,154,74))
        d.rectangle((0,y0,W,H),fill=(92,62,44)); d.rectangle((0,y0,W,y0+3*z),fill=(150,112,62))
        for j in range(-1,W//90+2): x=j*90-(yo%90); d.rectangle((x,y0+5*z,x+20,y0+5*z+8),fill=(60,38,28))
        q,ax=K[h][k]; p.paste(q,(X-ax,y0+z-q.height),q)
        if yazi=="Atar" and 800<=t0<960: x=X+int(75*z+(t0-800)*1.1*z); y=y0-int(113*z); d.rectangle((x,y-1,x+36*z,y+1),fill=(74,48,36)); d.polygon([(x+36*z,y-2*z),(x+42*z,y),(x+36*z,y+2*z)],fill=(170,176,190))
        if yazi=="Vurulur" and t0<60: d.arc((X-10*z,y0-150*z,X+90*z,y0-40*z),285,75,fill=(255,246,220),width=4*z)
        d.rectangle((0,0,W,38),fill=(28,20,20)); d.text((12,4),yazi,font=F,fill=(250,235,205)); out.append(p)
    q=out[len(out)//2].quantize(180); g=[o.quantize(palette=q,dither=0) for o in out]; g[0].save(dosya,save_all=True,append_images=g[1:],duration=ms,loop=0,disposal=1); print(dosya,len(g),round(len(ac)/100,2),"sn"); return out
if __name__=="__main__":
    ne=sys.argv[1]; O=sys.argv[2]
    if ne=="film":
        K={"y":{k:kes(Image.open(f"yeni_okcu_yuruyus_renkli/{k:03d}.png").convert("RGB"),170/615,605,667,22,22) for k in range(75,107)},"k":{k:kes(Image.open(f"yeni_okcu_kosu_tam/{k:03d}.png").convert("RGB"),.29,624,654,22,22) for k in range(85,106)},
           "a":gif("kaynak/yeni_okcu_atis_v1.gif",170/307.5,331,range(30)),"b":gif("kaynak/yeni_okcu_bekleme_v1.gif",170/311,334,range(4)),"v":gif("kaynak/yeni_okcu_vurus_yeme_v1.gif",170/317,337,range(4,19))}
        YUR=[("y",75+(8+i)%32,30) for i in range(64)]; KOS=[("k",85+(4+i)%21,50) for i in range(31)]      # 28 ve 60 hızında döngü: 0,95 ve 1,01 sn
        cal("film",[(YUR,"Gezer",28*.947/.96),(SAK[:6],"Durur, bakar",0),(KOS,"Seni görür, koşar",60*1.01/1.05),(GER+SON,"Atar",0),(SAK[:3],"Bekler",0),(VUR,"Vurulur",0),(SAK[:3],"Bekler",0)],720,450,300,K,"yeni_okcu_butun_hareketler.gif",40,2)[::12]
    else:
        K={"a":gif("kaynak/yeni_okcu_atis_v1.gif",170/307.5,331,[1],3),"b":gif("kaynak/yeni_okcu_bekleme_v1.gif",170/311,334,range(4),3),"v":gif("kaynak/yeni_okcu_vurus_yeme_v1.gif",170/317,337,range(4,19),3)}
        o=cal("vur",[(SAK[:4],"Bekler",0),(VUR,"Vurulur",0),(SAK[:2],"Bekler",0)],760,640,380,K,"yeni_okcu_vurulur.gif",30,3)
        s=Image.new("RGB",(5*380,2*320)); 
        for n,i in enumerate(range(23,33)): s.paste(o[i].resize((380,320),Image.LANCZOS),((n%5)*380,(n//5)*320))
        s.save(O+"/vur.png")
