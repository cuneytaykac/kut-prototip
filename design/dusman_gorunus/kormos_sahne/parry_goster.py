# Balta iner, karşılanır (0,18 donma), geri teper, çöker, kalkar (0,8 sn), oyun boyunda. python -X utf8 -B parry_goster.py <avi.py klasörü>
import sys; sys.path.insert(0,sys.argv[1]); from avi import ac,al
from PIL import Image
m,fr=ac("C:/Users/User/AppData/Local/Temp/kut_ses/bar_oynanis.avi"); z=al(m,fr,1862)
KUTU=(540,500,1180,760); ZEMIN=714; OL=129/500; ms=20; en,boy=640,260; W,H=1280,800
def kuc(f,e=110): f=f.resize((round(W*OL),round(H*OL)),Image.BOX); f.putalpha(f.getchannel("A").point(lambda v:255 if v>e else 0)); return f.transpose(0)
def iz(n):
    f=Image.open(f"vurus_izi/{n:03d}.png").resize((round(W*OL),round(H*OL)),Image.BOX); a=f.getchannel("A").point(lambda v:0 if v<14 else min(255,int(255*(v/255)**.5*1.12))); f=Image.new("RGBA",f.size,(255,251,240,0)); f.putalpha(a); return f.transpose(0)
def V(n):
    k=kuc(Image.open(f"vurus_temiz/{n:03d}.png"))
    if n>=41: i=iz(n); i.alpha_composite(k); return i
    return k
G=lambda n:kuc(Image.open(f"parry_yeme_katman/{n:03d}_govde.png"))
def E(n,bo=.85,mx=808,my=375,hx=915,hy=365):      # patlamanın ortası baltanın değdiği yere taşınır
    f=Image.open(f"parry_yeme_katman/{n:03d}_efekt.png"); return kuc(f.transform((W,H),Image.AFFINE,(1/bo,0,mx-hx/bo,0,1/bo,my-hy/bo),Image.BICUBIC),40)
BOS=G(140); L=[]                                    # (kare, süre, hâl)
def ek(l,s,h): L.extend((k,s/len(l),h) for k in l)
ek([BOS],.45,0); ek([V(n) for n in(10,12,14,16,18,20,23,25,28,30,32)],.45,0); ek([V(n) for n in(33,34,36,37)],.15,0); ek([V(n) for n in(41,43,44,45)],.08,0); ek([V(46)],.18,1)
ek([G(n) for n in(18,20,23,25,29,31,35,37,38,40)],.22,2); ek([G(n) for n in(42,45,50,50)],.36,2); ek([G(n) for n in(110,115,118,121,123,125,127,130)],.22,2); ek([G(135),BOS],.12,3); ek([BOS],.5,3)
EF=[E(n) for n in(3,5,7,9,11,13,15,17,19,21,23,25,28,30,33,36,38,42,45,50,55)]
Tc=.45+.45+.15+.08; Tr=Tc+.18; son=sum(s for _,s,_ in L); X1=246; out=[]; y=round(ZEMIN-500-(642+80)*OL)
for i in range(int(son*1000/ms)):
    t=i*ms/1000+.001; u=0
    for k,s,h in L:
        if t<u+s: break
        u+=s
    x=X1+(66*(1-(1-min(1,(t-Tr)/.3))**2) if t>Tr else 0); q=z.crop(KUTU)
    if 1.13<=t<1.17: x+=1
    q.paste(k,(round(x-(W-570)*OL),y),k)
    if t>=Tc and t<Tc+.72: e=EF[min(20,int((t-Tc)/.72*21))]; q.paste(e,(round(X1-(W-570)*OL),y),e)
    out.append(q.resize((en*2,boy*2),0))
pal=out[int((Tc+.1)*50)].quantize(220); g=[o.quantize(palette=pal,dither=0) for o in out]; g[0].save("kormos_parry_yeme_v1.gif",save_all=True,append_images=g[1:],duration=ms,loop=0,disposal=1); print(len(out),round(Tc,2),round(son,2))
s=Image.new("RGB",(4*400,4*260))
for j,t in enumerate([1.0,1.08,1.12,1.16,1.24,1.32,1.36,1.4,1.44,1.48,1.54,1.7,1.88,1.94,2.0,2.16]): s.paste(out[round(t*50)].resize((en,boy),1).crop((40,0,440,260)),((j%4)*400,(j//4)*260))
s.save(sys.argv[1]+"/kp_oyun.png")
