# Sırttaki davulu her karede bulur, maskesini ve yerleşimini çıkarır, yerine ayrı katman olarak kalkan çizer.
# kullanım: python back_item.py <kare_klasoru> <cikti_klasoru>
#   cikti/kalkanli/*.png, cikti/kalkan/*.png (yalnız kalkan katmanı), cikti/yerlesim.json
import sys,glob,os,json,math
from collections import deque
from PIL import Image
def beige(c): return c[3] and c[0]>=118 and 22<=c[0]-c[2]<=64 and 8<=c[0]-c[1]<=44
def hull(pts):
    pts=sorted(set(pts)); cr=lambda o,a,b:(a[0]-o[0])*(b[1]-o[1])-(a[1]-o[1])*(b[0]-o[0]); r=[]
    for seq in (pts,pts[::-1]):
        h=[]
        for q in seq:
            while len(h)>1 and cr(h[-2],h[-1],q)<=0: h.pop()
            h.append(q)
        r+=h[:-1]
    return r
def inside(h,x,y): return all((b[0]-a[0])*(y-a[1])-(b[1]-a[1])*(x-a[0])>=-.5 for a,b in zip(h,h[1:]+h[:1]))
def find(q):
    W,H=q.size; p=q.load(); top=q.getchannel("A").getbbox()[1]; y0,y1=top+55,top+170; seen=set(); cs=[]
    for y in range(y0,y1):
        for x in range(W):
            if (x,y) in seen or not beige(p[x,y]): continue
            c=[]; d=deque([(x,y)]); seen.add((x,y))
            while d:
                a,b=d.popleft(); c.append((a,b))
                for i in(-1,0,1):
                    for j in(-1,0,1):
                        n=(a+i,b+j)
                        if n not in seen and 0<=n[0]<W and y0<=n[1]<y1 and beige(p[n]): seen.add(n); d.append(n)
            if len(c)>=14: cs.append(c)
    if not cs: return None
    cs.sort(key=len,reverse=True); m=list(cs[0]); cx=sum(a for a,_ in m)/len(m); cy=sum(b for _,b in m)/len(m)
    for c in cs[1:]:
        if min(math.hypot(a-e,b-f) for a,b in c[::3] for e,f in cs[0][::5])<16 and math.hypot(sum(a for a,_ in c)/len(c)-cx,sum(b for _,b in c)/len(c)-cy)<46: m+=c
    return hull(m)
TEX=Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"kalkan_doku.png")).convert("RGB"); TP=TEX.load()  # savunmadaki kalkan
BUYUT=1.2  # davul kutusuna göre kalkan boyu
def shield(u,v,e):
    r=math.hypot(u,v)
    if r>1: return None
    if r>1-e: return (24,18,20,255)                # dış hat
    c=TP[int((u*.985+1)/2*(TEX.width-1)),int((v*.985+1)/2*(TEX.height-1))]
    return tuple(int(min(255,c[i]*(.95,.93,1.0)[i])) for i in range(3))+(255,)
# Karakterin öne döndüğü kareler: kalkan omzun arkasında, yalnız kenarı görünür (kutular, merkez, yarı genişlik)
FRONT={"09":([(201,117,228,148),(208,173,222,189)],(198,153),28),"10":([(199,117,227,148),(206,171,222,190)],(196,153),28),"11":([(202,122,213,135)],(186,160),28),"12":([(162,117,181,127),(152,157,164,178)],(188,154),34)}
def dim(c): return c[3] and c[0]>=92 and 12<=c[0]-c[2]<=64
if __name__=="__main__":
    src,out=sys.argv[1:3]; [os.makedirs(f"{out}/{n}",exist_ok=True) for n in("kalkanli","kalkan")]; info=[]
    for f in sorted(glob.glob(src+"/*.png")):
        q=Image.open(f).convert("RGBA"); p=q.load(); n=os.path.basename(f); fr=FRONT.get(n[:2]) if 'attack' in src else None
        hs=[h_ for h_ in([hull([(x,y) for y in range(b[1],b[3]) for x in range(b[0],b[2]) if dim(p[x,y])]) for b in fr[0]] if fr else [find(q)]) if h_]; h=[c for k in hs for c in k]
        if not h: print("yok",n); continue
        xs=[a for a,_ in h]; ys=[b for _,b in h]; pts=[(x,y) for y in range(min(ys)-3,max(ys)+4) for x in range(min(xs)-3,max(xs)+4)]
        core={c for c in pts if any(inside(k,*c) for k in hs)}; M=set(core)
        for _ in range(3):  # koyu dış hattı da al
            M|={(x,y) for x,y in pts if (x,y) not in M and p[x,y][3] and sum(p[x,y][:3])<170 and any((x+i,y+j) in M for i,j in((1,0),(-1,0),(0,1),(0,-1)))}
        cx=sum(a for a,_ in core)/len(core); cy=sum(b for _,b in core)/len(core); sx=sum((a-cx)**2 for a,_ in core)/len(core); sy=sum((b-cy)**2 for _,b in core)/len(core); sxy=sum((a-cx)*(b-cy) for a,b in core)/len(core)
        t=.5*math.atan2(2*sxy,sx-sy); ca,sa=math.cos(t),math.sin(t); e1=(sx+sy)/2+math.hypot((sx-sy)/2,sxy); e2=(sx+sy)/2-math.hypot((sx-sy)/2,sxy); A=2*math.sqrt(e1)+2; B=2*math.sqrt(max(e2,1))+2
        ustte=not fr and A>=33                     # kalkan arkadaki kolun önünde; omuz kapatıyorsa değil
        if fr: (cx,cy),B=fr[1],fr[2]; A=37; t=math.pi/2
        elif A<33: A,B=37,17; cx,cy=min(xs)+B-1,min(ys)+A-1; t=math.pi/2  # omuz kapatıyor: boyu sabit tut, görünen üst-sol kenara yasla
        ca,sa=math.cos(t),math.sin(t)
        # uzun eksen dikeye yakın: v ekseni uzun, u ekseni kısa
        s=Image.new("RGBA",q.size); z=s.load()
        A*=BUYUT; B*=BUYUT; o=q.copy(); w=o.load()
        for c in M: w[c]=(0,0,0,0)
        R=int(A)+3
        for x,y in [(x,y) for y in range(max(0,int(cy)-R),min(q.height,int(cy)+R)) for x in range(max(0,int(cx)-R),min(q.width,int(cx)+R)) if ustte or not w[x,y][3]]:
            dx,dy=x-cx,y-cy; a=(dx*ca+dy*sa)/A; b=(-dx*sa+dy*ca)/B
            if abs(sa)<.7: v_,u_=b,a
            else: v_,u_=(a if sa>0 else -a),(-b if sa>0 else b)
            c=shield(u_,v_,1.6/B if abs(u_)>abs(v_) else 1.6/A)
            if c and (not w[x,y][3] or u_<.30 or (v_>.55 and u_<.62)): z[x,y]=c
        o.paste(s,(0,0),s); o.save(f"{out}/kalkanli/{n}"); s.save(f"{out}/kalkan/{n}"); info.append({"kare":n,"x":round(cx,1),"y":round(cy,1),"uzun":round(A,1),"kisa":round(B,1),"aci":round(math.degrees(t),1),"alan":len(M)})
    json.dump(info,open(out+"/yerlesim.json","w"),indent=1); print([(i["kare"][-6:-4],i["uzun"],i["kisa"],i["alan"]) for i in info])
