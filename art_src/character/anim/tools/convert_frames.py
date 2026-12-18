# Video karelerini 294 px boyda, derinlikli, 64 renk oyun karesine çevirir.
# kullanım: python convert_frames.py <kare_klasoru> <cikti_klasoru> <kare,kare,...>
import sys,math,os
from collections import deque
from multiprocessing import Pool
from PIL import Image, ImageFilter, ImageChops
BOOT='idle' in ' '.join(sys.argv)  # yalnız beklemede
S=620/294; Y0,Y1=int(os.environ.get('KUT_Y0',90)),868  # zıplamada 10: üstte 38 px fazla yer
KORSUZ=bool(os.environ.get('KUT_KORSUZ'))  # 1: kor dairesi basılmaz, önündeki el bozulmaz (atılma, yatıştırma)
def grey(c): return max(c)-min(c)<24 and 96<min(c) and max(c)<186
def frame(path):
    im=Image.open(path).convert("RGB").crop((0,Y0,960,Y1)); W,H=im.size; p=im.load()
    g=bytearray(W*H)
    for y in range(H):
        for x in range(W):
            if grey(p[x,y]): g[y*W+x]=1
    # dış hattaki ince deliklerden sızmasın diye gri alan 1 px daraltılıp bölünür
    G=Image.frombytes("L",(W,H),bytes(255 if v else 0 for v in g)); e1=G.filter(ImageFilter.MinFilter(3)).tobytes()
    L=Image.new("L",(W,H),0); lp=L.load()
    for y in range(H):
        for x in range(W):
            c=p[x,y]
            if min(c)>=186 and max(c)-min(c)<30: lp[x,y]=255
    near=L.filter(ImageFilter.MaxFilter(13)).tobytes()
    lab=bytearray(W*H); back=bytearray(W*H); keep=bytearray(W*H)
    for i0 in range(W*H):
        if not e1[i0] or lab[i0]: continue
        comp=[]; d=deque([i0]); lab[i0]=1; st=0; border=False
        while d:
            i=d.popleft(); comp.append(i); x=i%W; y=i//W; st+=near[i]>0
            if x in(0,W-1) or y in(0,H-1): border=True
            for ok,j in((x<W-1,i+1),(x>0,i-1),(y<H-1,i+W),(y>0,i-W)):
                if ok and e1[j] and not lab[j]: lab[j]=1; d.append(j)
        t_=keep if not border and st>.20*len(comp) else back
        for i in comp: t_[i]=255
    bk=Image.frombytes("L",(W,H),bytes(back)).filter(ImageFilter.MaxFilter(3)).tobytes()
    kp=Image.frombytes("L",(W,H),bytes(keep)).filter(ImageFilter.MaxFilter(3)).tobytes()
    fg=Image.frombytes("L",(W,H),bytes(0 if g[i] and not kp[i] and (bk[i] or not near[i]) else 255 for i in range(W*H)))
    fg=fg.filter(ImageFilter.MedianFilter(3)); q=fg.load()
    seen=bytearray(W*H); best=[]
    for sy in range(0,H,3):
        for sx in range(0,W,3):
            if q[sx,sy] and not seen[sy*W+sx]:
                c=[]; d=deque([(sx,sy)]); seen[sy*W+sx]=1
                while d:
                    x,y=d.popleft(); c.append((x,y))
                    for a,b in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
                        if 0<=a<W and 0<=b<H and q[a,b] and not seen[b*W+a]: seen[b*W+a]=1; d.append((a,b))
                if len(c)>len(best): best=c
    k=Image.new("L",(W,H),0); z=k.load()
    for c in best: z[c]=255
    w,h=int(W/S),int(H/S); o=Image.new("RGB",(w,h)); al=Image.new("L",(w,h)); ln=Image.new("L",(w,h))
    for y in range(h):
        ys=range(int(y*S),min(H,math.ceil((y+1)*S)))
        for x in range(w):
            xs=range(int(x*S),min(W,math.ceil((x+1)*S)))
            v=[p[i,j] for j in ys for i in xs if z[i,j]]
            if y>255 and BOOT and v: v=[c for c in v if not(min(c)>150 and max(c)-min(c)<34)]  # çizme arasındaki açık leke
            if len(v)<.55*len(xs)*len(ys): continue
            dk=[c for c in v if sum(c)<140]; u=dk if len(dk)>=.45*len(v) else [c for c in v if sum(c)>=140] or v
            c=tuple(sorted(t[i] for t in u)[len(u)//2] for i in range(3)); o.putpixel((x,y),c); al.putpixel((x,y),255); ln.putpixel((x,y),0 if sum(c)<150 else 255)
    hg=ImageChops.multiply(ln,al); h1=hg.filter(ImageFilter.GaussianBlur(3.2)).load(); h2=hg.filter(ImageFilter.GaussianBlur(7.2)).load(); r=o.copy(); t=r.load(); e=o.load(); ap=al.load()
    top=al.getbbox()[1]; ox=oy=n_=0
    low=al.getbbox()[3]-top<170                 # yatan ya da çömelen gövdede kor daha yukarıda
    for y in range(top+(20 if low else 50),min(h,top+150)):
        for x in range(w):
            c=e[x,y]
            if ap[x,y] and c[0]>235 and c[1]>120 and c[2]<110 and c[0]-c[2]>140: ox+=x; oy+=y; n_+=1
    ox,oy=(ox/n_,oy/n_) if n_>3 and not KORSUZ else (-99,-99)
    for y in range(1,h-1):
        for x in range(1,w-1):
            if not ap[x,y]: continue
            c=e[x,y]; gx=(h1[x+1,y]-h1[x-1,y])*.5+h2[x+1,y]-h2[x-1,y]; gy=(h1[x,y+1]-h1[x,y-1])*.5+h2[x,y+1]-h2[x,y-1]
            l=(-gx*.75-gy*.65)*2/46+.10-.26*(max(0,y-top)/300)**1.5; l=round(max(-.40,min(.44,l))*9)/9
            if sum(c)<150: l*=.25
            steel=max(c)-min(c)<28 and min(c)>110
            if c[0]>150 and c[1]>120: l*=.4
            if steel: l*=.2
            n=[c[i]*(1+l)+(46,34,44)[i]*-l*.38 for i in range(3)] if l<0 else [c[i]+((255,200,136)[i]-c[i])*l*.55 for i in range(3)]
            dd=math.hypot(x-ox,(y-oy)*.8)/26
            if dd<1 and sum(c)>150: m=round((1-dd)**1.6*5)/5*.34; n=[n[i]+((255,138,52)[i]-n[i])*m for i in range(3)]
            rr=math.hypot(x-ox,y-oy)
            if rr<8 and sum(c)>300 and c[0]>c[2]+25: n=[(255,236,150),(255,176,60),(240,104,28)][0 if rr<1.8 else 1 if rr<3.6 else 2]
            t[x,y]=tuple(int(max(0,min(255,b))) for b in n)
    return r,al
if __name__=="__main__":
    src,out,ks=sys.argv[1:4]; K=[int(i) for i in ks.split(",")]; os.makedirs(out,exist_ok=True)
    with Pool(8) as po: R=po.map(frame,[f"{src}/{n:03d}.png" for n in K])
    w,h=R[0][0].size; pick=R[::max(1,len(R)//6)]; st=Image.new("RGB",(w*len(pick),h))
    for i,(r,a) in enumerate(pick): st.paste(Image.composite(r,Image.new("RGB",(w,h),(42,32,27)),a),(i*w,0))
    pal=st.quantize(64,method=Image.MEDIANCUT,kmeans=4)
    for i,(r,a) in enumerate(R):
        q=r.quantize(palette=pal,dither=Image.Dither.NONE).convert("RGBA"); q.putalpha(a); q.save(f"{out}/{i:02d}.png")
    print(w,h,[a.getbbox() for _,a in R])
