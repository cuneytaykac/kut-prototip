"""Dağ parçasının kanıt sayfası ve oyun hızında GIF'i; oyundaki dosyalardan okur. Depo kökünden:
python -B art_src/enemies/kul_bozkiri/tools/kormos_dag_kanit.py <çıktı klasörü>"""
import sys,json,os
from kormos_omuz_secenek_sayfa import oyun,zemin,koy,bugun,plaka,figur,hucre,ust,kat,G,POZ,PAY,ImageDraw,ImageFont,Image,OY
from kormos_dag import KLIP,KOK,yer
P="art_src/enemies/kul_bozkiri/kormos/anim/savunma/omuz_demiri_secenek/dag_paket/"; GD=OY+"guard/"; C=sys.argv[1]
def sayfa_kare(ad,i,s):
    r=json.load(open(P+"iron_%s.json"%ad)); a=r["hframes"]; w,h=r["hucre"]; return Image.open(GD+"iron_%s%s.png"%(ad,s)).crop((i%a*w,i//a*h,i%a*w+w,i//a*h+h)),r["offset"]
def yig(L,k):
    """Oyundaki gibi: her katman ayrı küçülür; kor katmanına güneş kenarı değmez"""
    o=None
    for im,kok,kenar in L:
        z,_=oyun(im,kok,k) if kenar else (im.convert("RGBa").resize((round(im.width*k),round(im.height*k)),Image.HAMMING).convert("RGBA"),0)
        o=z if o is None else ust(o,z)
    return o,(kok[0]*k,kok[1]*k)
def savunan(ad,i,kor=True,tas=True,k=.55):
    a,b,n=KLIP[ad]; im=hucre(ad,i,a,b); kok=(KOK[ad][0]+PAY,KOK[ad][1]+PAY); L=[(im,kok,True)]
    for s in ("","_glow")[:0 if not tas else 2 if kor else 1]:
        q,of=sayfa_kare(ad,i,s); o=Image.new("RGBA",im.size); o.paste(q,(kok[0]+of[0],kok[1]+of[1])); L.append((o,kok,not s))
    return yig(L,k)
def durusta(k=.55):
    kok=POZ["savunma"][1]; return yig([(kat(n),kok,n!="iron_glow") for n in ("body","cloth","iron_eski","iron","iron_glow","head","weapon","hands")],k)
def sira_kare(ad,i): return oyun(*[(hucre(ad,i,*KLIP[ad][:2]),(KOK[ad][0]+PAY,KOK[ad][1]+PAY))][0],.5)
G["iron"]=kat("iron_eski")
if __name__=="__main__":
    F=lambda n,k="":ImageFont.truetype("C:/Windows/Fonts/segoeui%s.ttf"%k,n); KR=(240,226,200); SL=(178,166,152); AL=(255,178,84)
    YENI=[savunan("idle",0),durusta(),savunan("walk",8),savunan("attack",4)]; ESKI=[bugun("ayakta"),yig([(plaka(kat("iron_eski")) if n=="iron" else kat(n),POZ["savunma"][1],n!="iron") for n in ("body","cloth","iron","head","weapon","hands")],.55),bugun("yuruyus"),bugun("kalkik")]; ET=("ayakta","savunma duruşunda","yürürken","balta kalkık")
    s1,s2=sira_kare("idle",0),sira_kare("walk",8); W=2400; o=Image.new("RGB",(W,5200),(27,24,30)); d=ImageDraw.Draw(o); Y=24
    def yaz(t,b=26,k="",c=KR,x=40):
        global Y; d.text((x,Y),t,font=F(b,k),fill=c); Y+=round(b*1.5)
    yaz("Dağ parçası: oyuna hazır hâli",44,"b"); yaz("Üst iki sıra oyun boyunda (1080p'de birebir): ortadaki savunan, yanındakiler sıradan Körmös. Taş ve kor iki ayrı katman; gövde resimleri değişmedi.",25,"",SL); yaz("Duruştaki ince açık çizgiler (kol, kuşak, sargı) parçadan değil: koda göre güneş kenarı her katmana ayrı çiziliyor; eskide de var. Sayfa resimlerden kuruldu, oyundan çekim değil.",25,"",SL)
    for ad,L in (("ESKİ: düz turuncu top",ESKI),("YENİ: dağ parçası",YENI)):
        yaz(ad,28,"b",SL if L is ESKI else AL)
        for i,f in enumerate(L): z,y=zemin(565,270); koy(z,s1,100,y); koy(z,f,280,y); koy(z,s2,465,y); o.paste(z.convert("RGB"),(40+i*585,Y))
        Y+=280
    Y+=10; yaz("3 kat büyütülmüş",28,"b",AL)
    for L,boy in ((YENI,250),(ESKI,250)):
        for i,f in enumerate(L):
            z,y=zemin(196,boy,(700,1100,860,1100)[i]); koy(z,f,(92,98,92,84)[i],y); z=z.resize((588,boy*3),0)
            if L is ESKI: z=z.crop((0,90,588,480))
            o.paste(z.convert("RGB"),(12+i*596,Y)); d.text((22+i*596,Y+6),("YENİ, " if L is YENI else "ESKİ, ")+ET[i],font=F(24,"b"),fill=(60,30,20))
        Y+=(750 if L is YENI else 390)+12
    Y+=14
    def serit(bas,L,sut,g,h,sol):
        global Y; yaz(bas,28,"b",AL)
        for j in range(0,len(L),sut):
            z,y=zemin(1140,h); z=ust(z); t=Image.new("RGBA",(W,h)); [t.paste(z,(x,0)) for x in range(0,W,1140)]
            for n,(ad,i) in enumerate(L[j:j+sut]): koy(t,savunan(ad,i),round((n+.5)*W/sut)+sol,y)
            e=ImageDraw.Draw(t); [e.text((n*W/sut+6,4),str(i),font=F(18,"b"),fill=(60,30,20)) for n,(ad,i) in enumerate(L[j:j+sut])]; o.paste(t.convert("RGB"),(0,Y)); Y+=h+6
        Y+=14
    serit("Yürüyüş: 24 karenin hepsi, sırayla (oyun boyu)",[("walk",i) for i in range(24)],12,200,230,0)
    serit("Vuruş: 14 karenin hepsi, sırayla (oyun boyu)",[("attack",i) for i in range(14)],7,340,320,0)
    serit("Q yedikten sonra: savrulma, çökme, doğrulma (oyun boyu; seçme kareler)",[("parry_reel",i) for i in (1,2,4,6,7,8,9,12,16,22,24)],11,215,300,-10)
    serit("Darbe (ölüm 1. karede başlar), yürüyüşten duruşa geçiş, bekleme (oyun boyu)",[("hurt",i) for i in range(4)]+[("settle",i) for i in (0,2,4,6,7)]+[("idle",i) for i in (0,4,8)],12,200,220,0)
    yaz("Kırılınca: yarıktan ikiye ayrılır, korlar söner; altta her Körmös'teki sıradan omuz demiri kalır (3 kat)",28,"b",AL)
    from math import cos,sin,radians
    def yari(z,ad,x,y,aci,kor,k=.55):
        q=Image.open(GD+"iron_half_%s.png"%ad)
        if kor: q=ust(q,Image.open(GD+"iron_half_%s_glow.png"%ad))
        q=q.rotate(aci,Image.NEAREST,expand=True); f=(q.convert("RGBa").resize((round(q.width*k),round(q.height*k)),Image.HAMMING).convert("RGBA"),(q.width*k/2,q.height*k/2)); koy(z,f,x,y)
    for i,t in enumerate(("sağlam","ayrılıyor","düşüyor, sönüyor","yerde, sönmüş")):
        z,y=zemin(196,250,700); koy(z,savunan("hurt",0) if not i else savunan("hurt",min(i,3),tas=False),88,y)
        if i==1: yari(z,"left",121,y-151,-4,True); yari(z,"right",157,y-146,-24,True)
        if i==2: yari(z,"left",60,y-92,70,True); yari(z,"right",168,y-78,-80,False)
        if i==3: yari(z,"left",38,y-13,96,False); yari(z,"right",168,y-16,-100,False)
        o.paste(z.resize((588,750),0).convert("RGB"),(12+i*596,Y)); d.text((22+i*596,Y+6),t,font=F(24,"b"),fill=(60,30,20))
    Y+=762; yaz("'Ayrılıyor' ve 'düşüyor' yerleri elle konmuş örnek; oyundaki düşüşü Kodlama kuracak.",24,"",SL); o.crop((0,0,W,Y+16)).save(C+"/dag_parcasi_kanit.png"); print(Y)
    # oyun hızında GIF: yürüyüş, sonra vuruş
    K=[]; 
    for t in range(2):
        for i in range(24): K.append((savunan("walk",i),21))
    SU=(.09,.09,.09,.09,.09,.15,.05,.05,.1,.35,.15,.067,.067,.066)
    for i,s in enumerate(SU): K.append((savunan("attack",i),round(s*1000)))
    for i in range(12): K.append((savunan("idle",i),150))
    R=[]
    for f,_ in K: z,y=zemin(400,330); koy(z,f,215,y); R.append(z.convert("RGB"))
    pal=R[4].quantize(255); R=[r.quantize(palette=pal,dither=0) for r in R]; R[0].save(C+"/dag_parcasi_oyun_hizi.gif",save_all=True,append_images=R[1:],duration=[max(20,round(s/10)*10) for _,s in K],loop=0)
