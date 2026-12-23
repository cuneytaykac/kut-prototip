# Kareleri şeride dizer, ölçer. python diz.py <bolgeler.js'in yazdığı klasör>
import sys,math,os
from functools import lru_cache
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
K=sys.argv[1]; C=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); W,H=640,360
AD={'h1':'Kül Bozkırı','h2':'Kül Bozkırı','orman':'Kemik Ormanı','irmak':'Kara Irmak','yurt_bal':'Ruhlar Yurdu','yurt_mor':'Ruhlar Yurdu','saray':'Demir Saray'}
A=['h1','orman','irmak','yurt_bal','saray']; B=['h2','orman','irmak','yurt_mor','saray']; ZE=(24,23,28); YA=(236,230,220); SO=(160,154,150)
F=lambda n,k='georgiab.ttf':ImageFont.truetype('C:/Windows/Fonts/'+k,n)
ac=lambda ad:Image.open(os.path.join(K,ad+'.png')).convert('RGB').resize((W,H),Image.BOX)
kare={k:ac(k) for k in AD}; arka={k:ac(k+'_arka') for k in AD}; maske={k:Image.open(os.path.join(K,k+'_maske.png')).convert('RGB').resize((W,H),Image.BOX) for k in AD}
def yaz(d,x,y,t,f,c=YA): d.text((x,y),t,font=f,fill=c,anchor='mm')
def serit(L,ara=10,ken=16,yz=88,pt=46):
    o=Image.new('RGB',(5*W+4*ara+2*ken,ken+H+yz),ZE); d=ImageDraw.Draw(o)
    for i,k in enumerate(L): x=ken+i*(W+ara); o.paste(kare[k],(x,ken)); yaz(d,x+W//2,ken+H+yz//2-2,AD[k],F(pt))
    return o
sA,sB=serit(A),serit(B); sA.save(os.path.join(C,'serit_A.png')); sB.save(os.path.join(C,'serit_B.png'))
b1,b2=serit(A,yz=104,pt=62),serit(B,yz=104,pt=62); bs=96; o=Image.new('RGB',(b1.width,2*(b1.height+bs)+20),ZE); d=ImageDraw.Draw(o)
for i,(s,t) in enumerate(((b1,'A   Kül Bozkırı mor'),(b2,'B   Kül Bozkırı küllü altın'))): y=i*(b1.height+bs+20); d.text((18,y+bs//2+8),t,font=F(66),fill=(255,214,150),anchor='lm'); o.paste(s,(0,y+bs))
o.save(os.path.join(C,'karsilastirma.png'))
# telefon: aynı kareler dikey, A solda B sağda
o=Image.new('RGB',(2*W+3*14,110+5*(H+76)+8),ZE); d=ImageDraw.Draw(o)
for j,(L,t) in enumerate(((A,'A · mor'),(B,'B · altın'))):
    x=14+j*(W+14); yaz(d,x+W//2,56,t,F(62),(255,214,150))
    for i,k in enumerate(L): y=110+i*(H+76); o.paste(kare[k],(x,y)); yaz(d,x+W//2,y+H+36,AD[k],F(46))
o.save(os.path.join(C,'karsilastirma_telefon.png'))
# ---------------------------------------------------------------- ölçüm (CIELAB)
@lru_cache(None)
def lab(c):
    r,g,b=[(v/255/12.92 if v/255<=.04045 else ((v/255+.055)/1.055)**2.4) for v in c]; f=lambda t:t**(1/3) if t>.008856 else 7.787*t+16/116
    x,y,z=f((.4124*r+.3576*g+.1805*b)/.95047),f(.2126*r+.7152*g+.0722*b),f((.0193*r+.1192*g+.9505*b)/1.08883); return 116*y-16,500*(x-y),200*(y-z)
def ort(P): n=len(P); return [sum(p[i] for p in P)/n for i in range(3)]
hue=lambda a,b:math.degrees(math.atan2(b,a))%360
print('KARAKTER: açıklık (L*, 0-100) figür / arkası / fark ; kenar: siluet kenarının açıklık ya da renk farkı 15 üstü olan payı')
for k in AD:
    P=kare[k].load(); R=arka[k].load()
    for i,(ad,cn) in enumerate((('çırak',0),('Körmös',1),('domuz',2))):
        m=maske[k].getchannel(cn).point(lambda v:255 if v>127 else 0); bb=m.getbbox()
        if not bb: continue
        x0,y0,x1,y1=[max(0,bb[0]-8),max(0,bb[1]-8),min(W,bb[2]+8),min(H,bb[3]+2)]; M=m.load(); g=m.filter(ImageFilter.MaxFilter(13)).load(); zem=868//3-1
        fi=[lab(P[x,y]) for y in range(y0,y1) for x in range(x0,x1) if M[x,y]]; ar=[lab(R[x,y]) for y in range(y0,min(y1,zem)) for x in range(x0,x1) if g[x,y] and not M[x,y]]
        kn=[]
        for y in range(y0,min(y1,zem)):
            for x in range(x0+3,x1-3):
                if M[x,y]:
                    for dx,dy in((1,0),(-1,0),(0,-1)):
                        if not M[x+dx,y+dy]: a,b=lab(P[x-dx,y-dy] if M[x-dx,y-dy] else P[x,y]),lab(R[x+2*dx,y+2*dy]); kn.append((abs(a[0]-b[0]),math.dist(a,b)))
        a,b=ort(fi),ort(ar); print(f'  {k:9}{ad:7} L {a[0]:4.0f} / {b[0]:4.0f} / fark {abs(a[0]-b[0]):4.0f} | kenar: açıklık {100*sum(q[0]>15 for q in kn)/len(kn):3.0f}%, renkle birlikte {100*sum(q[1]>15 for q in kn)/len(kn):3.0f}%')
print('KARE ORTALAMASI: açıklık, doygunluk, ton açısı, sıcaklık (artı sıcak, eksi soğuk)'); OZ={}
for k in AD:
    q=arka[k].crop((0,0,W,289)).resize((160,72),Image.BOX); D=[lab(c) for c in q.get_flattened_data()]; L,a,b=ort(D); cr=sum(math.hypot(p[1],p[2]) for p in D)/len(D); OZ[k]=(L,cr,hue(a,b),a*math.cos(math.radians(55))+b*math.sin(math.radians(55))); print(f'  {k:9} açıklık {L:4.0f}  doygunluk {cr:4.0f}  ton {OZ[k][2]:4.0f}  sıcaklık {OZ[k][3]:+4.0f}')
print('KOMŞULAR (eşik: ton 30 derece, açıklık 8, doygunluk 8, sıcaklık 12)')
for n,L in(('A',A),('B',B)):
    for p,q in zip(L,L[1:]):
        a,b=OZ[p],OZ[q]; t=abs((a[2]-b[2]+180)%360-180); f=[('ton',t,30),('açıklık',abs(a[0]-b[0]),8),('doygunluk',abs(a[1]-b[1]),8),('sıcaklık',abs(a[3]-b[3]),12)]; print(f'  {n} {p:9}-{q:9}',' '.join(f'{x} {v:.0f}{"+" if v>=e else "-"}' for x,v,e in f),'| ayrılan',sum(v>=e for _,v,e in f))
# ---------------------------------------------------------------- denetim sayfası
DM=(('ateş',(255,140,40)),('şimşek',(255,225,74)),('buz',(159,220,255)),('saldırı',(38,190,196))); w,h=W,H; TUM=['h1','h2','orman','irmak','yurt_bal','yurt_mor','saray']
GOK={'saray':(306,30),'irmak':(128,80),'orman':(236,44)}   # lekeler ağaca, köprüye, dağa değil göğe düşsün
def lekeli(k):
    im=arka[k].copy(); d=ImageDraw.Draw(im); P=arka[k].load(); S=[]
    for yer,(x0,y0) in(('ova',(236,266)),('gök',GOK.get(k,(150,120)))):
        for i,(ad,c) in enumerate(DM):
            x,y=x0+i*30,y0; ar=ort([lab(P[X,Y]) for X in range(x-13,x+14) for Y in range(y-13,y+14)]); f=lab(c); S.append((yer,ad,abs(f[0]-ar[0]),math.dist(f,ar))); d.ellipse((x-9,y-9,x+9,y+9),fill=c); d.ellipse((x-4,y-4,x+4,y+4),fill=tuple(min(255,v+(255-v)*6//10) for v in c))
    return im,S
print('LEKELER: açıklık farkı / toplam renk farkı'); o=Image.new('RGB',(16+7*(w+10),60+2*(h+10)+60),ZE); d=ImageDraw.Draw(o)
BA={'h1':'1 mor (A)','h2':'1 altın (B)','orman':'2 Kemik Ormanı','irmak':'3 Kara Irmak','yurt_bal':'4 bal (A)','yurt_mor':'4 mor (B)','saray':'5 Demir Saray'}
for i,k in enumerate(TUM):
    x=16+i*(w+10); yaz(d,x+w//2,30,BA[k],F(38)); o.paste(kare[k].convert('L').convert('RGB'),(x,60)); im,S=lekeli(k); o.paste(im,(x,60+h+10)); print(f'  {k:9}',' '.join(f'{y[0]}.{a} {l:.0f}/{e:.0f}' for y,a,l,e in S))
yaz(d,o.width//2,o.height-30,'Üst sıra: gri ton. Alt sıra, ovada ve gökte soldan sağa: ateş turuncusu, şimşek sarısı, buz mavisi, saldırı turkuazı (karaktersiz)',F(34,'georgia.ttf'),SO); o.save(os.path.join(C,'denetim.png'))
