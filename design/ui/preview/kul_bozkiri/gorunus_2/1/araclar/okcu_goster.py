"""İşaretli bölgeyi pembe gösterir: python -B okcu_goster.py çıktı.png"""
import sys
from PIL import Image
P="C:/Users/User/AppData/Local/Temp/kut_ses/gorunus_1/assets/character/kormos_archer/"
o=Image.new("RGB",(2000,1080),(222,170,86)); X=Y=0; hh=0
for n,a,b in (("idle",4,2),("walk",7,4),("attack",6,4),("hurt",4,1),("attack_arms",5,2)):
    f=Image.open(P+n+".png").convert("RGBA"); w,h=f.width//a,f.height//b
    for i in range(a*b):
        c=f.crop((i%a*w,i//a*h,i%a*w+w,i//a*h+h)); bb=c.getbbox()
        if not bb or (n in ("idle","walk") and i%3): continue
        d=c.copy(); al=c.getchannel("A").point(lambda v:255 if v==254 else 0); d.paste(Image.blend(c,Image.new("RGBA",c.size,(255,60,200,255)),.6),(0,0),al)
        d=d.crop((bb[0],bb[1],bb[2],bb[1]+min(230,bb[3]-bb[1]))); d=d.resize((int(d.width*.8),int(d.height*.8)),Image.BOX)
        if X+d.width>2000: X=0; Y+=hh+4; hh=0
        o.paste(d,(X,Y),d); X+=d.width+4; hh=max(hh,d.height)
o.save(sys.argv[1])
