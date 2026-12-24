"""Omuzluk seçenek sayfası. Depo kökünden: python -B art_src/enemies/kul_bozkiri/tools/kormos_omuz_secenek_sayfa.py <çıktı klasörü>
Oyundaki küçültme (0,5; savunan 0,55), güneş kenarı (character_body.gdshader) ve bugünkü turuncu leke (guard_iron/guard_plate) burada da hesaplanır."""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kormos_omuz_secenek import *
from PIL import ImageDraw,ImageFont
OY="assets/character/kormos/"; CIK=sys.argv[1]+"/"; PAY=70
def hucre(ad,i,a,b):
    im=Image.open(OY+ad+".png").convert("RGBA"); w,h=im.width//a,im.height//b; o=Image.new("RGBA",(w+2*PAY,h+2*PAY)); o.paste(im.crop((i%a*w,i//a*h,i%a*w+w,i//a*h+h)),(PAY,PAY)); return o
def kat(k): o=Image.new("RGBA",(539+2*PAY,411+2*PAY)); o.paste(Image.open(OY+"guard/"+k+".png").convert("RGBA"),(PAY,PAY)); return o
SIRA=("body","cloth","iron","head","weapon","hands"); G={k:kat(k) for k in SIRA}
P=lambda *a:tuple(v+PAY for v in a)
def ust(*im):
    o=Image.new("RGBA",im[0].size)
    for i in im: o.alpha_composite(i)
    return o
KOL=[P(*n) for n in ((335,140),(383,140),(383,210),(390,235),(391,262),(372,275),(330,265),(326,230))]   # balta kalkıkken parçayı örten kol
POZ={ # resim, kök, parçanın yeri, açısı, neyin ardında kaldığı
 "ayakta":(hucre("idle",0,4,3),P(202,344),P(262,90),0,lambda x,y:x<229+PAY and y<93+PAY),
 "yuruyus":(hucre("walk",8,6,4),P(202,344),P(264,77),6,lambda x,y:x<227+PAY and y<82+PAY),
 "kalkik":(hucre("attack",4,4,4),P(314,509),P(400,244),50,lambda x,y:icinde(x,y,KOL)),
 "savunma":(None,P(266,371),P(311,134),13,None)}
def figur(poz,parca=None,soguk=False):
    im,kok,yer,aci,m=POZ[poz]
    if poz=="savunma":
        a=[G["body"],G["cloth"],G["iron"]]; 
        if parca: a.append(yerles(G["body"].size,parca,yer,aci))
        return ust(*a,G["head"],G["weapon"],G["hands"]),kok
    return (ust(im,yerles(im.size,parca,yer,aci,m)) if parca else im),kok
RIM=(255,213,132)
def oyun(im,kok,k,gunes=1,leke=None):
    """Oyundaki boy: alan ortalaması + güneşin kenar ışığı. Dönen: küçük resim, kökün yeri. leke: bugünkü turuncu (yer)"""
    w,h=round(im.width*k),round(im.height*k); z=im.convert("RGBa").resize((w,h),Image.BOX if k==.5 else Image.HAMMING).convert("RGBA"); p=z.load(); A=z.getchannel("A").load()
    al=lambda x,y:A[x,y]/255 if 0<=x<w and 0<=y<h else 0
    o=z.copy(); q=o.load()
    for y in range(h):
        for x in range(w):
            r,g,b,a=p[x,y]
            if not a: continue
            hep=min(al(x+1,y),al(x-1,y),al(x,y+1),al(x,y-1)); isik=(al(x+gunes,y-1)+al(x+2*gunes,y-2))/2
            e=max(.38*(1-hep),.92*(1-isik)) if (b-r)/255<=.25 else 0; c=[v+(s-v)*e for v,s in zip((r,g,b),RIM)]
            if leke:
                d=hypot((x+.5)/k-leke[0],(y+.5)/k-leke[1]); u=max(0,min(1,(d-24.2)/19.8)); yakin=1-u*u*(3-2*u); L=(c[0]*.3+c[1]*.59+c[2]*.11)/255; v=max(0,min(1,(L-.294)/.126)); f=.9*yakin*(1-v*v*(3-2*v))
                c=[n+(min(255,s*(.55+1.6*L))-n)*f for n,s in zip(c,(255,128,26))]
            q[x,y]=tuple(int(min(255,n)) for n in c)+(a,)
    return o,(kok[0]*k,kok[1]*k)
def plaka(im):
    o=im.copy(); p=o.load()
    for y in range(im.height):
        for x in range(im.width):
            c=p[x,y]
            if c[3]: l=.55+sum(c[:3])/255*.567; p[x,y]=tuple(int(min(255,c[i]*.025+(240,104,24)[i]*l*.975)) for i in range(3))+(255,)
    return o
def bugun(poz):
    if poz=="savunma": return oyun(ust(G["body"],G["cloth"],plaka(G["iron"]),G["head"],G["weapon"],G["hands"]),POZ[poz][1],.55)
    im,kok,*_=POZ[poz]; return oyun(im,kok,.55,1,(kok[0]+64,kok[1]-246))
SAHNE=Image.open("design/ui/preview/kul_bozkiri/gorunus_2/1/b_ova.png").convert("RGBA")
def zemin(w,h,x0=700):
    """Onaylı akşam altını sahnesinden ova ve toprak; yer çizgisi h-34'te"""
    y=h-34; ova=SAHNE.crop((700,812-y,1270,812)); yer=SAHNE.crop((700,956,1270,956+34)); o=Image.new("RGBA",(1140,h))
    for r,q in ((ova,0),(yer,y)): o.paste(r,(0,q)); o.paste(r.transpose(Image.FLIP_LEFT_RIGHT),(570,q))   # aynalı: dikiş görünmez
    x0=min(x0-700,1140-w); return o.crop((x0,0,x0+w,h)),y
def koy(o,f,x,y): im,k=f; o.alpha_composite(im,(round(x-k[0]),round(y-k[1]+1)))
PARCA_YER={ # kırılınca yerdeki iki iri parça: kesim, yer (köke göre), açı
 "dag":([(-60,-70),(4,-22),(0,7),(3,50),(-60,50)],(-88,-24),-62,[(60,-70),(4,-22),(0,7),(3,50),(60,50)],(92,-27),74),
 "teke":([(-60,-24),(60,-24),(16,-10),(14,40),(-60,40)],(-86,-19),-8,[(-20,-80),(80,-80),(80,-36),(-20,-27)],(62,28),14),
 "pul":([(-60,-60),(60,-60),(60,-9),(-60,-9)],(-78,2),-20,[(-60,6),(70,6),(70,60),(-60,60)],(84,-36),12)}
def kirik(ad):
    im,kok,yer,aci,m=POZ["ayakta"]; t,k=SECENEK[ad]; a=PARCA_YER[ad]; o=Image.new("RGBA",im.size)
    for i in (0,3): o.alpha_composite(yerles(im.size,t,(kok[0]+a[i+1][0],kok[1]+a[i+1][1]),a[i+2],None,True,a[i]))
    o.alpha_composite(im); o.alpha_composite(yerles(im.size,k,yer,aci,m)); return o,kok
if __name__=="__main__":
    F=lambda n,k="":ImageFont.truetype("C:/Windows/Fonts/segoeui%s.ttf"%k,n)
    from kormos_omuz_secenek_yazi import YAZI,BAS,SON
    FIG={}
    for ad in SECENEK:
        for poz in ("ayakta","savunma","yuruyus","kalkik"): FIG[ad,poz]=oyun(*figur(poz,SECENEK[ad][0]),.55)
        FIG[ad,"kirik"]=oyun(*kirik(ad),.55)
    for poz in ("ayakta","savunma","yuruyus","kalkik"): FIG["bugun",poz]=bugun(poz)
    sira=oyun(*figur("ayakta"),.5),oyun(*figur("yuruyus"),.5)
    W=2400; HB=1130; H=1120+3*HB+430; o=Image.new("RGB",(W,H),(27,24,30)); d=ImageDraw.Draw(o); KR=(240,226,200); SL=(178,166,152); AL=(255,178,84)
    d.text((40,24),BAS[0],font=F(46,"b"),fill=KR); d.text((40,88),BAS[1],font=F(26),fill=SL)
    # okunurluk sırası: iki sıradan arasında savunan; üst satır savunurken, alt satır yürürken
    for i,ad in enumerate(("bugun","dag","teke","pul")):
        x=40+i*585; d.text((x,150),("BUGÜN","1  "+YAZI["dag"][0],"2  "+YAZI["teke"][0],"3  "+YAZI["pul"][0])[i],font=F(28,"b"),fill=AL if i else SL)
        for j,poz in enumerate(("ayakta","savunma")):
            z,y=zemin(565,250,700); koy(z,sira[0],105,y); koy(z,FIG[ad,poz],285,y); koy(z,sira[1],465,y); o.paste(z.convert("RGB"),(x,194+j*262)); 
    d.text((40,726),BAS[2],font=F(24),fill=SL)
    # aynı sıra 2 kat, yalnız yürürken / balta kalkıkken: dövüşün en kalabalık anı
    for i,ad in enumerate(("bugun","dag","teke","pul")):
        z,y=zemin(565,290,700); koy(z,sira[1],100,y); koy(z,FIG[ad,"yuruyus"],240,y); koy(z,FIG[ad,"kalkik"],440,y); o.paste(z.convert("RGB"),(40+i*585,772))
    d.text((40,1070),BAS[3],font=F(24),fill=SL)
    AD=("ayakta","savunma","yuruyus","kalkik","kirik"); ET=("ayakta","savunma duruşu","yürürken","balta kalkık","kırıldıktan sonra")
    for n,ad in enumerate(SECENEK):
        y0=1140+n*HB; d.rectangle((0,y0-14,W,y0-11),fill=(70,60,62)); d.text((40,y0),"%d   %s"%(n+1,YAZI[ad][0]),font=F(40,"b"),fill=AL)
        for k,s in enumerate(YAZI[ad][1]): d.text((40,y0+62+k*37),s,font=F(25),fill=KR if k<3 else SL)
        z,y=zemin(1090,250,700)
        for i,p in enumerate(AD): koy(z,FIG[ad,p],115+i*214,y)
        o.paste(z.convert("RGB"),(1270,y0+30)); d.text((1270,y0-8),"oyun boyunda (1080p ekranda birebir)",font=F(22),fill=SL)
        for i,p in enumerate(AD):
            z,y=zemin(154,240,(700,1100,860,1100,720)[i]); koy(z,FIG[ad,p],(80,84,80,70,80)[i],y); o.paste(z.resize((462,720),0).convert("RGB"),(20+i*474,y0+330)); d.text((28+i*474,y0+1054),ET[i]+("  (3 kat)" if not i else ""),font=F(24),fill=SL)
    y0=1140+3*HB; d.rectangle((0,y0-14,W,y0-11),fill=(70,60,62))
    for k,s in enumerate(SON): d.text((40,y0+4+k*40),s,font=F(27,"b") if k==0 else F(26),fill=AL if k==0 else KR)
    o.crop((0,0,W,y0+270)).save(CIK+"omuz_demiri_secenekler.png"); print(o.size)
