# h1/h2 x bozkır/oba -> durak_karsilastirma.png (2x2; satır hava, sütun durak; köşede yalnız H1/H2)
from PIL import Image,ImageDraw,ImageFont
import os
K=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..');s=Image.new('RGB',(1928,1088),(18,16,24));d=ImageDraw.Draw(s);f=ImageFont.truetype('arialbd.ttf',34)
for j,h in enumerate(['h1','h2']):
    for i,n in enumerate(['bozkir','oba']):
        x,y=i*968,j*548;s.paste(Image.open(f'{K}/{h}_{n}.png').convert('RGB').resize((960,540),Image.LANCZOS),(x,y))
        if i==0:d.text((x+14,y+8),h.upper(),font=f,fill=(255,255,255),stroke_width=4,stroke_fill=(24,20,34))
s.save(f'{K}/durak_karsilastirma.png')
