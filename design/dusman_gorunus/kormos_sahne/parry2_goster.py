# Dövüş içinde: 1. tur parry, karşılık yok; 2. tur parry, iki hafif + bir ağır karşı vuruş. Süreler oyundaki. python -X utf8 -B parry2_goster.py <avi.py klasörü>
import sys, math; sys.path.insert(0,sys.argv[1]); from avi import ac,al
from PIL import Image, ImageDraw, ImageFilter as Fl, ImageChops as C
m,fr=ac("C:/Users/User/AppData/Local/Temp/kut_ses/bar_oynanis.avi"); z=al(m,fr,1862)
KUTU=(540,500,1180,760); ZEMIN=714; OL=129/500; ms=20; en,boy=640,260; W,H=1280,800; Z={}
def kuc(f,e=110): f=f.resize((round(W*OL),round(H*OL)),Image.BOX); f.putalpha(f.getchannel("A").point(lambda v:255 if v>e else 0)); return f.transpose(0)
def bir(ad):
    if ad not in Z: Z[ad]=kuc(Image.open(ad))
    return Z[ad]
def V(n):
    k=bir(f"vurus_temiz/{n:03d}.png")
    if n<41: return k
    f=Image.open(f"vurus_izi/{n:03d}.png").resize(k.size,Image.BOX); a=f.getchannel("A").point(lambda v:0 if v<14 else min(255,int(255*(v/255)**.5*1.12))); i=Image.new("RGBA",k.size,(255,251,240,0)); i.putalpha(a); i=i.transpose(0); i.alpha_composite(k); return i
P=lambda n:bir(f"parry2_katman/{n:03d}_govde.png"); A=lambda n:bir(f"vurus_yeme_katman/{n:03d}_govde.png")
def kos(k):
    f=Image.open(f"kosu_kare/{k:03d}.png").convert("RGB"); r,g,b=f.split(); a=C.subtract(g,C.lighter(r,b)).point(lambda v:0 if v>14 else 255); f=Image.merge("RGB",(r,C.darker(g,C.lighter(r,b)),b)).convert("RGBA"); f.putalpha(a); o=Image.new("RGBA",(W,H),(0,0,0,0)); o.paste(f,(0,80)); return kuc(o)
def ef(ad,n,bo,mx,my,hx,hy,aci=0,ez=1):
    f=Image.open(f"{ad}/{n:03d}_efekt.png"); c,s=math.cos(math.radians(aci)),math.sin(math.radians(aci)); a,b=1/bo,1/(bo*ez); p,q,t=c*c*a+s*s*b,c*s*(a-b),s*s*a+c*c*b
    return kuc(f.transform((W,H),Image.AFFINE,(p,q,mx-p*hx-q*hy,q,t,my-q*hx-t*hy),Image.BICUBIC),40)
def kesik(o,yon,kal):
    k=Image.new("L",(W,H),0); d=ImageDraw.Draw(k); cx,cy,r=930,380,320; a0,a1=(115,250) if yon>0 else (245,110); u=a0+(a1-a0)*min(1,o*1.5); b=a0+(a1-a0)*max(0,o*1.5-.75); D=[];I=[]
    for i in range(41): t=b+(u-b)*i/40; w=kal*math.sin(math.pi*min(1,(i/40)**1.6))+2; q=math.radians(-t); D.append((cx+r*math.cos(q),cy+r*math.sin(q))); I.append((cx+(r-w)*math.cos(q),cy+(r-w)*math.sin(q)))
    d.polygon(D+I[::-1],fill=235); f=Image.new("RGBA",(W,H),(255,250,236,0)); f.putalpha(k.filter(Fl.GaussianBlur(2))); return f.resize((round(W*OL),round(H*OL)),Image.BOX).transpose(0)
BOS=P(110); VUR=[([BOS],.35)]+[([V(n) for n in l],s) for l,s in(((10,12,14,16,18,20,23,25,28,30,32),.45),((33,34,36,37),.15),((41,43,44,45),.08),((46,),.18))]; TC=1.03; TR=1.21
SEN=[([P(n) for n in(17,20,22,25,28,31,33,35,37,40)],.18),([P(n) for n in(44,50,56,60,64,68,72)],.42),([P(n) for n in(80,83,86,88,90,92,94,96,98,101)],.20)]
CARP=[ef("parry2_katman",n,.9,830,370,915,365) for n in(5,7,9,11,13,15,17,19,21,23,25,28,31)]
HAF=[[ef("vurus_yeme_katman",n,.55,640,380,620,380,a,.6) for n in(28,32,34,36,38,42,46)] for a in(70,-60)]; AGE=[ef("vurus_yeme_katman",n,.95,640,380,620,380,65,.8) for n in(88,90,92,94,96,98,100,104,107,110,114,118,122,126)]
AGIR=[A(n) for n in(96,98,100,104,107,110,110,110,114,114,118,122,126,130,134,138)]; KOS=[kos(k) for k in range(196,204)]
def sec(L,t):
    for l,s in L:
        if t<s: return l[min(len(l)-1,int(t/s*len(l)))]
        t-=s
    return BOS
it=lambda t,m,s:m*(1-(1-min(1,max(0,t)/s))**2)
X1=246; out=[]; T1=TR+.8+.25; TK=.26; T2=T1+TK; SON=T2+TR+.68+.62+.55; HV=[.16,.42,.68]; y=round(ZEMIN-500-(642+80)*OL)
def parla(k): r=Image.new("RGBA",k.size,(255,244,220,255)); q=Image.blend(k,r,.6); q.putalpha(k.getchannel("A")); return q
for i in range(int(SON*1000/ms)):
    g=i*ms/1000+.001; E=[]
    if g<T1: t=g; x=X1+it(t-TR,66,.3); k=sec(VUR+SEN,t); X=X1
    elif g<T2: u=(g-T1)/TK; x=X1+66*(1-u); k=KOS[min(7,int(u*8))]; t=-1; X=X1
    else:
        t=g-T2; x=X1+it(t-TR,66,.3); k=sec(VUR+SEN,t); h=t-TR
        for j,v in enumerate(HV):
            w=h-v
            if -.06<=w<.08: E.append((kesik((w+.06)/.14,(1,-1,1)[j],46 if j<2 else 88),x))
            if j<2 and 0<=w<.3: E.append((HAF[j][min(6,int(w/.3*7))],x)); 
            if j<2 and 0<=w<.04: k=parla(k)
            if j<2 and 0<=w<.08: x+=3
            if j==2 and w>=0:
                k=AGIR[min(15,int(w/.62*16))] if w<.62 else BOS
                if w<.55: E.append((AGE[min(13,int(w/.55*14))],X1+66))
                x+=it(w,60,.32)
    if TC<=t<TC+.5: E.append((CARP[min(12,int((t-TC)/.5*13))],X1))
    q=z.crop(KUTU); q.paste(k,(round(x-(W-570)*OL),y),k)
    for e,ex in E: q.paste(e,(round(ex-(W-570)*OL),y),e)
    out.append(q.resize((en*2,boy*2),0))
pal=out[int((TC+.1)*50)].quantize(220); G=[o.quantize(palette=pal,dither=0) for o in out]; G[0].save("kormos_parry_yeme_v2.gif",save_all=True,append_images=G[1:],duration=ms,loop=0,disposal=1); print(len(out),round(SON,2))
s=Image.new("RGB",(4*400,5*260)); b=T2+TR
for j,t in enumerate([1.0,1.05,1.12,1.24,1.3,1.36,1.42,1.6,1.78,1.86,1.94,2.02,b+.16,b+.2,b+.43,b+.5,b+.68,b+.74,b+.95,b+1.25]): s.paste(out[round(t*50)].resize((en,boy),1).crop((40,0,440,260)),((j%4)*400,(j//4)*260))
s.save(sys.argv[1]+"/kp2_oyun.png")
