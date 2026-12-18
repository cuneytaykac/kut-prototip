# Hazır kareleri modüler katmanlara ayırır (şimdilik bekleme hareketi).
# kullanım: python split_layers.py <x_kalkan klasoru> <cikti>   ->  cikti/<katman>/NN.png
# Her görünen piksel tek katmana gider; kor ve kuşağın altı kaftan rengiyle doldurulur; korun ışığı ayrı katmandır.
import sys,glob,os,math
from collections import deque,Counter
from PIL import Image
ORDER=["kalkan","kilic","cizme","pantolon","bas","kaftan","el","kulah","kusak","kor","isik"]   # arkadan öne
def split(body,shield):
    W,H=body.size; p=body.load(); s=shield.load(); bb=body.getbbox(); top=bb[1]
    op=lambda x,y:0<=x<W and 0<=y<H and p[x,y][3]>0
    g=[(x,y) for y in range(top+50,top+150) for x in range(W) if op(x,y) and p[x,y][0]>225 and 80<p[x,y][1]<190 and p[x,y][2]<60]
    cx=sum(x for x,_ in g)/len(g); cy=sum(y for _,y in g)/len(g)
    lab={}; sm=lambda c:c[0]+c[1]+c[2]
    for y in range(H):
        for x in range(W):
            if not op(x,y): continue
            c=p[x,y]; r=math.hypot(x-cx,y-cy); l=None; warm=c[0]-c[2]
            if s[x,y][3]: lab[x,y]="kalkan"; continue
            if r<13 and (c[0]>215 or (sm(c)>380 and warm<75) or r<7.5): l="kor"
            elif x>252 and top+135<y<top+170: l="kilic"
            elif y>top+110 and c[0]>66 and c[0]-c[1]>38 and c[1]-c[2]<22 and c[1]<.56*c[0]: l="kusak"
            elif c[0]>185 and c[1]>120 and warm>55: l="bas" if y<top+72 else "el" if y>top+110 else "?"
            elif y>=top+267 or (y>=top+240 and 208<=x<=225 and sm(c)>110): l="cizme"
            elif top+150<y<top+245 and x>200 and max(c[:3])-min(c[:3])<21 and 88<sm(c)<190: l="pantolon"
            elif top+25<y<top+68 and sm(c)<118 and warm<24 and sum(op(x+i,y+j) and sm(p[x+i,y+j])<135 for i in(-1,0,1) for j in(-1,0,1))>=8: l="bas"
            elif sm(c)>=150: l="?"
            if l: lab[x,y]=l
    face={}                                         # sütun başına en üst yüz/saç pikseli
    for (x,y),k in lab.items():
        if k=="bas": face[x]=min(face.get(x,999),y)
    # kahverengi alan: külah mı kaftan mı -> tepeden bağlı olan külah
    d=deque([min((q for q in lab if lab[q]=="?"),key=lambda q:q[1])]); lab[d[0]]="kulah"
    while d:
        x,y=d.popleft()
        for i in range(-2,3):
            for j in range(-2,3):
                n=(x+i,y+j)
                if lab.get(n)=="?" and n[1]<top+60: lab[n]="kulah"; d.append(n)
    for q in lab:
        if lab[q]=="?": lab[q]="kaftan"
    red=[q for q in lab if lab[q]=="kusak"]         # kuşağın kendi dış çizgisi
    for x,y in red:
        for i in(-2,-1,0,1,2):
            for j in(-2,-1,0,1,2):
                n=(x+i,y+j)
                if op(*n) and n not in lab and abs(i)+abs(j)<4: lab[n]="kusak"
    # koyu çizgiler en yakın parçaya
    d=deque(q for q in lab if lab[q]!="kalkan")
    while d:
        x,y=d.popleft()
        for n in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
            if op(*n) and n not in lab: lab[n]=lab[x,y]; d.append(n)
    # ufak adacıklar komşu çoğunluğa
    seen=set()
    for q in list(lab):
        if q in seen or lab[q] in("kalkan","kor"): continue
        b=[q]; seen.add(q); k=0; ed=Counter()
        while k<len(b):
            x,y=b[k]; k+=1
            for i in(-1,0,1):
                for j in(-1,0,1):
                    n=(x+i,y+j)
                    if n not in lab: continue
                    if lab[n]==lab[q]:
                        if n not in seen: seen.add(n); b.append(n)
                    elif lab[n]!="kalkan": ed[lab[n]]+=1
        if len(b)<(14 if lab[q] not in("kulah","kaftan","pantolon") else 90) and ed:
            t=ed.most_common(1)[0][0]
            for n in b: lab[n]=t
    def parts(k):
        left={q for q in lab if lab[q]==k}; o=[]
        while left:
            b=[left.pop()]
            for x,y in b:
                for i in(-1,0,1):
                    for j in(-1,0,1):
                        n=(x+i,y+j)
                        if n in left: left.remove(n); b.append(n)
            o.append(b)
        return sorted(o,key=len,reverse=True)
    chin=max(y for (x,y),k in lab.items() if k=="bas" and p[x,y][0]>185)
    for b in parts("kulah")[1:]:
        t="kaftan" if sum(y for _,y in b)/len(b)>chin-3 else "bas"
        for n in b: lab[n]=t
    for (x,y),k in list(lab.items()):
        if k=="kulah" and y>face.get(x,999): lab[x,y]="kaftan" if y>chin-3 else "bas"
    for b in parts("kilic")[1:]:
        for n in b: lab[n]="kaftan"
    L={k:Image.new("RGBA",(W,H)) for k in ORDER}; A={k:v.load() for k,v in L.items()}
    for q,k in lab.items(): A[k][q]=p[q]
    # ışık: dönüştürücünün kora verdiği sıcak ton sökülür, ayrı katmana konur
    for y in range(int(cy-34),int(cy+35)):
        for x in range(int(cx-27),int(cx+28)):
            dd=math.hypot(x-cx,(y-cy)*.8)/26
            if dd>=1 or (x,y) not in lab or lab[x,y] in("kor","kalkan") or sm(p[x,y])<=150: continue
            m=round((1-dd)**1.6*5)/5*.34
            if m<=0: continue
            c=p[x,y]; A[lab[x,y]][x,y]=tuple(int(max(0,min(255,(c[i]-m*(255,138,52)[i])/(1-m)))) for i in range(3))+(255,); A["isik"][x,y]=(255,138,52,round(m*255))
    # korun çevresindeki soluk leke atılır
    for (x,y),k in list(lab.items()):
        c=p[x,y]
        if k=="kor" and c[0]-c[2]<75 and sm(c)>330 and math.hypot(x-cx,y-cy)>5.5: A["kor"][x,y]=(0,0,0,0)
    # kor ve kuşağın altı: kaftan iki yandaki kumaştan devam eder
    K=A["kaftan"]; lo=135; cloth=lambda c:c[3] and lo<sm(c)<400 and 18<c[0]-c[2]<78 and c[0]-c[1]<44
    edge={}
    for q,k in lab.items():
        if k=="kaftan": edge[q[1]]=max(edge.get(q[1],0),q[0])
    md=lambda v:sorted(v)[len(v)//2]
    e0=md([edge[y] for y in edge if 15<cy-y<24] or [cx-6]); e1=md([edge[y] for y in edge if 14<y-cy<30])
    lim=lambda y:e0+(e1-e0)*max(0,min(1,(y-cy+19)/22))
    lit={q for q,k in lab.items() if k=="kaftan" and math.hypot(q[0]-cx,q[1]-cy)<24 and sm(p[q])>150 and p[q][0]-p[q][1]>44}
    hid={q for q,k in lab.items() if k=="kusak" or (k=="kor" and q[0]<=lim(q[1]))}|lit
    for y in range(int(cy-19),int(cy+20)):            # göğüs çentiği
        for x in range(int(cx-12),int(lim(y))+1):
            if not K[x,y][3] and lab.get((x,y)) in(None,"kor"): hid.add((x,y))
    pal=Counter(K[q][:3] for q,k in lab.items() if k=="kaftan" and cloth(K[q])); pal=[c for c,n in pal.items() if n>25]
    def ray(x,y,i,j,n):
        for t in range(1,n):
            a,b=x+i*t,y+j*t
            if not(0<=a<W and 0<=b<H): return None
            if (a,b) in hid: continue
            if not K[a,b][3] and (a,b) not in lab: return None
            if cloth(K[a,b]): return t,K[a,b]
        return None
    new={}
    for x,y in hid:
        best=None
        lo=235 if y<cy+24 else 135
        for u,w in(((-1,0),(1,0)),((0,-1),(0,1))):
            a=ray(x,y,*u,34); b=ray(x,y,*w,34)
            if a and b: z=(a[0]+b[0],[(a[1][i]*b[0]+b[1][i]*a[0])/(a[0]+b[0]) for i in range(3)])
            elif a or b: t,c=a or b; z=(t*2+30,c)
            else: continue
            if best is None or z[0]<best[0]: best=z
        if best: new[x,y]=min(pal,key=lambda c:sum((c[i]-best[1][i])**2 for i in range(3)))+(255,)
    for q,c in new.items(): K[q]=c
    GL=(255,128,44)                                   # korla kızaran kumaş: altı temiz kumaş, üstü yarı saydam ışık
    for q in lit:
        if q not in new: continue
        b=K[q]; v=[GL[i]-b[i] for i in range(3)]; m=sum((p[q][i]-b[i])*v[i] for i in range(3))/max(1,sum(a*a for a in v)); m=round(max(0,min(.8,m))*8)/8
        A["isik"][q]=GL+(round(m*255),) if m else (0,0,0,0)
    for x,y in new:                                   # dış kenar çizgisi
        if all(not K[x+i,y][3] and lab.get((x+i,y)) in(None,"kor","kilic") for i in(1,2)): K[x,y]=(32,21,21,255)
    # külahın altı: saçlı baş
    f=[q for q,k in lab.items() if k=="bas" and p[q][0]>185]; yb=sum(b for _,b in f)/len(f)-4; mx=max(a for a,_ in f)-23; rx=21
    for (x,y),k in lab.items():
        if k!="kulah": continue
        u=(x-mx)/rx; w=(y-yb)/27; e=u*u+w*w
        if y<=yb+8 and e<=1 and not A["bas"][x,y][3]: A["bas"][x,y]=((20,15,20) if e>.86 else (58,46,52) if abs(math.hypot(u+.1,w+.05)-.66)<.05 and -.5<u<.45 else (36,28,34))+(255,)
    return L,(cx,cy)
def hilt():
    """Onaylı büyük kılıcın kabzası: zıplamanın ilk karesinden (aynı duruş)."""
    q=Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","jump_temiz","00.png")).convert("RGBA"); W,H=q.size; p=q.load(); top=q.getbbox()[1]
    left={(x,y) for y in range(top+128,top+175) for x in range(W) if p[x,y][3]}; E=max(x for x,y in left if y>top+166)
    left={n for n in left if n[0]>E-1}; best=[]
    while left:
        b=[left.pop()]
        for x,y in b:
            for i in(-1,0,1):
                for j in(-1,0,1):
                    n=(x+i,y+j)
                    if n in left: left.remove(n); b.append(n)
        best=max(best,b,key=len)
    x0=min(x for x,_ in best); y0=min(y for _,y in best); o=Image.new("RGBA",(max(x for x,_ in best)-x0+1,max(y for _,y in best)-y0+1)); z=o.load()
    for x,y in best: z[x-x0,y-y0]=p[x,y]
    return o
if __name__=="__main__":
    HL=hilt(); HL.save("".join((sys.argv[2],"_kabza.png"))); print("kabza",HL.size)
    src,out=sys.argv[1:3]
    for k in ORDER: os.makedirs(f"{out}/{k}",exist_ok=True)
    tot=bad=0
    for f in sorted(glob.glob(src+"/kalkanli/*.png")):
        n=os.path.basename(f); b=Image.open(f).convert("RGBA"); L,c=split(b,Image.open(f"{src}/kalkan/{n}").convert("RGBA")); o=Image.new("RGBA",b.size)
        k0=L["kilic"].getbbox(); L["kilic"]=Image.new("RGBA",b.size); L["kilic"].paste(HL,(k0[0]-2,k0[1]-1))
        for k in ORDER: L[k].save(f"{out}/{k}/{n}"); o.alpha_composite(L[k])
        e=sum(a[3]!=z[3] or max(abs(a[i]-z[i]) for i in range(3))>6 for a,z in zip(b.getdata(),o.getdata()) if a[3] or z[3]); t=sum(a[3]>0 for a in b.getdata()); tot+=t; bad+=e
        print(n,"fark",e,"/",t,{k:sum(a>0 for a in L[k].getchannel("A").getdata()) for k in ORDER})
    print("TOPLAM fark",bad,"/",tot)
