# Savunma hareketini baştan modüler kurar: tek kalkan, tek kılıç kabzası, tek yüz, tek kor; her parça ayrı katman.
# kullanım: python block_layers.py <ek_temiz> <cikti>     (ek_temiz: video 6,8,58,60 -> convert_frames + clean_block + block paleti)
#   cikti/<katman>/NN.png, cikti/birlikte/NN.png, cikti/kalkan.json (kalkanın yeri: oyun başka kalkan takabilsin)
import sys,os,json,math
from collections import deque,Counter
from PIL import Image
import face
from back_item import shield
H_=os.path.dirname(os.path.abspath(__file__)); A_=os.path.join(H_,"..")
ORDER=["kilic","cizme","pantolon","bas","yuz","kaftan","el","kulah","kusak","kor","isik","kalkan","efekt"]   # arkadan öne; 00'da kalkan en arkada
BOY=52        # eldeki kalkanın yarı boyu (px). Sırttaki 44.
TR={(38,28,27),(52,37,33),(67,48,41)}
OUT=(32,21,21,255)
N8=[(i,j) for i in(-1,0,1) for j in(-1,0,1) if i or j]
sm=lambda c:c[0]+c[1]+c[2]
# kare: kaynak, eski kalkan elipsi (x,y,uzun,kisa,açı), yeni kalkan (x,y,kisa,açı), kabza ucu, yüz ifadesi, çizme çokgenleri
B1=[[(209,280),(223,280),(223,300),(236,300),(236,311),(253,311),(253,322),(248,333),(206,333),(209,300)]]
B8=[[(155,283),(154,295),(170,300),(170,308),(158,312),(145,320),(149,336),(120,336),(120,325),(140,300)],[(262,305),(285,305),(288,314),(302,318),(302,328),(257,328),(258,315)]]
R10=[(127,293),(140,297),(157,297),(157,305),(144,311),(144,320),(150,328),(149,337),(118,337),(119,325),(127,312)]
F10=[(221,299),(235,291),(243,282),(251,283),(262,300),(280,313),(302,321),(302,329),(255,329),(255,315),(240,306),(224,304)]
F12=[(225,300),(238,292),(250,283),(258,287),(266,300),(280,313),(302,321),(302,329),(255,329),(255,315),(240,307),(227,304)]
F13=[(230,301),(240,292),(254,284),(262,290),(268,302),(283,313),(302,321),(302,329),(255,329),(255,315),(242,307)]
K={
 "a": ("e1",None,(190,131,19,102),(276,180),"acik",B1),
 "b": ("01",None,(229,146,41,92),(279,180),"acik",B1),
 "02":("02",None,(266,153,45,90),(278,181),"acik",B1),
 "03":("03",None,(292,143,44,90),(282,181),"acik",[[(210,280),(222,280),(224,300),(243,300),(258,313),(258,324),(248,333),(207,333)]]),
 "04":("04",None,(307,135,40,90),(290,183),"acik",[[(213,281),(227,281),(230,300),(230,318),(248,325),(248,335),(208,335),(210,300)],[(262,292),(281,290),(281,310),(300,317),(300,327),(257,327),(260,300)]]),
 "05":("05",(321.5,132.5,54.5,31,86),(321,134,31,87),(295,189),"gayret",[[(207,285),(214,271),(222,280),(230,288),(228,299),(216,303),(217,313),(229,322),(229,333),(208,333),(190,312),(198,300)],[(262,300),(284,292),(281,312),(301,320),(301,328),(257,328),(262,310)]]),
 "06":("06",(322,140,55,28.5,86),(320,141,27,86),(292,195),"gayret",[[(187,273),(193,283),(198,295),(207,299),(190,306),(181,312),(183,333),(164,333),(157,312),(158,300),(172,288)],[(262,303),(285,299),(282,312),(303,320),(303,328),(257,328),(262,315)]]),
 "07":("07",(316,164.5,59,23,86),(315,165,22,86),(281,214),"gayret",[[(158,283),(158,295),(172,299),(172,307),(160,313),(148,320),(152,336),(121,336),(121,325),(140,300)],[(262,303),(285,308),(290,315),(305,319),(305,328),(256,328),(258,318)]]),
 "08":("08",(314.5,164.5,59,23,86),(313,165,22,86),(281,214),"gayret",B8),
 "09":("09",(314,164,59,23,86),(313,165,22,86),(281,214),"gayret",B8),
 "c": ("e2",(268,160,59,21,86),(266,160,21,86),(237,207),"aci",[[(140,294),(150,296),(160,300),(160,306),(148,311),(147,320),(152,326),(151,336),(120,336),(121,324),(133,310),(136,296)],[(252,298),(262,290),(273,285),(277,302),(279,313),(304,322),(304,329),(257,329),(258,313),(250,300)]]),
 "d": ("e3",(246,157,60,22,86),(246,157,21,86),(218,203),"aci",[[(133,295),(160,297),(158,307),(145,311),(147,322),(150,337),(117,337),(118,322),(127,312),(128,297)],[(232,300),(245,290),(258,282),(264,295),(278,311),(303,321),(303,329),(255,329),(256,315),(243,305),(234,304)]]),
 "10":("10",(239.5,155,60,23,86),(238,156,22,86),(212,204),"gayret",[R10,F10]),
 "11":("11",(239.5,155,60,23,86),(238,156,22,86),(212,204),"gayret",[R10,F10]),
 "12":("12",(236.5,155,60,23,86),(235,156,22,86),(209,203),"gayret",[R10,F12]),
 "13":("13",(236.5,155,60,23,86),(235,156,22,86),(209,203),"gayret",[R10,F13]),
 "14":("14",(236.5,155,60,23,86),(235,156,22,86),(209,203),"gayret",[R10,F13]),
 "15":("15",(275,156,60,23,86),(273,157,22,86),(247,205),"gayret",[[(146,291),(152,293),(158,300),(170,304),(166,310),(153,312),(146,320),(149,336),(118,336),(119,322),(135,312),(146,298)],[(258,299),(278,297),(281,313),(303,321),(303,329),(255,329)]]),
 "16":("16",(312,164,59,23,86),(310,165,22,86),(281,214),"gayret",[[(158,285),(160,296),(175,301),(172,309),(158,313),(147,322),(151,336),(119,336),(119,322),(140,300)],[(262,310),(284,304),(283,314),(302,319),(302,328),(255,328)]]),
 "17":("17",(313,164,59,23,86),(312,165,22,86),(281,214),"gayret",B8)}
# oynatma sırası ve süreleri (ms). 00 = bekleme
DIZI=[("00",400),("a",50),("b",45),("02",45),("03",45),("04",40),("05",40),("06",40),("07",60),("09",260),("c",50),("d",50),("10",220),("11",60),("12",70),("13",80),("14",90),("15",80),("16",80),("09",420),("06",45),("05",45),("04",45),("03",45),("02",45),("b",45),("a",50),("00",350)]
def pip(P,x,y):
    r=False; j=len(P)-1
    for i in range(len(P)):
        (a,b),(c,d)=P[i],P[j]
        if (b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a: r=not r
        j=i
    return r
c_=lambda c:c[:3] not in TR
def load(n): return Image.open(f"{EK}/0{n[1]}.png" if n[0]=="e" else f"{A_}/block_temiz/{n}.png").convert("RGBA")
def cells(W,H,f):
    for y in range(H):
        for x in range(W):
            if f(x,y): yield x,y
def ell(g,pad=0):
    cx,cy,a,b,t=g; t=math.radians(t); ca,sa=math.cos(t),math.sin(t); a+=pad; b+=pad
    return lambda x,y:(((x-cx)*ca+(y-cy)*sa)/a)**2+((-(x-cx)*sa+(y-cy)*ca)/b)**2<=1
def draw_shield(size,x,y,kisa,aci,boy=BOY):
    s=Image.new("RGBA",size); z=s.load(); t=math.radians(aci); ca,sa=math.cos(t),math.sin(t)
    for j in range(int(y-boy-3),int(y+boy+4)):
        for i in range(int(x-boy-3),int(x+boy+4)):
            dx,dy=i-x,j-y; v=(dx*ca+dy*sa)/boy; u=(dx*sa-dy*ca)/kisa
            c=shield(u,v,1.6/kisa if abs(u)>abs(v) else 1.6/boy)
            if c and 0<=i<size[0] and 0<=j<size[1]: z[i,j]=c
    return s
def grip(n,P):
    q=load(n); p=q.load(); return {(x,y):p[x,y] for y in range(170,230) for x in range(170,290) if pip(P,x+.5,y+.5) and p[x,y][3]}
def body(k):
    """Kalkansız, kabzasız, kayışsız, parlamasız gövde."""
    n,old,new,tip,_,_=K[k]; q=load(n); W,H=q.size; p=q.load(); no=(0,0,0,0)
    if old:
        e=ell(old,3.2)
        for c in cells(W,H,lambda x,y:p[x,y][3] and (e(x,y) or (x>=old[0]-6 and y<236))): p[c]=no
        for x,y in cells(W,H,lambda x,y:p[x,y][3] and x>old[0]-old[3]-18 and 100<y<198):          # yüzle kalkan arası gri leke
            c=p[x,y]
            if min(c[:3])>92 and max(c[:3])-min(c[:3])<40: p[x,y]=no
    if n in("e2","e3"):                                                     # göğüsteki patlama: 10. karenin temiz göğsü
        t=load("10"); z=t.load(); dx,dy=(37,7) if n=="e2" else (10,2); P=[(158,152),(172,139),(186,147),(196,148),(214,147),(216,170),(213,190),(190,192),(172,184),(160,168)]
        for x,y in cells(W,H,lambda x,y:pip(P,x-dx+.5,y-dy+.5)): p[x,y]=z[x-dx,y-dy]
        E=ell(old,3.2)
        for c in cells(W,H,lambda x,y:E(x,y)): p[c]=no
        S=[(x,y) for x,y in cells(W,H,lambda x,y:y>255 and p[x,y][3]) if 150<x<182 and min(p[x,y][:3])>62 and max(p[x,y][:3])-min(p[x,y][:3])<46 and c_(p[x,y])]   # diz parlaması
        for c in S: p[c]=(67,48,41,255)
        if n=="e2":
            for c in cells(W,H,lambda x,y:x<141 and 250<y<268): p[c]=no
        for c in [(x,y) for x,y in cells(W,H,lambda x,y:y>225 and p[x,y][3]) if min(p[x,y][:3])>66 and max(p[x,y][:3])-min(p[x,y][:3])<46 and x<132]: p[c]=(123,82,59,255)
    if k=="a":
        z=load("01").load(); L=[(150,88),(204,88),(204,101),(198,112),(196,119),(200,121),(200,186),(150,186)]
        for c in cells(W,H,lambda x,y:pip(L,x+.5,y+.5) or (x>=272 and y>149) or (x>=262 and y>183)): p[c]=no
        for y in range(186,301):
            d=round(2*max(0,290-y)/104)
            for x in range(W): p[x,y]=z[x+d,y] if x+d<W else no
        for x in range(W):
            for y in range(172,186):
                if x>248 and p[x,y][3] and (max(p[x,y][:3])-min(p[x,y][:3])<24 and sm(p[x,y])>150): p[x,y]=no
    if k=="b":
        A=[(176,108),(199,108),(196,116),(200,121),(200,183),(176,183)]; B=[(251,135),(256,131),(262,131),(267,126),(271,120),(285,120),(285,181),(252,181),(251,170)]
        for x,y in cells(W,H,lambda x,y:p[x,y][3] and (pip(A,x+.5,y+.5) or pip(B,x+.5,y+.5))): p[x,y]=no
        for x,y in cells(W,H,lambda x,y:p[x,y][3] and 232<x<252 and 97<y<104):
            if max(p[x,y][:3])-min(p[x,y][:3])<26 and sm(p[x,y])>100: p[x,y]=(64,45,40,255)
        for x,y in cells(W,H,lambda x,y:p[x,y][3] and 250<x<258 and 60<y<80):
            if max(p[x,y][:3])-min(p[x,y][:3])<30 and sm(p[x,y])>100: p[x,y]=no
        for x,y in cells(W,H,lambda x,y:p[x,y][3] and 240<x<251 and 130<y<137):
            if max(p[x,y][:3])-min(p[x,y][:3])<30 and sm(p[x,y])>100: p[x,y]=(81,54,43,255)
    ARM={"02":[(241,113),(247,117),(258,113),(271,109),(279,106),(285,112),(290,120),(291,128),(292,140),(290,150),(279,151),(262,155),(252,157)],
         "03":[(257,132),(289,129),(293,127),(305,130),(305,146),(295,149),(293,160),(287,165),(262,166),(250,168)],
         "04":[(266,132),(292,122),(290,119),(303,118),(307,124),(306,136),(301,139),(303,157),(283,160),(255,164)]}
    if k in ARM:
        lim={"02":lambda y:240 if y<113 else 252 if y<172 else 251 if y<184 else 250+(y-184)*.28,"03":lambda y:258 if y<133 else 256 if y<200 else 999,"04":lambda y:269 if y<133 else 266 if y<186 else 999}[k]
        for c in cells(W,H,lambda x,y:p[x,y][3] and 70<y<205 and (x>lim(y) or (k=="03" and x>254 and y<118)) and not pip(ARM[k],x+.5,y+.5)):
            if not(k in("02","04") and c[0]<272 and c[1]<(98 if k=="02" else 104)): p[c]=no
        if k=="02":
            for c in cells(W,H,lambda x,y:246<x<258 and 115<y<127 and p[x,y][0]-p[x,y][1]>50): p[c]=(104,67,48,255)
    if k in("07","09","08","17"):                                           # arkadaki eski kın ucu (başka hiçbir karede yok)
        for c in cells(W,H,lambda x,y:y>244 and y<276 and x<(171 if y>262 else 176) and x+ (y-244)*.28<176): p[c]=no
    if k=="16":                                                             # eski bıçaktan kalan çizgi
        for c in cells(W,H,lambda x,y:145<x<164 and 253<y<258.5+(163-x)*.786): p[c]=no
    g=GR(k); ox,oy=tip[0]-g[1][0],tip[1]-g[1][1]
    sp={(x+ox,y+oy) for x,y in g[0]}; was=[]
    for x,y in g[0]:                                                        # karedeki eski kabza
        for i in(-1,0,1):
            for j in(-1,0,1):
                a,b=x+ox+i,y+oy+j
                if p[a,b][3] and not(p[a,b][0]-p[a,b][1]>60): p[a,b]=no; was.append((a,b))
    if tip:
        for x,y in cells(W,H,lambda x,y:p[x,y][3] and tip[0]-28<x<tip[0]+4 and tip[1]-3<y<tip[1]+20):
            c=p[x,y]
            if max(c[:3])-min(c[:3])<24 and sm(c)>215: p[x,y]=no
    for x,y in was:                                                         # kabzanın yanında ceket kenarı delinmesin
        if (x,y) not in sp and not p[x,y][3] and any(p[x-t,y][3] for t in(1,2,3)) and x<tip[0]-18: p[x,y]=OUT
    for _ in(0,1):                                                          # gövdede gri olmaz: zeminden kalan kırıntılar
        for x,y in [c for c in cells(W,H,lambda x,y:p[x,y][3]) if min(p[c][:3])>70 and max(p[c][:3])-min(p[c][:3])<36]:
            v=[p[x+i,y+j] for i,j in N8 if p[x+i,y+j][3] and max(p[x+i,y+j][:3])-min(p[x+i,y+j][:3])>=20 and sm(p[x+i,y+j])<330]
            p[x,y]=min(v,key=sm) if len(v)>2 else no
    drop(q,60); return q
def comps(S):
    S=set(S); o=[]
    while S:
        b=[S.pop()]
        for x,y in b:
            for i,j in N8:
                n=(x+i,y+j)
                if n in S: S.remove(n); b.append(n)
        o.append(b)
    return o
def drop(q,n):
    p=q.load(); C=comps(cells(*q.size,lambda x,y:p[x,y][3])); m=max(C,key=len)
    for b in C:
        if b is not m and len(b)<n:
            for c in b: p[c]=(0,0,0,0)
def GR(k): return G10 if k in("10","11","12","13","14","15","d") else G01
def split(k):
    n,old,new,tip,ex,boots=K[k]; q=body(k); W,H=q.size
    pos=face.place(q); q,yuz=face.apply(q,ex,pos); fx,fy=pos[1:3]; p=q.load(); yp=yuz.load()
    if old:                                                                 # yüzün önünde ve kolun üstünde kalan ten kırıntısı
        for x,y in cells(W,H,lambda x,y:p[x,y][3] and x>=fx+4 and fy-1<=y<=fy+22):
            if (y<=fy+10 and x>=fx+9) or (y>fy+10 and sm(p[x,y])>400): p[x,y]=(0,0,0,0)
        for x,y in cells(W,H,lambda x,y:p[x,y][3] and x>=fx+20 and fy+10<=y<=fy+62):
            if p[x,y][0]>170 and p[x,y][1]>105 and p[x,y][2]>75: p[x,y]=(104,67,48,255)   # kalkanın arkasındaki eski el şeridi
    if k=="c":                                                              # parlamanın saça sıçrattığı renk
        for x,y in cells(W,H,lambda x,y:p[x,y][3] and fx-21<x<fx-8 and fy-5<y<fy+6 and not yp[x,y][3]):
            if sm(p[x,y])>130: p[x,y]=(36,28,34,255)
    op=lambda x,y:0<=x<W and 0<=y<H and p[x,y][3]>0
    g=[(x,y) for y in range(fy+12,fy+60) for x in range(fx-40,fx+30) if op(x,y) and p[x,y][0]>200 and 80<p[x,y][1]<160 and p[x,y][2]<70]
    kor=(sum(x for x,_ in g)/len(g),sum(y for _,y in g)/len(g)) if len(g)>12 else None
    lab={}; hid=set()
    for x,y in cells(W,H,lambda x,y:p[x,y][3]):
        c=p[x,y]; w=c[0]-c[2]; l=None
        if kor and math.hypot(x-kor[0],y-kor[1])<19 and not(y<fy+15 and x<fx+12 and c[2]>70) and (c[0]-c[1]>40 or c[0]>190 or math.hypot(x-kor[0],y-kor[1])<7): hid.add((x,y)); continue
        if any(pip(P,x+.5,y+.5) for P in boots) and c[:3] not in TR: l="cizme"
        elif y>fy+60 and c[:3] in TR: l="pantolon"
        elif (y>fy+50 or x<fx-62) and c[0]>66 and (c[0]-c[1]>38 and c[1]<.56*c[0] or c[0]-c[1]>55 and c[1]<118): l="kusak"
        elif c[0]>185 and c[1]>118 and w>50: l="bas" if abs(x-fx)<20 and y<fy+26 and x<fx+9 else "el"
        elif fy-22<y<fy+18 and fx-34<x<fx+10 and sm(c)<128 and w<24: l="bas"
        elif sm(c)>=140: l="?"
        if l: lab[x,y]=l
    for b in comps([c for c,l in lab.items() if l=="pantolon"]):
        if len(b)<60:
            for c in b: lab[c]="?" if sm(p[c])>=140 else "kaftan"
    for b in comps([c for c,l in lab.items() if l=="el"]):
        if len(b)<25:
            for c in b:
                t=c[0]>fx+6 and c[1]>fy+8; lab[c]="kaftan" if c[1]>fy+26 or t else "bas"
                if t: p[c]=(104,67,48,255)
    # külah: tepeden akan kahverengi
    s=min((c for c,l in lab.items() if l=="?"),key=lambda c:c[1]); d=deque([s]); lab[s]="kulah"
    while d:
        x,y=d.popleft()
        for i in(-2,-1,0,1,2):
            for j in(-2,-1,0,1,2):
                c=(x+i,y+j)
                if lab.get(c)=="?" and c[1]<fy+2-max(0,(c[0]-fx+6))*.45 and not(k=="b" and c[0]>249): lab[c]="kulah"; d.append(c)
    for c in lab:
        if lab[c]=="?": lab[c]="kaftan" if not(c[1]<fy+14 and fx-14<c[0]<fx+8 and c[1]>fy-10) else "bas"
    for x,y in [c for c,l in lab.items() if l=="kusak"]:
        for i in(-2,-1,0,1,2):
            for j in(-2,-1,0,1,2):
                c=(x+i,y+j)
                if op(*c) and c not in lab and c not in hid and abs(i)+abs(j)<4: lab[c]="kusak"
    d=deque(lab)
    while d:
        x,y=d.popleft()
        for c in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
            if op(*c) and c not in lab and c not in hid: lab[c]=lab[x,y]; d.append(c)
    for t,n_ in(("kulah",60),("kaftan",14),("bas",10),("cizme",30),("kusak",12)):          # ufak adacıklar komşu çoğunluğa
        for b in comps([c for c,l in lab.items() if l==t]):
            if len(b)<n_:
                e=Counter(lab[(x+i,y+j)] for x,y in b for i,j in N8 if (x+i,y+j) in lab and lab[(x+i,y+j)]!=t)
                if e:
                    for c in b: lab[c]=e.most_common(1)[0][0]
    L={t:Image.new("RGBA",(W,H)) for t in ORDER}; A={t:v.load() for t,v in L.items()}
    for c,t in lab.items(): A[t][c]=p[c]
    L["yuz"]=yuz; Kf=A["kaftan"]
    GLOW=lambda x,y:round(max(0,1-math.hypot(x-kor[0],(y-kor[1])*.8)/26)**1.6*5)/5*.34 if kor else 0
    for (x,y),t in lab.items():                                             # dönüştürücünün kumaşa bastığı kor ışığı sökülür, aşağıda ayrı katmana konur
        m=GLOW(x,y)
        if m>0 and t in("kaftan","bas") and sm(p[x,y])>150: A[t][x,y]=tuple(int(max(0,min(255,(p[x,y][i]-m*(255,138,52)[i])/(1-m)))) for i in range(3))+(255,); A["isik"][x,y]=(255,138,52,round(m*255))
    # gizli yerler: kor ve kuşağın altına iki yandan kumaş
    cloth=lambda c:c[3] and sm(c)>165 and 18<c[0]-c[2]<84 and c[0]-c[1]<46
    ku={c for c,t in lab.items() if t=="kusak"}; H2=hid|ku; new_={}
    pal=[c for c,m in Counter(Kf[c][:3] for c,t in lab.items() if t=="kaftan" and cloth(Kf[c])).items() if m>20]
    def ray(x,y,i,j):
        for t in range(1,60):
            c=(x+i*t,y+j*t)
            if c in H2: continue
            if not(0<=c[0]<W and 0<=c[1]<H) or lab.get(c)!="kaftan": return None
            if cloth(Kf[c]): return t,Kf[c]
            if t>14 and c not in H2: return None
    for x,y in H2:
        best=None
        for u,w in(((-1,0),(1,0)),((0,-1),(0,1)),((-1,-1),(1,1)),((-1,1),(1,-1))):
            a=ray(x,y,*u); b=ray(x,y,*w)
            if a and b: z=(a[0]+b[0],[(a[1][i]*b[0]+b[1][i]*a[0])/(a[0]+b[0]) for i in range(3)])
            elif (a or b) and (x,y) in hid: t,c=a or b; z=(t*2+40,c)
            else: continue
            if best is None or z[0]<best[0]: best=z
        if best: new_[x,y]=min(pal,key=lambda c:sum((c[i]-best[1][i])**2 for i in range(3)))+(255,)
        elif (x,y) in hid: new_[x,y]=(64,45,40,255)
    for c,v in new_.items(): Kf[c]=v
    kx=lambda x,y:0<=x<W and 0<=y<H and Kf[x,y][3]>0 and (x,y) not in ku
    for x,y in ku:                                                          # bel: kuşağın altında kumaş kesilmesin
        if Kf[x,y][3]: continue
        u=next((t for t in range(1,30) if kx(x,y-t)),0); w=next((t for t in range(1,30) if kx(x,y+t)),0)
        if u and w: Kf[x,y]=Kf[x,y-u] if u<=w else Kf[x,y+w]
    Pn=A["pantolon"]; any4=lambda x,y,D:[next((t for t in range(1,44) if 0<=x+i*t<W and 0<=y+j*t<H and (Kf[x+i*t,y+j*t][3] or Pn[x+i*t,y+j*t][3])),0) for i,j in D]
    for x,y in sorted(ku):                                                  # kuşak ucu pantolonun ya da kumaşın üstündeyse
        if Kf[x,y][3] or Pn[x,y][3]: continue
        D=((-1,0),(1,0),(0,-1),(0,1)); v=any4(x,y,D)
        if sum(t>0 for t in v)<4: continue
        t,(i,j)=min(zip(v,D)); c=(x+i*t,y+j*t)
        if Pn[c][3]: Pn[x,y]=(52,37,33,255)
        else: Kf[x,y]=Kf[c]
    for _ in(0,1):                                                          # dolgunun çizgileri yumuşasın
        n_={}
        for x,y in ku:
            if Kf[x,y][3]:
                v=sorted((Kf[x+i,y+j] for i in(-2,-1,0,1,2) for j in(-2,-1,0,1,2) if Kf[x+i,y+j][3]),key=sm); n_[x,y]=v[len(v)//2]
        for c,v in n_.items(): Kf[c]=v
    for c,t in lab.items():                                                 # kumaşta kalan kırmızı kuşak kırıntısı
        v=Kf[c]
        if c[1]>fy+60 and v[3] and v[0]>66 and (v[0]-v[1]>38 and v[1]<.56*v[0] or v[0]-v[1]>55 and v[1]<118): Kf[c]=(81,54,43,255)
    for b in comps(cells(W,H,lambda x,y:Kf[x,y][3] and x<fx-40)):          # havada uçan kuşağın altına dolgu konmaz; kopuk parça kuşağındır
        if len(b)<150 and min(x for x,_ in b)<fx-62 and max(x for x,_ in b)<fx-42 and max(y for _,y in b)<fy+110:
            for c in b:
                if c in lab and lab[c]=="kaftan": A["kusak"][c]=p[c]
                Kf[c]=(0,0,0,0)
    # göğüs ve çene altındaki küçük delik ve çentikler
    full=lambda x,y:0<=x<W and 0<=y<H and any(A[t][x,y][3] for t in("kaftan","bas","yuz","kusak","kulah"))
    for _ in(0,1):
        add=[]
        for y in range(fy+13,fy+60):
            for x in range(fx-30,fx+34):
                if full(x,y): continue
                n_=10 if x>fx+6 and y>fy+18 else 6; h=any(full(x-t,y) for t in range(1,n_)) and any(full(x+t,y) for t in range(1,n_)); v=any(full(x,y-t) for t in range(1,5)) and any(full(x,y+t) for t in range(1,5))
                if h or (v and y>fy+16): add.append((x,y))
        for c in add: Kf[c]=(64,45,40,255)
    for b in comps([c for c in cells(W,H,lambda x,y:fy<y<fy+115) if not op(*c) and not full(*c)]):
        if len(b)<9:
            for c in b: Kf[c]=OUT
    # külahın altı: saç
    yb=fy-5; mx=fx-13
    for (x,y),t in lab.items():
        u=(x-mx)/20; w=(y-yb)/24
        if t=="kulah" and y<=yb+8 and u*u+w*w<=1: A["bas"][x,y]=((20,15,20) if u*u+w*w>.86 else (36,28,34))+(255,)
    # kor ve ışığı: beklemedeki korun aynısı
    if kor:
        ki=Image.open(f"{A_}/idle_katman/kor/00.png").convert("RGBA"); b=ki.getbbox(); ki=ki.crop(b); x0,y0=round(kor[0]-ki.width/2),round(kor[1]-ki.height/2); L["kor"].paste(ki,(x0,y0)); cx,cy=x0+ki.width/2,y0+ki.height/2
        for x,y in hid:
            m=GLOW(x,y)
            if m>0: A["isik"][x,y]=(255,138,52,round(m*255))
    g=GR(k); ox,oy=tip[0]-g[1][0],tip[1]-g[1][1]
    for (x,y),c in g[0].items(): A["kilic"][x+ox,y+oy]=c
    # kalkanı tutan yumruk: kalkanın arkasında, kalkansız görünüşte kol boş kalmasın
    if old:
        arm=[c for c,t in lab.items() if t=="kaftan" and fy+14<c[1]<fy+62 and c[0]>fx-10]; ex_={}
        for x,y in arm: ex_[y]=max(ex_.get(y,0),x)
        ys=[y for y in ex_ if ex_[y]>=max(ex_.values())-6]; y0,y1=min(ys),max(ys); xr=max(ex_.values())
        for y in range(y0,y1+1):                                            # kolun kesik ucu: manşet
            r=ex_.get(y,0)
            if not r: continue
            c=next((p[r-t,y] for t in range(0,16) if op(r-t,y) and cloth(p[r-t,y])),(104,67,48,255)); e=xr+2
            for x in range(r-1,e+1): Kf[x,y]=OUT if y in(y0,y1) or x==e else c
            if y0<y<y1: Kf[e-4,y]=(59,28,18,255)
        for c in [c for c,t in lab.items() if t=="el"]: A["el"][c]=(0,0,0,0); Kf[c]=(104,67,48,255) if y0<c[1]<y1 else OUT
        for y in range(y0+1,y1):
            for x in range(fx+6,xr):
                if not any(A[t][x,y][3] for t in("kaftan","bas","yuz")) and any(Kf[x-t,y][3] for t in range(1,12)): Kf[x,y]=(104,67,48,255)
        ym=(y0+y1)//2-6
        for (x,y),c in FIST.items(): A["el"][x-FB[0]+xr-1,y-FB[1]+ym-7]=c
    L["kalkan"]=draw_shield((W,H),*new,boy=44 if k=="a" else 48 if k=="b" else BOY)
    return L,{"x":new[0],"y":new[1],"boy":44 if k=="a" else 48 if k=="b" else BOY,"en":new[2],"aci":new[3]},pos
def idle():
    L={t:Image.new("RGBA",(455,368)) for t in ORDER}
    for t in ORDER:
        f=f"{A_}/idle_katman/{t}/00.png"
        if os.path.exists(f): L[t]=Image.open(f).convert("RGBA")
    L["bas"],L["yuz"]=face.apply(L["bas"],"acik",(0,231,84,0))               # idle_katman eski yüzle ayrılmıştı
    return L
def spark(size,x,y,i):
    """Darbe kıvılcımı taslağı, kalkanın ön yüzünde. i: 0 parlama, 1 saçılma, 2 sönme"""
    q=Image.new("RGBA",size); p=q.load(); C=[(255,244,206,255),(255,196,92,255),(240,112,36,255)]
    def dot(a,b,c,r=0):
        for m in range(-r,r+1):
            for n in range(-r,r+1):
                if abs(m)+abs(n)<=r and 0<=a+m<size[0] and 0<=b+n<size[1]: p[a+m,b+n]=c
    A=[-72,-48,-22,4,30,55,78]; R=[(5,24),(14,38),(28,46)][i]
    for j,a in enumerate(A):
        t=math.radians(a); l=(1,.72,.9,1.1,.8,1,.7)[j]; r0,r1=R[0],R[1]*l
        if i==2: r0=r1-7
        for s in range(int(r0*2),int(r1*2)):
            s/=2; f=(s-r0)/max(1,r1-r0); dot(round(x+s*math.cos(t)),round(y+s*math.sin(t)+(i*s*s*.0035)),C[0 if f<.35 and i<2 else 1 if f<.7 else 2],1 if f<.5 and i<2 else 0)
    if i==0:
        for b in range(-13,14):
            for a in range(-8,9):
                e=(a/8)**2+(b/13)**2
                if e<=1: p[int(x)+a,int(y)+b]=C[0 if e<.35 else 1 if e<.75 else 2]
    return q
if __name__=="__main__":
    EK,out=sys.argv[1:3]
    G01=grip("01",[(251,180),(258,182),(262,185),(270,180),(281,179),(281,190),(268,192),(259,196),(258,200),(254,200),(251,188)]),(279,180)
    G10=grip("10",[(184,207),(191,208),(193,211),(204,203),(214,203),(214,216),(205,218),(194,221),(191,222),(188,218),(185,212)]),(212,204)
    z=load("e1").load(); fp=[(268,134),(271,128),(277,126),(284,127),(288,134),(287,143),(283,150),(270,150),(267,142)]
    FIST={(x,y):z[x,y] for y in range(122,154) for x in range(262,292) if pip(fp,x+.5,y+.5) and (z[x,y][0]>180 or sm(z[x,y])<110)}; FB=(min(x for x,_ in FIST),min(y for _,y in FIST))
    F={}; J={}
    L=idle(); F["00"]=L
    for k in K:
        L,J[k],pos=split(k); F[k]=L; print(k,"yüz",pos[1:3],{t:sum(a>0 for a in L[t].getchannel("A").get_flattened_data()) for t in("kulah","bas","kaftan","el","kusak","pantolon","cizme","kor","kilic")})
    for t in ORDER+["birlikte"]: os.makedirs(f"{out}/{t}",exist_ok=True)
    info=[]; hit=[i for i,(k,_) in enumerate(DIZI) if k=="c"][0]
    for i,(k,ms) in enumerate(DIZI):
        L=dict(F[k]); s=J.get(k)
        if 0<=i-hit<3: L["efekt"]=spark(L["kalkan"].size,s["x"]+s["en"]*.35,s["y"],i-hit)
        on=ORDER if k!="00" else ["kalkan"]+[t for t in ORDER if t!="kalkan"]
        if k=="a": on=["kalkan"]+[t for t in ORDER if t!="kalkan"]
        o=Image.new("RGBA",L["kaftan"].size)
        for t in on: L[t].save(f"{out}/{t}/{i:02d}.png"); o.alpha_composite(L[t])
        o.save(f"{out}/birlikte/{i:02d}.png"); info.append({"kare":i,"poz":k,"ms":ms,"kalkan_onde":on[0]!="kalkan","kalkan":s})
    json.dump({"sira":ORDER,"kareler":info},open(out+"/kalkan.json","w"),indent=1); print(len(DIZI),"kare",",".join(str(m) for _,m in DIZI))
