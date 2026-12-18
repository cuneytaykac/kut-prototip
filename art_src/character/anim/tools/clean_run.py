# Koşu karelerini temizler: diz/çorap -> pantolon, arkadaki bıçak ucu -> silinir, saçaktaki açık kırıntı -> saçak rengi.
# kullanım: python clean_run.py <kare_klasoru> <cikti_klasoru>
import sys,glob,os,math
from collections import deque
from PIL import Image
src,out=sys.argv[1:3]; os.makedirs(out,exist_ok=True)
TR=[(38,28,27),(52,37,33),(67,48,41)]; FR=[(87,54,42),(109,68,49)]
def pale(c): return c[3] and min(c[:3])>=100 and max(c[:3])-min(c[:3])<62
def skin(c): return c[3] and c[0]>=165 and c[1]>=105 and c[0]-c[2]>=40 and c[1]>c[2]
for f in sorted(glob.glob(src+"/*.png")):
    q=Image.open(f).convert("RGBA"); p=q.load(); W,H=q.size; seen=set(); st=[0,0,0]
    for y in range(176,H):
        for x in range(W):
            t=lambda c,yy:pale(c) or (yy>=228 and skin(c))
            if (x,y) in seen or not t(p[x,y],y): continue
            b=[]; d=deque([(x,y)]); seen.add((x,y))
            while d:
                a,e=d.popleft(); b.append((a,e))
                for i in(-1,0,1):
                    for j in(-1,0,1):
                        n=(a+i,e+j)
                        if n not in seen and 0<=n[0]<W and 176<=n[1]<H and t(p[n],n[1]): seen.add(n); d.append(n)
            cx=sum(a for a,_ in b)/len(b); cy=sum(e for _,e in b)/len(b)
            if cy<222 and cx<128 and len(b)>=6:      # bıçak ucu
                near=[(i,j) for i in range(int(min(a for a,_ in b))-3,int(max(a for a,_ in b))+4) for j in range(int(min(e for _,e in b))-3,int(max(e for _,e in b))+4)]
                kill=set(b)|{n for n in near if p[n][3] and sum(p[n][:3])<190 and min(math.hypot(n[0]-a,n[1]-e) for a,e in b)<3.2 and not any(p[n[0]+i,n[1]+j][3] and sum(p[n[0]+i,n[1]+j][:3])>=190 and (n[0]+i,n[1]+j) not in b for i in(-1,0,1) for j in(-1,0,1))}
                for n in kill: p[n]=(0,0,0,0)
                X0,X1,Y0,Y1=min(i for i,_ in near)-9,max(i for i,_ in near)+14,min(j for _,j in near)-5,max(j for _,j in near)+10
                for _ in range(22):                   # geride kalan kıl gibi dış hattı uçtan kemir
                    z=[(i,j) for i in range(X0,X1) for j in range(Y0,Y1) if p[i,j][3] and sum(p[i,j][:3])<210 and sum(p[i+u,j+v][3]>0 for u in(-1,0,1) for v in(-1,0,1))<=3]
                    if not z: break
                    for n in z: p[n]=(0,0,0,0)
                st[0]+=1
            elif cy>=228 and len(b)>=22:             # diz ve çorap
                x0=min(a for a,_ in b); x1=max(a for a,_ in b)
                for a,e in b:
                    k=(a-x0)/max(1,x1-x0); p[a,e]=TR[0 if k<.22 else 2 if .45<k<.8 else 1]+(255,)
                st[1]+=1
            elif cy>=228 or (len(b)<40 and not any(skin(p[a+i,e+j]) for a,e in b for i in(-2,0,2) for j in(-2,0,2) if 0<=a+i<W and 0<=e+j<H)):
                for a,e in b: p[a,e]=FR[(a+e)%5==0]+(255,)
                st[2]+=1
    # koltuk altında kalan davul parçası -> kaftan gölgesi
    seen=set()
    for y in range(122,176):
        for x in range(96,150):
            if (x,y) in seen or not pale(p[x,y]): continue
            b=[]; d=deque([(x,y)]); seen.add((x,y))
            while d:
                a,e=d.popleft(); b.append((a,e))
                for i,j in((1,0),(-1,0),(0,1),(0,-1)):
                    n=(a+i,e+j)
                    if n not in seen and pale(p[n]): seen.add(n); d.append(n)
            if 8<=len(b)<=160 and sum(e for _,e in b)/len(b)>134:
                for n in b: p[n]=(66,42,34,255)
    # gövdeden kopuk küçük noktalar
    seen=set()
    for y in range(H):
        for x in range(W):
            if (x,y) in seen or not p[x,y][3]: continue
            b=[]; d=deque([(x,y)]); seen.add((x,y))
            while d:
                a,e=d.popleft(); b.append((a,e))
                for i,j in((1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)):
                    n=(a+i,e+j)
                    if n not in seen and 0<=n[0]<W and 0<=n[1]<H and p[n][3]: seen.add(n); d.append(n)
            if len(b)<60:
                for n in b: p[n]=(0,0,0,0)
    q.save(out+"/"+os.path.basename(f)); print(os.path.basename(f),st)
