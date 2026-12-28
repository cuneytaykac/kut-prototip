# Göz rengi, alt alta: 1 şimdiki Körmös'ün turkuazı (fark edince yanar, koşarken kısık, balta kalkınca parlar); 2 kor, balta kalkınca turkuaz (saldırı uyarısı). python -X utf8 -B goz_rengi_goster.py <avi.py klasörü>
exec(open("fark_etme_goster.py",encoding="utf-8").read().split('print("fark etme"')[0])
import os
from PIL import ImageDraw,ImageFont
T1=.75; YAN=T1+.075; TR=.62; X0=246+255*TR+84*T1; TA=T1+TF+TR; KOR=((255,206,112),(255,120,34)); TUR=((190,255,250),(30,200,206)); fo=ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf",30)
def V(n):
    k=kuc(Image.open(f"vurus_temiz/{n:03d}.png"))
    if os.path.exists(f"vurus_izi/{n:03d}.png"):
        f=Image.open(f"vurus_izi/{n:03d}.png").resize(k.size,Image.BOX); a=f.getchannel("A").point(lambda v:0 if v<14 else min(255,int(255*(v/255)**.5*1.12))); i=Image.new("RGBA",k.size,(255,251,240,0)); i.putalpha(a); i=i.transpose(0); i.alpha_composite(k); k=i
    return (k,goz(f"vurus_kare_{n:03d}") if n<=37 and n not in(28,30) else None,570,642)
VUR=[([V(n) for n in(10,12,14,16,18,20,23,25,28,30,32)],.45),([V(n) for n in(33,34,36,37)],.15),([V(n) for n in(41,43,44,45)],.08),([V(n) for n in(46,47,48,50,52)],.6)]; SON=TA+1.28; satir=[[],[]]
for i in range(int(SON*1000/ms)):
    t=i*ms/1000+.001
    if t<T1: p=Y[int((t-T1+3*TY)/TY*40)%40]; x=X0-84*t
    elif t<T1+TF:
        u=t-T1; x=X0-84*T1
        for p,s in FARK:
            if u<s: break
            u-=s
    elif t<TA: u=t-T1-TF; p=K[int(u/TK*24+4)%24]; x=X0-84*T1-255*u
    else:
        u=t-TA; x=246
        for l,s in VUR:
            if u<s: p=l[min(len(l)-1,int(u/s*len(l)))]; break
            u-=s
    k,g,kx,alt=p; X=round(x-(W-kx)*OL); y=round(ZEMIN-500-(alt+80)*OL)
    for r in (0,1):
        q=z.crop(KUTU); q.paste(k,(X,y),k)
        if g and t>=YAN:
            kal=r==0 or t>=TA; ic,di=TUR if kal else KOR; b=TA if t>=TA else YAN; w=t-b; ac_=1 if b==TA else min(1,w/.06); par=max(0,1-w/.32); ac_*=.6+.4*par if r==0 and t<TA else 1
            q.paste(di,(X,y),g[2].point(lambda v:min(230,int(v*7*par*ac_)))); q.paste(di,(X,y),g[1].point(lambda v:min(200,int(v*(1.5+2*par)*ac_)))); q.paste(ic,(X,y),g[0].point(lambda v:int(v*ac_)))
        satir[r].append(q.resize((en*2,boy*2),0))
out=[]
for a,b in zip(*satir):
    s=Image.new("RGB",(1100,746),(20,20,26)); d=ImageDraw.Draw(s)
    for j,(g,ad) in enumerate(((a,"1: hep turkuaz, vururken parlar"),(b,"2: kor, vururken turkuaz"))): s.paste(g.crop((100,110,1200,480)),(0,j*376)); w=d.textlength(ad,font=fo); d.rectangle((1076-w,j*376+10,1090,j*376+52),fill=(20,20,26)); d.text((1083-w,j*376+14),ad,font=fo,fill="white")
    out.append(s)
pp=Image.new("RGB",(1100,1492)); pp.paste(out[int((YAN+.08)*50)],(0,0)); pp.paste(out[int((TA+.1)*50)],(0,746)); GOZ=[]
def yer(t): return int((X0-84*min(t,T1)-255*max(0,min(t,TA)-T1-TF))*2)-100
an=[YAN+.03,YAN+.06,YAN+.12,YAN+.2,T1+TF+.1,T1+TF+.3,TA+.03,TA+.08,TA+.15,TA+.3,TA+.5]; gz=Image.new("RGB",(110*len(an),180))
for n_,t in enumerate(an):
    for r in(0,1): c=yer(t); gz.paste(out[int(t*50)].crop((c-70,r*376+50,c+40,r*376+140)),(n_*110,r*90))
a_=pp.quantize(170,method=0).getpalette()[:510]; b_=gz.quantize(84,method=2).getpalette()[:252]; pal=Image.new("P",(1,1)); pal.putpalette((a_+b_+[0]*768)[:768]); gz.save(sys.argv[1]+"/gz.png"); G=[o.quantize(palette=pal,dither=0) for o in out]; G[0].save("kormos_goz_rengi.gif",save_all=True,append_images=G[1:],duration=ms,loop=0,disposal=1); print(len(out),round(SON,2))
s=Image.new("RGB",(3*640,2*434))
for j,t in enumerate([YAN+.06,T1+TF+.3,TA+.1,TA+.2,TA+.5,TA+.66]): s.paste(out[int(t*50)].resize((640,434),1),((j%3)*640,(j//3)*434))
s.save(sys.argv[1]+"/kg_oyun.png")
