# Zıplama, yıkılma gibi duruşu çok değişen karelerin son temizliği: pantolon rengi, saçak arası beyazlar, kopuk noktalar.
# kullanım: python clean_air.py <kare_klasoru> <cikti_klasoru>
import sys,glob,os
from PIL import Image
from clean_block import comps,neutral,TR,N8
src,out=sys.argv[1:3]; os.makedirs(out,exist_ok=True)
for f in sorted(glob.glob(src+"/*.png")):
    q=Image.open(f).convert("RGBA"); W,H=q.size; p=q.load(); bb=q.getbbox(); y0=bb[1]+int((bb[3]-bb[1])*.42); st=[0,0]
    for b in list(comps(p,W,H,(0,y0,W,H),lambda c:neutral(c) and 110<=sum(c[:3])<=430)):
        if len(b)<60: continue
        ys=[e for _,e in b]; xs=[a for a,_ in b]
        if max(ys)-min(ys)<12: continue
        for n in b: s=sum(p[n][:3]); p[n]=TR[0 if s<185 else 1 if s<300 else 2]+(255,)
        st[0]+=len(b)
    for b in list(comps(p,W,H,(0,y0,W,H),lambda c:c[3] and c[2]>.66*c[0] and max(c[:3])-min(c[:3])<56 and sum(c[:3])>215 and c[:3] not in TR)):  # pantolondaki parlama
        ed={(a+i,e+j) for a,e in b for i,j in N8}-set(b)
        if len(b)>=8 and sum(p[n][:3] in TR for n in ed if 0<=n[0]<W and 0<=n[1]<H)>.4*len(ed):
            for n in b: p[n]=TR[2]+(255,)
    for b in list(comps(p,W,H,(0,y0,W,H),lambda c:c[3] and min(c[:3])>=108 and max(c[:3])-min(c[:3])<46)):
        ed={(a+i,e+j) for a,e in b for i,j in N8}-set(b)
        if len(b)>90: continue
        dark=sum(p[n][:3] in TR for n in ed if 0<=n[0]<W and 0<=n[1]<H)
        for n in b: p[n]=TR[2]+(255,) if dark>.4*len(ed) else (0,0,0,0)
        st[1]+=len(b)
    for b in list(comps(p,W,H,(0,0,W,H),lambda c:c[3]>0)):
        if len(b)<60:
            for n in b: p[n]=(0,0,0,0)
    for y in range(H):                           # kalkan demiri: mavimsi -> nötr gri
        for x in range(W):
            c=p[x,y]
            if c[3] and c[2]-c[0]>8: g=(c[0]+c[1]+c[2])//3; p[x,y]=(g,max(0,g-3),min(255,g+4),255)
    q.save(out+"/"+os.path.basename(f)); print(os.path.basename(f)[:2],st,end=" ")
