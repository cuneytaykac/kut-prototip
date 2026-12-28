# İKİ EL seçeneği 2. tur (yalnız iki elin sapta olduğu kareler; darbede geri esner, sonra iter). Savunma zinciri: savunur, vuruş seker, karşılık baltası, o parry'lenir, açılır, iki karşı vuruş. python -X utf8 -B savunma_goster.py <avi.py klasörü>
import sys
exec(open("parry2_goster.py",encoding="utf-8").read().split("BOS=P(110)")[0])
S=lambda n:bir(f"savunma_katman/{n:03d}_govde.png"); BOS=P(110)
D=[("bos",[BOS],.35),("kur",[S(n) for n in(4,5,6,7,109,121)],.12),("dur",[S(n) for n in(121,120,119,118,119,120,121)],.5),("sek",[S(121)],.04),("esn",[S(109),S(7),S(6)],.08),("it",[S(n) for n in(7,109,110,111,112,114,116)],.15),("kal",[S(109),S(7)]+[V(n) for n in(14,16,18,20,23,25,28,30,32)],.30),("vur",[V(n) for n in(41,43,44,45)],.08),("don",[V(46)],.18),
("sav",[P(n) for n in(17,20,22,25,28,31,33,35,37,40)],.18),("sen",[P(n) for n in(44,50,56,60,64,68,72)],.42),("top",[P(n) for n in(80,83,86,88,90,92,94,96,98,101)],.20),("son",[BOS],.55)]
Z0={}; u=0
for a,l,s in D: Z0[a]=u; u+=s
SON=u; TS=Z0["sek"]; TC=Z0["don"]; TR=Z0["sav"]; X1=246; y=round(ZEMIN-500-(642+80)*OL); out=[]
SEK=[ef("savunma_katman",n,.62,754,326,800,330) for n in(92,93,94,95,96,97,98,99,100,102,104)]
def sicak(f):                                                       # yalnız kıvılcım: koyu ve mavimsi balta artığı atılır
    r,g,b,a=f.split(); m=C.multiply(r.point(lambda v:255 if v>150 else 0),C.subtract(r,b,1,0).point(lambda v:255 if v>12 else 0)); f.putalpha(C.multiply(a,m)); return f
SEK=[sicak(f) for f in SEK]
CARP=[ef("parry2_katman",n,.9,830,370,915,365) for n in(5,7,9,11,13,15,17,19,21,23,25,28,31)]
HAF=[[ef("vurus_yeme_katman",n,.55,640,380,620,380,a,.6) for n in(28,32,34,36,38,42,46)] for a in(70,-60)]; HV=[.18,.46]
def sec(L,t):
    for l,s in L:
        if t<s: return l[min(len(l)-1,int(t/s*len(l)))]
        t-=s
    return BOS
it=lambda t,m,s:m*(1-(1-min(1,max(0,t)/s))**2)
def parla(k): r=Image.new("RGBA",k.size,(255,244,220,255)); q=Image.blend(k,r,.6); q.putalpha(k.getchannel("A")); return q
for i in range(int(SON*1000/ms)):
    t=i*ms/1000+.001; k=sec([(l,s) for _,l,s in D],t); x=X1+it(t-TR,66,.3); E=[]
    w=t-TS
    if -.06<=w<.05: E.append((kesik(min(.52,(w+.06)/.12),1,46),X1-26))
    if .05<=w<.14: E.append((kesik(.52+(w-.05)/.2,-1,26),X1-34))          # kılıç geri savrulur
    if 0<=w<.36: E.append((SEK[min(10,int(w/.36*11))],X1))
    if TC<=t<TC+.5: E.append((CARP[min(12,int((t-TC)/.5*13))],X1))
    for j,v in enumerate(HV):
        w=t-TR-v
        if -.06<=w<.08: E.append((kesik((w+.06)/.14,(1,-1)[j],46),x))
        if 0<=w<.3: E.append((HAF[j][min(6,int(w/.3*7))],x))
        if 0<=w<.04: k=parla(k)
        if 0<=w<.08: x+=3
    q=z.crop(KUTU); q.paste(k,(round(x-(W-570)*OL),y),k)
    for e,ex in E: q.paste(e,(round(ex-(W-570)*OL),y),e)
    out.append(q.resize((en*2,boy*2),0))
pp=Image.new("RGB",(en*2,boy*4)); pp.paste(out[int((TS+.06)*50)],(0,0)); pp.paste(out[int((TC+.1)*50)],(0,boy*2)); pal=pp.quantize(240); G=[o.quantize(palette=pal,dither=0) for o in out]; G[0].save("kormos_savunma_v2_iki_el.gif",save_all=True,append_images=G[1:],duration=ms,loop=0,disposal=1); print(len(out),round(SON,2),{a:round(b,2) for a,b in Z0.items()})
s=Image.new("RGB",(4*400,5*260))
for j,t in enumerate([.2,.36,.4,.42,.44,.46,.6,.8,TS+.02,TS+.05,TS+.07,TS+.1,TS+.13,TS+.17,TS+.2,TS+.24,TS+.3,TS+.36,TS+.44,TC+.06]): s.paste(out[round(t*50)].resize((en,boy),1).crop((40,0,440,260)),((j%4)*400,(j//4)*260))
s.save(sys.argv[1]+"/ks3_oyun.png")
