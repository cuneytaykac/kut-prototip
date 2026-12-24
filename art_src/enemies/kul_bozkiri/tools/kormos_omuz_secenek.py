"""Savunan Körmös'ün omuzluğu: üç seçenek, her biri tek başına bir katman (kredisiz, kodla çizilir).
Parça kendi yerinde tanımlıdır (0,0 = omuz demirinin ortası, sola bakar, çizim pikseli); yerles() onu açıyla
istenen kareye oturtur. Gövdeye ve oyun dosyalarına dokunmaz. Sayfayı kormos_omuz_secenek_sayfa.py çizer."""
from PIL import Image
from math import sin,cos,radians,hypot,atan2,pi
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))
KENAR=H("05060c")
TAS=[H(x) for x in ("09090f","15151e","22212c","33313c","4a4650","6d6664","a08f7c")]
DEMIR=[H(x) for x in ("0a0d17","121929","1a2338","2d3a55","46536c","7b8494","b9b6ab","f2e6cb")]
CELIK=[H(x) for x in ("0e1420","202a3d","374258","56627a","7f8a9c","adb2b6","dcd5c4","fff6df")]
KEMIK=[H(x) for x in ("1c1a22","4a4040","7d6c5e","ab9679","cfba96","e9d9bb","fff3d6")]
BOYNUZ=[H(x) for x in ("120e12","2a2022","443430","624c3e","86694f","b08e69","dcbf92")]
DERI=[H(x) for x in ("1d0f0d","3c1f17","633322","8a4a2c","b26a3e")]
KOR=[H(x) for x in ("5a1208","a82a0a","e85c10","ff9a22","ffd45c","fff6c4")]
def ton(pal,t): return pal[max(0,min(len(pal)-1,int(t)))]
def gurultu(x,y,s=0):
    n=(int(x)*374761393+int(y)*668265263+s*69069)&0xffffffff; n=((n^(n>>13))*1274126177)&0xffffffff; return ((n^(n>>16))&1023)/1023
def icinde(x,y,P):
    r=False; j=len(P)-1
    for i in range(len(P)):
        a,b=P[i]; c,d=P[j]
        if (b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a: r=not r
        j=i
    return r
def uzak(x,y,Y):
    """Kırık çizgiye uzaklık ve çizgideki yer (0..1)"""
    en=(1e9,0); n=len(Y)-1
    for i in range(n):
        a,b=Y[i]; c,d=Y[i+1]; L=(c-a)**2+(d-b)**2 or 1; t=max(0,min(1,((x-a)*(c-a)+(y-b)*(d-b))/L)); q=hypot(x-a-t*(c-a),y-b-t*(d-b))
        if q<en[0]: en=(q,(i+t)/n)
    return en
def egri(P,n=14):
    """Noktalardan geçen yumuşak çizgi"""
    P=[P[0]]+list(P)+[P[-1]]; o=[]
    for i in range(1,len(P)-2):
        a,b,c,d=P[i-1:i+3]
        for k in range(n):
            t=k/n; o.append(tuple(.5*((2*b[j])+(c[j]-a[j])*t+(2*a[j]-5*b[j]+4*c[j]-d[j])*t*t+(3*b[j]-a[j]-3*c[j]+d[j])*t**3) for j in (0,1)))
    return o+[P[-2]]
def uzak_x(Y,y): return min(Y,key=lambda n:abs(n[1]-y))[0]
def zincir(x,y,Y,boy,adim=9.5,kalin=4.4):
    """Kalın halkalı zincir, Y boyunca: bir halka önden, bir halka yandan görünür. Halka yoksa None"""
    q,t=uzak(x,y,Y); s=t*boy; k=int(s//adim); u=abs(s%adim-adim/2)/adim
    if k%2:
        return None if q>2.3 or 0 else ton(DEMIR,6 if q<.8 else 4 if q<1.7 else 1)
    e=hypot(u/.78,q/kalin)
    if e>1: return None
    return ton(DEMIR,5 if e>.82 else 6 if e>.55 else 0)

# ---- 1: DAĞ PARÇASI. Demir dağdan kopmuş ham demir, içi hâlâ kor; ortasından yarık; zincirle sarılı
DAG=[(-27,15),(-31,-2),(-24,-19),(-20,-37),(-10,-53),(-3,-39),(4,-19),(9,-30),(20,-43),(28,-26),(37,-15),(39,4),(32,19),(18,27),(2,24),(-12,26)]
YARIK=[(4,-22),(1,-11),(6,-2),(0,7),(5,16),(3,27)]; KOLLAR=[[(6,-2),(14,1),(18,8)],[(1,-11),(-7,-7),(-12,0),(-19,1)]]
YUZEY=[(-20,-22,4),(-13,-40,5),(-8,-32,2),(-25,-3,4),(-17,-8,3),(-6,-18,2),(-20,10,2),(-9,10,2),(-4,0,3),(14,-27,4),(21,-34,3),(24,-18,2),(12,-12,3),(30,-8,2),(22,0,2),(33,6,1),(12,12,2),(24,18,1),(8,22,1),(-14,20,1)]
ZDAG=egri([(-39,15),(-24,15),(-6,18),(12,17),(28,9),(40,-3)])
def dag(x,y,soguk=False):
    z=None if soguk else zincir(x,y,ZDAG,88)
    if z: return z
    if not icinde(x,y,DAG): return None
    d=sorted((hypot(x-a,y-b)+gurultu(a,b)*2,t) for a,b,t in YUZEY)
    t=d[0][1]+(gurultu(x//2,y//2)>.86)-(gurultu(x//2,y//2,5)>.88)
    if d[1][0]-d[0][0]<1.1: t=d[0][1]+1 if d[0][1]>=d[1][1] else d[0][1]-1
    q,s=uzak(x,y,YARIK); g=2.7-1.0*s; k=min(q2*(1.5+1.3*t2) for q2,t2 in (uzak(x,y,K) for K in KOLLAR)); q=min(q,k*g/1.7+.5)
    if soguk: return ton(TAS,0) if q<g*.7 else ton(TAS,t)
    if q<g*.42: return KOR[5]
    if q<g*.8: return KOR[4]
    if q<g*1.25: return KOR[3]
    if q<g*1.75: return KOR[2]
    if q<g*2.4: return KOR[1]
    if q<g*3.2 and gurultu(x,y)>.45: return KOR[0]
    return ton(TAS,t)

# ---- 2: TEKE BAŞI. Dağ keçisinin kafatası ve kılıç gibi geriye giden boynuzları; demir çemberle omuza perçinli
KAFA=[(-3,-21),(-15,-19),(-27,-6),(-38,8),(-39,14),(-34,18),(-24,15),(-16,18),(-6,14),(6,14),(12,4),(10,-10),(5,-18)]
BY=egri([(-5,-16),(-3,-34),(6,-52),(22,-64),(41,-66),(57,-57)]); BU=egri([(4,-14),(10,-31),(21,-45),(36,-53),(50,-51),(60,-42)])
def boynuz(x,y,Y,koyu,son=1.0):
    q,t=uzak(x,y,Y); r=7.6*(1-t)**.75+1.0
    if q>r or t>son: return None
    i=min(int(t*(len(Y)-1)),len(Y)-2); a,b=Y[i]; c,d=Y[i+1]; yan=((x-a)*(d-b)-(y-b)*(c-a))/(hypot(c-a,d-b) or 1)/r  # +: dış/üst yan
    s=t*96; bogum=s%8<2.2 and t<.8
    return ton(BOYNUZ,(3.2 if not koyu else 1.7)+yan*2.3*(1 if not koyu else .7)-(1.7 if bogum else 0)+(.9 if 2.2<=s%8<4 and yan>.1 else 0))
CEMBER=egri([(17,-17),(25,-6),(27,8),(23,25)])
def teke(x,y,soguk=False):
    b=boynuz(x,y,BY,False)
    if b: return b
    if icinde(x,y,KAFA):
        e=hypot((x+11)/6.3,(y+4)/5.4)
        if e<.85: return KEMIK[0]
        if e<1.15: return KEMIK[6] if y<-5 else KEMIK[2]
        if hypot((x+32)/3.6,(y-9)/2.2)<1: return KEMIK[0]
        if uzak(x,y,[(-35,14),(-24,10),(-12,12),(4,8)])[0]<.8: return KEMIK[1]
        if y>12 and int(x)%4==0: return KEMIK[1]
        if uzak(x,y,[(-1,-17),(1,-9),(-3,-4),(2,3)])[0]<.7: return KEMIK[1]
        return ton(KEMIK,5.6-(y+18)*.055-max(0,x+2)*.17-(uzak(x,y,[(-16,-14),(-28,0),(-36,10)])[0]>6)*.9-(gurultu(x//2,y//2)>.88))
    b=boynuz(x,y,BU,True)
    if b: return b
    q,t=uzak(x,y,CEMBER); e=hypot((x-14)/25,(y-7)/24)
    if q<4.4 and e<1.08:
        if min(abs(t*46-a) for a in (8,23,38))<1.7 and q<1.7: return DEMIR[7]
        return ton(DEMIR,5.6 if q>3.2 and x<uzak_x(CEMBER,y) else 3.4-(gurultu(x//2,y//2)>.75))
    if e<1 and y<23+.012*(x-14)**2:                                    # deri yastık: omuzu kaplar, demir çember onu sıkar
        if .8<e<.9 and int(atan2(y-7,x-14)*9)%2: return DERI[4]          # dikiş
        return ton(DERI,2.9-e*1.2-(x-14)*.03-(y-5)*.03+(.8 if gurultu(x//3,y//2)>.85 else 0))
    return None

# ---- 3: PUL OMUZLUK. Isı yok: dört kat dövme çelik pul, deri sırımla örülü; boynu koruyan yüksek yaka
YAKA=[(-26,0),(-29,-17),(-26,-32),(-15,-42),(3,-48),(22,-55),(38,-66),(35,-48),(28,-33),(25,-14)]
KAT=[-7,6,18,29]
def pul(x,y,soguk=False,katlar=(0,1,2,3),yaka=True):
    for i in katlar:
        e=min(8.5,.0095*(x-2)**2); ust=-34 if i==0 else KAT[i-1]-5+e; alt=KAT[i]+e
        sol=-26+1.5*i; sag=29+3.4*i+(y-ust)*.28
        if not(ust<=y<=alt+ (1.6 if int(x+40)%9 in (3,4,5) else 0) and sol<=x<=sag): continue
        if i==0 and hypot((x-3)/31,(y+2)/31)>1: continue
        v=(y-ust)/(alt-ust+1e-6); k=int(x+40)%9
        isik=6.6-max(0,x-2)*.075-max(0,-14-x)*.12
        if y>alt-1.3: return ton(CELIK,isik-(gurultu(x//2,i)>.75)*1.5)
        if y>alt-2.6: return ton(CELIK,isik-2)
        if i and v<.36: 
            return CELIK[0]
        if i==0 and y<alt-13:
            if hypot(x+12,y+17)<2.6 or hypot(x-14,y+17)<2.6: return CELIK[7] if y<-17 else CELIK[1]
            return ton(CELIK,4.5-hypot((x+4)*.8,y+22)*.075-(gurultu(x//3,y//2)>.93))
        if k==0: return CELIK[0]
        if k in (4,5) and alt-10<y<alt-6: return DERI[4] if y<alt-8 else DERI[3]
        return ton(CELIK,(4.3 if k in (1,2) else 3.2)-max(0,x-4)*.055-max(0,-16-x)*.1-(gurultu(x//2,y//2)>.93))
    if yaka and icinde(x,y,YAKA):
        q=uzak(x,y,YAKA[1:])[0]                                         # önden arkaya kıvrılan boyunluk; kenarı dövülüp kıvrılmış
        if q<1.7: return ton(CELIK,7-max(0,x+8)*.11)
        if q<3.4: return ton(CELIK,4-max(0,x+8)*.05)
        if q<4.6: return CELIK[0]
        if min(hypot(x-a,y-b) for a,b in ((-19,-29),(-4,-38),(14,-43)))<1.8: return CELIK[6]
        return ton(CELIK,3.1-(x+22)*.05-(gurultu(x//3,y//2)>.93))
    return None

# ---- Kırıldıktan sonra omuzda kalan: altındaki sıradan omuz demiri görünür, bağın kopuk ucu sarkar
SARK=egri([(-26,8),(-21,20),(-24,34),(-19,50)])
def dag_kalan(x,y,soguk=False): return zincir(x,y,SARK,46) or (dag(x,y,True) if icinde(x,y,[(-31,-4),(-22,-8),(-14,4),(-17,18),(-27,20)]) else None)
def teke_kalan(x,y,soguk=False):
    b=boynuz(x,y,BY,False,.2)
    if b and y>-31+3*(int(x)%5>2)+(x+4)*.5: return b if y>-28+(x+4)*.5 else BOYNUZ[6]     # kırık yer: açık renkli, çentikli
    q,t=uzak(x,y,egri([(-7,-13),(9,-14),(21,-2),(22,17)]))
    if q<4.6: return DEMIR[7] if abs((t*52)%17-8)<2 and q<2 else ton(DEMIR,5 if q>3 else 3)
    return None
def pul_kalan(x,y,soguk=False):
    for i,(a,b,c) in enumerate(((-16,2,24),(-4,4,33),(9,5,27),(21,9,34))):
        q=abs(x-a-2.2*sin((y-b)/7+i))
        if b<=y<=b+c and q<1.7: return DERI[4 if q<.8 else 2]
        if i in (1,3) and b+c<y<b+c+11 and abs(x-a-1)<5: return ton(CELIK,7 if y>b+c+9 else 4)
    return None

def yerles(boy,parca,yer,aci=0,maske=None,soguk=False,kes=None,olcek=1.0):
    """Parçayı boy ölçüsünde boş bir katmana çizer. maske(px,py) doğruysa o piksel örtülüdür. kes: yalnız bu çokgenin içi"""
    im=Image.new("RGBA",boy); p=im.load(); X,Y=yer; c,s=cos(radians(aci)),sin(radians(aci)); D={}
    for py in range(max(0,int(Y-84)),min(boy[1],int(Y+84))):
        for px in range(max(0,int(X-84)),min(boy[0],int(X+84))):
            dx,dy=(px+.5-X)/olcek,(py+.5-Y)/olcek; x,y=dx*c+dy*s,-dx*s+dy*c
            if kes and not icinde(x,y,kes): continue
            r=parca(x,y,soguk)
            if r: D[px,py]=r
    for (px,py),r in D.items():
        if maske and maske(px,py): continue
        dis=(px,py+2) not in D or sum((px+a,py+b) not in D for a,b in ((1,0),(-1,0),(0,1),(0,-1)))
        p[px,py]=(KENAR if dis and r not in KOR else r)+(255,)
    return im
SECENEK={"dag":(dag,dag_kalan),"teke":(teke,teke_kalan),"pul":(pul,pul_kalan)}
