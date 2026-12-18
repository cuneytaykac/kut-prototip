# Katmanları ekranda takıp çıkararak modülerliği gösterir. kullanım: layer_demo.py <katman_klasoru> <cikti.gif> x0 y0 x1 y1 ms
import sys,glob,os
from PIL import Image, ImageDraw, ImageFont
from split_layers import ORDER
src,out=sys.argv[1:3]; x0,y0,x1,y1,ms=map(int,sys.argv[3:8]); BG=(54,66,62)
F=ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf",17)
N=[os.path.basename(f) for f in sorted(glob.glob(src+"/kaftan/*.png"))]
def tint(q,m):
    q=q.copy(); p=q.load()
    for y in range(q.height):
        for x in range(q.width):
            if p[x,y][3]: p[x,y]=m(*p[x,y][:3])+(p[x,y][3],)
    return q
blue=lambda r,g,b:(b,int(g*.6+r*.25),r); ice=lambda r,g,b:(min(255,b+20),int(g*.75+50),r)
V=[("Tam",(),{}),("Külahsız",("kulah",),{}),("Kalkansız",("kalkan",),{}),("Kuşaksız, kılıçsız",("kusak","kilic"),{}),("Kor sönük",("kor","isik"),{}),("Mavi kuşak, mavi kor",(),{"kusak":blue,"kor":ice,"isik":ice})]
w,h=(x1-x0)*2,(y1-y0)*2; G=[]
for n in N:
    L={k:Image.open(f"{src}/{k}/{n}").convert("RGBA") for k in ORDER}; c=Image.new("RGB",(w*len(V),h+34),BG); d=ImageDraw.Draw(c)
    for i,(t,off,rec) in enumerate(V):
        q=Image.new("RGBA",L["kaftan"].size)
        for k in ORDER:
            if k not in off: q.alpha_composite(tint(L[k],rec[k]) if k in rec else L[k])
        q=q.crop((x0,y0,x1,y1)).resize((w,h),Image.NEAREST); c.paste(q,(i*w,34),q); d.text((i*w+w//2,8),t,font=F,fill=(232,222,205),anchor="mt")
    G.append(c)
st=Image.new("RGB",(G[0].width,G[0].height*3)); [st.paste(G[i*len(G)//3],(0,i*G[0].height)) for i in range(3)]
pal=st.quantize(255,method=Image.MEDIANCUT,kmeans=2); G=[g.quantize(palette=pal,dither=Image.Dither.NONE) for g in G]
G[0].save(out,save_all=True,append_images=G[1:],duration=ms,loop=0,disposal=1); print(G[0].size,len(G))
