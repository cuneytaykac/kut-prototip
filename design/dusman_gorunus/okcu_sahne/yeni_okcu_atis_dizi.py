# Yeni okçunun atışı, oyun süresinde: germe 800 ms, bırakış 60, toparlanma 640. A: geldiği gibi. B: el önce sadağa gider (22-17 tersten), ok sadaktan gelmiş okunur.
from PIL import Image, ImageDraw, ImageFont, ImageChops
A=[(2,60),(3,70),(4,70),(5,70),(6,70),(7,70),(8,60),(9,50),(10,50),(11,50),(12,50),(13,50),(14,80)]
B=[(24,40),(22,40),(21,40),(20,40),(19,40),(18,50),(17,70),(7,40),(8,50),(9,50),(10,50),(11,50),(12,60),(13,60),(14,120)]
SON=[(15,60),(16,60),(17,60)]+[(k,50) for k in range(18,27)]+[(27,35),(28,35)]
if __name__=="__main__":
    import sys
    assert sum(t for _,t in A)==sum(t for _,t in B)==800 and sum(t for _,t in SON)==700
    im=Image.open("kaynak/yeni_okcu_atis_v1.gif"); K=[]
    for k in range(30):
        im.seek(k); f=im.convert("RGB")
        if k==15: f.paste(f.getpixel((15,15)),(450,0,640,360))          # uçan oku oyun çizer
        r,g,b=f.split(); m=ImageChops.multiply(ImageChops.subtract(g,r).point(lambda v:255 if v>18 else 0),ImageChops.subtract(g,b).point(lambda v:255 if v>12 else 0)).point(lambda v:255-v)
        q=f.convert("RGBA"); q.putalpha(m); q=q.crop((140,0,560,360)); o=170/307.5; q=q.resize((round(420*o),round(360*o)),Image.BOX); q.putalpha(q.getchannel("A").point(lambda v:255 if v>90 else 0)); K.append(q.resize((q.width*3,q.height*3),Image.NEAREST))
    W,H=720,660; alt=max(k.getbbox()[3] for k in K); F=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",24)
    def ac(D): return [k for k,t in [(29,400)]+D+SON+[(29,300)] for _ in range(round(t/10))]
    a,b=ac(A),ac(B); at=(400+800)//10
    def panel(k,yazi,z):
        p=Image.new("RGB",(W,H),(226,170,82)); d=ImageDraw.Draw(p); d.rectangle((0,590,W,H),fill=(92,62,44)); d.rectangle((0,590,W,599),fill=(150,112,62)); p.paste(K[k],(0,599-alt),K[k])
        if 0<=z-at<16: x=430+(z-at)*22; y=599-alt+round(124*170/307.5*3); d.rectangle((x,y-2,x+110,y),fill=(74,48,36)); d.polygon([(x+110,y-6),(x+128,y-1),(x+110,y+4)],fill=(170,176,190))
        d.rectangle((0,0,W,42),fill=(28,20,20)); d.text((12,5),yazi,font=F,fill=(250,235,205)); return p
    out=[]
    for z in range(0,len(a),4): s=Image.new("RGB",(W*2+8,H)); s.paste(panel(a[z],"1: geldiği gibi",z),(0,0)); s.paste(panel(b[z],"2: eli önce sadağa gider",z),(W+8,0)); out.append(s)
    q=out[0].quantize(200); g=[o.quantize(palette=q,dither=0) for o in out]; g[0].save("yeni_okcu_atis_1_ve_2.gif",save_all=True,append_images=g[1:],duration=40,loop=0,disposal=1); print(len(g))
    s=Image.new("RGB",(8*360,2*330)); 
    for n in range(16): i=(40+n*8); s.paste(panel(b[i],str(b[i]),i).resize((360,330),Image.NEAREST),((n%8)*360,(n//8)*330))
    s.resize((1920,440),Image.LANCZOS).save(sys.argv[1]+"/b_dizi.png")
