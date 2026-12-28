# Vuruş kareleri: yeşil ve çizilmiş açık yeşil iz silinir, kopan zincir parçası atılır, üstten kesilen balta ucu 28. karedeki baltayla tamamlanır.
# python -X utf8 -B vurus_temizle.py kare kare ...   -> vurus_temiz/NNN.png (1280x800, üstte 80 px pay)
import sys, os
from PIL import Image, ImageChops as C, ImageDraw, ImageFilter as Fl
PAY=80; SIL={}                       # SIL: kare -> zincirin çokgeni (kaynak ölçüsünde)
if os.path.exists("vurus_sil.txt"): exec(open("vurus_sil.txt",encoding="utf-8").read())
def oku(n):
    f=Image.open(f"vurus_kare/{n:03d}.png").convert("RGB"); r,g,b=f.split(); esik=5 if 39<=n<=50 else 14
    a=C.subtract(g,C.lighter(r,b)).point(lambda v:0 if v>esik else 255)
    if esik==5: a=a.filter(Fl.MedianFilter(3))
    f=Image.merge("RGB",(r,C.darker(g,C.lighter(r,b)),b)).convert("RGBA")
    if n in SIL: ImageDraw.Draw(a).polygon(SIL[n],fill=0)
    # kopuk parçalar
    L=a.load(); z=a.copy(); Z=z.load(); W,H=a.size
    for y0 in range(0,H,2):
        for x0 in range(200,1060,2):
            if Z[x0,y0]!=255: continue
            yig=[(x0,y0)]; Z[x0,y0]=1; ps=[]
            while yig:
                x,y=yig.pop(); ps.append((x,y))
                for u,v in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
                    if 0<=u<W and 0<=v<H and Z[u,v]==255: Z[u,v]=1; yig.append((u,v))
            if len(ps)<6000:
                for t in ps: L[t]=0
    f.putalpha(a); o=Image.new("RGBA",(W,H+PAY),(0,0,0,0)); o.paste(f,(0,PAY)); return o
def tamamla(o,n):
    s=oku(28).crop((335,PAY,475,PAY+130)); en=None; k=4; A=o.crop((300,PAY,760,PAY+200)); a=A.resize((115,50),Image.BOX); ag=a.convert("RGB").load(); aa=a.getchannel("A").load()
    for aci in range(-100,1,3):
        t=s.rotate(aci,Image.BICUBIC,expand=True); m=t.resize((t.width//k,t.height//k),Image.BOX); mg=m.convert("RGB").load(); ma=m.getchannel("A").load(); P=[(x,y,mg[x,y]) for x in range(m.width) for y in range(m.height) if ma[x,y]>200]
        for dy in range(-10,16):
            for dx in range(0,115-m.width):
                h=0; c=0
                for x,y,q in P[::3]:
                    if y+dy<0: h+=12; c+=1; continue
                    if y+dy>=50: h+=200; c+=1; continue
                    p=ag[x+dx,y+dy]; h+=(abs(p[0]-q[0])+abs(p[1]-q[1])+abs(p[2]-q[2])) if aa[x+dx,y+dy]>128 else 200; c+=1
                if en is None or h/c<en[0]: en=(h/c,aci,dx,dy)
    h,aci,dx,dy=en; t=s.rotate(aci,Image.BICUBIC,expand=True); ust=Image.new("RGBA",o.size,(0,0,0,0)); ust.paste(t,(300+dx*k,PAY+dy*k)); ust=ust.crop((0,0,o.width,PAY+3)); o.alpha_composite(ust); print("tamam",n,round(h,1),aci,dx*k+300,dy*k,flush=True)
if __name__=="__main__":
    os.makedirs("vurus_temiz",exist_ok=True)
    for n in map(int,sys.argv[1:]):
        o=oku(n)
        if n in(22,23,24,25,26,27,42,43): tamamla(o,n)
        o.save(f"vurus_temiz/{n:03d}.png")
