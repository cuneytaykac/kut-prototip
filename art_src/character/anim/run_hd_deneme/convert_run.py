import sys,math
from collections import deque
from PIL import Image, ImageFilter, ImageChops, ImageDraw, ImageFont
D=sys.argv[1]; A,N=34,20; X0,Y0,X1,Y1=130,110,850,868; S=620/294
def bg(p): return (max(p)-min(p)<24 and 96<min(p) and max(p)<186)
def frame(n):
    im=Image.open(f"{D}/vid/frames/{n:03d}.png").convert("RGB").crop((X0,Y0,X1,Y1)); W,H=im.size; p=im.load()
    m=Image.new("L",(W,H),0); q=m.load()
    for y in range(H):
        for x in range(W):
            if not bg(p[x,y]): q[x,y]=255
    m=m.filter(ImageFilter.MedianFilter(3)); q=m.load()
    # en büyük bileşen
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
        for x in range(w):
            g=[(i,j) for i in range(int(x*S),min(W,math.ceil((x+1)*S))) for j in range(int(y*S),min(H,math.ceil((y+1)*S)))]
            v=[p[c] for c in g if z[c]]
            if len(v)<.55*len(g): continue
            dk=[c for c in v if sum(c)<140]; u=dk if len(dk)>=.45*len(v) else [c for c in v if sum(c)>=140] or v
            c=tuple(sorted(t[i] for t in u)[len(u)//2] for i in range(3)); o.putpixel((x,y),c); al.putpixel((x,y),255); ln.putpixel((x,y),0 if sum(c)<150 else 255)
    # derinlik
    hg=ImageChops.multiply(ln,al); h1=hg.filter(ImageFilter.GaussianBlur(3.2)).load(); h2=hg.filter(ImageFilter.GaussianBlur(7.2)).load(); r=o.copy(); t=r.load(); e=o.load(); ap=al.load()
    ox=oy=cnt=0
    for y in range(40,150):
        for x in range(w):
            c=e[x,y]
            if ap[x,y] and c[0]>235 and c[1]>120 and c[2]<110 and c[0]-c[2]>140: ox+=x; oy+=y; cnt+=1
    ox,oy=(ox/cnt,oy/cnt) if cnt else (-99,-99)
    for y in range(1,h-1):
        for x in range(1,w-1):
            if not ap[x,y]: continue
            c=e[x,y]; gx=(h1[x+1,y]-h1[x-1,y])*.5+h2[x+1,y]-h2[x-1,y]; gy=(h1[x,y+1]-h1[x,y-1])*.5+h2[x,y+1]-h2[x,y-1]
            l=(-gx*.75-gy*.65)*2/46+.10-.26*((y)/h)**1.5; l=round(max(-.40,min(.44,l))*9)/9
            if sum(c)<150: l*=.25
            if c[0]>150 and c[1]>120: l*=.4
            n=[c[i]*(1+l)+(46,34,44)[i]*-l*.38 for i in range(3)] if l<0 else [c[i]+((255,200,136)[i]-c[i])*l*.55 for i in range(3)]
            dd=math.hypot(x-ox,(y-oy)*.8)/26
            if dd<1 and sum(c)>150: g=round((1-dd)**1.6*5)/5*.34; n=[n[i]+((255,138,52)[i]-n[i])*g for i in range(3)]
            rr=math.hypot(x-ox,y-oy)
            if rr<8 and sum(c)>300 and c[0]>c[2]+25: n=[(255,236,150),(255,176,60),(240,104,28)][0 if rr<1.8 else 1 if rr<3.6 else 2]
            t[x,y]=tuple(int(max(0,min(255,b))) for b in n)
    return r,al
R=[frame(A+i) for i in range(N)]
w,h=R[0][0].size; st=Image.new("RGB",(w*5,h))
for i in range(5): st.paste(Image.composite(R[i*4][0],Image.new("RGB",(w,h),(42,32,27)),R[i*4][1]),(i*w,0))
pal=st.quantize(64,method=Image.MEDIANCUT,kmeans=4)
out=[]
for i,(r,a) in enumerate(R):
    q=r.quantize(palette=pal,dither=Image.Dither.NONE).convert("RGBA"); q.putalpha(a); q.save(f"{D}/vid/out/run_{i:02d}.png"); out.append(q)
BG=(54,66,62); gi=[]
for q in out:
    c=Image.new("RGB",(w*2+20+w,h*2),BG); z=q.resize((w*2,h*2),Image.NEAREST); c.paste(z,(0,0),z)
    s=q.resize((round(w*196/294),round(h*196/294)),Image.LANCZOS); c.paste(s,(w*2+20,h*2-s.height-40),s); gi.append(c.quantize(128,dither=Image.Dither.NONE))
gi[0].save(D+"/shots/run_loop.gif",save_all=True,append_images=gi[1:],duration=42,loop=0)
c=Image.new("RGB",(w*5,h*2+0),BG)
for i in range(10): c.paste(out[i*2],((i%5)*w,(i//5)*h),out[i*2])
c.save(D+"/shots/run_sheet.png"); out[6].resize((w*3,h*3),Image.NEAREST).save(D+"/shots/run_big.png"); print(w,h)
