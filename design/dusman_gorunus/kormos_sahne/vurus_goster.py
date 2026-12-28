# Vuruş oyun süresinde (kaldırma .45, donma .15, vuruş .10, takılı .60, sökme .20) ve boyunda; sağdan koşar gelir, çırağın önünde vurur.
# İz: vurus_izi/ ayrı katman, baltanın arkasında, parlaklığı burada artırılır.
# python -X utf8 -B vurus_goster.py <avi.py klasörü>
import sys; sys.path.insert(0,sys.argv[1]); from avi import ac,al
from PIL import Image, ImageChops as C, ImageDraw
m,fr=ac("C:/Users/User/AppData/Local/Temp/kut_ses/bar_oynanis.avi"); z=al(m,fr,1862)
KUTU=(540,500,1180,760); ZEMIN=714; OL=129/500; ms=20; en,boy=640,260
def kuc(f): f=f.resize((round(f.width*OL),round(f.height*OL)),Image.BOX); f.putalpha(f.getchannel("A").point(lambda v:255 if v>110 else 0)); return f.transpose(0)
def kes(p):
    f=Image.open(p).convert("RGB"); r,g,b=f.split(); a=C.subtract(g,C.lighter(r,b)).point(lambda v:0 if v>14 else 255); f=Image.merge("RGB",(r,C.darker(g,C.lighter(r,b)),b)).convert("RGBA"); f.putalpha(a); o=Image.new("RGBA",(1280,800),(0,0,0,0)); o.paste(f,(0,80)); return kuc(o)
def iz(n):
    f=Image.open(f"vurus_izi/{n:03d}.png"); f=f.resize((round(f.width*OL),round(f.height*OL)),Image.BOX); a=f.getchannel("A").point(lambda v:0 if v<14 else min(255,int(255*(v/255)**.5*1.12))); f=Image.new("RGBA",f.size,(255,251,240,0)); f.putalpha(a); return f.transpose(0)
def tam(n):
    k=kuc(Image.open(f"vurus_temiz/{n:03d}.png"))
    if 41<=n<=49: z=iz(n); z.alpha_composite(k); return z
    return k
V=lambda l:[(tam(n),n) for n in l]
E=[(V([10,12,14,16,18,20,23,25,28,30,32]),.45),(V([33,34,36,37]),.15),(V([41,43,44,45,46,47]),.12),(V([48,48,48,49,49,50,50]+list(range(52,73,2))),.60),(V(range(74,91,4)),.20),(V(range(92,107,2)),.27)]
K=[kes(f"kosu_kare/{k:03d}.png") for k in range(185,209)]; D=E[0][0][0][0]
HK=255; TK=24*33.3*OL/HK; X1=228; T0=1.5; olay=[]                       # X1: gövdenin durduğu yer
t=0
while t<T0: olay.append((K[int(t/TK*24)%24],X1+HK*(T0-t),0)); t+=ms/1000
T=[T0]
for l,s in E: T.append(T[-1]+s)
son=T[-1]+.35; vur=T[3]
while t<son:
    p=D
    for (l,s),a in zip(E,T):
        if a<=t<a+s: p=l[min(len(l)-1,int((t-a)/s*len(l)))][0]
    olay.append((p,X1,t)); t+=ms/1000
out=[]
for p,x,t in olay:
    q=z.crop(KUTU); q.paste(p,(round(x-(1280-570)*OL),round(ZEMIN-500-(642+80)*OL)),p); out.append(q.resize((en*2,boy*2),0))
pal=out[len(out)//2].quantize(200); g=[o.quantize(palette=pal,dither=0) for o in out]; g[0].save("kormos_vurus_v1_izli.gif",save_all=True,append_images=g[1:],duration=ms,loop=0,disposal=1); print(len(out),[round(v,2) for v in T])
i0=int(T[2]/ms*1000); s=Image.new("RGB",(4*400,3*260))
for j in range(12): s.paste(out[i0-1+j].resize((en,boy),1).crop((30,0,430,260)),((j%4)*400,(j//4)*260))
s.save(sys.argv[1]+"/kv1_izli.png")
