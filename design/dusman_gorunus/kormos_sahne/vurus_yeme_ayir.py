# Vuruş yeme: gövde ile kıvılcım/kırıntı AYRI katman. python -X utf8 -B vurus_yeme_ayir.py kare... -> vurus_yeme_katman/NNN_govde.png, NNN_efekt.png (1280x800)
import sys, os
from PIL import Image
os.makedirs("vurus_yeme_katman",exist_ok=True); X0,X1=330,1200
def ayir(n):
    f=Image.open(f"vurus_yeme_kare/{n:03d}.png").convert("RGB"); W,H=f.size; p=f.load(); T=bytearray(W*H)          # 0 boş 1 gövde 2 kıvılcım
    for y in range(H):
        for x in range(X0,X1):
            r,g,b=p[x,y]
            if (r>150 and r>b+42) or (r>132 and r>b+75) or (r>225 and g>205): T[y*W+x]=2
            elif not(g>r+14 and g>b+14): T[y*W+x]=1
    for y in range(H):                                                                                            # kıvılcımın gövde üstündeki kısmı komşudan dolar
        x=X0; s=y*W
        while x<X1:
            if T[s+x]!=2: x+=1; continue
            a=x
            while x<X1 and T[s+x]==2: x+=1
            l,r_=a-3,x+2
            if x-a<70 and l>X0 and r_<X1 and T[s+l]==1 and T[s+r_]==1:
                A,B=p[l,y],p[r_,y]
                for u in range(a-2,x+2): k=(u-l)/(r_-l); p[u,y]=tuple(int(A[i]+(B[i]-A[i])*k) for i in range(3)); T[s+u]=1 if not a<=u<x else 3
    G=Image.new("RGBA",(W,H+80),(0,0,0,0)); E=Image.new("RGBA",(W,H+80),(0,0,0,0)); gp,ep=G.load(),E.load(); o=Image.open(f"vurus_yeme_kare/{n:03d}.png").convert("RGB").load(); gor=bytearray(W*H)
    for y0 in range(H):
        for x0 in range(X0,X1):
            if gor[y0*W+x0] or T[y0*W+x0] not in(1,3): continue
            yig=[(x0,y0)]; gor[y0*W+x0]=1; ps=[]
            while yig:
                x,y=yig.pop(); ps.append((x,y))
                for u,v in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
                    if X0<=u<X1 and 0<=v<H and not gor[v*W+u] and T[v*W+u] in(1,3): gor[v*W+u]=1; yig.append((u,v))
            if len(ps)<25: continue
            hedef=gp if len(ps)>6000 else ep
            for x,y in ps: r,g,b=p[x,y]; hedef[x,y+80]=(r,min(g,max(r,b)),b,255)
    for y in range(H):
        for x in range(X0,X1):
            if T[y*W+x] in(2,3): ep[x,y+80]=o[x,y]+(255,)
    G.save(f"vurus_yeme_katman/{n:03d}_govde.png"); E.save(f"vurus_yeme_katman/{n:03d}_efekt.png")
for n in map(int,sys.argv[1:]): ayir(n)
