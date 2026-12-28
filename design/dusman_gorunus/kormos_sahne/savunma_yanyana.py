# İki savunma seçeneği alt alta, zamanı eşit. python -X utf8 -B savunma_yanyana.py <kontrol resmi klasörü>
import sys
from PIL import Image,ImageDraw,ImageFont
f=ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf",30)
def ac(p):
    g=Image.open(p); l=[]
    for i in range(g.n_frames): g.seek(i); l+=[g.convert("RGB").crop((60,60,960,520))]*round(g.info["duration"]/20)
    return l
A,B=ac("kormos_savunma_v1.gif"),ac("kormos_savunma_v1_iki_el.gif"); print(len(A),len(B)); assert len(A)==len(B); out=[]
for a,b in zip(A,B):
    s=Image.new("RGB",(900,926),(20,20,26)); d=ImageDraw.Draw(s)
    for j,g in enumerate((a,b)): s.paste(g,(0,j*466)); d.rectangle((640,j*466+10,888,j*466+52),fill=(20,20,26)); d.text((652,j*466+14),("1: tek el","2: iki el")[j],font=f,fill="white")
    out.append(s)
pal=out[51].quantize(220); G=[o.quantize(palette=pal,dither=0) for o in out]; G[0].save("kormos_savunma_yanyana.gif",save_all=True,append_images=G[1:],duration=20,loop=0,disposal=1)
s=Image.new("RGB",(1800,926)); [s.paste(out[k].resize((600,617)),(600*i,0)) for i,k in enumerate((36,51,57))]; s.save(sys.argv[1]+"/ks_yan.png")
