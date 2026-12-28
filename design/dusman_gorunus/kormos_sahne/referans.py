# Baltalı Körmös'ün bugünkü oyun karesini sağa çevirip okçu referansının yeşiline, 1280x720'ye koyar.
from PIL import Image
R=Image.open("design/dusman_gorunus/okcu_sahne/yeni_okcu_referans.png").convert("RGB")
yesil=R.getpixel((5,5))
w=Image.open("assets/character/kormos/idle.png").convert("RGBA")
k=w.crop((0,0,w.width//4,w.height//3)); k=k.crop(k.getbbox()).transpose(0)
k=k.resize((k.width*2,k.height*2),0)
def boy(im):
    p=im.load(); ys=[y for y in range(im.height) if sum(max(abs(p[x,y][i]-yesil[i]) for i in range(3))>40 for x in range(0,im.width,2))>2]
    return ys[0],ys[-1]
ust,alt=boy(R); print("okcu",ust,alt,"kormos",k.size,yesil)
o=Image.new("RGB",R.size,yesil); o.paste(k,((1280-k.width)//2,min(alt+1,712)-k.height),k)
o.save("design/dusman_gorunus/kormos_sahne/kormos_eski_referans.png")
b=Image.new("RGB",(2560,720)); b.paste(R,(0,0)); b.paste(o,(1280,0)); b.resize((1280,360)).save("design/dusman_gorunus/kormos_sahne/iki_ek.png")
