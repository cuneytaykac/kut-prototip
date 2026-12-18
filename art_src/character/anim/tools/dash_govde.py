# Atılma/yatıştırma gövdesi: kareleri yatayda hizalar, çizili koru ve kızıl ışığını siler (kor ayrı katman), kın ucundaki deliği kapatır.
# kullanım: python dash_govde.py <dash|calm> <kaynak> <cikti> [yalniz_kaydir]
import sys,os
from multiprocessing import Pool
from PIL import Image
from move_layers import poly,doldur,comps,sm,sp,N4,N8,NO,OUT
from collections import Counter
from move_data import D
def job(a):
    mv,src,out,j,f,yal=a; d=D[mv]; i=j; q0=Image.open(f"{src}/{f}").convert("RGBA"); q=Image.new("RGBA",q0.size); q.paste(q0,(-d["kaydirma"][i] if "kaydirma" in d else 0,0)); o=f"{out}/{i:02d}.png"
    if yal: q.save(o); return i
    p=q.load(); W,H=q.size; kx,ky=d["kor"][i]; fx,fy=d["yuz_yer"][i][:2]; EY={c for P in d["el_yer"].get(i,[]) for c in poly(P)}; KE=d["kenar"][i]
    def dis(x,y):
        for (a,b),(c,e) in zip(KE,KE[1:]):
            if b<=y<=e: return x>a+(c-a)*(y-b)/max(1,e-b)
        return KE[-1][1]<y<KE[-1][1]+4 and x>KE[-1][0] and mv=="dash" and i!=11
    ten=lambda c:c[0]>200 and c[1]>140 and c[2]>95
    R=set()
    for y in range(max(1,ky-34),min(H-1,ky+58)):
        for x in range(kx-34,min(W-1,kx+56)):
            c=p[x,y]
            if not c[3] or (x,y) in EY or (x-fx)**2+(y-fy)**2<17**2 or y<fy+8: continue
            r=((x-kx)**2+(y-ky)**2)**.5; kiz=c[0]-c[1]>46 and c[0]>95 and c[2]<90 or c[0]-c[1]>38 and c[1]<48 and r<24
            if r<26 and (min(c[:3])>88 and sp(c)<66 or ten(c)) or r<31 and c[0]>172 and c[0]-c[2]>50 and not any((x+u,y+v) in EY for u,v in N8) or kiz and not(r>26 and c[1]-c[2]<26) and (r<36 or c[0]>190 and c[1]>90) and not(r>24 and any(ten(p[x+u,y+v]) for u in(-2,-1,0,1,2) for v in(-2,-1,0,1,2))) and not(r>30 and c[1]<52 and c[2]<60): R.add((x,y))
    ic=set()
    for c in R:
        if dis(*c): p[c]=NO
        else: ic.add(c)
    for x in range(kx-14,kx+16):                                            # göğüs çizgisinin içinde kalan boşluk
        for y in range(KE[0][1],KE[-1][1]+1):
            if not p[x,y][3] and not dis(x,y) and (x,y) not in R and any(p[x-t,y][3] for t in range(1,9)): ic.add((x,y))
    bil={}; kum=lambda c:c[3] and sm(c)>150 and 18<c[0]-c[2]<80 and c[0]-c[1]<44
    for x in range(max(0,kx-50),min(W,kx+64)):
        for y in range(max(0,ky-44),min(H,ky+64)):
            if (x,y) not in R and (x,y) not in EY and (x-fx)**2+(y-fy)**2>18**2 and kum(p[x,y]): bil[x,y]=(*p[x,y][:3],0)
    pal=[c for c,m in Counter(v[:3] for v in bil.values()).items() if m>8]; ek={(x+u,y+v) for x,y in ic for u in(-2,-1,0,1,2) for v in(-2,-1,0,1,2) if (x+u,y+v) not in bil and (x+u,y+v) not in EY and p[x+u,y+v][3]}
    for c,(t,v) in doldur(ic|ek,bil,pal,None).items():
        if c in ic: p[c]=v
    for x,y in ic:                                                          # göğüs kenarına dış çizgi
        if any(not p[x+u,y+v][3] for u,v in N4): p[x,y]=OUT
    for c in EY:                                                            # kızarmış parmak araları
        a=p[c]
        if not a[3]: continue
        if a[0]-a[1]>70 and a[1]<110: p[c]=(60,32,27,255)
        elif a[0]-a[2]>140 or (sp(a)<60 and min(a[:3])>120): p[c]=(212,132,91,255)
    if i in d["eski"]:                                                      # eski kabza: yerine üstündeki kumaş iner, kol kenarının dışı boş
        ES,kn=d["eski"][i]
        def sag(y):
            if not kn: return 999
            for (a,b),(c,e) in zip(kn,kn[1:]):
                if b<=y<=e: return a+(c-a)*(y-b)/max(1,e-b)
            return kn[-1][0]
        for P in ES:
            P=set(poly(P)); q_=q.copy().load()
            for x,y in P:
                if x>sag(y): p[x,y]=NO; continue
                n=1
                while (x,y-n) in P: n+=1
                c=q_[x,y-n]; p[x,y]=c if c[3] else (60,38,33,255)
            for x,y in P:
                if p[x,y][3] and x<=sag(y)<x+1: p[x,y]=OUT
    if i in d["kin"]:
        P=poly(d["kin"][i]); B={(x,y) for x in range(min(a for a,_ in P)-2,max(a for a,_ in P)+3) for y in range(min(b for _,b in P)-2,max(b for _,b in P)+3)}
        for b in comps([c for c in B if not p[c][3]],N4):
            if len(b)<70 and all((x+u,y+v) in B for x,y in b for u,v in N4):
                ya=min(y for _,y in b); yb=max(y for _,y in b)
                for x,y in b: p[x,y]=((178,176,180) if y<ya+(yb-ya)*.35 else (138,136,140))+(255,)
    q.save(o); return i
if __name__=="__main__":
    mv,src,out=sys.argv[1:4]; os.makedirs(out,exist_ok=True); F=[f for f in sorted(os.listdir(src)) if f.endswith(".png")]
    if mv=="calm" and len(F)==22: F=[f for k,f in enumerate(F) if k!=3]      # video 033, 030 ile aynı duruş
    with Pool(8) as po: print(po.map(job,[(mv,src,out,j,f,len(sys.argv)>4) for j,f in enumerate(F)]))
