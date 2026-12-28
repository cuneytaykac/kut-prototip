# Ölüm: iki hafif, sonra öldüren ağır vuruş; 1. tur olağan hız, 2. tur son düşman (ağır çekim). Kılıç izi ve küle dönme TEMSİLÎ. python -X utf8 -B olum_goster.py <avi.py klasörü>
import sys,random,json,os
exec(open("parry2_goster.py",encoding="utf-8").read().split("BOS=P(110)")[0]); BOS=P(110)
K=lambda n:kuc(Image.open(f"olum_katman/{n:03d}.png"),90)
R=lambda a,b,s:list(range(a,b,s))
D=[([6,8],.09),([10,12,14,16],.09),([20,24,28,30],.16),([32,34],.05),(R(36,49,2),.15),(R(50,65,2),.18),(R(66,81,2),.18),([82,84,86,88,92,96],.14),([96],.25),([100,104,108,112],.35)]
KR={n:K(n) for l,_ in D for n in l}; DD=[([KR[n] for n in l],s) for l,s in D]; TOP=sum(s for _,s in D); KUL=.55; YERDE=KR[112]
HAF=[[ef("vurus_yeme_katman",n,.55,640,380,620,380,a,.6) for n in(28,32,34,36,38,42,46)] for a in(70,-60)]
random.seed(4); w0,h0=YERDE.size; GR=Image.new("L",((w0+1)//2,(h0+1)//2)); GR.putdata([random.randrange(256) for _ in range(GR.size[0]*GR.size[1])]); GR=GR.resize((GR.size[0]*2,GR.size[1]*2),0).crop((0,0,w0,h0))
bx=YERDE.getbbox(); TOZ=[(random.uniform(bx[0],bx[2]),random.uniform(bx[1],bx[3]),random.random()*.35,random.uniform(8,34),random.uniform(-6,22),random.choice(((92,86,84),(120,112,106),(70,64,64),(196,120,60)))) for _ in range(150)]
def kul(u):
    k=YERDE.copy(); e=int(255*u*1.05); k.putalpha(C.multiply(k.getchannel("A"),GR.point(lambda v:255 if v>=e else 0))); d=ImageDraw.Draw(k)
    for x,y0,b,vy,vx,r in TOZ:
        q=(u*.55-b*.8)/.4
        if 0<q<1: d.rectangle((x+vx*q,y0-vy*q,x+vx*q+1,y0-vy*q+1),fill=r+(255,))
    return k
def sec(L,t):
    for l,s in L:
        if t<s: return l[min(len(l)-1,int(t/s*len(l)))]
        t-=s
    return None
def parla(k): r=Image.new("RGBA",k.size,(255,244,220,255)); q=Image.blend(k,r,.6); q.putalpha(k.getchannel("A")); return q
V=[.45,.83,1.27]; X1=246; y=round(ZEMIN-500-(642+80)*OL); out=[]; izler=[]
def tur(agir):
    t=0.0; g=0
    while t<V[2]+TOP+KUL+.35:
        izler.append((len(out),round(t,3),agir)); h=t-V[2]; x=X1; E=[]; k=BOS
        if h>=0: k=sec(DD,h) or (kul((h-TOP)/KUL) if h-TOP<KUL else None)
        for j,v in enumerate(V):
            w=t-v
            if -.06<=w<.08: E.append((kesik((w+.06)/.14,(1,-1,1)[j],46 if j<2 else 88),x))
            if j<2 and 0<=w<.3: E.append((HAF[j][min(6,int(w/.3*7))],x))
            if j<2 and 0<=w<.04: k=parla(k)
            if j<2 and 0<=w<.08: x+=3
        q=z.crop(KUTU)
        if k: q.paste(k,(round(x-(W-570)*OL),y),k)
        for e,ex in E: q.paste(e,(round(ex-(W-570)*OL),y),e)
        out.append(q.resize((en*2,boy*2),0)); t+=.02*(.3 if agir and .33<=h<.62 else 1)
tur(False); tur(True); json.dump(izler,open(sys.argv[1]+"/olum_iz.json","w")); print(len(out),len(out)/50)
pp=Image.new("RGB",(en*2,boy*4)); i0=int((V[2]+.05)*50); pp.paste(out[i0],(0,0)); pp.paste(out[i0+24],(0,boy*2)); pal=pp.quantize(240); G=[o.quantize(palette=pal,dither=0) for o in out]; G[0].save("kormos_olum_v1.gif",save_all=True,append_images=G[1:],duration=ms,loop=0,disposal=1)
s=Image.new("RGB",(4*400,5*260))
for j,h in enumerate([-.03,.02,.1,.16,.24,.33,.38,.44,.5,.56,.62,.68,.76,.84,.95,1.3,1.62,1.78,1.95,2.1]): s.paste(out[round((V[2]+h)*50)].resize((en,boy),1).crop((40,0,440,260)),((j%4)*400,(j//4)*260))
s.save(sys.argv[1]+"/ko_oyun.png")
