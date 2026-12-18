# Zıplama karelerinde (960x960 video karesi) kalkanı savunmadaki kalkanla değiştirir, çıplak bıçak ucunu kına çevirir.
# kullanım: python jump_shield.py <jump_v1_frames> <cikti_klasoru>
import sys,math,os
from collections import deque
from multiprocessing import Pool
from PIL import Image, ImageFilter
# kare: (merkez x, y, uzun yarı, kısa yarı, açı, kol kalkanı örtüyor mu)
E={6:(411,376,76.5,34.5,-80,0),9:(418,380,74,32,-74,0),12:(445,414,74,34,-50,1),18:(482,509,78,46,-44,1),24:(475,502,75,36,-44,1),27:(457,460,75,32,-56,0),31:(437,272,76,36,-60,1),34:(442,224,75,38,-53,1),37:(442,207,75,38,-46,1),40:(442,200,75,38,-44,1),43:(443,200,75,38,-44,1),46:(444,207,75,38,-40,1),49:(437,225,78,36,-38,1),51:(454,261,74,40,-23,1),55:(450,361,73,35,-27,0),58:(462,467,77,38,-48,0),63:(470,505,78,36,-50,0),69:(474,499,75,36,-44,0),74:(470,492,77,36,-45,0),78:(452,450,76,34,-55,0),82:(430,393,74,32,-70,0),86:(418,380,75.5,33,-77,0),92:(410,376,77,33,-80,0)}
G=1.18; INK=(20,14,18); BOS=bool(os.environ.get("KUT_BOS")); HERE=os.path.dirname(os.path.abspath(__file__)); T=Image.open(HERE+"/kalkan_doku.png").convert("RGB"); t=T.load()
KIN=[(46,30,24),(74,47,34),(98,64,44)]
bg=lambda c:max(c)-min(c)<14 and 120<sum(c)/3<178
def tex(u,v):
    c=t[int((u*.985+1)/2*(T.width-1)),int((v*.985+1)/2*(T.height-1))]
    if max(c)-min(c)<26: c=(max(0,c[0]-12),max(0,c[1]-6),min(255,c[2]+20))   # demir: zemin grisiyle karışmasın
    return c
def one(a):
    src,out,n=a; im=Image.open(f"{src}/{n:03d}.png").convert("RGB"); p=im.load(); W,H=im.size; X,Y,A,B,g,arm=E[n]; th=math.radians(g); ca,sa=math.cos(th),math.sin(th)
    def loc(x,y,A,B,cx,cy): dx,dy=x-cx,y-cy; return (dx*ca+dy*sa)/A,(-dx*sa+dy*ca)/B
    box=[(x,y) for y in range(max(0,int(Y-110)),int(Y+110)) for x in range(int(X-110),int(X+110))]
    inn={q for q in box if math.hypot(*loc(*q,A+7,B+7,X,Y))<=1}
    # eski kalkan: göbek çevresinden, koyu çizgiyi aşmadan
    gold=lambda c:c[1]>.685*c[0] and c[1]-c[2]>26 and c[0]>88
    M={q for q in inn if gold(p[q]) or (p[q][0]>130 and p[q][1]<85 and p[q][2]<70 and p[q][0]-p[q][1]>70) or (max(p[q])-min(p[q])<34 and not bg(p[q]) and sum(p[q])>150)}
    # yalnız en büyük bağlı parça (kumaştaki tek tük benzer renkler atılır)
    seen=set(); best=[]
    for q in list(M):
        if q in seen: continue
        d=deque([q]); seen.add(q); c=[]
        while d:
            i,j=d.popleft(); c.append((i,j))
            for e in(-3,-2,-1,0,1,2,3):
                for f in(-3,-2,-1,0,1,2,3):
                    m=(i+e,j+f)
                    if m in M and m not in seen: seen.add(m); d.append(m)
        if sum(gold(p[m]) for m in c)>sum(gold(p[m]) for m in best): best=c
    im_=Image.new("L",(W,H),0); z=im_.load()
    for q in best: z[q]=255
    im_=im_.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3)); z=im_.load(); core={q for q in inn if z[q]}
    red=lambda c:c[0]>95 and c[0]-c[1]>48 and c[1]<.56*c[0] and abs(c[1]-c[2])<26
    M=core|{(x+e,y+f) for x,y in box if red(p[x,y]) and math.hypot(*loc(x,y,A*.9,B*.9,X,Y))<=1 for e in(-1,0,1) for f in(-1,0,1)}
    for _ in range(4):                          # eski kalkanın koyu dış hattı
        M|={(x+e,y+f) for x,y in M for e,f in((1,0),(-1,0),(0,1),(0,-1)) if 0<=y+f<H and sum(p[x+e,y+f])<190}
    inside={q for q in inn if bg(p[q]) and math.hypot(*loc(*q,A*.5,B*.6,X,Y))<=1}; M|=inside
    for q in M:
        b_=loc(*q,A,B,X,Y)[1]; p[q]=(150,152,156) if b_<.15 else INK   # gövde tarafında boşluk açılmasın
    if BOS:                                     # KUT_BOS=1: kalkan hiç çizilmez, yalnız gövde kalır (katman ayırma için)
        for q in M: p[q]=(150,152,156)
        im.save(f"{out}/{n:03d}.png"); return n
    cx=X+sa*B*(G-1)*.9; cy=Y-ca*B*(G-1)*.9; A2,B2=A*G,B*G
    Q=set()
    for x,y in box:
        a_,b_=loc(x//2*2+1,y//2*2+1,A2,B2,cx,cy); r=math.hypot(a_,b_)
        if r>1 or not 0<=y<H: continue
        free=(x,y) in M or bg(p[x,y])
        if not free and (arm or b_>.30): continue
        p[x,y]=INK if r>1-(3.2/B2 if abs(b_)>abs(a_) else 3.2/A2) else tex(b_,-a_)
        Q.add((x,y))
    for _ in range(3):                          # kalkanın içinde kalan eski kırıntılar
        add=[(x,y) for x,y in box if (x,y) not in Q and math.hypot(*loc(x,y,A2*.93,B2*.93,cx,cy))<=1 and sum((x+e,y+f) in Q for e in range(-8,9,2) for f in range(-8,9,2))>.60*81]
        for x,y in add: Q.add((x,y)); a_,b_=loc(x//2*2+1,y//2*2+1,A2,B2,cx,cy); p[x,y]=tex(b_,-a_)
    for x,y in [q for q in Q if any((q[0]+e,q[1]+f) not in Q and not bg(p[q[0]+e,q[1]+f]) and sum(p[q[0]+e,q[1]+f])>170 for e in(-2,0,2) for f in(-2,0,2))]: p[x,y]=INK   # kumaşla arasına çizgi
    # çıplak bıçak -> kın: eteğin arkasında, kalça hizasında açık gri, ince uzun parça
    reach=bytearray(W*H); d=deque()             # dış zemin
    for x in range(W): d.extend(((x,0),(x,H-1)))
    for y in range(H): d.extend(((0,y),(W-1,y)))
    near=lambda c:max(c)-min(c)<18 and 112<sum(c)/3<186
    while d:
        x,y=d.popleft()
        if not(0<=x<W and 0<=y<H) or reach[y*W+x] or not near(p[x,y]): continue
        reach[y*W+x]=1; d.extend(((x+1,y),(x-1,y),(x,y+1),(x,y-1)))
    seen=set(); y0=int(Y+95); xr=int(X+75)
    st=lambda q:max(p[q])-min(p[q])<30 and sum(p[q])/3>128 and not reach[q[1]*W+q[0]]
    for y in range(y0,min(H,y0+330)):
        for x in range(250,xr):
            if (x,y) in seen: continue
            c=p[x,y]
            if not st((x,y)): continue
            d=deque([(x,y)]); seen.add((x,y)); b=[]
            while d:
                i,j=d.popleft(); b.append((i,j))
                for e in(-2,-1,0,1,2):
                    for f in(-2,-1,0,1,2):
                        q=(i+e,j+f)
                        if q not in seen and 250<=q[0]<xr and y0<=q[1]<min(H,y0+330) and st(q): seen.add(q); d.append(q)
            xs=[i for i,_ in b]; ys=[j for _,j in b]; w,h=max(xs)-min(xs)+1,max(ys)-min(ys)+1
            if len(b)<60 or w<14 or h>w*1.1 or h>60: continue
            # parça sınırları içindeki her şey (çizgi hariç) kın rengi
            S=set(b); lo={}; hi={}
            for i,j in b: lo[i]=min(lo.get(i,9999),j); hi[i]=max(hi.get(i,0),j)
            for i in lo:
                for j in range(lo[i]-5,hi[i]+6):
                    q=(i,j)
                    if sum(p[q])<130: continue
                    edge=j<lo[i]-1 or j>hi[i]+1
                    if edge and bg(p[q]): continue
                    k=(j-lo[i])/max(1,hi[i]-lo[i]); p[q]=KIN[2 if k<.35 else 1 if k<.75 else 0]
    im.save(f"{out}/{n:03d}.png"); return n
if __name__=="__main__":
    src,out=sys.argv[1:3]; os.makedirs(out,exist_ok=True)
    with Pool(8) as po: print(po.map(one,[(src,out,n) for n in E]))
