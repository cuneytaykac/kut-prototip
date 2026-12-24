"""Savunma pozunu oyunun renklerine boyar (karakter_al.py tablosu; idle 0. karede 0 farkla sınandı) ve kanıt sayfasını çizer.
Önce: python -B tools/kormos_savunma.py kormos/anim/savunma/gri   Sonra: python -B tools/kormos_savunma_kanit.py"""
from PIL import Image, ImageDraw
OY="../../../assets/character/kormos/"
R=lambda *d:[(v,tuple(int(h[i:i+2],16) for i in (1,3,5))) for v,h in d]
DUS=R((0,"#05060c"),(30,"#0a0d17"),(62,"#121929"),(96,"#1a2338"),(128,"#222d45"),(158,"#2d3a55"),(178,"#46536c"),(190,"#8f8d8a"),(206,"#e0d3ba"),(255,"#fff8e2"))
YUZ=R((0,"#0a0a12"),(60,"#1a1c28"),(100,"#6a6060"),(135,"#c0ab90"),(165,"#e9d9bb"),(200,"#fff3d6"),(255,"#fffbea"))
def rampa(im,du):
    a=im.getchannel("A"); g=im.convert("RGB").convert("L"); kan=[]
    for i in range(3):
        t=[]
        for v in range(256):
            for (v0,c0),(v1,c1) in zip(du,du[1:]):
                if v<=v1 or (v1,c1)==du[-1]:
                    f=min(max((v-v0)/(v1-v0),0),1); t.append(round(c0[i]+(c1[i]-c0[i])*f)); break
        kan.append(g.point(t))
    y=Image.merge("RGB",kan); y.putalpha(a); return y
def boya(im,yuz=None):
    """yuz: yuz merkezi (v6'da 256,95)"""
    y=rampa(im,DUS)
    if yuz:
        m=Image.new("L",im.size); X,Y=yuz; ImageDraw.Draw(m).ellipse((X-26,Y-8,X+26,Y+34),fill=255); y=Image.composite(rampa(im,YUZ),y,m)
    return y
def hucre(ad,i,a,b):
    im=Image.open(OY+ad+".png").convert("RGBA"); w,h=im.width//a,im.height//b; return im.crop((i%a*w,i//a*h,i%a*w+w,i//a*h+h))
def kucult(im,k): return im.convert("RGBa").resize((round(im.width*k),round(im.height*k)),Image.BOX if k==.5 else Image.LANCZOS).convert("RGBA")
D="kormos/anim/savunma/"; SIRA=("body","cloth","iron","head","weapon","hands"); YUZ_YERI=(230,129); KOK=(266,371)
T=[(0,(70,74,82)),(.35,(150,34,16)),(.65,(240,104,24)),(.85,(255,190,70)),(1,(255,250,222))]
def kizgin(im,isi=.65):
    """Kül Domuzu'nun demir yüzündeki hesap (boar_body.gdshader), pay 1"""
    r=next(c for a,c in T if a>=isi); im=im.copy(); p=im.load()
    for y in range(im.height):
        for x in range(im.width):
            c=p[x,y]
            if c[3]: l=.55+sum(c[:3])/255*.567; k=min(1,isi*1.5); p[x,y]=tuple(int(min(255,c[i]*(1-k)+r[i]*l*k)) for i in range(3))+(255,)
    return im
def birles(K,sicak=False):
    o=Image.new("RGBA",(539,411))
    for k in SIRA: o.alpha_composite(kizgin(K[k]) if sicak and k=="iron" else K[k])
    return o
if __name__=="__main__":
    G={k:Image.open(D+"gri/"+k+".png").convert("RGBA") for k in SIRA}; K={k:boya(v,YUZ_YERI if k=="head" else None) for k,v in G.items()}
    for k,v in K.items(): v.save(D+k+".png")
    b=birles(K); b.save(D+"onizleme.png"); s=birles(K,True)
    L=[("ayakta",hucre("idle",0,4,3),(202,344),.5),("bugunku 7. kare",hucre("parry_reel",7,5,6),(314,509),.5),("YENI savunma",b,KOK,.55),("YENI, demir kizgin",s,KOK,.55),("kalkmis balta",hucre("attack",4,4,4),(314,509),.5)]
    W=230; o=Image.new("RGBA",(W*len(L),480),(205,150,98,255)); d=ImageDraw.Draw(o); d.rectangle((0,220,o.width,239),fill=(92,66,52)); d.rectangle((0,240,o.width,480),fill=(236,224,200))
    for i,(ad,im,kok,k) in enumerate(L):
        g=Image.new("RGBA",im.size,(0,0,0,255)); g.putalpha(im.getchannel("A"))
        for q,y in ((im,220),(g,465)): z=kucult(q,k); o.alpha_composite(z,(round(W*i+125-kok[0]*k),round(y-kok[1]*k)))
        d.text((W*i+6,4),ad,fill=(40,20,10))
    o.convert("RGB").save(D+"kanit_oyun_boyu.png"); o.convert("RGB").resize((o.width*2,o.height*2),0).save(D+"kanit_2kat.png"); print(b.getbbox(),K["iron"].getbbox())
