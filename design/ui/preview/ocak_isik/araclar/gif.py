import sys,glob
from PIL import Image
src,out,w,h=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]); kutu=tuple(map(int,sys.argv[5].split(','))) if len(sys.argv)>5 else None
fr=[]
for f in sorted(glob.glob(src+'/k*.png')):
    im=Image.open(f).convert('RGB')
    if kutu: im=im.crop(kutu)
    fr.append(im.resize((w,h),Image.LANCZOS))
pal=fr[len(fr)//2].quantize(colors=255,method=Image.Quantize.MEDIANCUT)
q=[f.quantize(palette=pal,dither=Image.Dither.NONE) for f in fr]
q[0].save(out,save_all=True,append_images=q[1:],duration=83,loop=0,optimize=True)
print(len(fr))
