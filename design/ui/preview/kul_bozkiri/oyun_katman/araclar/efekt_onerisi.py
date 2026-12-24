# python efekt_onerisi.py <film karesi> : aynı yay, sol: tek düz renk, sağ: parlak çekirdek + koyu dış çizgi; altta gri hâli
import sys,os
from PIL import Image,ImageDraw
K=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../denetim/'); f=Image.open(sys.argv[1]).convert('RGB').crop((560,640,1840,900))
def yay(d,x,y,r,k,c): d.arc((x-r,y-r,x+r,y+r),250,20,fill=c,width=k)
o=Image.new('RGB',(1280,520)); d=ImageDraw.Draw(f)
for i,(c,p) in enumerate((((38,190,196),(214,255,250)),((255,138,42),(255,240,190)))):
    x=120+i*170; yay(d,x,190,90,16,c)
    x=760+i*190; yay(d,x,190,93,22,(10,22,34)); yay(d,x,190,90,16,c); yay(d,x,190,86,6,p)
o.paste(f,(0,0)); o.paste(f.convert('L').convert('RGB'),(0,260)); o.save(K+'efekt_onerisi.png')
