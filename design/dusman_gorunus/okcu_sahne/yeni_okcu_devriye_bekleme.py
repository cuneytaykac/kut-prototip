# Devriye: yürür (28), uçta 1,2 sn durur, döner. Üstte ilk bekleme (4-19), altta sakin bekleme (0-3 gidip gelir, 180 ms).
import sys
from PIL import Image, ImageDraw, ImageFont, ImageChops
def mk(f,a,b): r,g,c=f.split(); return ImageChops.multiply(ImageChops.subtract(g,r).point(lambda v:255 if v>a else 0),ImageChops.subtract(g,c).point(lambda v:255 if v>b else 0)).point(lambda v:255-v)
def kes(f,kutu,o,a,b):
    f=f.crop(kutu); q=f.convert("RGBA"); q.putalpha(mk(f,a,b)); q=q.resize((round(f.width*o),round(f.height*o)),Image.BOX); q.putalpha(q.getchannel("A").point(lambda v:255 if v>100 else 0)); return q.resize((q.width*2,q.height*2),Image.NEAREST)
Y=[kes(Image.open(f"yeni_okcu_yuruyus_renkli/{k:03d}.png").convert("RGB"),(345,10,865,690),170/615,22,22) for k in range(75,107)]
im=Image.open("kaynak/yeni_okcu_bekleme_v1.gif"); B=[]
for k in range(20): im.seek(k); B.append(kes(im.convert("RGB"),(170,0,430,345),170/311,18,12))
SAKIN=[0,1,2,3,3,2,1,0]; ILK=list(range(4,20)); T=.947; YOL=3*T; DUR=1.2; TUR=2*(YOL+DUR)
ay,ab=max(k.getbbox()[3] for k in Y),max(k.getbbox()[3] for k in B)
W,H=900,400; F=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",20)
def poz(t,bek,ms):
    t%=TUR; sol=t>=YOL+DUR; u=t-(YOL+DUR if sol else 0)
    if u<YOL: q=Y[(8+int(u/T*32))%32]; a=ay; s=u/YOL
    else: q=B[bek[int((u-YOL)*1000/ms)%len(bek)]]; a=ab; s=1.0
    x=290+318*((1-s) if sol else s)
    return (q.transpose(Image.FLIP_LEFT_RIGHT) if sol else q),a,x
def sahne(t,bek,ms,yazi):
    p=Image.new("RGB",(W,H),(226,170,82)); d=ImageDraw.Draw(p); d.rectangle((0,376,W,H),fill=(92,62,44)); d.rectangle((0,376,W,381),fill=(150,112,62))
    for j in range(0,W,90): d.rectangle((j,384,j+20,391),fill=(60,38,28))
    q,a,x=poz(t,bek,ms); p.paste(q,(round(x-q.width/2),381-a),q); d.text((10,4),yazi,font=F,fill=(50,28,20)); return p
out=[]; n=int(TUR*1000/50)
for z in range(n): t=z*.05; s=Image.new("RGB",(W,H*2+6)); s.paste(sahne(t,ILK,100,"İlk hâli"),(0,0)); s.paste(sahne(t,SAKIN,180,"Sakin hâli"),(0,H+6)); out.append(s)
q=out[60].quantize(160); g=[o.quantize(palette=q,dither=0) for o in out]; g[0].save("yeni_okcu_devriye_sakin.gif",save_all=True,append_images=g[1:],duration=50,loop=0,disposal=1); print("kare",n,"tur",round(TUR,2))
s=Image.new("RGB",(4*450,2*403)); 
for i,z in enumerate((20,54,57,62,68,74,80,84)): s.paste(out[z].resize((450,403),Image.LANCZOS),((i%4)*450,(i//4)*403))
s.save(sys.argv[1]+"/dev.png")
