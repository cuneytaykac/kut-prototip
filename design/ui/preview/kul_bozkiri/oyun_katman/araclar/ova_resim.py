"""python ova_resim.py <eski klasör> <yeni klasör> : yan yana, üç ekranlık örnek ve efekt denemesi. Klasörler: node oda.js uc <klasör> (eskisi KUT_ESKI=1 ile)"""
import sys,os
from PIL import Image,ImageDraw,ImageFont
E,Y=sys.argv[1]+'/',sys.argv[2]+'/'; K=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')+'/'; f=lambda n:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',n); Z=(24,23,28); ac=lambda p:Image.open(p).convert('RGB')
# yan yana
W,H,A,B=1920,1080,24,90; o=Image.new('RGB',(2*W+3*A,B+H+A+660+A),Z); d=ImageDraw.Draw(o)
for i,(k,b) in enumerate(((ac(E+'uc_1.png'),'Eski'),(ac(Y+'uc_1.png'),'Yeni'))):
    x=A+i*(W+A); d.text((x+W//2,B//2),b,font=f(56),fill=(236,230,220),anchor='mm'); o.paste(k,(x,B)); o.paste(k.crop((820,480,1444,920)).resize((936,660),0),(x,B+H+A)); o.paste(k.crop((540,620,1180,1060)).resize((960,660),0),(x+960,B+H+A))
o.save(K+'ova_eski_yeni.png')
# üç ekran: aynı odanın başı, ortası, sonu
o=Image.new('RGB',(3*W+4*A,B+H+A),Z); d=ImageDraw.Draw(o)
for i,b in enumerate(('Odanın başı','Ortası','Sonu')): x=A+i*(W+A); d.text((x+W//2,B//2),b,font=f(56),fill=(236,230,220),anchor='mm'); o.paste(ac(Y+f'uc_{i}.png'),(x,B))
o.save(K+'ova_uc_ekran.png')
# efekt: düz renk ile parlak çekirdek + koyu dış çizgi, eski ve yeni ovada
o=Image.new('RGB',(1940,1130),Z); d=ImageDraw.Draw(o)
for i,(k,b) in enumerate(((ac(E+'uc_0.png'),'Eski'),(ac(Y+'uc_0.png'),'Yeni'))):
    k=k.crop((960,720,1920,980)); q=ImageDraw.Draw(k)
    def yay(x,r,g,c): q.arc((x-r,170-r,x+r,170+r),250,20,fill=c,width=g)
    for j,(c,p) in enumerate((((38,190,196),(214,255,250)),((255,138,42),(255,240,190)))): yay(110+j*190,90,16,c); x=590+j*190; yay(x,93,22,(10,22,34)); yay(x,90,16,c); yay(x,86,6,p)
    x=10+i*965; d.text((x+480,34),b,font=f(40),fill=(236,230,220),anchor='mm'); d.text((x+230,84),'düz renk',font=f(26),fill=(190,186,178),anchor='mm'); d.text((x+700,84),'parlak çekirdek, koyu çizgi',font=f(26),fill=(190,186,178),anchor='mm'); o.paste(k.crop((0,0,955,260)),(x,110)); o.paste(k.convert('L').convert('RGB').crop((0,0,955,260)),(x,376)); o.paste(k.crop((40,30,420,220)).resize((955,477),0),(x,642))
o.save(K+'denetim/ova_efekt.png')
