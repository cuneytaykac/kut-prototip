# Savunma karelerini temizler: arkadaki çıplak bıçak silinir, saçak arası beyazlar açılır, pantolon koyulaşır.
# kullanım: python clean_block.py <kare_klasoru> <cikti_klasoru>
import sys,glob,os
from collections import deque
from PIL import Image
TR=[(38,28,27),(52,37,33),(67,48,41)]
N8=[(i,j) for i in(-1,0,1) for j in(-1,0,1) if i or j]
def comps(p,W,H,box,t):
    seen=set()
    for y in range(box[1],box[3]):
        for x in range(box[0],box[2]):
            if (x,y) in seen or not t(p[x,y]): continue
            b=[]; d=deque([(x,y)]); seen.add((x,y))
            while d:
                a,e=d.popleft(); b.append((a,e))
                for i,j in N8:
                    n=(a+i,e+j)
                    if n not in seen and box[0]<=n[0]<box[2] and box[1]<=n[1]<box[3] and t(p[n]): seen.add(n); d.append(n)
            yield b
neutral=lambda c:c[3] and c[2]>.74*c[0] and max(c[:3])-min(c[:3])<46
if __name__=="__main__":
    src,out=sys.argv[1:3]; os.makedirs(out,exist_ok=True)
    for f in sorted(glob.glob(src+"/*.png")):
        q=Image.open(f).convert("RGBA"); W,H=q.size; p=q.load(); st=[0,0,0]
        bb=q.getbbox(); foot=[x for x in range(W) if any(p[x,y][3] for y in range(bb[3]-6,bb[3]))]; cx=(min(foot)+max(foot))/2
        # bıçak: kalça hizasında, solda, açık gri
        for b in list(comps(p,W,H,(0,195,W,272),lambda c:neutral(c) and min(c[:3])>=84)):
            mx=sum(a for a,_ in b)/len(b)
            if len(b)<8 or mx>cx-8: continue
            op=sum(any(not p[max(0,min(W-1,a+i)),e+j][3] for i in(-4,0,4) for j in(-4,0,4)) for a,e in b)/len(b)
            if op<.5: continue                        # dışa açık değilse bıçak değil, pantolon parlaması
            S=set(b); K=set(b)
            for a,e in b:
                for i in range(-3,4):
                    for j in range(-3,4):
                        n=(a+i,e+j)
                        if 0<=n[0]<W and 0<=n[1]<H and p[n][3] and neutral(p[n]) and n not in S: K.add(n)
                for i,j in N8:
                    for m in(1,2):
                        n=(a+i*m,e+j*m)
                        if 0<=n[0]<W and 0<=n[1]<H and p[n][3] and sum(p[n][:3])<150: K.add(n)
            for n in K: p[n]=(0,0,0,0)
            st[0]+=len(K)
        # pantolon: koyu nötr gri
        for b in list(comps(p,W,H,(0,190,W,300),lambda c:neutral(c) and 120<=sum(c[:3])<=520)):
            if len(b)<150 or sum(a for a,_ in b)/len(b)>cx+45: continue
            for n in b: s=sum(p[n][:3]); p[n]=TR[0 if s<190 else 1 if s<290 else 2]+(255,)
            st[1]+=len(b)
        for b in list(comps(p,W,H,(0,200,W,300),lambda c:neutral(c) and sum(c[:3])>250)):  # pantolon içindeki parlama
            ed={(a+i,e+j) for a,e in b for i,j in N8}-set(b); dark=sum(p[n][:3] in TR for n in ed if 0<=n[0]<W and n[1]<H)
            if len(b)>=10 and dark>.5*len(ed):
                for n in b: p[n]=TR[2]+(255,)
        # saçak arası açık kırıntı
        for b in list(comps(p,W,H,(0,235,W,bb[3]),lambda c:c[3] and min(c[:3])>=112 and max(c[:3])-min(c[:3])<58)):
            for n in b: p[n]=(0,0,0,0)
            st[2]+=len(b)
        # yüzle kalkan arasında kalan zemin
        for b in list(comps(p,W,H,(262,120,294,180),lambda c:c[3] and min(c[:3])>=105 and max(c[:3])-min(c[:3])<30)):
            mx=sum(a for a,_ in b)/len(b)
            if 6<=len(b)<=140 and mx<290 and all(any(p[a+i,e][3] for i in range(-14,0)) for a,e in b):
                for n in b: p[n]=(0,0,0,0)
                print("ara",len(b),int(mx),end=" ")
        # kopuk noktalar
        for b in list(comps(p,W,H,(0,0,W,H),lambda c:c[3]>0)):
            if len(b)<60:
                for n in b: p[n]=(0,0,0,0)
        # kalkan çemberindeki delikler -> demir
        for b in list(comps(p,W,H,(285,60,W,262),lambda c:not c[3])):
            if len(b)<60:
                for n in b: p[n]=(112,110,114,255)
        near=lambda x,y,i,j,m:next((p[x+i*k,y+j*k] for k in range(1,m) if 0<=x+i*k<W and p[x+i*k,y+j*k][3]),None)
        rim=[]
        for y in range(198,226):
            for x in range(232,345):
                if p[x,y][3]: continue
                v=[near(x,y,1,0,14),near(x,y,-1,0,14),near(x,y,0,-1,10),near(x,y,0,1,6)]
                if all(v) and all(neutral(c) for c in (v[0],v[1],v[3])): rim.append((x,y))
        if len(rim)<90:
            for n in rim: p[n]=(112,110,114,255)
        q.save(out+"/"+os.path.basename(f)); print(os.path.basename(f),st,end="; ")
