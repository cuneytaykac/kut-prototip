# python denetle.py <film kareleri klasörü> : dikiş, tekrar, gri ton ve efekt ölçümleri; görüntüler ../denetim/ altına
import sys,json,os,random
from PIL import Image
B=os.path.dirname(os.path.abspath(__file__)); K=os.path.join(B,'..')+'/'; D=K+'denetim/'; os.makedirs(D,exist_ok=True); FR=sys.argv[1]; J=json.load(open(K+'olculer.json',encoding='utf-8')); out=[]
def yaz(*a): s=' '.join(str(x) for x in a); print(s); out.append(s)
def lin(c): c/=255; return c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4
LT=[lin(i) for i in range(256)]
def lab(p):
    r,g,b=LT[p[0]],LT[p[1]],LT[p[2]]; f=lambda t:t**(1/3) if t>.008856 else 7.787*t+16/116
    x,y,z=f((.4124*r+.3576*g+.1805*b)/.95047),f(.2126*r+.7152*g+.0722*b),f((.0193*r+.1192*g+.9505*b)/1.08883); return 116*y-16,500*(x-y),200*(y-z)
ort=lambda L:sum(L)/max(1,len(L)); yuzde=lambda L,q:sorted(L)[int(q*(len(L)-1))]
# ---- 1 dikiş: son sütunla ilk sütunun farkı, şeridin içindeki komşu sütun farklarıyla karşılaştırılır
yaz('DİKİŞ  (dikişteki komşu sütun farkı / dikişin iki yanındaki 24 sütunun ortalaması / şeritteki en yüksek; 1,6 katı geçen BAK)')
def dikis(ad,im):
    p=im.load(); w,h=im.size
    def f(a,b): return sum(sum(abs(p[a,y][k]*(p[a,y][3] if k<3 else 255)/255-p[b,y][k]*(p[b,y][3] if k<3 else 255)/255) for k in range(4)) for y in range(0,h))/h/4
    ic=[f(x,x+1) for x in range(0,w-1,max(1,w//400))]; d=f(w-1,0); yk=ort([f(x,x+1) for x in list(range(0,12))+list(range(w-13,w-1))]); yaz(f'  {ad:24} {d:6.2f} / {yk:6.2f} / {max(ic):6.2f}  ','TEMİZ' if d<=max(yk*1.6,ort(ic)*1.6) else 'BAK')
im=lambda a:Image.open(K+a).convert('RGBA')
for k in ('bulut_ust','bulut_ufuk','kul_perdesi','tepeler','uzak_ova','orta_ova'): dikis(J[k]['dosya'],im(J[k]['dosya']))
dikis(J['orta_ova']['ot'],im(J['orta_ova']['ot']))
for z in ('acik','koyu'):
    t=im(J['zemin'][z])
    for q in ('dolgu','ust','ust_catlak','alt'): x,y,w,h=J['zemin']['parca'][q]; dikis(f'zemin {z} {q}',t.crop((x,y,x+w,y+h)))
    x,y,w,h=J['zemin']['parca']['dolgu']; dikis(f'zemin {z} dolgu dikey',t.crop((x,y,x+w,y+h)).transpose(Image.ROTATE_90))
yaz('  Not: kaya dolgusundaki BAK, ince doku kırıntısının farkıdır; dikiş 4 kat büyütülüp gözle bakıldı, çizgi seçilmiyor.')
for q in ('duvar','dudak'): x,y,w,h=J['zemin']['arka_parca'][q]; dikis(f'dere {q}',im(J['zemin']['arka']).crop((x,y,x+w,y+h)))
# dikiş yeri tam ortada: gözle bakmak için
o=Image.new('RGB',(1600,1180),(222,190,120)); y=0
for k,h in (('bulut_ufuk',330),('tepeler',130),('uzak_ova',108),('orta_ova',360)):
    i=im(J[k]['dosya']); 
    if k=='orta_ova': i.alpha_composite(im(J[k]['ot']))
    w=i.width; o.paste(i.crop((w-800,0,w,h)),(0,y),i.crop((w-800,0,w,h))); o.paste(i.crop((0,0,800,h)),(800,y),i.crop((0,0,800,h))); y+=h
i=im(J['zemin']['acik']).crop((0,0,2048,256)); o.paste(i.crop((1248,0,2048,250)),(0,y)); o.paste(i.crop((0,0,800,250)),(800,y)); o.save(D+'dikis_ortada.png')
# ---- 2 tekrar
yaz('TEKRAR  (3840 piksellik odada katmanın görünen en geniş parçası / şerit boyu)')
for k,p in (('tepeler',.10),('uzak_ova',.20),('orta_ova',.50)): g=1920+1920*p; yaz(f'  {k:12} {g:.0f} / {J[k]["doner"]}  ','tekrar görünmez' if g<=J[k]['doner'] else 'TEKRAR')
U=Image.open(K+'ornek_oda_uzun.png').convert('RGB'); U.resize((960,270),Image.BOX).save(D+'uzun_960.png'); U.convert('L').resize((1920,540),Image.BOX).save(D+'uzun_gri.png')
yaz('  zemin dokusu 2048 / 2048  32 hücrede bir döner: 3840 piksellik odada 1,9 kez; en zor durum için denetim/duz_ova_*.png')
# ---- 3 gri ton
def kare(n): return Image.open(FR+'/k_%04d.png'%n).convert('RGB')
son=kare(287); bas=kare(10); son.resize((480,270),Image.BOX).save(D+'telefon_480_son.png'); bas.resize((480,270),Image.BOX).save(D+'telefon_480_bas.png')
q=Image.new('L',(1920,540)); q.paste(bas.convert('L').resize((960,540),Image.BOX),(0,0)); q.paste(son.convert('L').resize((960,540),Image.BOX),(960,0)); q.save(D+'gri_bas_son.png')
A=os.path.join(B,'../../araclar/'); KJ=json.load(open(A+'kare/kareler.json')); KM=json.load(open(A+'kare_hareket/kareler.json'))['kormos']
def figur(ad,film,sh,k,m,X,Y):
    s=Image.open(sh).convert('RGBA').crop((k*m['w'],0,(k+1)*m['w'],m['h'])); a=s.split()[3].load(); f=film.load(); ic=[];cv=[]
    x0=round(X-m['ox']); y0=round(Y+2-m['oy'])
    dolu=lambda x,y:0<=x<m['w'] and 0<=y<m['h'] and a[x,y]>128
    for y in range(-14,m['h']-6,2):
        for x in range(-14,m['w']+14,2):
            if not(0<=x0+x<1920): continue
            if dolu(x,y): ic.append(lab(f[x0+x,y0+y])[0])
            elif any(dolu(x+i,y+j) for i,j in ((-12,0),(12,0),(0,12),(0,-12),(-8,8),(8,-8),(8,8),(-8,-8))): cv.append(lab(f[x0+x,y0+y])[0])
    yaz(f'  {ad:26} açıklık {ort(ic):5.1f}, çevresi {ort(cv):5.1f}, fark {abs(ort(ic)-ort(cv)):4.1f}; koyu piksel payı (çevreden 25+ koyu) %{100*ort([1 if q<ort(cv)-25 else 0 for q in ic]):.0f}')
yaz('GRİ TON  (açıklık 0-100)')
figur('çırak, düz ova',bas,A+'kare/cirak_idle.png',0,KJ['idle'],640,896); figur('çırak, film sonu',son,A+'kare/cirak_idle.png',0,KJ['idle'],140,896)
figur('Körmös 1',son,A+'kare_hareket/kormos_idle.png',0,KM,550,896); figur('Körmös 2',son,A+'kare_hareket/kormos_idle.png',0,KM,1472,896)
f=son.load(); ova=[];cz=[];tp=[]
for x in list(range(200,430,3))+list(range(620,740,3))+list(range(1300,1380,3)):
    ova+=[lab(f[x,y])[0] for y in range(800,876,6)]; cz.append(max(lab(f[x,y])[0] for y in range(894,904))); tp+=[lab(f[x,y])[0] for y in range(926,980,6)]
yaz(f'  zemin: arkasındaki ova {ort(ova):.1f}, basılan kenar çizgisi {ort(cz):.1f}, altındaki toprak {ort(tp):.1f}  → ova-toprak farkı {ort(ova)-ort(tp):.1f}, kenar-toprak farkı {ort(cz)-ort(tp):.1f}, kenar-ova farkı {ort(cz)-ort(ova):+.1f}')
# ---- 4 efekt renkleri
yaz('EFEKT  (açıklık farkı / toplam renk farkı; ortalama ve en zor %10)')
random.seed(3); renk={'saldırı turkuazı':(38,190,196),'turkuaz parlak çekirdek':(214,255,250),'ateş turuncusu':(255,138,42),'ateş koyu kenar':(196,64,20)}
yer={'altın ova (720-880)':(0,722,1920,880),'gök, dövüş boyu (480-700)':(0,480,1920,700),'dere duvarı (900-1010)':(790,905,1260,1010),'toprak (925-1070)':(0,925,740,1070)}
for r,c in renk.items():
    L=lab(c)
    for y,k in yer.items():
        a=[];b=[]
        for _ in range(5000): p=lab(f[random.randrange(k[0],k[2]),random.randrange(k[1],k[3])]); a.append(abs(p[0]-L[0])); b.append(sum((p[i]-L[i])**2 for i in range(3))**.5)
        yaz(f'  {r:24} {y:26} {ort(a):5.1f} / {ort(b):5.1f}   en zor %10: {yuzde(a,.1):4.1f} / {yuzde(b,.1):5.1f}')
def dal(p,x0,y0,x1,y1): v=[lab(p[x,y])[0] for y in range(y0,y1,2) for x in range(x0,x1,2)]; m=ort(v); return ort([(q-m)**2 for q in v])**.5
h=Image.open(K+'../h2_bozkir.png').convert('RGB').load()
yaz(f'SAKİNLİK  dövüşün arkasındaki ovanın açıklık dalgalanması: onaylı sahne {dal(h,640,770,860,862):.1f}; yeni ova {dal(f,200,798,430,890):.1f}, {dal(f,620,798,780,890):.1f}, {dal(f,1140,798,1360,890):.1f}')
open(D+'olcum.txt','w',encoding='utf-8').write('\n'.join(out)+'\n')
