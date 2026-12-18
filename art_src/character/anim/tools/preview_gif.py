# kullanım: preview_gif.py <kare_klasoru> <cikti.gif> <x0> <x1> <ms,ms,...>  (solda 2x, sağda 2560x1440 ekrandaki boy)
import sys,glob
from PIL import Image
n,out,x0,x1,du=sys.argv[1:6]; x0=int(x0); x1=int(x1); B=(54,66,62); R=196/294
HH=345 if Image.open(sorted(glob.glob(n+"/*.png"))[0]).height<380 else 385  # zıplama tuvali daha yüksek
I=[Image.open(f).crop((x0,0,x1,HH)) for f in sorted(glob.glob(n+"/*.png"))]; D=[int(i) for i in du.split(",")]; D=D*len(I) if len(D)==1 else D; w=x1-x0; G=[]
for q in I:
    z=q.resize((w*2,HH*2),Image.NEAREST); s=q.resize((round(w*R),round(HH*R)),Image.LANCZOS)
    c=Image.new("RGB",(w*2+s.width+10,HH*2),B); c.paste(z,(0,0),z); c.paste(s,(w*2+5,HH*2-s.height),s); G.append(c)
from collections import Counter
cnt=Counter(); [cnt.update({c[1][:3]:c[0] for c in q.getcolors(99999) if c[1][3]==255}) for q in I]
cols=[B]                                                      # sık renkler + az ama parlak olanlar (kor, kıvılcım, yüz)
for c,n_ in sorted(cnt.items(),key=lambda k:-k[1]*(30 if max(k[0])>190 else 1)):
    if len(cols)<256 and all(abs(c[0]-d[0])+abs(c[1]-d[1])+abs(c[2]-d[2])>9 for d in cols): cols.append(c)
pi=Image.new("P",(1,1)); pl=[v for c in cols for v in c]; pi.putpalette(pl+list(B)*(256-len(cols)))
G=[g.quantize(palette=pi,dither=Image.Dither.NONE) for g in G]; G[0].save(out,save_all=True,append_images=G[1:],duration=D,loop=0,disposal=1); print(len(G),len(cols),sum(D))
