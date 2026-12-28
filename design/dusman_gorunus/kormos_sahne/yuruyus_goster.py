# Baltalının yürüyüşü bozkırda, oyun boyunda ve hızında (28). Döngü: videonun 17-56. kareleri (40), oynatma 1,5 kat.
# Film karesi 1440 geniş: 1 birim 3 px (oyunda 4). Körmös oyunda 172 px, burada 129. python -X utf8 -B yuruyus_goster.py <avi.py klasörü>
import sys; sys.path.insert(0,sys.argv[1]); from avi import ac,al
from PIL import Image, ImageChops as C, ImageDraw
A="C:/Users/User/AppData/Local/Temp/kut_ses/bar_oynanis.avi"; m,fr=ac(A); z=al(m,fr,1862)
KUTU=(540,540,986,760); ZEMIN=714; OL=129/500; KOK=580; ALT=641
def kes(k):
    f=Image.open(f"yuruyus_kare/{k:03d}.png").convert("RGB").crop((400,120,900,650)); r,g,b=f.split()
    y=C.subtract(g,C.lighter(r,b)); a=y.point(lambda v:0 if v>14 else 255); g=C.darker(g,C.lighter(r,b)); f=Image.merge("RGB",(r,g,b)).convert("RGBA"); f.putalpha(a)
    f=f.resize((round(f.width*OL),round(f.height*OL)),Image.BOX); f.putalpha(f.getchannel("A").point(lambda v:255 if v>110 else 0)); return f
K=[kes(k) for k in range(17,57)]
kx,ky=(KOK-400)*OL,(ALT-120)*OL
TUR=40/24/1.5; HIZ=28*3; YOL=TUR*HIZ; N=6; ms=40; n=round(N*TUR*1000/ms); en=KUTU[2]-KUTU[0]
print("tur",round(TUR,3),"yol",round(YOL,1),"kare",n)
out=[]
for i in range(n):
    t=i*N*TUR/n; q=z.crop(KUTU); p=K[int(t/TUR*40)%40]; x=-55+t*HIZ
    q.paste(p,(round(x-kx),round(ZEMIN-KUTU[1]-ky)),p); out.append(q.resize((en*2,(KUTU[3]-KUTU[1])*2),0))
pal=out[n//2].quantize(200); g=[o.quantize(palette=pal,dither=0) for o in out]
g[0].save("kormos_yuruyus_v1.gif",save_all=True,append_images=g[1:],duration=ms,loop=0,disposal=1)
s=Image.new("RGB",(3*en*2,3*440))
for j in range(9): s.paste(out[40+j*9],((j%3)*en*2,(j//3)*440))
s.resize((s.width//2,s.height//2),1).save(sys.argv[1]+"/kw1_oyun.png")
