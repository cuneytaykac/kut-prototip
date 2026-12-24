"""Savunan Körmös'ün dağ parçası (kullanıcı seçti, 24 Aralık 2026): iri ham demir, ortasında kalın kor yarığı, zincirle bağlı.
Üç ayrı açı çizilir: YAN (ayakta, yürüyüş, darbe, duruş), KALKIK (kol yukarıda: tepeler geriye bakar), EGIK (öne eğilmiş: sırtın üstünden görünür).
Her açı iki katman verir: taş (soğuk, tek başına sönmüş hâl) ve kor (yalnız ışıyan pikseller, taşın üstüne konur). Kredisiz, kodla çizilir.
Depo kökünden: python -B art_src/enemies/kul_bozkiri/tools/kormos_dag.py <çıktı klasörü>   (oyuna yazmaz)"""
import json,os,sys
from PIL import Image
from math import cos,sin,radians,hypot
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kormos_omuz_secenek import H,KENAR,KOR,DEMIR,ton,gurultu,icinde,uzak,egri
KAY="art_src/enemies/kul_bozkiri/kormos/anim/savunma/omuz_demiri_secenek/kaynak/"; OY="assets/character/kormos/"
TAS=[H(x) for x in ("08080e","13131b","1f1e28","2f2c37","45404a","625a5e","8d7f74","c0aa8c")]
class Aci:
    def __init__(s,dis,yarik,kollar,zincir,en,tepe,sol=-28):
        s.sol=sol
        s.dis,s.yarik,s.kollar,s.zincir,s.en,s.tepe=dis,yarik,kollar,egri(zincir),en,tepe
        s.boy=sum(hypot(c-a,d-b) for (a,b),(c,d) in zip(s.zincir,s.zincir[1:]))
        # yüzeyler: düzensiz ızgara; her yarının kendi tepesi var, ışık sol üstten
        s.yuz=[]
        for j in range(-6,6):
            for i in range(-6,7):
                x=i*17+(j%2)*8+(gurultu(i,j,1)-.5)*15; y=j*20+(gurultu(i,j,2)-.5)*17
                if not icinde(x,y,[(a*1.12,b*1.12) for a,b in dis]): continue
                m=min(tepe,key=lambda t:hypot(x-t[0],y-t[1])); nx,ny=(x-m[0])/26,(y-m[1])/34; s.yuz.append((x,y,3.1+(-.55*nx-.75*ny)*1.9+(gurultu(i,j,3)-.5)*1.3))
    def renk(s,x,y):
        """(soğuk renk, kor rengi ya da None); parça yoksa None"""
        z=halka(x,y,s.zincir,s.boy)
        ic=icinde(x,y,s.dis)
        if z and (ic or x<s.sol): return z,None                                          # zincir taşın dışına yalnız göğüsteki kayışa doğru çıkar
        if not ic: return None
        d=sorted((hypot(x-a,(y-b)*.7)+gurultu(x//3,y//3,7)*1.6,t) for a,b,t in s.yuz)[:2]; t=d[0][1]
        if d[1][0]-d[0][0]<1.0: t=max(t,d[1][1])+.9 if d[0][1]>=d[1][1] else t-.8      # kırık yüzeylerin arası
        t+=(gurultu(x//2,y//2)>.9)*.8-(gurultu(x//2,y//2,5)>.9)*.8
        q,r=uzak(x,y,s.yarik); g=s.en[0]+(s.en[1]-s.en[0])*r; q/=g
        for K,ke in s.kollar: k,kr=uzak(x,y,K); q=min(q,k/(ke*(1.05-.75*kr)))
        q+=(gurultu(x//2,y//2,9)-.5)*.16
        if q<1.32:
            soguk=TAS[0] if q<.75 else TAS[1] if q<1.1 else TAS[4 if gurultu(x//2,y//2,4)>.5 else 2]
            for esik,k in ((.36,5),(.62,4),(.86,3),(1.1,2),(1.32,1)):
                if q<esik: return soguk,KOR[k]
        c=ton(TAS,min(t,5.9)); u=(q-1.32)*g                                             # taşa vuran hafif ışık: iki basamak, yalnız yarığın dibinde
        if u<3 or (u<8.5 and t>2.6): p=.42 if u<3 else .22; return c,tuple(int(a+(b-a)*p) for a,b in zip(c,(214,72,18)))
        return c,None
def halka(x,y,Y,boy,adim=13.0,kalin=6.2):
    q,t=uzak(x,y,Y)
    if q>kalin: return None
    s=t*boy; u=abs(s%adim-adim/2)/adim
    if int(s//adim)%2: return None if q>3 else ton(DEMIR,6 if q<1 else 4 if q<2.1 else 1)
    e=hypot(u/.72,q/kalin)
    return None if e>1 else ton(DEMIR,3 if e>.88 else 6 if e>.66 else 4 if e>.52 else 0)
YAN=Aci([(-29,17),(-36,3),(-32,-10),(-34,-24),(-27,-40),(-23,-56),(-12,-71),(-6,-56),(1,-44),(8,-27),(15,-39),(20,-52),(33,-64),(37,-47),(47,-39),(46,-22),(57,-9),(51,3),(47,13),(38,24),(20,30),(2,27),(-14,30)],
        [(8,-34),(10,-22),(1,-13),(7,1),(-4,11),(-1,32)],[([(8,-20),(20,-14),(24,-3),(35,1)],3.6),([(-2,9),(-13,7)],2.6)],
        [(-40,14),(-27,19),(-6,20),(16,18),(36,10),(54,-4)],(7.4,5.6),((-13,-26),(29,-18)))
KALKIK=Aci([(-22,-30),(-8,-37),(6,-35),(17,-47),(32,-50),(47,-61),(45,-42),(37,-27),(27,-11),(41,-13),(54,-5),(69,-4),(60,10),(50,20),(46,33),(30,37),(15,46),(-3,43),(-18,36),(-26,16),(-25,-10)],
        [(33,-13),(21,-12),(12,-3),(-1,-6),(-11,3),(-28,1)],[([(19,-11),(16,1),(24,8),(25,19)],3.6),([(-9,2),(-8,13)],2.6)],
        [(-6,-42),(1,-22),(-3,-2),(2,18),(-3,34),(1,52)],(7.4,5.6),((19,-28),(25,14)),-99)
EGIK=Aci([(-35,14),(-40,-3),(-33,-17),(-35,-31),(-25,-46),(-18,-62),(-8,-49),(2,-40),(10,-27),(18,-40),(27,-51),(42,-60),(45,-42),(56,-34),(56,-17),(65,-3),(57,10),(50,22),(35,31),(16,28),(0,31),(-18,25)],
        [(10,-33),(13,-20),(3,-11),(9,2),(-3,11),(0,32)],[([(11,-18),(24,-13),(29,-2),(41,2)],3.6),([(-1,9),(-14,6)],2.6)],
        [(-43,8),(-30,14),(-8,18),(16,18),(38,12),(59,-1)],(7.6,5.6),((-16,-20),(34,-16)),-34)
def ciz(boy,aci,yer,don=0,orten=None,kes=None):
    """(taş, kor) katmanları. orten(px,py): o pikselin önünde baş ya da kol var. kes: yalnız bu çokgenin içi"""
    tas,kor=Image.new("RGBA",boy),Image.new("RGBA",boy); a,b=tas.load(),kor.load(); X,Y=yer; c,s=cos(radians(don)),sin(radians(don)); D={}
    for py in range(max(0,int(Y-92)),min(boy[1],int(Y+92))):
        for px in range(max(0,int(X-92)),min(boy[0],int(X+92))):
            dx,dy=px+.5-X,py+.5-Y; x,y=dx*c+dy*s,-dx*s+dy*c
            if kes and not icinde(x,y,kes): continue
            r=aci.renk(x,y)
            if r: D[px,py]=r
    for (px,py),(r,k) in D.items():
        if orten and orten(px,py): continue
        dis=(px,py+2) not in D or (px+2,py) not in D or any((px+u,py+v) not in D for u,v in ((1,0),(-1,0),(0,1),(0,-1)))
        ust=not dis and ((px,py-2) not in D or (px-2,py) not in D)                        # sol ve üst kenarda ince ışık
        if dis: r=KENAR; k=k if k in KOR[2:] else None
        elif ust and not k: r=TAS[6] if (px,py-2) not in D else TAS[5]
        a[px,py]=r+(255,)
        if k: b[px,py]=k+(255,)
    return tas,kor
# ---- kareler
KLIP=dict(idle=(4,3,12),walk=(6,4,24),settle=(4,2,8),attack=(4,4,14),hurt=(4,1,4),parry_reel=(5,6,26)); KOK=dict(idle=(202,344),walk=(187,344),settle=(187,344),attack=(314,509),hurt=(202,344),parry_reel=(314,509))
IZ=json.load(open(KAY+"iz.json"))
KOL={ # kalkık kolun kenarı: parça kolun ardında
 ("attack",4):[(340,140),(384,140),(384,207),(388,216),(392,232),(389,248),(381,262),(370,274),(340,274)],
 ("attack",5):[(340,140),(402,140),(400,205),(402,216),(405,232),(401,248),(393,259),(384,267),(340,267)],
 ("parry_reel",1):[(380,165),(440,165),(437,215),(431,232),(434,248),(432,264),(424,278),(412,288),(380,288)],
 ("parry_reel",2):[(380,165),(470,165),(470,200),(462,225),(449,240),(444,254),(441,268),(428,282),(411,290),(380,290)],
 ("parry_reel",3):[(393,178),(453,178),(450,228),(444,245),(447,261),(445,277),(437,291),(425,301),(393,301)]}
ACI={"settle":(-6,-6,-5,-4,-3,-2,-1,0),"hurt":(0,3,1,0),"attack":(4,22,0,5,18,22,3,2,2,2,2,0,-4,2),"parry_reel":(2,18,28,20,5,24,8,-3,0)+(2,)*13+(2,0,-4,2)}
_w=[IZ["walk %d"%i][2] for i in range(24)]
for _ in range(2): _w=[(_w[i-1]+2*_w[i]+_w[(i+1)%24])/4 for i in range(24)]                 # ölçüm titremesi parçanın ucunu titretmesin
def yer(ad,i):
    """(açı, yer, dönüş): izlenen omuz demirinin üst bandının ortasına göre"""
    x,y,a=IZ["%s %d"%(ad,i)]
    if ad=="idle" or (ad,i) in (("hurt",0),("hurt",3)): x+=2;y+=8
    d=-6+(_w[i]-1)*.8 if ad=="walk" else 0 if ad=="idle" else ACI[ad][i]
    v=KALKIK if (ad,i) in [("attack",k) for k in (2,3,4,5)]+[("parry_reel",k) for k in range(5)] else EGIK if (ad=="attack" and 6<=i<=10) or (ad=="parry_reel" and 9<=i<=22) else YAN
    return v,((x-2,y-8+({'walk':5,'settle':(5,5,5,4,3,2,1,0)[i%8]}.get(ad,0))) if v is not KALKIK else (x,y)),d
def kare(ad,i):
    a,b,n=KLIP[ad]; im=Image.open(OY+ad+".png"); w,h=im.width//a,im.height//b; M=Image.open(KAY+"bas_"+ad+".png").convert("L").crop((i%a*w,i//a*h,i%a*w+w,i//a*h+h)).load()
    v,(x,y),d=yer(ad,i); P=60; kol=KOL.get((ad,i))
    return ciz((w+2*P,h+2*P),v,(x+P,y+P),d,lambda px,py:(0<=px-P<w and 0<=py-P<h and M[px-P,py-P]) or (kol and icinde(px-P,py-P,kol))),(w,h,P)
def yap(ad,C):
    a,b,n=KLIP[ad]; L=[]
    for i in range(n): (t,k),(w,h,P)=kare(ad,i); L.append((t,k)); 
    B=[t.getbbox() for t,_ in L]; x0,y0,x1,y1=min(q[0] for q in B)-4,min(q[1] for q in B)-4,max(q[2] for q in B)+4,max(q[3] for q in B)+4
    assert x0>=0 and y0>=0 and x1<=w+2*P and y1<=h+2*P,(ad,x0,y0,x1,y1); cw,ch=x1-x0,y1-y0
    for j,s in enumerate(("","_glow")):
        o=Image.new("RGBA",(cw*a,ch*b)); [o.paste(q[j].crop((x0,y0,x1,y1)),(i%a*cw,i//a*ch)) for i,q in enumerate(L)]; o.save("%s/iron_%s%s.png"%(C,ad,s))
    r=dict(hframes=a,vframes=b,kareler=n,hucre=[cw,ch],offset=[x0-P-KOK[ad][0],y0-P-KOK[ad][1]],omuz=[[round(yer(ad,i)[1][0]-KOK[ad][0]),round(yer(ad,i)[1][1]-KOK[ad][1])] for i in range(n)]); json.dump(r,open("%s/iron_%s.json"%(C,ad),"w")); print(ad,r["hucre"],r["offset"],flush=True)
DURUS=((539,411),(311,123),8)                                                               # savunma pozu: guard/ tuvali, kök (266,371)
def durus(): return ciz(DURUS[0],YAN,DURUS[1],DURUS[2])
def yarilar(C):
    """Yarıktan ikiye ayrılan parça: sol ve sağ yarı, zincirsiz; ortası (dönme noktası) resmin ortasında"""
    v=Aci(YAN.dis,YAN.yarik,YAN.kollar,[(900,900),(910,900),(920,900)],YAN.en,YAN.tepe); Y=[(9,-90)]+YAN.yarik+[(-1,60)]
    for ad,k in (("left",Y+[(-90,60),(-90,-90)]),("right",Y+[(90,60),(90,-90)])):
        t,g=ciz((200,200),v,(100,110),0,None,k); b=t.getbbox(); m=((b[0]+b[2])//2,(b[1]+b[3])//2); r=max(m[0]-b[0],b[2]-m[0])+4,max(m[1]-b[1],b[3]-m[1])+4
        for q,s in ((t,""),(g,"_glow")): q.crop((m[0]-r[0],m[1]-r[1],m[0]+r[0],m[1]+r[1])).save("%s/iron_half_%s%s.png"%(C,ad,s))
        print(ad,(2*r[0],2*r[1]),"parçanın ortasına göre yeri",(m[0]-100,m[1]-110))
if __name__=="__main__":
    C=sys.argv[1]; os.makedirs(C,exist_ok=True)
    for ad in sys.argv[2:] or [*KLIP,"durus","yarilar"]:
        if ad=="durus": t,g=durus(); t.save(C+"/iron.png"); g.save(C+"/iron_glow.png"); print("durus",t.getbbox())
        elif ad=="yarilar": yarilar(C)
        else: yap(ad,C)
