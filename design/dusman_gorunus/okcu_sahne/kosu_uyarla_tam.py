# TAM BOY (1280x720), SEÇİLEN KOŞU: koşu v2 videosundaki şövalyeyi bizim okçuya çevirir. Hareket ve tuğ videodan; miğfer bizim okçudan; renk koyu lacivert; baldır çelik.
# python -B kosu_uyarla_tam.py kare_klasoru cikti bas son
import sys, colorsys
from collections import deque
from PIL import Image, ImageDraw, ImageChops, ImageStat
K,C,A,B=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
q=lambda x,y:(280+x/1.1176,40+y/1.1176)                          # yakın resim -> tam boy
def yari(k): return Image.open(f"{K}/{k:03d}.png").convert("RGB")
def yes(r,g,b): return g>r+22 and g>b+22
# bizim miğfer (tuğsuz)
w=Image.open("yeni_okcu_yuruyus_renkli/090.png").convert("RGB"); u=lambda x,y:(380+(x-770)/1.1176,20+y/1.1176)
P=[u(*p) for p in((1021,86),(1034,86),(1036,97),(1062,106),(1082,130),(1094,160),(1094,190),(1084,226),(1066,222),(1040,206),(1020,210),(972,206),(984,170),(986,130),(1000,108),(1018,98))]
m=Image.new("L",w.size,0); ImageDraw.Draw(m).polygon(P,fill=255); r,g,b=w.split()
m=ImageChops.subtract(m,ImageChops.multiply(ImageChops.subtract(g,r).point(lambda v:255 if v>18 else 0),ImageChops.subtract(g,b).point(lambda v:255 if v>18 else 0)))
h=w.convert("RGBA"); h.putalpha(m); bx=m.getbbox(); h=h.crop(bx); S=0.95; h=h.resize((round(h.width*S),round(h.height*S)),Image.BOX); h.putalpha(h.getchannel("A").point(lambda v:255 if v>110 else 0))
ux,uy=((u(1027,90)[0]-bx[0])*S,(u(1027,90)[1]-bx[1])*S)
# şövalyenin miğferi (88. karede) ve takibi
V=[q(*p) for p in((472,100),(446,112),(434,140),(430,192),(462,204),(482,192),(484,206),(521,230),(534,214),(543,180),(541,138),(520,108),(490,98))]
rb=(int(q(434,98)[0]),int(q(434,98)[1]),int(q(541,98)[0]),int(q(541,226)[1])); ref=yari(88).crop(rb)
for k in range(A,B):
    f=yari(k); en=min((sum(ImageStat.Stat(ImageChops.difference(ref,f.crop((rb[0]+x,rb[1]+y,rb[2]+x,rb[3]+y)))).mean),x,y) for x in range(-12,13,1) for y in range(-30,22)); dx,dy=en[1:]
    p=f.load(); W,H=f.size
    alt=[(x,y) for y in range(400,680) for x in range(300,1040) if not yes(*p[x,y])]
    kv={(x,y) for x,y in alt if p[x,y][0]>p[x,y][2]+12 and p[x,y][0]>45}                 # kahverengi
    hx,hy=q(385,455)[0]+dx,q(385,455)[1]+dy                                             # kalça
    gor=set(); par=[]; kivrim=set()
    for s in kv:
        if s in gor: continue
        d=deque([s]); gor.add(s); c=[]
        while d:
            x,y=d.popleft(); c.append((x,y))
            for n in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
                if n in kv and n not in gor: gor.add(n); d.append(n)
        if len(c)>1000 and max((x-hx)**2+(y-hy)**2 for x,y in c)>150**2 and sum(y for _,y in c)/len(c)>hy+50: par.append(c)
        elif 250<len(c)<3000 and sum(y for _,y in c)/len(c)>2*243+dy and sum(x for x,_ in c)/len(c)<2*352: kivrim|=set(c)      # ayrı kalan çizme kıvrımı
    celik=set()
    for c in par:
        ax,ay=min(c,key=lambda t:(t[0]-hx)**2+(t[1]-hy)**2); u0=max(((x-ax)**2+(y-ay)**2)**.5 for x,y in c)
        celik|={(x,y) for x,y in c if ((x-ax)**2+(y-ay)**2)**.5<0.60*u0}
    EL={90:lambda x,y:x<270 or y>302,91:lambda x,y:(x<284 and y<293) or y>303,103:lambda x,y:(y>300 and x<299) or (y>256 and 287<x<316 and x<301+(y-256) and x-287>(y-264)*.3),92:lambda x,y:y>300 or (x>293 and y>277)}   # bacaklar üst üste: ayaklar elle (yarım boy ölçüsü)
    if k in EL: celik={t for c in par for t in c if not EL[k](t[0]/2,t[1]/2)}
    celik|=kivrim
    KOL={85:(266,135,263,161),86:(267,136,263,161),87:(271,141,268,167),88:(276,149,274,177),89:(282,157,285,184),90:(289,161,296,186),91:(300,164,313,185),92:(312,166,330,180),93:(322,160,339,174),94:(328,159,351,166),95:(333,158.5,355,159),96:(335,157,360,158.5),97:(334,160,357,161),98:(329,163,352,168.5),99:(325,166,346,177),100:(315,170,335,185),101:(307,166,321,183),102:(296,166,306,186),103:(284,157,292,183),104:(279,148.5,281.5,174),105:(273.5,141,271,166)}
    ax,ay,bx_,by_=[2*v for v in KOL[k]]; L=((bx_-ax)**2+(by_-ay)**2)**.5; ex,ey=(bx_-ax)/L,(by_-ay)/L; bilek=set()      # dirsek -> bilek
    for y in range(int(min(ay,by_))-30,int(max(ay,by_))+30):
        for x in range(int(min(ax,bx_))-30,int(max(ax,bx_))+30):
            t=(x-ax)*ex+(y-ay)*ey; n=abs((y-ay)*ex-(x-ax)*ey); r,g,b=p[x,y]
            if -5<t<L-2 and n<25-7*max(0,t)/L and r>b+8 and r>g+3: bilek.add((x,y))
    for y in range(H):
        for x in range(W):
            r,g,b=p[x,y]
            if yes(r,g,b): continue
            if (x,y) in bilek: l=(r*.45+g*.4+b*.15)*1.12; p[x,y]=(int(l*.80),int(l*.93),int(min(255,l*1.14))); continue
            if (x,y) in celik: l=(r*.45+g*.4+b*.15)*0.98; p[x,y]=(int(l*.80),int(l*.93),int(min(255,l*1.14))); continue
            hh,s,v=colorsys.rgb_to_hsv(r/255,g/255,b/255)
            if b>=r-4: l=(r+g+b)/3*.80; p[x,y]=(int(l*.80),int(l*.93),int(min(255,l*1.16)))
            elif v<.80: p[x,y]=(int(r*.76),int(g*.74),int(b*.74))
    m2=Image.new("L",f.size,0); ImageDraw.Draw(m2).polygon([(x+dx,y+dy) for x,y in V],fill=255)
    yz=ImageDraw.Draw(f); bos=Image.new("RGB",f.size,(88,168,93)); f.paste(bos,(0,0),m2)
    yz.polygon([(q(*t)[0]+dx,q(*t)[1]+dy) for t in((452,182),(470,150),(512,170),(516,214),(500,226),(478,214))],fill=(19,23,31))
    tx,ty=q(472,103)[0]+dx,q(472,103)[1]+dy; f.paste(h,(round(tx-ux),round(ty-uy)),h)
    f.save(f"{C}/{k:03d}.png"); print(k,dx,dy,round(en[0],1),[len(c) for c in par],end=" | ")
