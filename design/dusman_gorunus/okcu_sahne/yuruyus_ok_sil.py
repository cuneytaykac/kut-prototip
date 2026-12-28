# Beğenilen yürüyüşün (v1) 14-25. karelerinde eldeki oku siler, yuruyus_oksuz/ içine yazar; v2 ile 28 hızında yan yana GIF yapar.
# Çalıştır: python -I -X utf8 yuruyus_ok_sil.py <geçici klasör>
import sys
from PIL import Image, ImageDraw, ImageFont
S=sys.argv[1]+"/"
def yesil(p): return p[1]>p[0]+18 and p[1]>p[2]+12
def sil(i):
    a=i.copy(); p=a.load(); X0,X1,Y0,Y1=312,352,162,200
    kr={(x,y) for x in range(X0,X1) for y in range(Y0,Y1) if p[x,y][0]>104 and p[x,y][0]>=p[x,y][2]+6 and p[x,y][1]>88}
    hepsi=set(kr)
    en=set()
    while kr:
        b=[kr.pop()]; g=set(b)
        while b:
            x,y=b.pop()
            for dx in (-1,0,1):
                for dy in (-1,0,1):
                    q=(x+dx,y+dy)
                    if q in kr: kr.remove(q); g.add(q); b.append(q)
        if len(g)>len(en): en=g
    # tüy iki parça: büyük parçaya 9 px'ten yakın bütün açık pikseller
    en={q for q in hepsi if min(max(abs(q[0]-a_),abs(q[1]-b_)) for a_,b_ in en)<=9}
    m={(x+dx,y+dy) for x,y in en for dx in (-2,-1,0,1,2) for dy in (-2,-1,0,1,2)}
    ux,uy=max(en,key=lambda q:q[0]+q[1])
    for t in range(0,17):
        for dx in range(-2,3):
            for dy in range(-2,3): m.add((ux+t+dx,uy+round(t*0.95)+dy))
    # tüyün üst ucu ele yakın: elin kahverengisi korunur
    m={q for q in m if q in en or not(p[q][0]>p[q][2]+14 and p[q][0]<110 and q[1]<min(y for _,y in en)+4)}
    n=len(m)
    while m:
        ek={}
        for x,y in m:
            k=[p[x+dx,y+dy] for dx in (-1,0,1) for dy in (-1,0,1) if (x+dx,y+dy) not in m and not(p[x+dx,y+dy][0]>95 and p[x+dx,y+dy][0]>p[x+dx,y+dy][2])]
            if len(k)>=2:
                ye=[c for c in k if yesil(c)]; ko=[c for c in k if not yesil(c)]
                t=ye if len(ye)>len(ko) else ko; t=sorted(t,key=sum); ek[(x,y)]=t[len(t)//2]
        if not ek: break
        for q,c in ek.items(): p[q]=c
        m-=set(ek)
    return a,n
def oku(f):
    im=Image.open(f); r=[]
    for k in range(30): im.seek(k); r.append(im.convert("RGB"))
    return r
v1=oku("kaynak/okcu_yuruyus_v1.gif"); v2=oku("kaynak/okcu_yuruyus_v2.gif"); tm=[]
for n,k in enumerate(range(14,26)):
    a,s=sil(v1[k]); a.save(f"yuruyus_oksuz/{n:02d}.png"); tm.append(a); print(k,s,end=" ")
e=Image.new("RGB",(6*350,2*325))
for n,a in enumerate(tm): e.paste(a.crop((295,140,365,205)).resize((350,325),Image.NEAREST),((n%6)*350,(n//6)*325))
e.save(S+"el2.png")
def kes(i,olc,Z=2):
    o=i.crop((140,0,460,360)).convert("RGBA"); q=o.load()
    for x in range(o.width):
        for y in range(o.height):
            R,G,B,_=q[x,y]
            if yesil((R,G,B)): q[x,y]=(0,0,0,0)
            elif G>max(R,B): q[x,y]=(R,max(R,B),B,255)
    a=o.resize((round(o.width*olc),round(o.height*olc)),Image.BOX); a.putalpha(a.getchannel("A").point(lambda v:255 if v>90 else 0)); return a.resize((a.width*Z,a.height*Z),Image.NEAREST)
o1,o2=170/323,170/352
A=[kes(i,o1) for i in tm]; B=[kes(v2[11+k],o2) for k in range(15)]
c1=135; c2=14*15*o2; t1=c1/4/28; t2=c2/4/28; print("\ndongu sn",round(t1,2),round(t2,2),"adim/dk",round(120/t1),round(120/t2))
W,H=520,470; f=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",22)
ba,bb=max(k.getbbox()[3] for k in A),max(k.getbbox()[3] for k in B)
def panel(k,b,yol,yazi):
    p=Image.new("RGB",(W,H),(226,170,82)); d=ImageDraw.Draw(p); d.rectangle((0,410,W,H),fill=(92,62,44)); d.rectangle((0,410,W,416),fill=(150,112,62))
    for j in range(-1,8): x=j*90-(yol%90); d.rectangle((x,418,x+22,428),fill=(60,38,28))
    p.paste(k,((W-k.width)//2,416-b),k); d.rectangle((0,0,W,38),fill=(28,20,20)); d.text((12,4),yazi,font=f,fill=(250,235,205)); return p
L=3600; da=L/36; db=L/60; out=[]; zam=sorted({round(i*da/10)*10 for i in range(36)}|{round(i*db/10)*10 for i in range(60)}); u=[0]
for z in zam[1:]:
    if z-u[-1]>=20: u.append(z)
for z in u:
    i=int((z+6)/da); j=int((z+6)/db); s=Image.new("RGB",(W*2+8,H)); s.paste(panel(A[i%12],ba,i*270/12,"İlk yürüyüş, oku silinmiş"),(0,0)); s.paste(panel(B[j%15],bb,j*c2*2/15,"Yeni gelen"),(W+8,0)); out.append(s)
du=[b-a for a,b in zip(u,u[1:]+[L])]; q=out[0].quantize(200); g=[o.quantize(palette=q,dither=0) for o in out]
g[0].save("okcu_yuruyus_1_ve_2.gif",save_all=True,append_images=g[1:],duration=du,loop=0,disposal=1); out[0].save(S+"yy.png"); print(len(g),sum(du))
