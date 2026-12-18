# Yıkılma karelerini (960x960) düzeltir: çıplak diz ve mavi şort -> koyu pantolon, gri kol -> kaftan kolu, yandaki açık ten -> iç kumaş, çıplak bıçak -> kın.
# kullanım: python fix_fall.py <fall_v1_frames> <cikti> kare,kare,...
import sys,os
from collections import deque
from multiprocessing import Pool
from PIL import Image
KIN=[(46,30,24),(74,47,34),(98,64,44)]; PAN=[(40,30,30),(56,42,40),(72,55,50)]
lum=lambda c:(c[0]*3+c[1]*6+c[2])/10
skin=lambda c:c[0]>140 and c[0]-c[2]>45 and c[1]>c[2]+8 and c[1]>.58*c[0] and c[0]-c[1]<90
def comps(p,box,t,W,H,g=1):
    seen=set()
    for y in range(max(0,box[1]),min(H,box[3])):
        for x in range(max(0,box[0]),min(W,box[2])):
            if (x,y) in seen or not t(p[x,y]): continue
            b=[]; d=deque([(x,y)]); seen.add((x,y))
            while d:
                i,j=d.popleft(); b.append((i,j))
                for e in range(-g,g+1):
                    for f in range(-g,g+1):
                        q=(i+e,j+f)
                        if q not in seen and box[0]<=q[0]<box[2] and box[1]<=q[1]<min(H,box[3]) and t(p[q]): seen.add(q); d.append(q)
            yield b
def one(a):
    src,out,n=a; im=Image.open(f"{src}/{n:03d}.png").convert("RGB"); p=im.load(); W,H=im.size
    leg=(0,590,W,H) if n<24 else (0,670,W,H) if n<30 else (0,695,W,H) if n<57 else (0,690,455,H)
    for b in list(comps(p,leg,skin,W,H)):                       # çıplak bacak
        if len(b)<25: continue
        for q in b: l=lum(p[q]); p[q]=PAN[0 if l<130 else 1 if l<185 else 2]
    for y in range(480,H):                                      # mavi şort
        for x in range(W):
            c=p[x,y]
            if c[2]-c[0]>9 and lum(c)<92 and lum(c)>26: p[x,y]=PAN[0 if lum(c)<46 else 1 if lum(c)<72 else 2]
    if n<30:                                                    # yandaki açık iç kısım
        for b in list(comps(p,(340,325,480,500),skin,W,H)):
            if len(b)<150 : continue
            cx=sum(i for i,_ in b)/len(b); cy=sum(j for _,j in b)/len(b)
            if cy<345 or cx>462: continue
            for q in b: c=p[q]; p[q]=(int(c[0]*.50),int(c[1]*.45),int(c[2]*.44))
    sl=lambda c:5<c[0]-c[2]<32 and c[0]-c[1]<20 and 48<lum(c)<150 and c[0]>=c[1]   # gri gömlek kolu
    for b in list(comps(p,(150,150,900,H),sl,W,H)):
        if len(b)<220: continue
        for q in b: l=lum(p[q]); p[q]=(int(min(255,l*1.30)),int(l*.88),int(l*.62))
    box=(150,600,405,735) if 27<=n<57 else (300,540,430,690) if 57<=n<67 else (330,655,425,735) if n>=67 else None
    if box:                                                     # çıplak bıçak
        st=lambda c:max(c)-min(c)<30 and c[2]>=c[0]-2 and 48<lum(c)<133
        for b in list(comps(p,box,st,W,H)):
            if len(b)<40: continue
            lo={}; hi={}
            for i,j in b: lo[i]=min(lo.get(i,9999),j); hi[i]=max(hi.get(i,0),j)
            for i,j in b: k=(j-lo[i])/max(1,hi[i]-lo[i]); p[i,j]=KIN[2 if k<.35 else 1 if k<.75 else 0]
    im.save(f"{out}/{n:03d}.png")
if __name__=="__main__":
    src,out,ks=sys.argv[1:4]; os.makedirs(out,exist_ok=True)
    with Pool(8) as po: po.map(one,[(src,out,int(n)) for n in ks.split(",")])
