# Atılma ve yatıştırma: dash_calm_v1 karelerinden kalkansız gövde hazırlar (960 px). Sonra convert_frames.py + clean_air.py.
# kullanım: python dash_body.py <dash|calm> <dash_calm_v1_frames> <cikti_klasoru>
import sys,os,math
from PIL import Image
from multiprocessing import Pool
import jump_shield as J
# kalkanın yeri: (merkez x, y, uzun yarı, kısa yarı, açı, 1)
E={"dash":{3:(416,379,91,50,-80,1),5:(438,382,96,60,-52,1),6:(500,405,98,64,-40,1),7:(665,492,98,66,-14,1),9:(672,499,98,66,-14,1),11:(671,502,98,66,-14,1),13:(671,502,98,66,-14,1),15:(671,501,98,66,-14,1),19:(650,485,98,66,-25,1),21:(648,484,98,66,-25,1),23:(464,389,93,52,-68,1),25:(430,382,92,52,-78,1)},
 "calm":{25:(430,382,92,52,-78,1),**{n:(426,383,92,52,-80,1) for n in(27,30,33,36,38,40,42,44,46,48,51,54,57,70,73,76,79,82,85,87,89)}}}
def job(a):
    mv,src,out,n=a; J.BOS=True; J.E=E[mv]; J.one((src,out,n)); f=f"{out}/{n:03d}.png"; q=Image.open(f).convert("RGB"); p=q.load()
    X,Y,A,B,g,_=E[mv][n]; t=math.radians(g); ca,sa=math.cos(t),math.sin(t)  # kalkandan kalan kırmızı işaretler
    ic=lambda x,y:(((x-X)*ca+(y-Y)*sa)/A)**2+((-(x-X)*sa+(y-Y)*ca)/B)**2<1
    R={(x,y) for x in range(int(X-A),int(X+A)) for y in range(int(Y-A),int(Y+A)) if ic(x,y) and p[x,y][0]>48 and p[x,y][0]-p[x,y][1]>26 and p[x,y][1]<.52*p[x,y][0] and abs(p[x,y][1]-p[x,y][2])<22}
    K=set()
    while R:
        b=[R.pop()]
        for x,y in b:
            for u in(-2,-1,0,1,2):
                for v in(-2,-1,0,1,2):
                    if (x+u,y+v) in R: R.remove((x+u,y+v)); b.append((x+u,y+v))
        if len(b)>14 and sum(J.bg(p[x+u,y+v]) for x,y in b for u,v in((6,0),(-6,0),(0,6),(0,-6)))>.5*len(b)**.5: K|={(x+u,y+v) for x,y in b for u in range(-4,5) for v in range(-4,5) if sum(p[x+u,y+v])<150 or (u*u+v*v<5)}
    for c in K|set(R): p[c]=(150,152,156)
    q.save(f); return n
if __name__=="__main__":
    mv,src,out=sys.argv[1:4]; os.makedirs(out,exist_ok=True)
    with Pool(8) as po: print(",".join(map(str,po.map(job,[(mv,src,out,n) for n in E[mv]]))))
