# Fark etme anı: devriye (28, göz karanlık) -> durur, gözü yanar, baltayı kavrar, eğilir (0,30 sn; oyundaki notice_time) -> koşu (85). Yalnız videodaki kareler; göz ışığı ayrı katman (goz_isigi/). python -X utf8 -B fark_etme_goster.py <avi.py klasörü>
import sys,json; sys.path.insert(0,sys.argv[1]); from avi import ac,al
from PIL import Image,ImageChops as C,ImageFilter as F
m,fr=ac("C:/Users/User/AppData/Local/Temp/kut_ses/bar_oynanis.avi"); z=al(m,fr,1862)
KUTU=(540,500,1180,760); ZEMIN=714; OL=129/500; ms=20; en,boy=640,260; W,H=1280,800; Z={}
def kuc(f,e=110): f=f.resize((round(W*OL),round(H*OL)),Image.BOX); f.putalpha(f.getchannel("A").point(lambda v:255 if v>e else 0)); return f.transpose(0)
def kes(p):
    f=Image.open(p).convert("RGB"); r,g,b=f.split(); a=C.subtract(g,C.lighter(r,b)).point(lambda v:0 if v>14 else 255); f=Image.merge("RGB",(r,C.darker(g,C.lighter(r,b)),b)).convert("RGBA"); f.putalpha(a); o=Image.new("RGBA",(W,H),(0,0,0,0)); o.paste(f,(0,80)); return kuc(o)
def goz(ad):
    k=Image.open(f"goz_isigi/{ad}.png"); sz=(round(W*OL),round(H*OL)); a=k.resize(sz,Image.BOX).point(lambda v:min(255,int(v*1.7))); h=k.filter(F.GaussianBlur(13)).resize(sz,Image.BOX); g=k.filter(F.GaussianBlur(30)).resize(sz,Image.BOX)
    return [x.transpose(0) for x in (a,h,g)]
Y=[(kes(f"yuruyus_kare/{k:03d}.png"),None,580,642) for k in range(17,57)]
K=[(kes(f"kosu_kare/{k:03d}.png"),goz(f"kosu_kare_{k:03d}"),580,642) for k in range(185,209)]
S=lambda n:(kuc(Image.open(f"savunma_katman/{n:03d}_govde.png")),goz(f"savunma_kare_{n:03d}"),570,642); BOS=(kuc(Image.open("parry2_katman/110_govde.png")),goz("parry2_kare_110"),570,642)
FARK=[(BOS,.05)]+[(S(n),s) for n,s in((4,.025),(5,.025),(6,.03),(7,.03),(109,.03),(121,.05),(120,.035),(7,.025))]; TF=sum(s for _,s in FARK); TY=40/36; TK=24*33.3*OL/255; T1=1.35; YAN=T1+.075
print("fark etme",round(TF,3),"koşu turu",round(TK,3)); X0=246+255*.95+84*T1; out=[]; olay=[]; SON=T1+TF+.93; KIR=(255,120,34); eski=None
for i in range(int(SON*1000/ms)):
    t=i*ms/1000+.001
    if t<T1: j=int((t-T1+3*TY)/TY*40)%40; p=Y[j]; x=X0-84*t; ad=("y",(j-10)//20%2)
    elif t<T1+TF:
        u=t-T1; x=X0-84*T1; ad=("f",0)
        for p,s in FARK:
            if u<s: break
            u-=s
    else: u=t-T1-TF; j=int(u/TK*24+4)%24; p=K[j]; x=X0-84*T1-255*u; ad=("k",(j-4)//12%2)
    if ad!=eski: olay.append((round(t,3),ad[0])); eski=ad
    k,g,kx,alt=p; X=round(x-(W-kx)*OL); y=round(ZEMIN-500-(alt+80)*OL); q=z.crop(KUTU); q.paste(k,(X,y),k)
    if g and t>=YAN:
        w=t-YAN; ac_=min(1,w/.06); par=max(0,1-w/.32)
        q.paste(KIR,(X,y),g[2].point(lambda v:min(230,int(v*(7*par)*ac_)))); q.paste(KIR,(X,y),g[1].point(lambda v:min(200,int(v*(1.5+2*par)*ac_)))); q.paste((255,206,112),(X,y),g[0].point(lambda v:int(v*ac_)))
    out.append(q.resize((en*2,boy*2),0))
pal=out[int((YAN+.08)*50)].quantize(240); G=[o.quantize(palette=pal,dither=0) for o in out]; G[0].save("kormos_fark_etme_v1.gif",save_all=True,append_images=G[1:],duration=ms,loop=0,disposal=1); json.dump([olay,YAN],open(sys.argv[1]+"/fark_olay.json","w")); print(len(out),olay)
s=Image.new("RGB",(4*480,3*320))
for j,t in enumerate([1.0,1.33,1.37,1.41,1.45,1.49,1.53,1.58,1.63,1.67,1.85,2.1]):
    o=out[round(t*50)]; x=int((X0-84*min(t,T1)-255*max(0,t-T1-TF))*2); x=max(0,min(1280-360,x-200)); s.paste(o.crop((x,150,x+360,390)).resize((480,320),0),((j%4)*480,(j//4)*320))
s.save(sys.argv[1]+"/kf_oyun.png")
