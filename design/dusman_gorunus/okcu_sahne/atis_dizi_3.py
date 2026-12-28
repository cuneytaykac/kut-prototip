# Okçu atışı: iki videoyu oyunun atış süresinde (0,80 / 0,06 / 0,64 sn) yan yana dizer; yayın kesik ucunu 7. kareden tamamlar.
# Çalıştır: python -I -X utf8 atis_dizi.py <geçici klasör>
import sys
from PIL import Image, ImageDraw, ImageFont
S=sys.argv[1]+"/"; UST=40; Z=2; OLC=170/340
def oku(f):
    im=Image.open(f); r=[]
    for k in range(30): im.seek(k); r.append(im.convert("RGB"))
    return r
def yesil(p): return p[1]>p[0]+18 and p[1]>p[2]+12
def ayikla(i):
    o=Image.new("RGBA",(640,360+UST),(0,0,0,0)); q=o.load(); p=i.load()
    for y in range(360):
        for x in range(120,528):
            R,G,B=p[x,y]
            if yesil((R,G,B)): continue
            q[x,y+UST]=(R,max(R,B),B,255) if G>max(R,B) else (R,G,B,255)
    return o
def uc_tamamla(L,ks):
    a=L[7].load(); ys=[(x,y) for y in range(0,30) for x in range(370,470) if not yesil(a[x,y])]
    ty=min(y for _,y in ys); tx=[x for x,y in ys if y==ty][0]
    kal=[(x,y) for y in range(ty+12,ty+34) for x in range(tx-10,tx+22)]      # ucun altındaki parça: yeri bununla bulunur
    out={}
    for k in ks:
        o=ayikla(L[k]); b=L[k].load()
        if any(not yesil(b[x,0]) for x in range(345,470)):
            en=None
            for dy in range(-ty-11,3):
                for dx in range(-45,16):
                    t=0;n=0
                    for x,y in kal[::3]:
                        if 0<=y+dy<360: c=a[x,y]; e=b[x+dx,y+dy]; t+=abs(c[0]-e[0])+abs(c[1]-e[1])+abs(c[2]-e[2]); n+=1
                    if n>60 and (en is None or t/n<en[0]): en=(t/n,dx,dy)
            _,dx,dy=en; q=o.load(); say=0
            for y in range(ty,ty+30):
                if y+dy>=1: break
                for x in range(tx-14,tx+20):
                    if not yesil(a[x,y]): q[x+dx,y+dy+UST]=a[x,y]+(255,); say+=1
            print("kare",k,"kayma",dx,dy,"sapma",round(en[0]),"eklenen",say)
        out[k]=o
    return out
def kucult(o):
    a=o.crop((120,0,540,400)); a=a.resize((round(420*OLC),round(400*OLC)),Image.BOX); a.putalpha(a.getchannel("A").point(lambda v:255 if v>90 else 0)); return a.resize((a.width*Z,a.height*Z),Image.NEAREST)
v1=oku("kaynak/okcu_atis_v1.gif"); v2=oku("kaynak/okcu_atis_v3.gif")
son=[(k,50) for k in range(17,29)]+[(29,40)]
D1=[(28,40),(26,50),(25,60),(2,40),(3,40),(4,40),(5,40),(6,40),(7,40),(8,40),(10,120),(12,120),(14,130),(16,60)]+son
D2=[(k,40) for k in range(1,11)]+[(11,130),(12,130),(14,140),(15,60)]+[(16,50)]+son[:-2]+[(29,40)]
assert sum(d for _,d in D1)==1500 and sum(d for _,d in D2)==1500
K1=uc_tamamla(v1,{k for k,_ in D1}); K2={k:ayikla(v2[k]) for k,_ in D2}  # yay ucu kadrajda, tamamlama gerekmez
K1={k:kucult(o) for k,o in K1.items()}; K2={k:kucult(o) for k,o in K2.items()}
W,H=520,470; f=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",22)
def panel(k,yazi):
    p=Image.new("RGB",(W,H),(226,170,82)); d=ImageDraw.Draw(p); d.rectangle((0,414,W,H),fill=(92,62,44)); d.rectangle((0,414,W,420),fill=(150,112,62))
    b=k.getbbox()[3]; p.paste(k,(50,418-b),k); d.rectangle((0,0,W,38),fill=(28,20,20)); d.text((12,4),yazi,font=f,fill=(250,235,205)); return p
def an(D):
    r=[];t=0
    for k,d in D: r.append((t,k)); t+=d
    return r
A1,A2=an(D1),an(D2); zam=sorted({t for t,_ in A1+A2}); t2=[0]
for a in zam[1:]:
    if a-t2[-1]>=20: t2.append(a)
sec=lambda A,t:[k for a,k in A if a<=t+8][-1]
out=[]
for t in t2:
    s=Image.new("RGB",(W*2+8,H)); s.paste(panel(K1[sec(A1,t)],"1. atış (oku belinden alır)"),(0,0)); s.paste(panel(K2[sec(A2,t)],"3. atış (yeni gelen)"),(W+8,0)); out.append(s)
du=[b-a for a,b in zip(t2,t2[1:]+[1500])]; du[-1]+=700
q=out[len(out)//2].quantize(200); g=[o.quantize(palette=q,dither=0) for o in out]
g[0].save("okcu_atis_1_ve_3.gif",save_all=True,append_images=g[1:],duration=du,loop=0,disposal=1); print("kare",len(g),"sure",sum(du))
t=Image.new("RGB",(5*420,3*400)); n=0
for K,ks in ((K1,(28,26,25,2,4,7,8,12,16,18)),(K2,(1,8,12,15,24))):
    for k in ks: t.paste(panel(K[k],str(k)).crop((50,40,470,440)),((n%5)*420,(n//5)*400)); n+=1
t.save(S+"bak7.png")
