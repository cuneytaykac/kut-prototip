import sys
from PIL import Image
S='C:/Users/User/AppData/Local/Temp/claude/s/537372608083/scratchpad/gor/'
no=sys.argv[1];kx=int(sys.argv[2]) if len(sys.argv)>2 else 0
o=Image.new('RGBA',(1920,480),(250,215,150,255));D=f'../{no}/steppe/'
for n,y in (('hills',-64),('plain_far',44),('plain_mid',80),('plain_grass',80)):
    i=Image.open(D+n+'.png');i=i.crop((kx,max(0,-y),kx+1920,i.height));o.alpha_composite(i,(0,max(0,y)))
o.convert('RGB').save(S+'ova.png')
