"""Yanlış katmanda kalmış pikselleri gerçek sahibine taşır; boyadan ÖNCE, bellekteki katmanlarda. Kaynak katman dosyalarına dokunmaz, siluet ve birleşik kare değişmez.

Kaynak çizim baştan sona kahveydi: önlüğün Kor'dan aydınlanan göğüs kenarı ve omuz askısı gömlek katmanında kalmış, kahve üstünde belli olmamıştı. Gömlek al olunca kırmızı leke oldu.
onluk(): önlüğe kaynakta yumuşak geçişle bağlı, doygunluğu düşük (gri, kül kahvesi) pikseller önlüğündür. Gömleğe taştığı kareler YASAK'ta sınırlı.
aski(): önlüğün omuz askısı; gömlek ve kol katmanında kalmış kalın koyu şerit (dış çizgi ince olduğu için girmez). Yalnız ASKI'daki karelerde.
boyun(): çenenin hemen altında gömlek katmanında kalmış ten; başa gider. Gömleğin düz kahvesi (140,96,77) ve Kor'un aydınlattığı göğüs tene çok yakın renkte: yalnız açık ton (parlaklık en az 0,60) ve çeneden en çok 14 piksel aşağısı sayılır.
TASI: gözle bulunan ötekiler (eski katman, alan, yeni katman).
duzelt(ad, kare, {katman: resim}) → {katman: resim}, taşınan piksel sayısı
"""
import colorsys
from PIL import Image, ImageDraw
SIRA=("uzak_kol","kin","cizme","pantolon","bas","yuz","gomlek","onluk","kilic","namlu","kusak","kor","kol")
N4=((1,0),(-1,0),(0,1),(0,-1)); N8=[(a,e) for a in (-1,0,1) for e in (-1,0,1) if a or e]
uz=lambda a,b: sum(abs(u-v) for u,v in zip(a,b))
def hsv(c,_o={}):
    if c not in _o: _o[c]=colorsys.rgb_to_hsv(*(v/255 for v in c))
    return _o[c]
def koyu(c): h,s,v=hsv(c); return v<=.165 or v<=.24 and s>=.70
def ustteki(K):                                                 # piksel -> (en üstteki katman, renk)
    U={}
    for t,im in K.items():
        b=im.getbbox()
        if not b: continue
        p=im.load()
        for y in range(b[1],b[3]):
            for x in range(b[0],b[2]):
                if p[x,y][3]>127: U[(x,y)]=(t,p[x,y][:3])
    return U
def icinde(alan,boy):
    if isinstance(alan,tuple): return lambda n: alan[0]<=n[0]<=alan[2] and alan[1]<=n[1]<=alan[3]
    b=Image.new("L",boy); ImageDraw.Draw(b).polygon(alan,fill=255,outline=255); b=b.load(); return lambda n: b[n]>0
def aday(t,c):
    h,s,v=hsv(c)
    if koyu(c): return False
    return s<.43 and .18<v<=.48 if t=="gomlek" else s<.24 and .19<v<=.48 if t in ("kol","uzak_kol","pantolon") else False
def parcalar(C):
    kal=set(C); R=[]
    while kal:
        g=[kal.pop()]
        for x,y in g:
            for a,e in N4:
                n=(x+a,y+e)
                if n in kal: kal.remove(n); g.append(n)
        R.append(g)
    return R
def onluk(U,yasak,alma=(),enuz=16):
    on={n for n,(t,c) in U.items() if t=="onluk" and not koyu(c)}; hepsi={n for n,(t,_) in U.items() if t=="onluk"}; R=set()
    if not hepsi: return R
    C={n for n,(t,c) in U.items() if t!="onluk" and t not in alma and aday(t,c) and not yasak(n)}
    for g in parcalar(C):
        G=set(g); d={n:1 for n in g if any((n[0]+a,n[1]+e) in on and uz(U[n][1],U[(n[0]+a,n[1]+e)][1])<=46 for a,e in N4)}
        if len(d)<4: continue
        h=list(d)
        for x,y in h:
            for a,e in N4:
                n=(x+a,y+e)
                if n in G and n not in d and d[(x,y)]<enuz: d[n]=d[(x,y)]+1; h.append(n)
        if len(h)>=8: R|=set(h)
    for tur in range(4):                                        # önlüğün içinde kalan parlak ve koyu pikseller
        H=hepsi|R; R|={n for n,(t,_) in U.items() if t=="gomlek" and t not in alma and n not in H and not yasak(n) and sum((n[0]+a,n[1]+e) in H for a,e in N8)>=5}
    H=hepsi|R
    for g in parcalar({n for n,(t,_) in U.items() if t=="gomlek" and t not in alma and n not in H}):   # perçin: çevresi hep önlük olan küçük ada
        if len(g)<=60 and all((x+a,y+e) in H or (x+a,y+e) in g for x,y in g for a,e in N4): R|=set(g)
    return R
def aski(U,izin,dar,esik=.285,en_az=26):                         # izin: kutu; dar değilse kutu yalnız kol katmanını sınırlar
    al=lambda n: izin(n) or not dar and U[n][0]=="gomlek"
    K={n for n,(t,c) in U.items() if t in ("gomlek","kol","uzak_kol") and hsv(c)[2]<=esik}; ic={n for n in K if al(n) and all((n[0]+a,n[1]+e) in K for a,e in N8)}; R=set()
    for g in parcalar({(x+a,y+e) for x,y in ic for a in (-1,0,1) for e in (-1,0,1)}):
        if len(g)>=en_az and max(max(x for x,_ in g)-min(x for x,_ in g),max(y for _,y in g)-min(y for _,y in g))>=9: R|=set(g)
    for tur in range(4): R|={n for x,y in list(R) for a,e in N8 for n in ((x+a,y+e),) if n in U and n not in R and U[n][0] in ("gomlek","kol","uzak_kol") and al(n) and sum((n[0]+p,n[1]+q) in R or U.get((n[0]+p,n[1]+q),("",))[0]=="onluk" for p,q in N8)>=5}
    return R
BOYUN_YOK={"attack_1:0","air_attack:2","air_attack:3","death:0","death:8","wall_catch:0"}      # gözle bakıldı: buradaki açık parça yaka ya da omuz, boyun değil
def boyun(U):
    ten=lambda c: hsv(c)[2]>=.50 and .28<=hsv(c)[1]<=.62; kal={n for n,(t,c) in U.items() if t=="gomlek" and ten(c)}; R=set(); T={n for n,(t,c) in U.items() if t in ("bas","yuz") and ten(c)}; cene=max((y for (_,y),(t,_) in U.items() if t=="yuz"),default=9999)
    while kal:
        g=[kal.pop()]
        for x,y in g:
            for a,e in N4:
                n=(x+a,y+e)
                if n in kal and uz(U[n][1],U[(x,y)][1])<=46: kal.remove(n); g.append(n)
        if len(g)<=140 and sum(max(U[n][1]) for n in g)/len(g)>=.60*255 and max(y for _,y in g)<=cene+14 and sum((x+a,y+e) in T and uz(U[(x+a,y+e)][1],U[(x,y)][1])<=60 for x,y in g for a,e in N4)>=3: R|=set(g)
    for tur in range(3): R|={n for x,y in list(R) for n in ((x+a,y+e) for a,e in N8) if n in U and n not in R and U[n][0]=="gomlek" and hsv(U[n][1])[2]>=.42 and sum((n[0]+p,n[1]+q) in R or (n[0]+p,n[1]+q) in T for p,q in N8)>=5}
    return R
G="gomlek"                                                      # YASAK'ta katman adı: o katmandan hiç alma; kutu ya da çokgen: orada hiç alma
YASAK={k:[G] for k in ("attack_2:3","heavy_rec:2","air_attack:0","air_attack:1","air_attack:4","air_attack:5","jump_rise:0","ledge_climb:2","run:15")}
YASAK.update({f"wall_hold:{i}":[(270,160,312,203)] for i in range(10)}); YASAK["wall_hold:2"]+=[(270,200,288,240)]
YASAK["air_attack:3"]=[(225,350,275,385)]
YASAK.update({"death:7":[(280,453,330,480)],"hurt:0":[(200,330,224,380)],"hurt:2":[(190,330,212,380)],"ledge_climb:9":[(255,275,282,330)],"wall_catch:4":[(297,200,318,222)],"wall_catch:5":[(270,215,292,260),(285,185,314,215)],"wall_catch:6":[(275,200,296,245),(294,180,316,203)],
              "wall_kick:4":[(195,190,238,255),(247,188,262,212)],"jump_land:3":[(130,155,160,215)],"jump_land:0":[(130,180,161,241),(166,180,190,196)],"jump_fall:5":[(150,94,172,110)],"jump_rise:3":[(146,118,165,136)],"plunge:2":[(215,335,236,360)],
              "death:3":[(320,350,357,410),(355,350,374,364),(340,372,363,410)]})
TASI={"heavy:2":[(G,(184,370,204,394),"uzak_kol")],"attack_3:0":[(G,(178,276,190,290),"kol")],"air_attack:3":[(G,(341,284,396,304),"kol")],"death:0":[(G,(380,284,398,293),"uzak_kol")],
      "heavy_windup:1":[(t,[(205,297),(213,288),(222,286),(222,300),(210,309),(205,309)],"kol") for t in ("yuz","bas")],
      "air_attack:4":[("pantolon",[(189,391),(214,389),(214,400),(189,400)],"kusak")],
      "air_attack:5":[(G,[(262,289),(263,291),(253,302),(246,312),(241,322),(237,331),(233,340),(231,348),(226,348),(228,335),(232,318),(236,304),(241,296),(250,292)],"onluk")],
      "jump_land:0":[("onluk",[(128,229),(162,226),(156,232),(149,236),(140,238),(131,236)],G)],
      "heavy_windup:3":[("pantolon",[(198,418),(201,401),(205,401),(204,410),(200,420)],"kin")],
      "jump_fall:5":[("pantolon",[(148,194),(152,196),(161,210),(169,220),(178,230),(183,237),(178,237),(173,230),(164,220),(156,210)],"onluk")],
      "hurt:2":[("pantolon",[(250,434),(266,430),(268,442),(250,443)],"onluk")],
      "hurt:3":[("pantolon",[(232,412),(250,412),(262,425),(262,438),(252,441),(250,436),(253,428),(248,421),(236,418)],"onluk")],
      "hurt:4":[("pantolon",[(224,421),(232,422),(242,434),(242,442),(237,442),(224,427)],"onluk")],
      "jump_rise:1":[("kol",(148,148,158,161),"onluk",(.24,.20,1))],"jump_rise:2":[("kol",(146,150,158,163),"onluk",(.24,.20,1))],
      "plunge_land:0":[(t,[(269,470),(274,470),(279,476),(286,481),(292,484),(286,486),(278,484),(272,478)],"onluk") for t in (G,"pantolon")]+[(t,[(276,470),(290,467),(302,464),(312,463),(312,470),(300,471),(290,476),(284,480),(279,476)],"pantolon") for t in (G,"kol")],
      "plunge_land:1":[(t,[(268,470),(278,468),(278,478),(283,490),(279,490),(272,484),(268,477)],"onluk") for t in (G,"pantolon")]+[(t,[(279,470),(290,467),(302,464),(314,462),(314,470),(300,472),(288,476),(280,479)],"pantolon") for t in (G,"kol")]}
for i,x in ((2,277),(3,276),(4,277),(5,277)): TASI[f"plunge_land:{i}"]=[(t,(x-5,468,x,488),"onluk") for t in (G,"pantolon")]+[(t,[(x+1,469),(288,467),(300,465),(314,462),(314,470),(300,472),(288,476),(x+1,479)],"pantolon") for t in (G,"kol")]
# bekleme: askının üst yarısı kol, ortası gömlek katmanında kalmış. 4. sayı üçlüsü: en çok doygunluk, en az ve en çok parlaklık
for i in range(18): TASI[f"idle:{i}"]=[(t,[(122,84),(136,84),(147,92),(156,104),(156,112),(147,112),(145,106),(138,100),(122,98)],"onluk",(.35,.04,.36)) for t in ("kol",G)]+[(t,(147,106,157,131),"onluk",(.42,.04,.36)) for t in ("kol",G)]
ASKI={"attack_1:2":(226,324,290,370),"attack_1:3":(226,324,290,370),"attack_1_rec:0":(222,324,290,370),"attack_1_rec:1":(226,324,290,370),"attack_2:1":(195,318,262,352),"attack_2:2":(204,325,262,372),"attack_2:3":(195,320,262,366),
      "attack_2_rec:0":(190,313,250,352),"attack_2_rec:1":(188,313,245,350),"attack_3:2":(224,350,292,415),"attack_3:3":(224,350,292,415),"attack_3_rec:0":(224,350,292,415),"attack_3_rec:1":(222,335,282,392),"attack_3_rec:2":(200,325,262,385),
      "heavy_windup:1":None,"heavy_windup:2":None,"heavy:2":(206,345,262,408),"heavy:3":(206,345,262,408),"heavy_rec:0":(206,345,262,408),"heavy_rec:1":(206,335,262,408),"heavy_rec:2":(195,320,262,366),"heavy_rec:3":(190,313,250,352),
      "plunge_rec:0":(224,350,292,415),"plunge_rec:1":(222,335,282,392),"plunge_rec:2":(200,325,262,385),"ledge_climb:2":None}          # kutu: kol katmanından da al (bileklik de koyu, o yüzden sınırlı); None: yalnız gömlekten
# yeni koşu (kosu3): askı omuzdan önlüğe; kutu yaka gölgesini ve bilekliği dışarıda tutar
DAR={7:(148,92,172,108),8:(148,94,183,150),9:(148,96,180,150),10:(148,96,179,150),11:(148,96,178,150),12:(148,94,178,148),13:(146,92,177,146),14:(146,88,176,142),15:(144,86,175,140),16:(144,84,174,138),17:(142,82,172,138),18:(142,80,170,134),19:(142,80,169,132),20:(140,80,167,132),
     21:(140,80,167,132),22:(140,82,167,135),23:(140,84,168,137),24:(140,88,168,138),25:(142,92,171,142),26:(144,94,172,144),27:(145,96,174,148),28:(146,98,176,150),29:(148,98,179,150),30:(148,96,179,150),31:(150,94,182,150),32:(152,92,184,150),33:(150,88,174,104)}
ASKI.update({f"kosu3:{i}":b for i,b in DAR.items()}); YASAK.update({f"kosu3:{i}":[(95,166,175,215)] for i in range(38)})     # kuşağın altındaki etek gömleğindir
YASAK["kosu3:9"]+=[(125,150,146,165)]     # gömleğin alt ucu
# yeni koşu: arkadaki bilekliğin kuşağa yakın şeridi gömlek katmanında kalmış (koyu deri; gömlek orada parlak)
BILEK={3:[(123,150),(128,152),(129,158),(127,166),(127,168),(121,173),(116,178),(113,180),(113,165),(123,165)],4:[(123,148),(130,148),(131,152),(129,158),(127,162),(127,168),(122,172),(118,176),(118,170),(123,165)],5:[(123,146),(131,146),(131,154),(130,158),(127,164),(126,170),(122,173),(120,173),(122,160)],
       6:[(113,153),(131,149),(131,156),(130,161),(127,166),(125,174),(121,172),(117,164),(112,156)],7:[(120,160),(132,157),(134,161),(130,164),(127,170),(127,175),(123,172),(121,166)],33:[(122,154),(137,147),(137,156),(136,159),(134,163),(132,171),(130,170),(127,164),(123,158)],
       34:[(116,148),(137,142),(138,148),(136,153),(135,157),(133,163),(131,169),(129,168),(122,160),(116,152)],35:[(126,142),(137,138),(137,143),(134,150),(134,155),(131,161),(130,167),(125,168),(127,155)],36:[(128,142),(134,145),(134,153),(133,158),(131,164),(128,166),(124,171),(122,171),(127,160)],37:[(127,150),(131,153),(132,157),(130,163),(128,166),(122,173),(120,173),(126,160)]}
TASI.update({f"kosu3:{i}":[(G,a,"uzak_kol",(1.1,0,.31))] for i,a in BILEK.items()})
TASI["kosu3:31"]=[(G,[(142,165),(144,163),(152,163),(152,167),(147,168),(142,166)],"onluk",(.30,.10,.60))]     # kuşağın üstündeki önlük ucu
TASI["kosu3:29"]=[("onluk",(127,150,134,166),G)]; TASI["kosu3:12"]=[("onluk",(122,175,131,184),G)]     # dirseğin arkasındaki ve kuşağın altındaki gömlek parçası
TASI["kosu3:28"]=[("onluk",[(166,140),(169,140),(168,142),(167,143),(166,144),(165,145),(164,147),(163,147),(163,142),(164,141)],"kol",(1.1,.27,1))]     # askının solundaki kol kumaşı önlük katmanında kalmış
def serit(k,alan,*sinir): TASI.setdefault(k,[]).extend((t,alan,"onluk")+sinir for t in (G,"kol","uzak_kol"))      # Kor'un aydınlattığı ya da kısa askı: alanı elle
for i,a in {10:[(158,102),(164,102),(170,107),(175,113),(178,118),(177,130),(175,146),(171,146),(172,130),(172,118),(168,111),(163,107),(158,107)],14:[(160,93),(166,96),(171,104),(174,112),(175,125),(174,140),(169,140),(169,112),(165,104),(158,97)],
            29:[(158,100),(165,102),(171,108),(175,115),(176,128),(175,146),(170,146),(171,130),(171,118),(168,111),(162,106),(156,106)],31:[(160,98),(167,100),(174,106),(179,114),(181,122),(181,145),(176,145),(177,130),(176,118),(172,110),(166,105),(158,104)]}.items(): serit(f"kosu3:{i}",a,(1.1,0,.30)); serit(f"kosu3:{i}",a,(.30,0,.60))
serit("attack_1:0",[(204,321),(210,321),(210,358),(203,358),(203,338)]); serit("attack_1:0",[(237,334),(243,336),(243,346),(241,350),(241,358),(236,358),(237,346)])
serit("attack_1:1",[(213,324),(220,324),(220,342),(221,358),(213,358)]); serit("attack_1:1",[(246,326),(251,330),(251,352),(250,358),(245,358),(246,342)])
serit("attack_2_rec:2",[(226,314),(230,314),(230,326),(233,338),(233,358),(224,358),(224,330)]); serit("attack_2_rec:2",[(257,326),(260,328),(262,334),(260,343),(259,352),(258,360),(253,360),(255,350),(255,342),(257,334)])
serit("attack_3:0",[(220,320),(227,320),(227,354),(219,354),(218,340)]); serit("attack_3:0",[(254,326),(256,326),(259,334),(259,343),(257,351),(255,360),(250,360),(251,350),(252,342),(255,334)])
serit("attack_3:1",[(238,328),(243,332),(245,344),(245,349),(243,354),(242,364),(237,364),(239,354),(240,346),(239,338)]); serit("attack_3:1",[(266,334),(269,334),(268,343),(267,352),(267,359),(265,366),(262,366),(264,356),(264,342)])
serit("heavy_windup:3",[(198,321),(204,324),(208,326),(212,331),(215,337),(217,344),(211,344),(209,338),(205,332),(200,328)])
serit("heavy:1",[(203,386),(205,376),(208,364),(210,352),(218,344),(231,334),(234,337),(222,347),(217,354),(213,362),(211,372),(208,386)],(1.1,0,.285))
serit("plunge_rec:3",[(221,321),(231,321),(235,327),(238,334),(240,342),(238,351),(236,360),(230,360),(230,342),(228,334),(224,327)])
serit("ledge_climb:3",[(258,452),(261,456),(263,464),(262,474),(256,476),(256,468),(257,460)],(1.1,0,.285)); serit("ledge_climb:4",[(266,404),(270,406),(271,414),(271,424),(270,432),(267,432),(266,414)],(1.1,0,.345))
serit("run_start:0",[(158,95),(163,100),(168,105),(171,112),(172,120),(172,136),(167,136),(167,118),(165,108),(160,102)]); serit("run_start:0",[(138,112),(138,106),(146,97),(158,95),(164,99),(160,103),(152,101),(147,102),(141,109)],(1.1,0,.285))
serit("run_start:1",[(150,98),(157,95),(163,99),(168,106),(170,112),(171,120),(171,136),(165,136),(166,122),(165,112),(162,106),(158,101),(152,100)])
# ikinci bakış (24 Aralık): yakanın arkası ve göğsün ön kenarı kurşuni kalmıştı, ikisi de gömlektir; iki karede askı al kalmıştı; önlüğün üst kenarı
def al(k,alan): YASAK.setdefault(k,[]).append(alan); TASI.setdefault(k,[]).append(("onluk",alan,G))
KOYU_=(1.1,0,.30); GRI=(.30,0,.45)
al("attack_2:0",[(225,314),(241,314),(246,334),(241,336),(237,333),(233,330),(229,329),(225,329)]); al("attack_2:0",(256,330,272,380)); serit("attack_2:0",[(221,330),(230,330),(234,331),(238,334),(242,337),(247,343),(246,345),(243,344),(239,341),(236,338),(230,337),(222,335)],KOYU_)
ASKI["attack_2:4"]=(200,322,262,356); al("attack_2:4",(196,356,214,392)); serit("attack_2:4",[(238,336),(243,340),(246,344),(247,350),(248,357),(246,357),(243,350),(241,344),(238,340)],KOYU_); al("attack_3_rec:3",(255,345,268,372))
for k in ("attack_3_rec:2","plunge_rec:2"): al(k,[(236,322),(252,322),(254,343),(250,340),(246,337),(242,334),(237,333)])
for z in (KOYU_,GRI): serit("attack_3_rec:3",[(214,328),(222,326),(229,327),(234,332),(237,338),(239,345),(240,353),(237,353),(235,346),(233,340),(229,335),(224,331),(216,331)],z)
al("jump_land:3",[(162,155),(173,155),(173,172),(168,172),(167,168),(165,164),(162,160)]); al("jump_land:3",[(140,156),(153,156),(156,163),(158,167),(140,168)])
al("jump_land:4",[(147,122),(162,122),(162,144),(159,144),(157,140),(154,135),(150,132),(147,131)])
al("jump_rise:0",[(126,112),(146,112),(146,121),(141,121),(134,127),(126,128)]); al("ledge_climb:2",[(146,500),(166,500),(166,510),(161,510),(154,516),(146,518)]); al("ledge_climb:1",(156,538,172,550))
for z in (KOYU_,GRI): serit("jump_rise:0",[(140,121),(146,121),(152,126),(157,133),(161,141),(157,145),(153,139),(150,133),(145,127),(140,124)],z)
al("heavy_windup:3",(218,314,246,338)); al("heavy:0",(253,330,264,370)); TASI.setdefault("heavy:0",[]).append((G,[(236,357),(244,359),(254,363),(254,369),(240,365)],"onluk"))
for k in ("attack_2_rec:0","heavy_rec:3"): TASI.setdefault(k,[]).append((G,[(243,361),(257,361),(257,372),(251,371),(244,365)],"onluk"))
for k,u,v in (("jump_rise:0",0,0),("ledge_climb:2",20,389)):       # dirseğin altından görünen sırt: gömlek (kol ve önlük katmanında kalmış)
    al(k,[(137+u,184+v),(151+u,184+v),(150+u,191+v),(148+u,193+v),(137+u,193+v)]); TASI[k].append(("kol",[(138+u,185+v),(142+u,182+v),(145+u,180+v),(148+u,178+v),(151+u,176+v),(155+u,174+v),(155+u,176+v),(152+u,184+v),(151+u,187+v),(138+u,187+v)],G,(1.1,0,.44)))
for z in (KOYU_,GRI): serit("jump_rise:1",[(140,129),(146,129),(151,133),(151,138),(146,136),(141,133)],z); serit("jump_rise:2",[(141,131),(147,131),(152,135),(152,140),(147,138),(142,135)],z)
al("jump_fall:5",[(143,90),(153,90),(153,104),(150,102),(147,100),(144,99)])
for k,a in (("jump_rise:1",[(138,191),(150,187),(152,188),(146,199),(138,199)]),("jump_rise:2",[(138,197),(149,191),(151,192),(146,202),(138,202)])): al(k,a); TASI[k].append(("kol",a,G,(1.1,0,.40)))
al("attack_2_rec:1",(252,326,262,362)); TASI.setdefault("attack_2_rec:1",[]).append((G,[(233,358),(254,358),(254,367),(240,367)],"onluk"))
TASI["attack_3:1"].append((G,(260,376,273,403),"uzak_kol"))
# yatarken askı omzun çevresini dolanır; sol yarısı kol katmanında kalmış
serit("death:8",[(253,498),(238,500),(227,505),(220,512),(218,522),(219,531),(223,539),(226,541),(225,533),(223,523),(226,515),(233,508),(243,505),(253,505)])
serit("death:9",[(248,501),(232,504),(220,510),(213,520),(210,532),(212,541),(220,546),(221,541),(217,532),(219,522),(226,513),(236,509),(248,507)])
serit("death:10",[(245,501),(230,504),(219,512),(212,522),(210,534),(212,541),(218,545),(219,541),(216,533),(218,523),(224,514),(234,508),(246,507)])
# duvarda uzak omzun askısı da görünür; bazı karelerde gömlekte kalmıştı (oynarken renk titrerdi)
serit("wall_catch:0",[(319,185),(321,183),(323,185),(325,192),(326,198),(327,206),(318,206),(318,190)]); serit("wall_catch:0",[(318,205),(328,205),(328,214),(318,214)])
serit("wall_catch:1",[(326,193),(328,193),(328,204),(326,204)])
serit("wall_catch:2",[(337,239),(339,239),(339,248),(337,248)]); serit("wall_catch:3",[(341,239),(344,239),(344,251),(341,251)])
serit("wall_catch:4",[(332,214),(335,214),(336,222),(336,246),(333,246),(333,228),(331,221)])
serit("wall_catch:5",[(323,198),(328,198),(327,203),(328,212),(329,216),(329,226),(324,226),(324,214),(323,206)])
al("wall_catch:6",[(286,181),(298,181),(298,197),(294,197),(292,194),(291,192),(289,190),(288,188),(287,185)]); al("wall_catch:6",[(314,183),(323,183),(322,189),(320,190),(319,196),(314,196)])
for k,dx,dy in (("wall_kick:0",0,0),("wall_kick:1",-22,32)):
    serit(k,[(x+dx,y+dy) for x,y in ((197,203),(200,203),(201,208),(200,214),(198,216),(196,217),(195,222),(195,231),(193,231),(193,214),(195,210),(196,206))])
    TASI[k].append((G,(192+dx,231+dy,198+dx,238+dy),"onluk",(.30,0,1.1)))
for i in range(3): TASI.setdefault(f"wall_hold:{i}",[]).append(("onluk",(312,174,321,192),G,(1.1,.38,1.1)))      # yakanın ışıklı ucu
# Kor'un ortasına göre: uzak omzun askısı (düşüş, yükseliş, bekleme) ve bekleme ile dash'te yakanın açıklığındaki ten (boyuna bağlı olmadığı için gömlekte kalmıştı)
KOR_={"idle":[(168,113),(167,114),(167,114),(166,114),(166,114)]+[(165,115)]*2+[(165,116)]*7+[(165,117)]+[(166,117)]*3,"jump_fall":[(176,150),(176,146),(176,142),(176,129),(177,125),(177,123)],"jump_rise":[None]*3+[(174,149),(175,152),(175,154)]}
DUSUS_=[(5,-18),(8,-18),(9,-12),(9,-8),(10,-3),(11,2),(12,6),(12,13),(7,13),(7,4),(6,-2),(5,-6),(5,-10),(4,-13)]; DURUS_=[(2,-16),(5,-16),(6,-10),(8,-5),(9,0),(9,6),(9,15),(4,15),(4,9),(6,5),(6,-4),(4,-8),(2,-12)]
for ad_,m_ in KOR_.items():
    for i_,o_ in enumerate(m_):
        if not o_: continue
        a_=[(x+o_[0],y+o_[1]) for x,y in (DURUS_ if ad_=="idle" else DUSUS_)]
        for t_ in (G,"uzak_kol"):
            for z_ in ((1.1,0,.26),(.50,0,.44)): TASI.setdefault(f"{ad_}:{i_}",[]).append((t_,a_,"onluk",z_))
        if ad_=="idle": TASI[f"idle:{i_}"].append((G,(o_[0]-12,o_[1]-22,o_[0]-1,o_[1]-7),"bas",(.60,.70,1.1)))
TASI.setdefault("dash:0",[]).append((G,(222,154,229,166),"bas",(.60,.70,1.1)))
for i_,(ox,oy),a_ in ((0,(182,216),[(10,-20),(14,-22),(14,-13),(12,-11),(11,-6),(8,-5),(8,-9),(9,-14)]),(1,(182,219),[(11,-20),(15,-21),(15,-14),(13,-11),(12,-6),(9,-5),(9,-12)]),(2,(183,216),[(10,-20),(14,-21),(14,-14),(13,-11),(12,-6),(8,-5),(8,-11),(9,-15)]),(3,(181,193),[(8,-19),(12,-21),(12,-6),(9,-5),(7,-9),(7,-14)])):
    for t_ in (G,"uzak_kol"): TASI.setdefault(f"jump_land:{i_}",[]).append((t_,[(x+ox,y+oy) for x,y in a_],"onluk",(.66,0,.48)))
al("wall_kick:4",[(264,212),(266,204),(271,199),(277,199),(277,210),(268,211)]); al("wall_kick:5",[(248,177),(249,170),(252,165),(257,165),(259,172),(255,175),(250,176)])
# LEKE: kendi gövdesinden kopuk, yanlış katmanda kalmış küçük parçalar (eski katman, parçanın bütünüyle içinde kaldığı kutu, yeni katman); kahve kaynakta görünmüyordu, renkli boyada sırıttı
LEKE={"run_start:0":[("cizme",(167,236,169,238),"onluk"),("pantolon",(178,262,185,262),"onluk")],"jump_rise:5":[("pantolon",(139,219,144,223),"onluk"),("bas",(167,146,170,147),G)],
 "jump_fall:0":[("pantolon",(137,214,143,218),"onluk")],"jump_fall:5":[("bas",(167,114,172,117),G),("pantolon",(147,195,148,198),"onluk")],
 "jump_land:0":[("pantolon",(163,259,173,267),"kusak"),("bas",(177,207,180,208),G)],"jump_land:1":[("bas",(175,209,181,211),G)],"jump_land:3":[("pantolon",(170,297,172,299),"onluk"),("bas",(175,184,178,185),G)],
 "attack_1:1":[("onluk",(178,459,180,468),"pantolon")],"attack_1:2":[("onluk",(331,329,341,331),"kol")],"attack_1:3":[("onluk",(197,449,202,456),"pantolon")],
 "attack_3:1":[("pantolon",(183,454,186,458),"kusak")],"attack_3:3":[("onluk",(231,503,233,505),"pantolon")],"air_attack:0":[("onluk",(326,403,329,405),"pantolon")],"air_attack:1":[("onluk",(318,409,321,410),"pantolon")],
 "air_attack:5":[("pantolon",(193,357,207,362),"kusak")],"plunge:1":[("onluk",(198,439,205,449),"pantolon"),("pantolon",(225,354,231,359),"kusak")],"plunge:2":[("onluk",(194,466,199,474),"pantolon")],
 "plunge:3":[("pantolon",(188,358,195,369),"kusak")],"plunge_land:0":[("onluk",(320,493,323,495),"pantolon")],"plunge_land:2":[(G,(284,468,285,471),"pantolon")],
 "plunge_rec:3":[(t,a,"onluk") for t in ("kol","uzak_kol") for a in ((224,407,230,412),(238,418,241,419))],"hurt:0":[("onluk",(310,446,316,451),"pantolon")],"hurt:1":[(G,(259,368,261,370),"onluk")],
 "hurt:3":[("pantolon",(245,421,248,423),"kusak")],"death:1":[(G,(385,324,387,326),"onluk")],"death:3":[("onluk",(391,517,404,524),"pantolon")],"ledge_climb:3":[("onluk",(180,514,184,518),"kusak")],
 "ledge_climb:7":[("pantolon",(313,398,323,402),G)],"ledge_climb:9":[(G,(306,309,307,311),"onluk")],"wall_catch:0":[("onluk",(265,179,269,180),"kol")],"wall_hold:8":[("pantolon",(281,275,287,292),"kin")]}
for i_,a_ in ((2,(134,84,137,86)),(4,(133,85,137,86)),(5,(133,84,137,87)),(6,(134,84,136,86)),(15,(133,89,135,93))): LEKE[f"idle:{i_}"]=[("onluk",a_,G)]      # yakanın arka ucu
TASI.setdefault("heavy:3",[]).append(("onluk",[(273,480),(291,484),(291,495),(263,495),(265,492),(269,489),(272,485)],"pantolon"))      # önlüğün ucuyla çizme arasındaki bacak
TASI.setdefault("wall_hold:8",[]).append(("kusak",[(282,265),(288,265),(287,276),(280,276)],"kin"))      # öteki iki karedeki gibi: kuşağın ardındaki kın
# Kabzayla kuşak arasındaki boşluk (duvar): üstte önlüğün gri ucu, altta kın; wall_catch 6 ve wall_hold'daki gibi. Yakalamada pantolon sanılmıştı, renk karede karede değişiyordu
for i_,a_,b_ in ((1,[(276,262),(286,262),(284,270),(283,279),(281,279),(279,272),(276,268)],(271,261,285,295)),(2,[(296,297),(305,297),(303,304),(301,309),(299,309),(298,303)],(295,297,304,313)),
 (3,[(299,302),(308,302),(306,308),(305,313),(302,313),(300,307)],(297,301,307,320)),(4,[(292,292),(301,292),(299,298),(298,302),(295,302),(293,297)],(290,291,299,309)),
 (5,[(281,274),(291,274),(289,281),(287,287),(284,287),(282,280)],(278,274,290,303))): TASI.setdefault(f"wall_catch:{i_}",[]).extend([("pantolon",a_,"onluk"),("pantolon",b_,"kin")])
TASI.setdefault("wall_hold:6",[]).extend([("kusak",[(279,269),(287,269),(287,278),(278,278)],"kin"),("pantolon",(281,276,287,297),"kin")])
LEKE["wall_catch:5"]=[("kusak",(276,290,280,297),"kin")]; LEKE["wall_hold:2"]=[("pantolon",(280,298,284,305),"kin")]; LEKE["wall_hold:3"]=[("pantolon",(280,290,286,306),"kin")]
LEKE["death:4"]=[("pantolon",(375,445,397,454),"kusak")]; LEKE["death:7"]=[("pantolon",(363,451,373,460),"kusak")]; TASI.setdefault("death:5",[]).append(("pantolon",(373,447,387,476),"onluk"))


def lekeler(k,K):
    if k not in LEKE: return 0
    W=ustteki(K); P={t:im.load() for t,im in K.items()}; n_=0
    for eski,(a,b,c,d),yeni in LEKE[k]:
        C={n for n,(t,_) in W.items() if t==eski and a-1<=n[0]<=c+1 and b-1<=n[1]<=d+1}
        for G_ in parcalar(C):
            if any(not (a<=x<=c and b<=y<=d) for x,y in G_): continue
            if yeni not in K: K[yeni]=Image.new("RGBA",K[eski].size); P[yeni]=K[yeni].load()
            for n in G_: P[yeni][n]=W[n][1]+(255,); P[eski][n]=(0,0,0,0); n_+=1
    return n_


def duzelt(ad,i,K):
    k=f"{ad}:{i}"; boy=next(iter(K.values())).size; U=ustteki(K); Y=[icinde(a,boy) for a in YASAK.get(k,()) if not isinstance(a,str)]; alma=[a for a in YASAK.get(k,()) if isinstance(a,str)]; K={t:im.copy() for t,im in K.items()}; P={t:im.load() for t,im in K.items()}; n_=0; gitti=set()
    def tasi(n,yeni):
        eski,c=U[n]
        if yeni not in K: K[yeni]=Image.new("RGBA",boy); P[yeni]=K[yeni].load()
        P[yeni][n]=c+(255,)
        if yeni!="onluk" or eski!="gomlek": P[eski][n]=(0,0,0,0)       # önlüğün altında gömlek durur; ötekiler eski yerinden kalkar
    T=[(q[0],icinde(q[1],boy),q[2],q[3:]) for q in TASI.get(k,())]
    for n in onluk(U,lambda n: any(f(n) for f in Y),alma): tasi(n,"onluk"); n_+=1; gitti.add(n)
    if k in ASKI:
        izin=icinde(ASKI[k],boy) if ASKI[k] else lambda n: False
        baska=[f for e,f,y,_ in T if y!="onluk"]                   # elle başka katmana verilen yer askı değildir
        for n in aski(U,izin,ad=="kosu3"):
            if n not in gitti and not any(f(n) for f in baska): tasi(n,"onluk"); n_+=1; gitti.add(n)
    for n in () if k in BOYUN_YOK else boyun(U):
        if n not in gitti: tasi(n,"bas"); n_+=1; gitti.add(n)
    for e,f,y,sinir in T:
        for n,(t,c) in U.items():
            if t==e and f(n) and n not in gitti and (not sinir or hsv(c)[1]<sinir[0][0] and sinir[0][1]<=hsv(c)[2]<=sinir[0][2]): tasi(n,y); n_+=1; gitti.add(n)
    def onde():                                                 # görünen renk aynı kalmalı: taşınanın önüne çıkan gizli piksel kalkar
        for n,(t,c) in U.items():
            for y in reversed(SIRA):
                if y in P and P[y][n][3]>127:
                    if P[y][n][:3]==c: break
                    P[y][n]=(0,0,0,0)
    onde(); m_=lekeler(k,K)
    if m_: P={t:im.load() for t,im in K.items()}; onde(); n_+=m_
    return {t:K[t] for t in SIRA if t in K},n_
