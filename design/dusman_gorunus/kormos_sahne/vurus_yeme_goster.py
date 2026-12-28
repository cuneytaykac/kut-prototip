# İki hafif, bir ağır kılıç darbesi, oyun boyunda. Kılıç izi TEMSİLÎ. Kıvılcım kılıcın yönüne yatırılır; hafifte yarı boy. python -X utf8 -B vurus_yeme_goster.py <avi.py klasörü>
import sys, math; sys.path.insert(0,sys.argv[1]); from avi import ac,al
from PIL import Image, ImageDraw, ImageFilter as Fl
m,fr=ac("C:/Users/User/AppData/Local/Temp/kut_ses/bar_oynanis.avi"); z=al(m,fr,1862)
KUTU=(540,500,1180,760); ZEMIN=714; OL=129/500; ms=20; en,boy=640,260; W,H=1280,800; MX,MY=640,380
def kuc(f,e=110):
    f=f.resize((round(W*OL),round(H*OL)),Image.BOX); f.putalpha(f.getchannel("A").point(lambda v:255 if v>e else 0)); return f.transpose(0)
def govde(n): return kuc(Image.open(f"vurus_yeme_katman/{n:03d}_govde.png"))
def efekt(n,bo,aci,ez):          # bo: boy, aci: kılıcın yönü, ez: enine ezme
    f=Image.open(f"vurus_yeme_katman/{n:03d}_efekt.png"); c,s=math.cos(math.radians(aci)),math.sin(math.radians(aci)); a,b=1/bo,1/(bo*ez)
    M=(c*c*a+s*s*b,c*s*(a-b),0,c*s*(a-b),s*s*a+c*c*b,0); f=f.transform((W,H),Image.AFFINE,(M[0],M[1],MX-M[0]*MX-M[1]*MY,M[3],M[4],MY-M[3]*MX-M[4]*MY),Image.BICUBIC)
    return kuc(f,40)
def kesik(o,yon,kal):            # hilal: o 0..1 açılma
    k=Image.new("L",(W,H),0); d=ImageDraw.Draw(k); cx,cy,r=930,MY,320; n=40; a0,a1=(115,250) if yon>0 else (245,110); u=a0+(a1-a0)*min(1,o*1.5); b=a0+(a1-a0)*max(0,o*1.5-.75)
    dis=[];ic=[]
    for i in range(n+1): t=b+(u-b)*i/n; w=kal*math.sin(math.pi*min(1,(i/n)**1.6))+2; q=math.radians(-t); dis.append((cx+r*math.cos(q),cy+r*math.sin(q))); ic.append((cx+(r-w)*math.cos(q),cy+(r-w)*math.sin(q)))
    d.polygon(dis+ic[::-1],fill=235); f=Image.new("RGBA",(W,H),(255,250,236,0)); f.putalpha(k.filter(Fl.GaussianBlur(2))); f=f.resize((round(W*OL),round(H*OL)),Image.BOX); return f.transpose(0)
BOS=govde(20); DUR=.20
G_H=[govde(n) for n in(42,42,42,46)]; E_H=[efekt(n,.55,a,.6) for a in(70,) for n in(28,32,34,36,38,42,46)]; E_H2=[efekt(n,.55,-60,.6) for n in(28,32,34,36,38,42,46)]
AG=[96,98,100,104,107,110,110,110,114,114,118,122,126,130,134,138]; G_A=[govde(n) for n in AG]; E_A=[efekt(n,.95,65,.8) for n in(88,90,92,94,96,98,100,104,107,110,114,118,122,126)]
T=[.6,.98,1.42]; SON=2.75; S_A=.62; out=[]; X1=235
for i in range(int(SON*1000/ms)):
    t=i*ms/1000; b=BOS; ek=[]; x=X1
    for j,(v,yon) in enumerate(zip(T,(1,-1,1))):
        u=t-v
        if -.06<=u<.08: ek.append(kesik((u+.06)/.14,yon,46 if j<2 else 88))
        if j<2 and 0<=u<DUR: b=G_H[min(3,int(u/DUR*4))]
        if j<2 and 0<=u<.30: l=(E_H,E_H2)[j]; ek.append(l[min(6,int(u/.30*7))])
        if j==2 and u>=0:
            if u<S_A: b=G_A[min(15,int(u/S_A*16))]
            if u<.55: ek.append(E_A[min(13,int(u/.55*14))])
            x=X1+66*(1-(1-min(1,u/.32))**2)
    q=z.crop(KUTU); y=round(ZEMIN-500-(642+80)*OL)
    q.paste(b,(round(x-(W-570)*OL),y),b)
    for e in ek: q.paste(e,(round(X1-(W-570)*OL),y),e)
    out.append(q.resize((en*2,boy*2),0))
pal=out[int((T[2]+.06)*50)].quantize(220); g=[o.quantize(palette=pal,dither=0) for o in out]; g[0].save("kormos_vurus_yeme_v1.gif",save_all=True,append_images=g[1:],duration=ms,loop=0,disposal=1); print(len(out))
s=Image.new("RGB",(4*400,4*260))
for j,t in enumerate([.56,.62,.68,.76,.96,1.0,1.06,1.4,1.44,1.48,1.54,1.6,1.7,1.8,1.92,2.1]): s.paste(out[round(t*50)].resize((en,boy),1).crop((40,0,440,260)),((j%4)*400,(j//4)*260))
s.save(sys.argv[1]+"/ky_oyun.png")
