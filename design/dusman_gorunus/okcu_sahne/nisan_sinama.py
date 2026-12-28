# Sef sinamasi: far kol+yay arkada, govde satir kaydirarak egilir (dikissiz), bas yarim, on kol omuzdan tam doner
import sys,math
from PIL import Image,ImageDraw
src=Image.open("art_src/enemies/kul_bozkiri/okcu_yeni/kare/atis/13_14.png")
im=src.resize((320,230),0) if False else src.crop((0,0,640,460)).resize((320,230),Image.BOX)
px=im.load()
for y in range(230):
    for x in range(320):
        r,g,b,a=px[x,y]; px[x,y]=(r,g,b,255) if a>120 else (0,0,0,0)
P=lambda pts:[(60+x/8,30+y/8) for x,y in pts]
def mask(*polys):
    m=Image.new("L",im.size,0); d=ImageDraw.Draw(m)
    for p in polys: d.polygon(P(p),fill=255)
    return m
def take(m):
    o=Image.new("RGBA",im.size); o.paste(im,(0,0),m); return o
# kiris temizligi
for y in range(230):
    for x in range(320):
        X,Y=(x-60)*8,(y-30)*8; r,g,b,a=px[x,y]
        if not a: continue
        if 830<=X<=985 and (Y<440 or 610<Y<850): px[x,y]=(0,0,0,0)
        elif 720<=X<=830 and (505<Y<625 or 370<Y<455) and min(r,g,b)>105: px[x,y]=px[x-2,y] if px[x-2,y][3] and min(px[x-2,y][:3])<105 else (34,38,50,255)
bow=mask([(812,495),(1160,495),(1160,440),(985,200),(985,100),(1240,100),(1240,930),(980,930),(980,840),(1180,620),(812,612)])
arrow=mask([(745,455),(1330,455),(1330,498),(925,498),(925,530),(760,520)])
arm=mask([(370,455),(445,440),(660,452),(748,452),(752,535),(700,545),(640,545),(540,552),(470,556),(395,552)])
head=mask([(455,100),(720,100),(720,205),(835,280),(835,462),(700,452),(590,436),(590,330),(520,370),(455,370)])
L_bow,L_arrow,L_arm,L_head=take(bow),take(arrow),take(arm),take(head)
body=im.copy()
for m in (bow,arrow,arm,head): body.paste((0,0,0,0),(0,0),m)
# altta kalan yerler
under=Image.new("RGBA",im.size); d=ImageDraw.Draw(under)
d.polygon(P([(470,600),(470,470),(540,440),(640,425),(740,435),(800,470),(815,540),(812,640),(640,620)]),fill=(27,31,43,255))
d.polygon(P([(560,440),(640,425),(740,435),(800,470),(700,470)]),fill=(44,51,70,255))
d.ellipse([60+500/8,30+455/8,60+640/8,30+590/8],fill=(52,62,86,255),outline=(20,23,32,255))
under.alpha_composite(body); body=under
sh=Image.new("RGBA",im.size); d=ImageDraw.Draw(sh)
d.polygon(P([(690,505),(830,505),(830,600),(700,600)]),fill=(24,26,33,255)); sh.alpha_composite(L_bow); L_bow=sh
def rot(l,deg,c):
    k=4; b=l.resize((l.width*k,l.height*k),0).rotate(deg,Image.NEAREST,center=((c[0]+.5)*k,(c[1]+.5)*k))
    return b.resize(l.size,Image.NEAREST)
def pt(p,deg,c):
    a=math.radians(-deg); x,y=p[0]-c[0],p[1]-c[1]; return (c[0]+x*math.cos(a)-y*math.sin(a),c[1]+x*math.sin(a)+y*math.cos(a))
SH=(60+690/8,30+510/8); NK=(60+690/8,30+440/8); BEL=30+760/8
def pose(A):
    lean=A*.22; o=Image.new("RGBA",im.size)
    f=lambda y:-math.tan(math.radians(lean))*max(0,BEL-y)*min(1,max(0,BEL-y)/20)
    sx=f(SH[1]); mv=lambda l:l.transform(l.size,Image.AFFINE,(1,0,-round(sx),0,1,0),0)
    arma=A
    T=[pt((60+a/8,30+b/8),arma,SH) for a,b in((1003,175),(738,490),(1000,860))]
    o.alpha_composite(mv(rot(L_bow,arma,SH)))
    b=Image.new("RGBA",im.size)
    for y in range(230): b.paste(body.crop((0,y,320,y+1)),(round(f(y)),y))
    ImageDraw.Draw(o).line([(round(x+sx),round(y)) for x,y in T],fill=(196,190,172,255))
    o.alpha_composite(b); o.alpha_composite(mv(rot(L_head,A*.6,NK)))
    o.alpha_composite(mv(rot(L_arrow,arma,SH))); o.alpha_composite(mv(rot(L_arm,arma,SH)))
    return o
out=Image.new("RGB",(4*560,2*600),(226,170,82))
for i,A in enumerate((60,40,20,0,-20,-40,-60)):
    q=pose(A).crop((60,5,247,205)).resize((561,600),0); out.paste(q,(i%4*560,i//4*600),q)
q=im.crop((60,5,247,205)).resize((561,600),0); out.paste(q,(3*560,600),q)
out.save(sys.argv[1])
