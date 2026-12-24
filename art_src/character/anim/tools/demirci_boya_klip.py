"""Oyundaki bütün hareketlerin YENİ (bölge bölge) boyası. Kredisiz. Oyuna ve ortak boya.py'ye dokunmaz.

Kol: renk parçaları kumaş, deri ve ten diye birlikte çözülür (renk tablosu demirci_boya_renk.json, komşu parçalar birbirini çeker); sonra kolun kuralı uygulanır: kolluk, dirsekte ten, bileklik ve eldiven.
Çizgi yanındakine uyar. Gözle bakılıp yanlış bulunan yerler ELLE tablosunda. Baş: al yalnız alın bağının şeridinde (demirci_boya_bag). Öteki katmanlar bugünkü kural (cirak_kat).
Boyadan önce yanlış katmanda kalan pikseller (önlüğün göğüs kenarı, omuz askısı, bilekliğin kenarı) gerçek sahibine taşınır: demirci_boya_sahip.
python -B tools/demirci_boya_klip.py <klip,klip | hepsi> [yalnız sayfa: s]
  → demirci_boya2/<klip>/<katman>/NN.png, birlikte/  ve  demirci_boya2/sayfa_<klip>.png (bugün oyundaki | yeni)
"""
import collections, colorsys, json, math, os, re, sys
sys.dont_write_bytecode = True
T_ = os.path.dirname(os.path.abspath(__file__)); A = os.path.normpath(T_ + "/.."); KOK = os.path.normpath(A + "/../../.."); OYUN = KOK + "/assets/character/player_demirci/"; arg = sys.argv[1:]; sys.argv = ["x", "1"]
sys.path[:0] = [T_, KOK + "/design/ui/preview/kul_bozkiri/gorunus_2/1/araclar"]
from PIL import Image, ImageDraw, ImageFont
from boya import CIRAK, rampa, cirak_kat
from demirci_boya_bag import bag, KESIK
from demirci_boya_sahip import duzelt
from demirci_kosu3_boya import AD, SIRA
KLIP=[("idle","demirci_idle_katman"),("run","demirci_run_katman"),("run_start","demirci_gecis_katman"),("jump_rise","demirci_jump_rise_katman"),("jump_fall","demirci_jump_fall_katman"),("jump_land","demirci_jump_land_katman"),("dash","demirci_dash_katman")]+[(c,f"demirci_{c}_katman") for c in ("attack_1","attack_1_rec","attack_2","attack_2_rec","attack_3","attack_3_rec","heavy_windup","heavy","heavy_rec")]+[("air_attack","demirci_air_attack_katman"),("plunge","demirci_down_attack_katman"),("plunge_land","demirci_down_land_katman"),("plunge_rec","demirci_plunge_rec_katman"),("hurt","demirci_hurt_katman"),("death","demirci_death_katman"),("ledge_climb","demirci_ledge_climb_katman"),("wall_catch","demirci_wall_catch_katman"),("wall_hold","demirci_wall_hold_v2_katman"),("wall_kick","demirci_wall_kick_katman")]
def bilgi(k): return json.load(open(f"{A}/{k}/klip.json",encoding="utf-8"))
N4=((1,0),(-1,0),(0,1),(0,-1)); M=("al","deri","ten"); FARK=26; KOY=.20
hsv=lambda c: colorsys.rgb_to_hsv(*(v/255 for v in c)); uz=lambda a,b: sum(abs(u-v) for u,v in zip(a,b))
def cizgi(c,_o={}):                                            # kontur: cok koyu ya da koyu ve doygun kizil
    if c not in _o: h,q,v=hsv(c); _o[c]=v<=.165 or v<=.24 and q>=.70
    return _o[c]
def tablo(S):
    R={}
    for l,C in S.items(): T=[sum(v[m] for v in C.values()) for m in range(3)]; R[l]={c:[(v[m]+.4)/(T[m]+.4*len(C)) for m in range(3)] for c,v in C.items() if sum(v)>=12}
    return R
def olasilik(c,t,_o={}):
    k=(c,id(t))
    if k not in _o:
        q=t.get(c) or t[min(t,key=lambda d:uz(c,d))]; e=[-math.log(v) for v in q]; m=min(e); _o[k]=[min(4.,v-m) for v in e]
        if cizgi(c): _o[k]=[v*.25 for v in _o[k]]                       # cizgi: yanindakine uyar
    return _o[k]
def parcala(im):
    p=im.load(); k=im.getbbox(); P={(x,y):p[x,y][:3] for y in range(k[1],k[3]) for x in range(k[0],k[2]) if p[x,y][3]>7}; kal=set(P); no={}; G=[]
    for s in sorted(P):
        if s not in kal: continue
        kal.remove(s); g=[s]; no[s]=len(G)
        for x,y in g:
            for a,e in N4:
                n=(x+a,y+e)
                if n in kal and uz(P[n],P[(x,y)])<FARK: kal.remove(n); no[n]=len(G); g.append(n)
        G.append(g)
    return P,G,no
def coz(P,G,no,U,beta=1.5):
    W=collections.defaultdict(float)
    for (x,y),i in no.items():
        for a,e in N4[:1]+N4[2:3]:
            j=no.get((x+a,y+e))
            if j is not None and j!=i: W[(min(i,j),max(i,j))]+=beta*math.exp(-uz(P[(x,y)],P[(x+a,y+e)])/45)+.12
    K=collections.defaultdict(list)
    for (i,j),w in W.items(): K[i].append((j,w)); K[j].append((i,w))
    ms={(i,j):[0.]*3 for i in K for j,_ in K[i]}
    for tur in range(60):
        yeni={}; d=0.
        for i in K:
            b=[U[i][m]+sum(ms[(j,i)][m] for j,_ in K[i]) for m in range(3)]
            for j,w in K[i]:
                h=[b[m]-ms[(j,i)][m] for m in range(3)]; e=min(h); q=[min(v,e+w)-e for v in h]; o=ms[(i,j)]; q=[.5*u+.5*v for u,v in zip(q,o)]; d=max(d,max(abs(u-v) for u,v in zip(q,o))); yeni[(i,j)]=q
        ms=yeni
        if d<1e-3: break
    L=[min(range(3),key=lambda m:U[i][m]+sum(ms[(j,i)][m] for j,_ in K[i])) for i in range(len(G))]
    for _ in range(10):
        deg=0
        for i in range(len(G)):
            e=[U[i][m]+sum(w for j,w in K[i] if L[j]!=m) for m in range(3)]; m=min(range(3),key=e.__getitem__)
            if e[m]<e[L[i]]-1e-9: L[i]=m; deg=1
        if not deg: break
    return L
KKK=[set()]
def adalar(E,P,m):                                              # ayni malzemenin cizgiyi asmayan parcalari
    kal={n for n,v in E.items() if v==m and (not cizgi(P[n]) or m==1 and n in KKK[0])}; R=[]
    while kal:
        g=[kal.pop()]
        for x,y in g:
            for a,e in N4:
                n=(x+a,y+e)
                if n in kal: kal.remove(n); g.append(n)
        R.append(g)
    return sorted(R,key=len,reverse=True)
def yol(P,kaynak,engel):                                        # kaynaktan her piksele: kac piksel engelden (ya da cizgiden) gecilir
    import heapq
    D=dict.fromkeys(kaynak,0); h=[(0,n) for n in kaynak]; heapq.heapify(h)
    while h:
        u,(x,y)=heapq.heappop(h)
        if u>D[(x,y)]: continue
        for a,e in N4:
            n=(x+a,y+e)
            if n in P:
                w=u+(1 if n in engel or cizgi(P[n]) else 0)
                if w<D.get(n,1e9): D[n]=w; heapq.heappush(h,(w,n))
    return D
def yuzde(v,q): v=sorted(v); return v[min(len(v)-1,int(len(v)*q))] if v else 0
def cevre(a,E,P,r=2):                                          # parcanin iki piksel otesindeki malzemeler (cizgiler atlanir)
    A_=set(a); C=[0,0,0]; gor=set()
    for x,y in a:
        for u in range(-r,r+1):
            for v in range(-r,r+1):
                n=(x+u,y+v)
                if n in P and n not in A_ and n not in gor and not cizgi(P[n]): gor.add(n); C[E[n]]+=1
    return C
V=lambda P,a,q: yuzde([max(P[n])/255 for n in a],q)
def ince(a,E,P,m,r=3):                                         # parcanin ne kadari m malzemesine r pikselden yakin
    K=0
    for x,y in a: K+=any(E.get((x+u,y+v))==m and not cizgi(P[(x+u,y+v)]) for u in range(-r,r+1) for v in range(-r,r+1))
    return K/len(a)
TAM=[0]                                                         # son resimde hem kolluk hem deri bulundu mu
KAL=(3.,0.,4.)
def kalin(P):
    k={n for n in P if max(P[n])/255<=.255}
    ic={(x,y) for x,y in k if sum((x+u,y+v) in k for u in (-1,0,1) for v in (-1,0,1))>=8}
    return {(x+u,y+v) for x,y in ic for u in (-1,0,1) for v in (-1,0,1) if (x+u,y+v) in k}
def etiket(im,uzak,golge=False,tohum=(),zorla=()):
    """tohum: [(x,y,malzeme)] o renk parcasi kesin; zorla: [(cokgen,malzeme)] cokgenin ici, en sonda uygulanir"""
    if not im.getbbox(): return {},{},"-"
    t=TAB["uzak_kol" if uzak and golge else "kol"]; P,G,no=parcala(im); KK=KKK[0]=kalin(P); U=[[sum((KAL[m] if n in KK else olasilik(P[n],t)[m]) for n in g) for m in range(3)] for g in G]; ek=[[0.]*3 for _ in G]; Z={no[(x,y)]:M.index(m) for x,y,m in tohum}
    for i,m in Z.items(): U[i]=[0. if q==m else 1e6 for q in range(3)]
    def bak():
        L=coz(P,G,no,[[u+v for u,v in zip(a,b)] for a,b in zip(U,ek)]); return {n:L[i] for n,i in no.items()}
    def yasak(a,m):
        for i in {no[n] for n in a}:
            if i not in Z: ek[i][m]=8.*len(G[i])
    E=bak(); cekirdek={n for i,m in Z.items() if m==0 for n in G[i]}
    for tur in range(4):
        once=[list(e) for e in ek]; A0,A1,A2=(adalar(E,P,m) for m in range(3)); D=[a for a in A1 if len(a)>=60]; K=[a for a in A0 if len(a)>=150 or cekirdek&set(a)]; ds={n for a in D for n in a}; ks={n for a in K for n in a}
        uk=yol(P,K[0] if not cekirdek else ks,ds) if K else {}; ud=yol(P,D[0],ks) if D else {}
        for i,g in enumerate(G):
            if i in Z: continue
            if D: ek[i][0]=max(ek[i][0],sum(8. for n in g if uk.get(n,99)>10))      # deriden otede kumas olmaz; hic kolluk yoksa kumas yok
            if K and D: ek[i][2]=max(ek[i][2],sum(8. for n in g if ud.get(n,99)>12)) # kumasin icinde ten olmaz
        if K and D:
            par=V(P,[n for a in A2 for n in a],.9) if A2 else 1
            for a in A2:
                deger=any((x+u,y+v) in ds for x,y in a for u in (-2,-1,0,1,2) for v in (-2,-1,0,1,2))
                if not deger and V(P,a,.8)<par-.12 and uk.get(a[0],99)<=10: yasak(a,2)
        if ek==once: break
        E=bak()
    TAM[0]=bool(K and D)
    A0,A1,A2=(adalar(E,P,m) for m in range(3)); ks={n for a in A0 if len(a)>=150 or cekirdek&set(a) for n in a}
    if ks and A1:                                               # son rotus: omuz yaninda kalan "deri" kumasin golgesidir
        dc=yol(P,A1[0],{n for n in P if E[n]!=1}); kc=yol(P,ks,{n for n in P if E[n]!=0})
        for a in A1[1:]:
            c=cevre(a,E,P); uzakta=min(dc.get(n,99) for n in a)>=5 and min(kc.get(n,99) for n in a)<=3 and len(a)<.6*len(A1[0])
            if uzakta or len(a)<400 and sum(n in KK for n in a)<.3*len(a) and ince(a,E,P,0)>.8 and sum(c[1:])<.35*(sum(c) or 1):
                for n in a: E[n]=0
    if ks and A1:                                               # derinin yaninda olmayan "ten" kumasin parlak yeridir
        ds={n for a in A1 if len(a)>=60 for n in a if P[n] and E[n]==1}; uk=yol(P,ks,ds)
        for a in A2:
            if not any((x+u,y+v) in ds for x,y in a for u in range(-3,4) for v in range(-3,4)) and uk.get(a[0],99)<=10:
                for n in a: E[n]=0
        kc=yol(P,{n for n in ks if E[n]==0},{n for n in P if E[n]!=0}); A2=[a for a in adalar(E,P,2) if min(kc.get(n,99) for n in a)<=2]
        for a in A2[1:]:                                        # kolun kumasa degen tek teni dirsektir; kucuk otekiler kumasin parlak yeri
            if len(a)<.4*len(A2[0]) and V(P,a,.8)<.9:
                for n in a: E[n]=0
    R={n:v for n,v in E.items() if not cizgi(P[n]) or n in KK and v==1}; q=sorted(R)
    if R:
        for x,y in q:
            for a,e in N4:
                n=(x+a,y+e)
                if n in P and n not in R: R[n]=R[(x,y)]; q.append(n)
        for n in P: R.setdefault(n,1)
    else: R=E
    if zorla=="bekleme":                                       # bekleme klibinin uzak kolu: en dar satirin ustu kolluk, alti dirsek ve deri
        g={y:sum((x,y) in P for x in range(im.width)) for y in range(143,154)}; m=min(g.values()); kes=max(y for y in g if g[y]==m)
        for n in R: R[n]=0 if n[1]<=kes else 2 if max(P[n])/255>=.48 and (n[1]<kes+14 or R[n]==2) else 1 if R[n]!=2 else 2
        zorla=()
    for c,m,eski in zorla:
        if isinstance(c,tuple): ic=lambda n:c[0]<=n[0]<=c[2] and c[1]<=n[1]<=c[3]
        else: b=Image.new("L",im.size); ImageDraw.Draw(b).polygon(c,fill=255,outline=255); b=b.load(); ic=lambda n:b[n]
        for n in R:
            if ic(n) and (eski is None or M[R[n]]==eski): R[n]=(2 if max(P[n])/255>=.48 else 1) if m=="el" else M.index(m)
    return {n:M[v] for n,v in R.items()},P,"U" if uzak and golge else "Y"
D={}
def e(ad,*z): D[ad]=list(z)
for i,(a,b,c,d) in {3:(188,126,212,146),16:(188,128,212,146),17:(188,125,212,143),18:(188,125,212,143),19:(188,125,212,142),20:(188,130,208,146),33:(180,133,200,150),35:(188,126,212,142),36:(188,126,212,142),37:(188,127,212,144),38:(186,127,210,144)}.items(): e(f"run:{i}U",((a,b,c,d),"al","ten"))
e("run:7U",((118,105,142,134),"al",None),([(121,134),(133,134),(134,149),(121,149)],"ten",None))
e("run:12U",((100,95,150,139),"al","deri"))
e("run:13U",((110,115,150,139),"al","deri"))
e("run:24U",((100,95,155,137),"al","deri"))
e("run:50U",((195,150,230,185),"el","al"))
e("attack_1_rec:1Y",((296,324,311,361),"al","ten"))
e("attack_2:0Y",((240,355,262,370),"al","ten"),([(243,377),(250,372),(258,371),(262,373),(263,392),(256,396),(250,392),(243,384)],"ten","al"))
e("attack_2:4Y",([(236,360),(262,360),(262,378),(250,377),(243,381),(236,381)],"al","ten"))
e("attack_2_rec:1Y",([(205,348),(240,348),(240,364),(228,363),(218,369),(205,369)],"al","ten"))
e("attack_3:2U",((202,358,219,384),"ten","al"))
e("attack_3:3U",((202,358,220,384),"ten","al"))
e("attack_3_rec:0U",((202,358,220,384),"ten","al"))
e("plunge_rec:0U",((202,358,220,384),"ten","al"))
e("plunge_rec:1U",((203,383,218,390),"ten","al"))
e("plunge_rec:3Y",((250,390,285,420),"deri","al"))
e("heavy_windup:0U",([(246,350),(263,350),(262,370),(256,372),(248,376)],"al",None))
e("heavy:1U",((196,386,212,398),"deri","al"))
e("heavy_rec:1U",((190,386,212,404),"deri","al"))
e("run_start:1U",((170,130,195,154),"al",None))
e("dash:0U",([(160,158),(180,158),(178,172),(172,180),(169,176),(166,171),(160,172)],"al","deri"))
e("jump_rise:0U",([(190,126),(203,132),(208,139),(206,146),(203,151),(203,160),(207,171),(190,172)],"al",None))
e("jump_rise:1U",([(190,140),(198,143),(206,150),(206,158),(203,166),(202,172),(205,183),(212,187),(190,187)],"al",None))
e("jump_rise:2U",([(190,140),(207,150),(205,160),(202,168),(201,174),(206,183),(206,189),(190,189)],"al","deri"))
e("jump_fall:0Y",([(155,150),(155,160),(148,179),(137,180),(139,174),(148,160)],"al","deri"))
e("jump_land:0Y",([(153,213),(153,222),(147,232),(134,234),(121,229),(121,224),(131,228),(139,222),(151,214)],"al","deri"))
e("jump_land:4Y",((124,199,140,212),"deri","al"))
e("ledge_climb:2U",([(212,517),(222,520),(228,526),(228,533),(225,541),(224,549),(227,557),(231,562),(212,562)],"al",None))
e("ledge_climb:4U",([(276,468),(285,466),(293,464),(297,466),(297,472),(285,479),(276,473)],"ten","al"))
e("ledge_climb:10U",((318,270,352,326),"al",None))
e("wall_kick:5U",((250,168,267,201),"al",None),([(234,211),(256,211),(252,218),(247,222),(247,228),(252,233),(234,231)],"al","deri"))
e("jump_fall:1Y",([(156,150),(156,162),(150,172),(154,180),(154,186),(148,187),(142,182),(138,177),(139,172),(143,162),(149,152)],"al","deri"))
e("jump_fall:2Y",([(156,143),(156,156),(146,172),(149,185),(142,183),(137,174),(139,166),(144,155),(150,145)],"al","deri"))
e("jump_fall:3Y",([(157,131),(157,145),(146,163),(139,175),(137,172),(137,158),(139,152),(146,142),(151,133)],"al","deri"))
e("jump_land:1Y",([(156,214),(156,224),(146,240),(140,244),(134,243),(129,236),(129,231),(138,223),(140,219),(148,216)],"al","deri"))
e("jump_land:2Y",([(156,211),(156,224),(146,239),(141,242),(134,241),(129,234),(129,228),(138,221),(139,217),(148,214)],"al","deri"))
e("jump_land:3Y",((122,214,130,221),"deri","al"),([(157,191),(157,202),(146,217),(136,221),(130,217),(131,211),(140,206),(141,200),(149,194)],"al","deri"),((128,207,134,213),"al","deri"))
e("air_attack:0U",((190,300,207,340),"ten",None),((207,300,252,345),"al","deri"))
e("air_attack:0Y",((275,310,322,360),"al","deri"),((322,320,345,358),"ten","deri"))
e("air_attack:1U",((190,305,206,338),"ten",None),((206,300,252,350),"al","deri"))
e("air_attack:1Y",([(327,328),(342,336),(343,353),(337,355),(324,353),(326,345),(327,335)],"ten","al"),((275,310,323,360),"al","deri"),((323,320,345,358),"ten","deri"))
e("attack_2:2Y",([(247,396),(256,392),(258,398),(256,406),(250,406),(247,402)],"ten",None),([(255,385),(276,385),(277,396),(271,397),(268,391),(256,395)],"al","deri"),([(256,392),(268,390),(277,398),(276,405),(266,410),(256,408)],"ten","al"))
e("death:1Y",([(262,376),(287,376),(287,380),(278,386),(262,392)],"ten","al"),((286,374,306,386),"al","deri"))
e("death:3U",((430,420,455,450),"el",None))
e("plunge_land:0Y",((284,450,312,467),"al","deri"))
e("plunge_land:2Y",((284,450,312,467),"al","deri"))
e("plunge_land:3Y",((284,450,312,467),"al","deri"))
e("ledge_climb:3Y",([(250,462),(262,462),(262,479),(252,479)],"al","deri"))
e("jump_rise:1Y",([(146,148),(158,148),(158,156),(152,160),(147,163)],"al","deri"))
e("jump_rise:2Y",([(146,150),(158,150),(158,158),(152,163),(147,165)],"al","deri"))
e("death:9Y",((225,498,288,516),"al","deri"))
e("death:7Y",((303,468,314,482),"al","deri"))
e("run:40Y",((146,155,158,166),"deri","al"))
D.setdefault("jump_land:1U",[]).append(((190,190,200,202),"al","deri"))
for k in ("death:8Y","death:9Y","death:10Y"): D.setdefault(k,[]).append(((214,536,272,552),"al","deri"))
D["death:8Y"].append(((250,518,262,552),"al","deri")); D["jump_land:0Y"].append(((128,205,152,226),"al","deri")); e("air_attack:2U",((215,333,230,352),"al","deri"))
e("wall_kick:2Y",([(343,263),(351,263),(352,290),(338,290),(343,280)],"ten","al")); e("wall_kick:3Y",([(320,292),(328,292),(329,319),(315,319),(320,309)],"ten","al"))
for i in range(18): D.setdefault(f"idle:{i}Y",[]).append(((143,94,154,109),"al","deri"))      # yakanın altında, askının ucundaki zeytin noktalar
D["attack_2:0Y"]+=[([(250,362),(264,362),(270,374),(262,376),(254,372)],"al","deri")]
T={k:[rampa(Image.new("RGBA",(1,1),(v,v,v,255)),CIRAK[k]).getpixel((0,0))[:3] for v in range(256)] for k in ("al","deri")}; L_=lambda c: round(.299*c[0]+.587*c[1]+.114*c[2])
TAB=tablo({k:{tuple(map(int,c.split(","))):v for c,v in s.items()} for k,s in json.load(open(T_+"/demirci_boya_renk.json")).items()})
yazi=lambda n: ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf",n)
def halka(L):
    """kolluğun dirsek kenarındaki ve kıvrımındaki ince koyu çizgi deri sanılmıştı (zeytin rengi halka); kolluğa değen, bilekliğe bağlı olmayan ince deri kolluktur"""
    de={n for n,m in L.items() if m=="deri"}; ic={(x,y) for x,y in de if all((x+a,y+b) in de for a in range(-2,3) for b in range(-2,3))}; kaln={(x+a,y+b) for x,y in ic for a in range(-3,4) for b in range(-3,4)}; kal=de-kaln; R=dict(L)
    while kal:
        g=[kal.pop()]
        for x,y in g:
            for a in (-1,0,1):
                for b in (-1,0,1):
                    n=(x+a,y+b)
                    if n in kal: kal.remove(n); g.append(n)
        for x,y in g:                                           # kolluk iki pikselden yakınsa ve kalın deri üç pikselden uzaksa
            if any(L.get((x+a,y+b))=="al" for a in range(-2,3) for b in range(-2,3)): R[(x,y)]="al"
    return R
def kol(im,ad,i,uzak):
    if not im.getbbox(): return im
    Z=D.get(f"{ad}:{i}{'U' if uzak else 'Y'}",()); L,P,_=etiket(im,uzak,ad=="run",(),"bekleme" if ad=="idle" and uzak else Z); L=halka(L); im=im.copy(); p=im.load()
    for n,m in L.items():
        if m!="ten": p[n]=(T["deri"][min(255,round(L_(P[n])*1.35))] if m=="deri" else T["al"][L_(P[n])])+(p[n][3],)
    return im
def bas(im,ad,i):
    im=im.copy(); p=im.load()
    for n in bag(im,KESIK.get(f"{ad}:{i}")): p[n]=T["al"][L_(p[n][:3])]+(p[n][3],)
    return im
def yeni(ad,k,i):                                               # katman -> boyali resim (once yanlis katmanda kalan pikseller gercek sahibine gider)
    K={t:Image.open(f"{A}/{k}/{t}/{i:02d}.png").convert("RGBA") for t in SIRA if os.path.exists(f"{A}/{k}/{t}/{i:02d}.png")}; K,TASINAN[(ad,i)]=duzelt(ad,i,K)
    return {t:kol(K[t],ad,i,t=="uzak_kol") if t in ("kol","uzak_kol") else bas(K[t],ad,i) if t=="bas" else cirak_kat(AD[t],K[t]) if t in AD else K[t] for t in SIRA if t in K}
TASINAN={}
OYUN_AD={"uzak_kol":"arm_far","kin":"scabbard","cizme":"boots","pantolon":"trousers","bas":"head","yuz":"face","gomlek":"shirt","onluk":"apron","kilic":"sword","namlu":"blade","kusak":"sash","kor":"ember","kol":"arm"}
def bugun(ad,boy,ayak,n):                                        # oyundaki kareler, kaynağın tuvalinde
    O=[Image.new("RGBA",boy) for _ in range(n)]
    for t in SIRA:
        s=open(f"{OYUN}base/{OYUN_AD[t]}.tres",encoding="utf-8").read(); m=re.search(rf'clip_name = &"{ad}"\ntexture = ExtResource\("t_(\w+)"\)\ncolumns = (\d+)\ncell = Rect2i\(([^)]*)\)',s)
        if not m: continue
        r=Image.open(f"{OYUN}base/{OYUN_AD[t]}/{m.group(1)}.png").convert("RGBA"); c=int(m.group(2)); x,y,w,h=(int(v) for v in m.group(3).split(","))
        for i,o in enumerate(O): o.alpha_composite(r.crop((i%c*w,i//c*h,i%c*w+w,i//c*h+h)),(ayak[0]+x,ayak[1]+y))
    return O
def sayfa(ad,B,Y,cik):
    k=[im.getbbox() for im in B+Y]; k=(min(b[0] for b in k)-4,min(b[1] for b in k)-4,max(b[2] for b in k)+4,max(b[3] for b in k)+4); w,h=k[2]-k[0],k[3]-k[1]; s=max(1,min(len(B),2400//w)); b=24; ust=58; o=Image.new("RGB",(max(1100,s*w),ust+-(-len(B)//s)*(2*h+b+10)),(22,21,26)); d=ImageDraw.Draw(o)
    d.text((10,18),f"{ad}: {len(B)} kare. Üstte bugün oyunda olan, altta yeni boya. Çerçeve ve sayı: bugün yanlış boyanan piksel",font=yazi(20),fill=(255,214,150),anchor="lm"); d.text((10,42),"Çizim boyu 294 px; oyunda bunun yarısı görünür. Oyuna girmedi.",font=yazi(15),fill=(190,185,175),anchor="lm"); L=[]
    for i,(p,q) in enumerate(zip(B,Y)):
        x,y=i%s*w,ust+i//s*(2*h+b+10); a,c=p.load(),q.load(); n=sum(uz(a[u,v][:3],c[u,v][:3])>90 for v in range(k[1]+4,k[3]-4) for u in range(k[0]+4,k[2]-4) if c[u,v][3]); L.append(n)
        for z,im in enumerate((p,q)): r=Image.new("RGB",(w-2,h-2),(205,172,97)); g=im.crop(k); r.paste(g,(0,0),g); o.paste(r,(x,y+b+z*h))
        d.text((x+5,y+12),f"{i}   leke {n}",font=yazi(15),fill=(255,140,110) if n>=150 else (200,196,186),anchor="lm")
        if n>=150: d.rectangle((x,y+b,x+w-3,y+b+h-3),outline=(255,110,80),width=2)
    o.save(cik); return o.size,L
if __name__=="__main__":
    sec=[ad for ad,_ in KLIP] if arg[0]=="hepsi" else arg[0].split(","); H=A+"/demirci_boya2"
    for ad,k in KLIP:
        if ad not in sec: continue
        j=bilgi(k); n=max(j["dizi"])+1; Y=[]
        for i in range(n):
            if arg[1:]==["s"]: Y.append(Image.open(f"{H}/{ad}/birlikte/{i:02d}.png").convert("RGBA")); continue
            R=yeni(ad,k,i); top=Image.new("RGBA",next(iter(R.values())).size)
            for t,im in R.items(): os.makedirs(f"{H}/{ad}/{t}",exist_ok=True); im.save(f"{H}/{ad}/{t}/{i:02d}.png"); top.alpha_composite(im)
            os.makedirs(f"{H}/{ad}/birlikte",exist_ok=True); top.save(f"{H}/{ad}/birlikte/{i:02d}.png"); Y.append(top)
        B=bugun(ad,Y[0].size,j["ayak"],n)
        for i,(p,q) in enumerate(zip(B,Y)):
            if p.getchannel("A").tobytes()!=q.getchannel("A").tobytes(): print(f"  {ad}:{i} siluet oyundakiyle aynı değil")
        print(ad,*sayfa(ad,B,Y,f"{H}/sayfa_{ad}.png"),flush=True)
