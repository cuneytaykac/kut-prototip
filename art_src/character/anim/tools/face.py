# Çırağın tek ve sabit yüzü (onaylı resimden, 24x25 px). Bütün hareketler bunu kullanır; yalnız ifade değişir.
# kullanım: python face.py <kare_klasoru> <cikti_klasoru> [kare:ifade[:açı],...]  (* hepsi)   ifadeler: acik, kapali, gayret, aci
# 4. değer (isteğe bağlı): yüzün arkasındaki boşluğu doldurulacak kareler, örn. 9,10,11,12 (yalnız saldırı)
import sys,glob,os,math
from PIL import Image
C={"h":(37,28,26),"j":(60,39,35),"l":(248,171,124),"m":(212,132,91),"b":(250,141,78),"d":(151,97,70),"n":(148,89,63),"r":(201,79,60),"e":(14,13,16),"o":(27,20,20),"w":(240,226,206),"k":(112,44,40)}
# pikseller doğrudan onaylı yüzden (player_hd/hedef_294.png); yalnız kenardaki soluk lekeler temizlendi
BASE="""
...............hhhhhhhee
............hhhhhhhhhjee
..........hhjjhhhllhhjee
.........hhjjjjhhlllhjhe
.......hhjjjjjjhjjhhhjhe
.....hhhjjjjjjhhlllbhjh.
..hhhhhhjjjjjhhhllllho..
.ohhhhhhhjjhjhhmeeeelo..
ohhhjmmmhhjhhhmmeeeelo..
ohlldmmhhhhhhhddmleello.
olbbrllhlhhhhdddmlllllo.
.obbrmlmmdhhddrbblbbllo.
.ommnmdddddddddmbbbbbllo
..oddddddddddddmbbbbbblo
...oddddddddmmllllbbbbo.
...ohhdddddmllllllllllo.
...hdhhdddmlllllllllllo.
...odddddmllllllllllllo.
...oddddddllllllllllllo.
...ohdddmllllllllllllo..
...onnnndlllllllllllo...
...onnnnmlllllllllllo...
....onnnmlllllllllloo...
....onnnmblllllllloo....
....onnnmblloooooo......
""".split()
def var(ed):
    g=[list(r) for r in BASE]
    for y,x,t in ed:
        for i,c in enumerate(t):
            if c!=" ": g[y][x+i]=c
    return ["".join(r) for r in g]
FACE={"acik":BASE,
 "kapali":var([(7,15,"mlllll"),(8,14,"mmlllll"),(9,14,"dmeeeel"),(10,14,"ddmmmml")]),
 "gayret":var([(6,15,"heeell"),(7,15,"mmheee"),(16,17,"lloooo"),(17,17,"lowwwo"),(18,17,"lloooo")]),
 "aci":var([(5,15,"heelll"),(6,15,"llheel"),(7,15,"melllll"),(8,14,"mmleell"),(9,14,"ddmlleel"),(10,14,"ddmeeell"),(15,16,"looooo"),(16,16,"owwwwo"),(17,16,"okkkko"),(18,16,"lokkoo"),(19,16,"lloool")])}
def face_img(k):
    r=FACE[k]; q=Image.new("RGBA",(24,len(r))); p=q.load()
    for y,s in enumerate(r):
        for x,c in enumerate(s):
            if c!=".": p[x,y]=C[c]+(255,)
    return q
sm=lambda c:c[0]+c[1]+c[2]
skin=lambda c:c[3] and c[0]>178 and c[1]>112 and c[0]-c[2]>45 and c[1]-c[2]>8 and c[0]-c[1]<95
def rot(k,ang):
    """Yüzün harf haritası, istenen açıda (baş geriye +, öne -). {(u,v):harf}, u,v merkeze göre."""
    K=sorted(C); r=FACE[k]; m=Image.new("L",(24,len(r)))
    for y,t in enumerate(r):
        for x,c in enumerate(t):
            if c!=".": m.putpixel((x,y),K.index(c)+1)
    if not ang: return {(x-12,y-12):K[m.getpixel((x,y))-1] for y in range(m.height) for x in range(24) if m.getpixel((x,y))}
    b=Image.new("L",(44,44)); b.paste(m,(10,10)); b=b.resize((352,352),0).rotate(ang,Image.NEAREST,center=(176,176)); o={}; z=b.load()
    for y in range(44):
        for x in range(44):
            n={}
            for a in range(1,8,2):
                for e in range(1,8,2):
                    t=z[x*8+a,y*8+e]; n[t]=n.get(t,0)+(1.6 if t and K[t-1] in "eo" else 1)
            t=max(n,key=n.get)
            if t: o[x-22,y-22]=K[t-1]
    return o
def place(q,angs=(0,),near=None):
    """Sabit yüzün karedeki yeri ve açısı: ten alanı en çok örtüşen."""
    p=q.load(); W,H=q.size; bb=q.getbbox(); S={(x,y) for y in range(bb[1],min(H,bb[1]+110)) for x in range(bb[0],bb[2]) if skin(p[x,y])}
    best=None
    for ang in angs:
        m=rot("acik",ang); F=[c for c,t in m.items() if t in "lmbrwdn"]; Hh=[c for c,t in m.items() if t in "hje"]
        for cy in range(bb[1]+12,min(H-4,bb[1]+95)):
            for cx in range(bb[0]+8,bb[2]-4):
                if near and abs(cx-near[0])+abs(cy-near[1])>26: continue
                if (cx,cy) not in S and (cx+3,cy+2) not in S: continue
                n=sum((x+cx,y+cy) in S for x,y in F)
                if n<90: continue
                k=n-.5*sum((x+cx,y+cy) in S for x,y in Hh)+.35*sum(0<=x+cx<W and 0<=y+cy<H and p[x+cx,y+cy][3]>0 and sm(p[x+cx,y+cy])<150 for x,y in Hh)
                if best is None or k>best[0]: best=(k,cx,cy,ang)
    return best
def kir(p,lp,W,H,cx,cy,ca,sa):
    """Kulağın üstünde ve arkasında, saçın içinde kalmış eski yüzün ten kırıntıları."""
    o=[]
    for y in range(max(1,cy-16),min(H-1,cy+4)):
        for x in range(max(1,cx-24),min(W-1,cx+14)):
            if not p[x,y][3] or lp[x,y][3]: continue
            a,b=x-cx,y-cy; u=a*ca-b*sa+12; v=a*sa+b*ca+12
            dk=sum(p[x+i,y+j][3]>0 and sm(p[x+i,y+j])<130 or lp[x+i,y+j][3]>0 for i in(-2,-1,0,1,2) for j in(-2,-1,0,1,2)) if 2<x<W-3 and 2<y<H-3 else 0
            if -8<u<24 and 0<v<15 and dk>=13 and p[x,y][0]>135 and p[x,y][1]>85: o.append((x,y))
            elif -8<u<24 and 0<v<15 and p[x,y][0]>188 and p[x,y][1]>112 and p[x,y][0]-p[x,y][2]>45: o.append((x,y))
    return o
def apply(q,expr,pos,dolgu=False):
    """(yüzsüz kare, yalnız yüz katmanı)"""
    q=q.copy(); p=q.load(); W,H=q.size; _,cx,cy,ang=pos; m=rot(expr,ang); base=rot("acik",ang); lay=Image.new("RGBA",q.size); lp=lay.load()
    for (u,v),t in m.items():
        if 0<=u+cx<W and 0<=v+cy<H: lp[u+cx,v+cy]=C[t]+(255,)
    v_=lambda b:abs(ang)>20 or b<-4
    ca,sa=math.cos(math.radians(ang)),math.sin(math.radians(ang)); gone=set()
    for y in range(max(0,cy-24),min(H,cy+25)):
        for x in range(max(0,cx-24),min(W,cx+25)):
            if not p[x,y][3]: continue
            c=p[x,y]; a,b=x-cx,y-cy; u=a*ca-b*sa+12; v=a*sa+b*ca+12           # yüzün kendi ekseni
            pale=min(c[:3])>105 and max(c[:3])-min(c[:3])<46; tan=sm(c)>300 and 20<c[0]-c[2]<90 and c[0]-c[1]<48
            if (a,b) in m: p[x,y]=C["h"]+(255,) if base.get((a,b)) in("h","j","e") and v_(b) else (0,0,0,0)
            elif not(-9<u<30 and -2<v<28): continue
            elif u>=12 and (skin(c) or (v>6 and u>17 and u<29 and v<26 and (sm(c)<150 or pale or tan) and not(c[2]>=c[0]-6 and sm(c)>190))): p[x,y]=(0,0,0,0); gone.add((x,y))
            elif u<12 and v>5 and (skin(c) or (pale and c[0]>c[2]+8)): p[x,y]=C["h"]+(255,) if v<15 else C["n"]+(255,)
    op=lambda x,y:0<=x<W and 0<=y<H and (p[x,y][3] or lp[x,y][3])
    main=set(); left={(x,y) for y in range(H) for x in range(W) if op(x,y)}; best=[]
    while left:                                                         # kopuk kırıntılar
        b=[left.pop()]
        for x,y in b:
            for n in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
                if n in left: left.remove(n); b.append(n)
        if len(b)<45 and all(abs(x-cx)<34 and abs(y-cy)<34 for x,y in b):
            for n in b: p[n]=(0,0,0,0); gone.add(n)
    for b in kir(p,lp,W,H,cx,cy,ca,sa): p[b]=C["h"]+(255,)
    if not dolgu:                                                       # çene altı ve burun önünde yalnız yüze değen kırıntı
        R=[(x,y) for y in range(max(0,cy-10),min(H-3,cy+19)) for x in range(max(0,cx-6),min(W-3,cx+18)) if p[x,y][3]]
        for x,y in R:
            t=next((i for i in range(1,5) if not p[x,y+i][3]),9); u=next((i for i in range(1,5) if not p[x,y-i][3]),9)
            if t+u<=4 and y>cy+9: gone.add((x,y)); p[x,y]=(0,0,0,0)
        S_={(x,y) for y in range(max(0,cy-30),min(H,cy+60)) for x in range(max(0,cx-40),min(W,cx+45)) if p[x,y][3]}
        while S_:
            b=[S_.pop()]
            for x,y in b:
                for n in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
                    if n in S_: S_.remove(n); b.append(n)
            if len(b)<14 and all(cx-8<x<cx+18 and cy-9<y<cy+20 for x,y in b):
                for n in b: p[n]=(0,0,0,0)
    for x,y in sorted(gone) if dolgu else ():                                            # yüzün arkasında başka nesne varsa delik kalmasın
        if op(x,y): continue
        r=next((t for t in range(1,9) if op(x+t,y) and (x+t,y) not in gone and not lp[min(W-1,x+t),y][3]),0); l=next((t for t in range(1,12) if op(x-t,y) and (x-t,y) not in gone),0)
        if r and l and r+l<13: p[x,y]=p[x+r,y] if sm(p[x+r,y])>150 or not op(x+r+2,y) else p[x+r+2,y] if p[min(W-1,x+r+2),y][3] else p[x+r,y]
    for y in range(max(5,cy-16),min(H-5,cy-7)):                         # kâkül ile külah arasında açılan delik saçla kapanır
        for x in range(max(0,cx-6),min(W-3,cx+12)):
            if not op(x,y) and any(op(x,y-i) for i in range(1,5)) and any(op(x,y+i) for i in range(1,5)) and any(op(x+i,y) for i in range(1,9)): p[x,y]=C["h"]+(255,)
    return q,lay
def job(a):
    f,out,e,ang,dolgu=a; n=os.path.basename(f); q=Image.open(f).convert("RGBA"); pos=place(q,ang)
    if not pos: return n+" YER YOK"
    a,b=apply(q,e,pos,dolgu); a.save(f"{out}/yuzsuz/{n}"); b.save(f"{out}/yuz/{n}"); a.alpha_composite(b); a.save(f"{out}/birlikte/{n}"); return f"{n[:-4]} {pos[1:]} {pos[0]:.0f} {e}"
if __name__=="__main__":
    from multiprocessing import Pool
    src,out=sys.argv[1:3]; E={}; DOL={int(i) for i in sys.argv[4].split(",")} if len(sys.argv)>4 else set()
    for t in (sys.argv[3].split(",") if len(sys.argv)>3 else []):
        k=t.split(":"); E[k[0]]=(k[1],[int(k[2])+d for d in(-10,-5,0,5,10)] if len(k)>2 else (0,))
    for k in("yuzsuz","yuz","birlikte"): os.makedirs(f"{out}/{k}",exist_ok=True)
    F=sorted(glob.glob(src+"/*.png")); A=[]
    for f in F:
        i=str(int("".join(c for c in os.path.basename(f) if c.isdigit()))); e=E.get(i,E.get("*",("acik",(0,)))); A.append((f,out,*e,int(i) in DOL))
    with Pool(8) as po: print(" | ".join(po.map(job,A)))
