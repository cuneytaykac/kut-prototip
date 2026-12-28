# Videodaki vuruş izi AYRI katman: yeşil zeminin üstündeki yarı saydam beyaz çözülür (alfa = kırmızı farkı), sıcak beyaza çevrilir. vurus_izi/NNN.png (1280x800)
import sys, os
from PIL import Image, ImageFilter as Fl, ImageDraw
exec(open("vurus_sil.txt",encoding="utf-8").read()); RENK=(255,246,226); GUC=1.35
os.makedirs("vurus_izi",exist_ok=True)
def iz(n):
    f=Image.open(f"vurus_kare/{n:03d}.png").convert("RGB"); W,H=f.size; p=f.load(); a=Image.new("L",(W,H),0); q=a.load(); zr=p[1200,30][0]
    for y in range(H):
        for x in range(200,1100):
            r,g,b=p[x,y]
            if g>r+4 and g>b+4 and r>zr+9: q[x,y]=min(255,int((r-zr-5)/(235-zr)*255*GUC))
    a=a.filter(Fl.MedianFilter(3)); kap=a.filter(Fl.MaxFilter(13)).filter(Fl.MinFilter(13))      # içinden geçen zincirin boşluğu kapanır
    a=Image.composite(kap,a,a.point(lambda v:255 if v<12 else 0)); o=Image.new("RGBA",(W,H),RENK+(0,)); o.putalpha(a); z=Image.new("RGBA",(W,800),RENK+(0,)); z.paste(o,(0,80)); return z
if __name__=="__main__":
    for n in map(int,sys.argv[1:]): iz(n).save(f"vurus_izi/{n:03d}.png")
