# Baltalı v1 -> yürüyüş isteğinin eki: düz yeşil 1280x720, zırh okçuya yakın koyulukta, çevresi boş. Proje kökünden: python -X utf8 -B <bu dosya>
from PIL import Image
K="design/dusman_gorunus/kormos_sahne/"
Y=(88,144,89); TON=(.75,.77,.80); BOY=500
v=Image.open(K+"kaynak/kormos_gorunus_v1.jpg").convert("RGB"); w,h=v.size; p=v.load()
g=p[20,20]
def yesil(c): return c[1]-max(c[0],c[2])          # figürde yeşil baskın piksel yok
m=Image.new("L",v.size); q=m.load(); t=yesil(g)
for y in range(h):
    for x in range(w):
        q[x,y]=max(0,min(255,round(255*(1-(yesil(p[x,y])-6)/(t-14)))))
        a=q[x,y]/255
        c=p[x,y] if a>.98 else tuple(max(0,min(255,round((p[x,y][i]-g[i]*(1-a))/max(a,.05)))) for i in range(3))
        if a<=.98: c=(c[0],min(c[1],max(c[0],c[2])),c[2])
        p[x,y]=tuple(round(c[i]*TON[i]) for i in range(3))
kes=m.point(lambda a:255 if a>150 else 0)
kutu=kes.getbbox(); print("figur",kutu)
f=v.crop(kutu); a=kes.crop(kutu); s=BOY/f.height; b=(round(f.width*s),BOY)
f=f.resize(b,1); a=a.resize(b,1).point(lambda z:255 if z>127 else 0)
o=Image.new("RGB",(1280,720),Y); o.paste(f,((1280-b[0])//2,(720-BOY)//2+30),a); o.save(K+"yuruyus_referans.png"); print(b)
