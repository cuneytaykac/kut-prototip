# Baltalının koşusu bozkırda, oyun boyunda: devriye yürüyüşü (28), sonra koşu (85). Koşu döngüsü videonun 185-208. kareleri (24 kare, 2 adım).
# python -X utf8 -B kosu_goster.py <avi.py klasörü>
import sys; sys.path.insert(0,sys.argv[1]); from avi import ac,al
from PIL import Image, ImageChops as C, ImageDraw
m,fr=ac("C:/Users/User/AppData/Local/Temp/kut_ses/bar_oynanis.avi"); z=al(m,fr,1862)
KUTU=(540,540,1180,760); ZEMIN=714; OL=129/500; KOK=580; ALT=642; ms=40; en,boy=640,220
def kes(f):
    f=Image.open(f).convert("RGB").crop((340,120,940,660)); r,g,b=f.split(); a=C.subtract(g,C.lighter(r,b)).point(lambda v:0 if v>14 else 255)
    f=Image.merge("RGB",(r,C.darker(g,C.lighter(r,b)),b)).convert("RGBA"); f.putalpha(a); f=f.resize((round(600*OL),round(540*OL)),Image.BOX); f.putalpha(f.getchannel("A").point(lambda v:255 if v>110 else 0)); return f
Y=[kes(f"yuruyus_kare/{k:03d}.png") for k in range(17,57)]; K=[kes(f"kosu_kare/{k:03d}.png") for k in range(185,209)]
TY=40/36; HK=85*3; TK=24*33.3*OL/HK; T1=2.0; print("koşu turu",round(TK,3),"kare/sn",round(24/TK,1),"adım/dk",round(120/TK))
out=[]; n=round((T1+(en-190+120)/HK)*1000/ms)
for i in range(n):
    t=i*ms/1000; q=z.crop(KUTU)
    if t<T1: x=20+84*t; p=Y[int((t-T1+3*TY)/TY*40)%40]
    else: u=t-T1; x=20+84*T1+HK*u; p=K[int(u/TK*24)%24]
    q.paste(p,(round(x-(KOK-340)*OL),round(ZEMIN-540-(ALT-120)*OL)),p); out.append(q.resize((en*2,boy*2),0))
pal=out[n//2].quantize(200); g=[o.quantize(palette=pal,dither=0) for o in out]; g[0].save("kormos_kosu_v1.gif",save_all=True,append_images=g[1:],duration=ms,loop=0,disposal=1); print(n)
s=Image.new("RGB",(3*en,3*boy))
for j in range(9): s.paste(out[min(n-1,46+j*4)].resize((en,boy),1),((j%3)*en,(j//3)*boy))
s.save(sys.argv[1]+"/kk1_oyun.png")
s=Image.new("RGB",(8*236,3*216))
for j in range(24): t=Image.open(f"kosu_kare/{185+j}.png").convert("RGB").crop((340,100,960,668)).resize((236,216),1); ImageDraw.Draw(t).text((3,3),str(185+j)); s.paste(t,((j%8)*236,(j//8)*216))
s.save(sys.argv[1]+"/kk1_dongu.png")
