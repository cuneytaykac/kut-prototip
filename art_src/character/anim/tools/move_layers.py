# Bekleme, koşu, saldırı, zıplama ve yıkılma karelerini savunmadaki 13 katmana ayırır.
# kullanım: python move_layers.py <hareket> <govde_klasoru> <kaynak_klasoru> <cikti>
#   govde: kalkansız kareler (NN.png); kaynak: eski birleşik kareler (kalkanın neyin önünde olduğunu bulmak için)
#   cikti/<katman>/NN.png, cikti/birlikte/NN.png, cikti/kalkan.json (block_katman ile aynı biçim; ek anahtar: kilic_onde)
import sys,os,json,math,glob
from collections import deque,Counter
from multiprocessing import Pool
from PIL import Image
import face
from back_item import shield
from move_data import D
A_=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..")
ORDER=["kilic","cizme","pantolon","bas","yuz","kaftan","el","kulah","kusak","kor","isik","kalkan","efekt"]
BOY=44; OUT=(32,21,21,255); NO=(0,0,0,0); N4=((1,0),(-1,0),(0,1),(0,-1)); N8=[(i,j) for i in(-1,0,1) for j in(-1,0,1) if i or j]
TR=[(38,28,27),(52,37,33),(67,48,41)]
sm=lambda c:c[0]+c[1]+c[2]
sp=lambda c:max(c[:3])-min(c[:3])
def pip(P,x,y):
    r=False; j=len(P)-1
    for i in range(len(P)):
        (a,b),(c,d)=P[i],P[j]
        if (b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a: r=not r
        j=i
    return r
def poly(P): return {(x,y) for y in range(int(min(b for _,b in P)),int(max(b for _,b in P))+1) for x in range(int(min(a for a,_ in P)),int(max(a for a,_ in P))+1) if pip(P,x+.5,y+.5)}
def comps(S,N=N8):
    S=set(S); o=[]
    while S:
        b=[S.pop()]
        for x,y in b:
            for i,j in N:
                n=(x+i,y+j)
                if n in S: S.remove(n); b.append(n)
        o.append(b)
    return o
def kalkan(size,x,y,kisa,aci,boy=BOY):
    s=Image.new("RGBA",size); z=s.load(); t=math.radians(aci); ca,sa=math.cos(t),math.sin(t)
    for j in range(max(0,int(y-boy-3)),min(size[1],int(y+boy+4))):
        for i in range(max(0,int(x-boy-3)),min(size[0],int(x+boy+4))):
            dx,dy=i-x,j-y; v=(dx*ca+dy*sa)/boy; u=(dx*sa-dy*ca)/kisa; c=shield(u,v,1.6/kisa if abs(u)>abs(v) else 1.6/boy)
            if c: z[i,j]=c
    return s
def yerler(mv,n):
    """Kalkanın her karedeki yeri (x,y,yarı en,açı); titreme komşu karelerle yumuşatılır."""
    d=D[mv]
    if "kalkan" in d: return d["kalkan"]
    if mv=="jump":
        from jump_shield import E,G; o=[]
        for X,Y,A,B,g,_ in E.values():
            t=math.radians(g); o.append([(X+math.sin(t)*B*(G-1)*.9)/2.109,(Y-math.cos(t)*B*(G-1)*.9-10)/2.109,B*G/2.109,g+180])
    else: o=[[k["x"],k["y"],k["kisa"],(k["aci"]+360)%180] for k in json.load(open(f"{A_}/{mv}_kalkan/yerlesim.json"))]
    if mv=="run": o[3][1]+=0
    if mv=="attack":
        for i in(13,): o[i][3]=95
        for i in(0,1,2): o[i][2]=min(o[i][2],24)
    lo,hi=(0,n) if mv!="attack" else (0,9); r=[]
    for i,k in enumerate(o):
        v=[o[j] for j in((i-1)%n if mv in("idle","run") else i-1,i,(i+1)%n if mv in("idle","run") else i+1) if 0<=j<n and abs(o[j][2]-k[2])<4 and math.hypot(o[j][0]-k[0],o[j][1]-k[1])<9]
        r.append([round((k[c]*2+sum(a[c] for a in v)/len(v)*2)/4,1) for c in range(4)])
        if mv=="idle": r[-1][2]=19
    return r
def kabza_al():
    """Onaylı gümüş siperli kabza (savunmadaki)."""
    q=Image.open(A_+"/block_temiz/01.png").convert("RGBA"); p=q.load(); P=[(251,180),(258,182),(262,185),(270,180),(281,179),(281,190),(268,192),(259,196),(258,200),(254,200),(251,188)]
    return {(x-255,y-190):p[x,y] for x,y in poly(P) if p[x,y][3]}
KAB=kabza_al(); KA=math.degrees(math.atan2(182-190,279-255))
def kabza(gx,gy,tx,ty):
    r=math.radians(math.degrees(math.atan2(ty-gy,tx-gx))-KA); r=0 if abs(math.degrees(r))<4 else r; ca,sa=math.cos(r),math.sin(r); o={}
    if not r: return {(round(gx)+x,round(gy)+y):c for (x,y),c in KAB.items()}
    for y in range(-34,35):
        for x in range(-34,35):
            v=Counter()
            for i in(-.25,.25):
                for j in(-.25,.25):
                    a,b=x+i,y+j; v[KAB.get((round(a*ca+b*sa),round(-a*sa+b*ca)))]+=1
            c=max(v,key=lambda k:(v[k],k is not None))
            if c: o[round(gx)+x,round(gy)+y]=c
    return o
def doldur(R,K,pal,bg):
    """R içini çevresindeki kumaşla yumuşak doldurur. K: bilinen {piksel:(r,g,b,pantolon?)}; pal: kumaş paleti."""
    R=set(R)
    if not R: return {}
    L=sorted(R); src=[v for v in K.values()]
    if not src: return {}
    V={c:None for c in L}; d=deque()
    for c in L:                                                             # başlangıç: en yakın bilinen
        for i,j in N4:
            k=K.get((c[0]+i,c[1]+j))
            if k and V[c] is None: V[c]=list(k); d.append(c)
    while d:
        x,y=d.popleft()
        for i,j in N4:
            n=(x+i,y+j)
            if n in V and V[n] is None: V[n]=list(V[x,y]); d.append(n)
    L=[c for c in L if V[c] is not None]; nb={c:[n for n in((c[0]+i,c[1]+j) for i,j in N4) if n in K or V.get(n) is not None] for c in L}
    for t in range(260):
        for c in (L if t%2 else reversed(L)):
            a=b=e=f=0; m=nb[c]
            for n in m: k=K.get(n) or V[n]; a+=k[0]; b+=k[1]; e+=k[2]; f+=k[3]
            V[c]=[a/len(m),b/len(m),e/len(m),f/len(m)]
    o={}
    for c in L:
        v=V[c]
        if v[3]>.5: o[c]=("pantolon",min(TR,key=lambda t:sum((t[i]-v[i])**2 for i in range(3)))+(255,))
        else: o[c]=("kaftan",min(pal,key=lambda t:sum((t[i]-v[i])**2 for i in range(3)))+(255,))
    return o
def z_dis(i,x,y):
    """Yıkılma 00-02: yeni kalkanın eskisinden taşan kenarı (alt yarıda pelerinin üstünde, üstte gövdenin dışında)."""
    return y>166 and x<190 or y<127 and x<150
def kare(a):
    mv,gov,src,i,yer=a; d=D[mv]; g=lambda k,v=None:d.get(k,{}).get(i,v)
    q=Image.open(f"{gov}/{i:02d}.png").convert("RGBA"); W,H=q.size; p=q.load(); eski=Image.open(sorted(glob.glob(src+"/*.png"))[i]).convert("RGBA")
    ki=set(poly(g("kin")) if g("kin") else ()); bel0=q.getbbox()[1]
    R=set()                                                                 # doldurulacak yerler
    tr={c for P in g("cizme",[]) for c in poly(P)}
    t=math.radians(yer[3]); ca,sa=math.cos(t),math.sin(t); EL={(x,y) for y in range(max(3,int(yer[1]-54)),min(H-3,int(yer[1]+54))) for x in range(max(3,int(yer[0]-54)),min(W-3,int(yer[0]+54))) if (((x-yer[0])*ca+(y-yer[1])*sa)/54)**2+(((x-yer[0])*sa-(y-yer[1])*ca)/(yer[2]+10))**2<=1}
    if not d.get("kalkan_temiz"):                                           # eski kalkandan kalan ince çizgi ve noktalar (açma işlemi)
        dl=lambda x,y:p[x,y][3]>0
        er={(x,y) for x in range(max(3,int(yer[0]-62)),min(W-3,int(yer[0]+62))) for y in range(max(3,int(yer[1]-62)),min(H-3,int(yer[1]+62))) if all(dl(x+u,y+v) for u in(-2,-1,0,1,2) for v in(-2,-1,0,1,2) if abs(u)+abs(v)<4)}
        ka={(x+u,y+v) for x,y in er for u in(-2,-1,0,1,2) for v in(-2,-1,0,1,2) if abs(u)+abs(v)<4}
        for c in EL:
            if p[c][3] and c not in ka: p[c]=NO
    for x,y in [(x,y) for y in range(bel0+90,H-3) for x in range(3,W-3) if p[x,y][3] and sm(p[x,y])<175 and (x,y) not in ki]:   # eski bıçaktan kalan ince koyu çizgi
        v=[p[x+u,y+w] for u in(-2,-1,0,1,2) for w in(-2,-1,0,1,2) if p[x+u,y+w][3]]
        if len(v)<=13 and all(sm(c)<190 for c in v): p[x,y]=NO
    P_=comps((x,y) for y in range(H) for x in range(W) if p[x,y][3]); m_=max(P_,key=len)
    for b in P_:
        if len(b)<40:
            for c in b: p[c]=NO
    # eski kabza ve artıklar
    egik=mv=="fall"; gb=g("kabza"); GB=kabza(*gb) if gb else {}; KS_=poly(g("kilic_kes")) if g("kilic_kes") else (); GB={c:v for c,v in GB.items() if c not in set(KS_)}
    for P in g("sil",[]):
        for c in poly(P): p[c]=NO
    YENI=d.get("temiz_kor"); nb=d.get("nabiz",{}).get(i)
    if (mv in("jump","fall") or YENI and i not in d["eski"] and mv=="dash") and gb:
        gx,gy,tx,ty=gb; n=math.hypot(tx-gx,ty-gy); ux,uy=(tx-gx)/n,(ty-gy)/n
        for y in range(int(gy-22),int(gy+22)):
            for x in range(int(gx-12),int(gx+32)):
                s=(x-gx)*ux+(y-gy)*uy; t=abs((x-gx)*uy-(y-gy)*ux)
                if not p[x,y][3] or not(-5<s<n+5 and t<(12 if s<6 else 8 if egik and i<9 else 6.5)): continue
                c=p[x,y]
                if c[0]-c[1]>44 or (c[0]>180) or (sm(c)>190 and sp(c)>38): continue
                ic=sum(any(p[x+u*k,y+v*k][3] and sp(p[x+u*k,y+v*k])>38 and sm(p[x+u*k,y+v*k])>190 for k in range(1,13)) for u,v in N4)
                if ic>=3 or egik and i>8 or YENI and ic==2 and p[x,y][3] and sum(p[x+u,y+v][3]>0 for u in range(-4,5) for v in range(-4,5))>70: R.add((x,y))
                p[x,y]=NO
    # açık gri kırıntı: saçak arasında zemin, kumaşta yok
    steel=set()
    if mv=="attack":
        B=[(x,y) for y in range(H) for x in range(W) if p[x,y][3] and min(p[x,y][:3])>112 and sp(p[x,y])<26]
        steel=set(max(comps(B),key=len)); ax,ay,bx,by,ln=d["siper"][i]; mx,my=(ax+bx)/2,(ay+by)/2; n=math.hypot(bx-ax,by-ay); ux,uy=(bx-ax)/n,(by-ay)/n; cx=sum(x for x,_ in steel)/len(steel); cy=sum(y for _,y in steel)/len(steel)
        vx,vy=-uy,ux
        if (cx-mx)*vx+(cy-my)*vy>0: vx,vy=-vx,-vy                           # v: siperden ele doğru
        sw=set()
        for y in range(H):
            for x in range(W):
                if not p[x,y][3]: continue
                s=(x-mx)*ux+(y-my)*uy; t=(x-mx)*vx+(y-my)*vy; c=p[x,y]; ten=c[0]>150 and c[0]-c[2]>50
                if ten: continue
                if abs(s)<=n/2+3 and -5<=t<=4.2: sw.add((x,y))
                elif abs(s)<=6.5 and 4<t<=ln and (sm(c)<250 and sp(c)<42) and not(t>14 and ln<14): sw.add((x,y))
        hl=set(steel)
        for _ in range(3): hl|={(x+u,y+v) for x,y in hl for u,v in N8 if 0<=x+u<W and 0<=y+v<H and p[x+u,y+v][3] and (x+u-mx)*vx+(y+v-my)*vy<0}
        sw|=hl; b=max(comps(sw),key=len); sw={c for c in sw if c in set(b) or (ln>20 and (c[0]-mx)*vx+(c[1]-my)*vy>8 and abs((c[0]-mx)*ux+(c[1]-my)*uy)<6.5)}
        SW={c:p[c] for c in sw}
        for c in sw:                                                        # siper gümüş
            s=(c[0]-mx)*ux+(c[1]-my)*uy; t=(c[0]-mx)*vx+(c[1]-my)*vy
            if c not in steel and abs(s)<=n/2+3 and -4.5<=t<=4.2 and sm(p[c])>120: l=sm(p[c]); SW[c]=((96,94,98),(138,136,140),(178,176,180))[0 if l<190 else 1 if l<290 else 2]+(255,)
        for c in sw: p[c]=NO
    pos=tuple([0]+list(d["yuz_yer"][i])) if "yuz_yer" in d else face.place(q); ex=d["yuz"].get(i,d["yuz"].get("*")); q,yuz=face.apply(q,ex,pos); p=q.load(); yp=yuz.load(); fx,fy=pos[1:3]; egik=mv=="fall"
    EY={c for P in g("el_yer",[]) for c in poly(P)}
    if egik:                                                                # yüz yerleşirken ele dokunulmaz
        o_=Image.open(f"{gov}/{i:02d}.png").convert("RGBA").load()
        for c in EY:
            if o_[c][3]: p[c]=o_[c]; yp[c]=NO
        ac=lambda x,y:0<=x<W and 0<=y<H and (p[x,y][3]>0 or yp[x,y][3]>0)
        yk_=[]
        for x in range(fx-34,fx+35):
            for y in range(fy-34,fy+35):
                c=p[x,y] if 0<=x<W and 0<=y<H else None
                if c is None or (x,y) in EY or yp[x,y][3]: continue
                if not c[3]:                                                # eski yüzden açılan boşluk
                    if o_[x,y][3] and sum(any(ac(x+u*t,y+v*t) for t in range(1,15)) for u,v in N4)>=(3 if i<9 else 4 if i<15 else 3) and (i>8 or y>fy+8 and x<fx+10): yk_.append((x,y))
                elif c[0]>172 and c[1]>108 and c[0]-c[2]>44 or (min(c[:3])>96 and sp(c)<46):   # eski yüzün ten ve beyaz kırıntısı
                    k=sum(ac(x+u,y+v) and sm(p[x+u,y+v])<135 and p[x+u,y+v][3]>0 for u in(-3,-2,-1,0,1,2,3) for v in(-3,-2,-1,0,1,2,3)); p[x,y]=(37,28,26,255) if k>13 else (117,79,58,255) if i>8 else (148,89,63,255)
        for c in yk_: p[c]=(148,89,63,255) if i<9 else (47,30,26,255)
        yp=yuz.load()
    op=lambda x,y:0<=x<W and 0<=y<H and p[x,y][3]>0
    if not egik:
        for x in range(max(0,fx-26),min(W,fx+27)):                          # saçta kalan beyaz kırıntı
            for y in range(max(0,fy-26),min(H,fy+16)):
                if p[x,y][3] and not yp[x,y][3] and min(p[x,y][:3])>96 and sp(p[x,y])<46: p[x,y]=(37,28,26,255)
        for P in g("dolgu",[]):                                             # kaynakta çizmenin üstünde açık kalmış boşluk
            for c in poly(P):
                if not p[c][3] or min(p[c][:3])>70: p[c]=(38,28,27,255)
        for P in g("kumas",[]):                                             # saçakta kalan el kırıntısı
            for c in poly(P):
                if p[c][3] and p[c][0]>158: p[c]=(117,79,58,255)
    for b in comps((x,y) for y in range(H) for x in range(W) if p[x,y][3] and (y>fy+26 or y>fy+8 and x<fx-8 or mv=="jump" and x<fx-70) and min(p[x,y][:3])>88 and sp(p[x,y])<46 and (x,y) not in ki and not(p[x,y][0]>170 and p[x,y][0]-p[x,y][2]>38)):
        for c in b:
            v=[p[c[0]+u,c[1]+w] for u in(-2,-1,0,1,2) for w in(-2,-1,0,1,2) if op(c[0]+u,c[1]+w) and sp(p[c[0]+u,c[1]+w])>24 and 90<sm(p[c[0]+u,c[1]+w])<330]
            if len(b)<60: p[c]=min(v,key=sm) if len(v)>9 else NO
    # kor
    kz=d.get("korsuz",[]); gk=[]
    if YENI: pass
    elif i not in kz:
        gk=[(x,y) for y in range(fy+6,min(H,fy+75)) for x in range(max(0,fx-50),min(W,fx+45)) if op(x,y) and p[x,y][0]>215 and 80<p[x,y][1]<150 and p[x,y][2]<62]
        if gk: gk=max(comps(gk),key=len)
    else:
        for y in range(fy+14,min(H,fy+75)):                                 # kolun örttüğü kordan kalan leke
            for x in range(fx-30,min(W,fx+32)):
                c=p[x,y]
                if c[3] and (c[0]-c[2]>120 and c[0]>190 or (c[0]>165 and c[1]>120 and x<fx+26 and y<fy+62 and sum(op(x+u,y+v) and p[x+u,y+v][0]>165 and p[x+u,y+v][1]>120 for u,v in N8)<9 and not(x>fx+18 and mv!="attack"))): 
                    if mv!="attack" or x<fx+24: R.add((x,y)); p[x,y]=NO
    kor=g("kor") or ((sum(x for x,_ in gk)/len(gk),sum(y for _,y in gk)/len(gk)) if len(gk)>5 else None)
    pe={c for P in g("pan_ek",[]) for c in poly(P)}
    for P in g("boya",[]):
        for c in poly(P):
            if p[c][3] and sm(p[c])>215: p[c]=TR[1]+(255,)
    lab={}; KU_=poly(g("kulah")) if g("kulah") else None
    GLOW=lambda x,y:round(max(0,1-math.hypot(x-kor[0],(y-kor[1])*.8)/(26 if nb is None else 25+13*nb))**1.6*5)/5*(.34 if nb is None else .24+.34*nb) if kor else 0
    pan=poly(g("pantolon")) if g("pantolon") else None; hid=set(); es=d.get("bas_yari",22)
    for y in range(H):
        for x in range(W):
            if not p[x,y][3]: continue
            c=p[x,y]; w=c[0]-c[2]; l=None
            if kor and not YENI and (x,y) not in EY and math.hypot(x-kor[0],y-kor[1])<(22 if egik else 18) and not(y<fy+15 and x<fx+12 and c[2]>70 and not egik) and (c[0]-c[1]>52 and c[0]>120 or c[0]>182 or math.hypot(x-kor[0],y-kor[1])<6 or (sp(c)<60 and min(c[:3])>96)): hid.add((x,y)); continue
            if (x,y) in ki: l="kilic"
            elif (x,y) in pe and sm(c)<215 and not(YENI and c[0]-c[1]>34): l="pantolon"
            elif (x,y) in tr and not(c[0]-c[1]>58 and c[1]<90) and not(sp(c)<15 and 80<sm(c)<230): l="cizme"
            elif KU_ is not None and (x,y) in KU_ and not(sm(c)<118 and w<22): l="kulah"
            elif c[0]>66 and (c[0]-c[1]>38 and c[1]<(.56 if c[0]>120 else .49)*c[0] or c[0]-c[1]>58 and c[1]<118) and (y>fy+42 or abs(x-fx)>52): l="kusak"
            elif c[0]>175 and c[1]>112 and w>48: l="el" if (x,y) in EY else "bas" if math.hypot(x-fx,y-fy)<26 else "kaftan" if egik else "el"
            elif pan is not None and (x,y) in pan: l="pantolon"
            elif pan is None and y>((205 if i<9 else 250) if egik else fy+62) and (sp(c)<24 and 84<sm(c)<262 and c[2]>.585*c[0] or c[:3] in TR): l="pantolon"
            elif math.hypot(x-fx+6,y-fy)<es+6 and sm(c)<128 and w<24 and (egik or fy-22<y<fy+18): l="bas"
            elif sm(c)>=140: l="?"
            if l: lab[x,y]=l
    def azalt(t,n,to=None):
        for b in comps([c for c,l in lab.items() if l==t]):
            if len(b)<n:
                e=Counter(lab[(x+u,y+v)] for x,y in b for u,v in N8 if (x+u,y+v) in lab and lab[(x+u,y+v)] not in(t,"?"))
                for c in b: lab[c]=to or (e.most_common(1)[0][0] if e else "kaftan")
    if pan is None:                                                         # saçaktaki koyu teller pantolon değil: açma + çizmeye yakınlık
        Z={c for c,l in lab.items() if l=="pantolon"}; D5=[(u,v) for u in(-2,-1,0,1,2) for v in(-2,-1,0,1,2) if abs(u)+abs(v)<4]
        er={(x,y) for x,y in Z if sum((x+u,y+v) in Z or not(op(x+u,y+v)) and False for u,v in D5)>=15}; ka={(x+u,y+v) for x,y in er for u,v in D5}
        cz={(x//4,y//4) for (x,y),l in lab.items() if l=="cizme"}
        ok=set()
        for b in comps(Z&ka):
            if len(b)>=40 and (egik or any((x//4+u,y//4+v) in cz for x,y in b[::3] for u in(-3,-2,-1,0,1,2,3) for v in(-3,-2,-1,0,1,2,3,4))): ok|=set(b)
        for c in Z-ok:
            if c not in pe: lab[c]="?"
    if not egik:                                                            # korun kızarttığı kumaş kıvrımı: temiz kumaşla dolar
        for t_ in("el","kusak"):
            for b in comps([c for c,l in lab.items() if l==t_]):
                if len(b)<130 and all(fx-(60 if mv=="jump" else 32)<x<fx+14 and fy+16<y<fy+(62 if mv=="jump" and i in(5,16,17,18,19) else 75) for x,y in b) and (t_=="el" or len(b)<45):
                    for c in b: del lab[c]; p[c]=NO; R.add(c)
    for b in comps([c for c,l in lab.items() if l=="el"]):
        if len(b)<16:
            for c in b: lab[c]="kaftan"; p[c]=(117,79,58,255)
    if KU_ is None:
        s=min((c for c,l in lab.items() if l=="?" and fx-45<c[0]<=fx and c[1]<fy-12),key=lambda c:c[1]+(0 if fx-32<c[0]<fx-4 else 30)); ks=d.get("kulah_sol",{}).get(i,-34); dq=deque([s]); lab[s]="kulah"
        while dq:
            x,y=dq.popleft()
            for u in(-2,-1,0,1,2):
                for v in(-2,-1,0,1,2):
                    c=(x+u,y+v)
                    if lab.get(c)=="?" and c[1]<(fy+d.get("kulah_alt",13) if c[0]<fx-13 else fy+2-max(0,(c[0]-fx+6))*.45) and (c[1]<fy-12 or c[0]>fx+ks) and abs(c[0]-fx)<90: lab[c]="kulah"; dq.append(c)
    for c in lab:
        if lab[c]=="?": lab[c]="kaftan" if egik or not(c[1]<fy+14 and fx-14<c[0]<fx+8 and c[1]>fy-10) else "bas"
    for _ in(0,1,2):                                                        # elin gölgeli teni
        for c in {(x+u,y+v) for (x,y),l in lab.items() if l=="el" for u,v in N8}:
            if lab.get(c)=="kaftan" and p[c][0]>164 and p[c][0]-p[c][2]>52: lab[c]="el"
    for x,y in [c for c,l in lab.items() if l=="el"]:                       # elin kendi dış çizgisi
        for u,v in N8:
            c=(x+u,y+v)
            if op(*c) and c not in hid and lab.get(c) in(None,"kaftan") and sm(p[c])<150: lab[c]="el"
    for t in("kusak","kilic"):
        for x,y in [c for c,l in lab.items() if l==t]:
            for u in(-2,-1,0,1,2):
                for v in(-2,-1,0,1,2):
                    c=(x+u,y+v)
                    if op(*c) and c not in lab and c not in hid and abs(u)+abs(v)<(4 if t=="kusak" else 3): lab[c]=t
    dq=deque(lab)
    while dq:
        x,y=dq.popleft()
        for u,v in N4:
            c=(x+u,y+v)
            if op(*c) and c not in lab and c not in hid: lab[c]=lab[x,y]; dq.append(c)
    for c in [c for c in hid if False]: pass
    for t,n in(("kulah",60),("kaftan",14),("bas",12),("cizme",26),("kusak",14),("pantolon",20)): azalt(t,n)
    azalt("kusak",45)
    for b in comps([c for c,l in lab.items() if l=="kusak"]):
        if len(b)<200 and not egik and min(y for _,y in b)>fy+170:
            for c in b: lab[c]="pantolon"
    Z=comps([c for c,l in lab.items() if l=="kaftan"],N4); m_=max(Z,key=len)
    for b in Z:
        if b is not m_ and len(b)<400 and max(y for _,y in b)<fy+6 and not egik and sum(lab.get((x+u,y+v))=="kulah" for x,y in b for u,v in N4)>2:
            for c in b: lab[c]="kulah"
        elif egik and len(b)<60 and sum(lab.get((x+u,y+v))=="kulah" for x,y in b for u,v in N4)>2:
            for c in b: lab[c]="kulah"
    for b in comps([c for c,l in lab.items() if l=="kaftan"],N4):          # tabandaki açık çizgi çizmenindir
        if len(b)<60 and sum(lab.get((x+u,y+v))=="cizme" for x,y in b for u,v in N4)>=.6*len(b)**.5+2 and min(y for _,y in b)>fy+150:
            for c in b: lab[c]="cizme"
    D5=[(u,v) for u in(-2,-1,0,1,2) for v in(-2,-1,0,1,2) if abs(u)+abs(v)<4]
    G_={c for c,l in lab.items() if l in("kaftan","pantolon")}|{c for c in hid if op(*c)}; er={c for c in G_ if sum((c[0]+u,c[1]+v) in G_ for u,v in D5)>=20}; ka={(x+u,y+v) for x,y in er for u,v in D5}
    yk={t:{(x+u,y+v) for (x,y),l in lab.items() if l==t for u in(-2,-1,0,1,2) for v in(-2,-1,0,1,2) if abs(u)+abs(v)<3} for t in("kusak","kilic","el")}
    for c in [c for c in G_-ka if lab.get(c)=="kaftan" and (sm(p[c])<190 or sp(p[c])<26)]:   # komşu parçanın dış çizgisi kumaşta kalmasın
        for t in("kilic","kusak","el"):
            if c in yk[t]: lab[c]=t; break
    L={t:Image.new("RGBA",(W,H)) for t in ORDER}; A={t:v.load() for t,v in L.items()}
    for c,t in lab.items(): A[t][c]=p[c]
    L["yuz"]=yuz; Kf=A["kaftan"]; Pn=A["pantolon"]
    for (x,y),t in lab.items():
        m=GLOW(x,y)
        if m>0 and YENI:
            if t in("kaftan","bas","el") and sm(p[x,y])>110: A["isik"][x,y]=(255,138,52,round(m*255))
        elif m>0 and t in("kaftan","bas","el") and sm(p[x,y])>150: A[t][x,y]=tuple(int(max(0,min(255,(p[x,y][k]-m*(255,138,52)[k])/(1-m)))) for k in range(3))+(255,); A["isik"][x,y]=(255,138,52,round(m*255))
    # kol yaması: sırttaki kalkanın arkasında kalan kol
    ku={c for c,t in lab.items() if t=="kusak"}; el={c for c,t in lab.items() if t=="el"}
    dolu=lambda x,y:0<=x<W and 0<=y<H and any(A[t][x,y][3] for t in ORDER[:9])
    yama=set()
    if g("yama"):
        P=poly(g("yama")); near=[Kf[c] for c in lab if lab[c]=="kaftan" and c[0]<min(x for x,_ in P)+22 and min(y for _,y in P)-4<c[1]<max(y for _,y in P)+10 and sm(Kf[c])>170]; near.sort(key=sm); ton=near[len(near)//2][:3] if near else (92,60,45)
        yama={c for c in P if not dolu(*c)}; R|=yama
    # gizli yerler: kor, kuşak, el ve eski kabzanın altı
    kum=lambda c:c[3] and sm(c)>165 and 18<c[0]-c[2]<86 and c[0]-c[1]<48
    ic=set()
    U=ku|hid|el|R
    def isin(x,y,u,v,n=100):
        for t in range(1,n):
            c=(x+u*t,y+v*t)
            if c in U: continue
            if not(0<=c[0]<W and 0<=c[1]<H): return 0
            if Kf[c][3] or Pn[c][3]: return t
            return 0
        return 0
    for x,y in U:
        l,r,o,a=(isin(x,y,*u) for u in((-1,0),(1,0),(0,-1),(0,1)))
        if (x,y) in el and (x,y) not in hid: k_=(l>0)+(r>0)+(o>0)+(a>0)>=(3 if mv=="jump" and i>13 else 4)
        else: k_=(l and r) or (o and a)
        if k_ or (x,y) in hid and (l+r+o+a) and not(not r and not a) or (x,y) in yama: ic.add((x,y))
    if egik:
        for c in hid: ic.add(c)
    elif kor and not YENI and not(mv=="attack" and i<13):                                # kor göğsün kenarındaysa kumaş kenarı düz iner
        def ken(y):
            x=int(kor[0])-30
            while x<W-1 and not Kf[x,y][3]: x+=1
            while x<W-1 and (Kf[x,y][3] or (x,y) in hid or (x,y) in R): x+=1
            return x-1
        a=[ken(y) for y in range(max(0,int(kor[1])-25),int(kor[1])-18)]; b=[ken(y) for y in range(int(kor[1])+15,min(H,int(kor[1])+24))]; a=sorted(a)[len(a)//2]; b=sorted(b)[len(b)//2]
        for x,y in hid:
            e=a+(b-a)*max(0,min(1,(y-kor[1]+20)/36))
            (ic.add if x<=e else ic.discard)((x,y))
        if max(a,b)<kor[0]+16 and not(mv=="attack" and i<13):
            for y in range(int(kor[1])-17,int(kor[1])+16):
                e=a+(b-a)*max(0,min(1,(y-kor[1]+20)/36))
                for x in range(int(e)+1,min(W,int(kor[0])+22)):
                    if lab.get((x,y))=="kaftan": Kf[x,y]=NO; A["isik"][x,y]=NO
                for x in range(int(kor[0])-14,int(e)+1):
                    if not dolu(x,y): ic.add((x,y))
    for _ in(0,1): ic={c for c in ic if sum((c[0]+u,c[1]+v) in ic or (op(c[0]+u,c[1]+v) and lab.get((c[0]+u,c[1]+v)) in("kaftan","pantolon")) for u,v in N8)>=4}|yama
    xs=[x for x,_ in ic] or [0]; ys=[y for _,y in ic] or [0]; box=(min(xs)-7,min(ys)-7,max(xs)+7,max(ys)+7); bil={}
    for (x,y),t in lab.items():
        if not(box[0]<=x<=box[2] and box[1]<=y<=box[3]): continue
        if t=="kaftan" and kum(Kf[x,y]): bil[x,y]=(*Kf[x,y][:3],0)
        elif t=="pantolon" and sm(Pn[x,y])>70: bil[x,y]=(*Pn[x,y][:3],1)
    ek={(x+u,y+v) for x,y in ic for u in range(-4,5) for v in range(-4,5) if abs(u)+abs(v)<6 and lab.get((x+u,y+v)) in("kaftan","pantolon") and (x+u,y+v) not in bil}   # aradaki dış çizgi çözüme girer, yazılmaz
    pal=[c for c,m in Counter(Kf[c][:3] for c,t in lab.items() if t=="kaftan" and kum(Kf[c])).items() if m>12]
    F=doldur(ic|ek,bil,pal,None)
    for c,(t,v) in F.items():
        if c in ic:
            A[t][c]=v
    for c in [c for c in ic if c in F and F[c][0]=="kaftan"]:               # pantolonla kumaş arasında ince çizgi
        if any(F.get((c[0]+u,c[1]+v),("",))[0]=="pantolon" and (c[0]+u,c[1]+v) in ic for u,v in N4): Kf[c]=(47,30,26,255)
    kes=ic|R|{(x+u,y+v) for x,y in poly([(0,0),(1,0),(1,1)]) for u,v in N4}
    sinir=set(kes)
    for c in kes: sinir|={(c[0]+u,c[1]+v) for u,v in N8}
    es_=None
    if g("yama") or i in d["onde"] or mv in("run","attack","idle","fall","dash","calm"):  # kalkan çıkınca açıkta kalan kumaş kenarı
        E=yer; t=math.radians(E[3]); ca,sa=math.cos(t),math.sin(t)
        for y in range(max(1,int(E[1]-52)),min(H-1,int(E[1]+52))):
            for x in range(max(1,int(E[0]-52)),min(W-1,int(E[0]+52))):
                if ((x-E[0])*ca+(y-E[1])*sa)**2/50**2+((x-E[0])*sa-(y-E[1])*ca)**2/(E[2]+8)**2<=1: sinir.add((x,y))
    for x,y in [c for c in sinir if 0<c[0]<W-1 and 0<c[1]<H-1 and Kf[c][3] and sm(Kf[c])>150]:
        if any(not dolu(x+u,y+v) for u,v in N4): Kf[x,y]=OUT
    # külahın altı: saç
    if not g("sacsiz"):
        an=math.radians(pos[3]); ca,sa=math.cos(an),math.sin(an)
        for (x,y),t in lab.items():
            if t!="kulah": continue
            a,b=x-fx,y-fy; u=(a*ca-b*sa+13)/20; w=(a*sa+b*ca+5)/24
            if a*sa+b*ca<=(14 if a*ca-b*sa<-11 else 3) and u*u+w*w<=1: A["bas"][x,y]=((20,15,20) if u*u+w*w>.86 else (36,28,34))+(255,)
    if mv in("attack","fall"):                                              # dolgu gövdeden ince çubuk gibi taşmasın
        D9=[(u,v) for u in range(-4,5) for v in range(-4,5) if u*u+v*v<=17]; b_=(box[0]-6,box[1]-6,box[2]+6,box[3]+6)
        Kt={(x,y) for x in range(max(0,b_[0]),min(W,b_[2])) for y in range(max(0,b_[1]),min(H,b_[3])) if Kf[x,y][3] or Pn[x,y][3] or A["cizme"][x,y][3]}
        er={(x,y) for x,y in Kt if all((x+u,y+v) in Kt or not(b_[0]<=x+u<b_[2] and b_[1]<=y+v<b_[3]) for u,v in D9)}; ka={(x+u,y+v) for x,y in er for u,v in D9}
        tas={c for c in ic if c not in ka and c not in yama and lab.get(c) not in("kaftan","pantolon")}
        for c in tas: Kf[c]=NO; Pn[c]=NO
        for x,y in tas:
            for u,v in N4:
                c=(x+u,y+v)
                if c in ic and c not in tas and Kf[c][3] and not dolu(x,y): Kf[c]=OUT
    if kor:
        k_=Image.open(A_+"/idle_katman/kor/00.png").convert("RGBA"); k_=k_.crop(k_.getbbox()); x0,y0=round(kor[0]-k_.width/2),round(kor[1]-k_.height/2); L["kor"].paste(k_,(x0,y0)); A["kor"]=L["kor"].load()
        if YENI:                                                            # öndeki el koru örter
            for x,y in el|EY:
                if A["el"][x,y][3]: A["kor"][x,y]=NO
        if nb is not None:                                                  # nabız: ışık havaya da taşar, basamaklı
            for y in range(max(0,int(kor[1])-44),min(H,int(kor[1])+45)):
                for x in range(max(0,int(kor[0])-44),min(W,int(kor[0])+45)):
                    m=GLOW(x,y)*.5
                    if m>.03 and not dolu(x,y) and not A["kor"][x,y][3]: A["isik"][x,y]=(255,138,52,round(m*255))
        for x,y in hid:
            m=GLOW(x,y)
            if m>0 and dolu(x,y): A["isik"][x,y]=(255,138,52,round(m*255))
    for c,v in GB.items():
        if 0<=c[0]<W and 0<=c[1]<H: A["kilic"][c]=v
    if mv=="attack":
        for c,v in SW.items(): A["kilic"][c]=v
    # gövdeden kopuk küçük parça: yanındaki kılıcın, elin ya da kuşağın çizgisidir
    G5=("cizme","pantolon","bas","yuz","kaftan","kulah"); A["yuz"]=L["yuz"].load()
    Z=comps((x,y) for y in range(H) for x in range(W) if any(A[t][x,y][3] for t in G5)); m_=max(Z,key=len)
    for b in Z:
        if b is m_ or len(b)>(200 if egik else 90): continue
        n=Counter(t for x,y in b for u in range(-4,5) for v in range(-4,5) if 0<=x+u<W and 0<=y+v<H for t in("kilic","kusak","el") if A[t][x+u,y+v][3]); t=n.most_common(1)[0][0] if n else None
        for c in b:
            v=Kf[c] if Kf[c][3] else Pn[c]
            if t and v[3] and c in lab and not A[t][c][3] and not(t=="kilic" and GB): A[t][c]=v
            for k in G5: A[k][c]=NO
            A["isik"][c]=NO
    if mv=="attack":                                                        # pantolondaki parlak lekeler öbür hareketlerdeki koyu tona iner
        for y in range(H):
            for x in range(W):
                v=A["pantolon"][x,y]
                if v[3] and sm(v)>122: A["pantolon"][x,y]=TR[2 if sm(v)>250 else 1]+(255,)
    for c in (poly(g("el_tam")) if g("el_tam") else ()):
        for t in("kaftan","bas","pantolon","kusak","kilic","kulah","cizme"):
            if A[t][c][3] and not A["el"][c][3]: A["el"][c]=A[t][c]
            A[t][c]=NO
    # kalkan
    K=kalkan((W,H),*yer); onde=i in d["onde"]
    if onde:
        if egik:
            import fall_body; KG={(x+u,y+v) for P,_ in fall_body.K_[i] for x,y in poly(P) for u in(-3,0) for v in(-3,0,3)}&{c for P,_ in fall_body.K_[i] for c in poly(P)}|{(x,y) for y in range(H) for x in range(W) if z_dis(i,x,y)}
        z=K.load(); e=eski.load(); g0=Image.open(f"{gov}/{i:02d}.png").convert("RGBA").load(); ks=sorted(glob.glob(f"{A_}/{mv}_kalkan/kalkan/*.png")); S_=Image.open(ks[i]).convert("RGBA").load() if ks else None
        on=set()
        for y in range(H):
            for x in range(W):
                if not z[x,y][3]: continue
                if egik: v=(x,y) in KG and not any(A[t][x,y][3] for t in("bas","yuz","kulah","el","kusak"))
                elif S_: v=S_[x,y][3]>0
                else: v=e[x,y][3] and max(abs(e[x,y][k]-g0[x,y][k]) for k in range(3))>34
                if v or not egik and ((x,y) in yama or not dolu(x,y)): on.add((x,y))
        n=lambda x,y:sum((x+u,y+v) in on for u in(-1,0,1) for v in(-1,0,1))
        on={(x,y) for y in range(1,H-1) for x in range(1,W-1) if z[x,y][3] and n(x,y)>=5}; b=max(comps(on,N4),key=len) if on else []; on=set(b) if not egik else {c for k in comps(on,N4) if len(k)>45 for c in k}
        for b in comps([(x,y) for y in range(H) for x in range(W) if z[x,y][3] and (x,y) not in on],N4):   # kalkanın içindeki küçük delik
            if len(b)<160 and all(z[x+u,y+v][3] for x,y in b for u,v in N4 if 0<=x+u<W and 0<=y+v<H): on|=set(b)
        for y in range(H):
            for x in range(W):
                if z[x,y][3] and (x,y) not in on: z[x,y]=NO
    L["kalkan"]=K; ko=i in d.get("kilic_onde",[])
    return i,{t:L[t] for t in ORDER},{"kare":i,"poz":f"{i:02d}","ms":d["ms"][i],"kalkan_onde":onde,"kilic_onde":ko,"kalkan":{"x":yer[0],"y":yer[1],"boy":BOY,"en":yer[2],"aci":yer[3]},**({"kaydirma":d["kaydirma"][i]} if "kaydirma" in d else {})},pos
def sira(k):
    """Karedeki çizim sırası (arkadan öne)."""
    o=list(ORDER)
    if not k["kalkan_onde"]: o.remove("kalkan"); o.insert(0,"kalkan")
    if k.get("kilic_onde"): o.remove("kilic"); o.insert(o.index("kaftan")+1,"kilic")
    return o
if __name__=="__main__":
    mv,gov,src,out=sys.argv[1:5]; n=len(D[mv]["ms"]); Y=yerler(mv,n); sec=[int(x) for x in sys.argv[5].split(",")] if len(sys.argv)>5 else range(n)
    for t in ORDER+["birlikte"]: os.makedirs(f"{out}/{t}",exist_ok=True)
    J=[]
    with Pool(8) as po:
        for i,L,k,pos in po.imap(kare,[(mv,gov,src,i,Y[i]) for i in sec]):
            o=Image.new("RGBA",L["kaftan"].size)
            for t in sira(k): L[t].save(f"{out}/{t}/{i:02d}.png"); o.alpha_composite(L[t])
            o.save(f"{out}/birlikte/{i:02d}.png"); J.append(k); print(i,"yüz",pos[1:],"kor" if L["kor"].getbbox() else "-",flush=True)
    if len(J)==n: json.dump({"sira":ORDER,**{k:({"bas":D[mv][k][0],"son":D[mv][k][1]}) for k in("cekirdek","dongu") if k in D[mv]},"kareler":J},open(out+"/kalkan.json","w"),indent=1)
