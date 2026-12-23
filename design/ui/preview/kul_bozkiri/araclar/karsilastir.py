# renkli_1..4.png -> renkli_karsilastirma.png (2x2, köşede yalnız numara)
from PIL import Image,ImageDraw,ImageFont
import os
K=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..');s=Image.new('RGB',(1928,1088),(18,16,24));d=ImageDraw.Draw(s);f=ImageFont.truetype('arialbd.ttf',40)
for i in range(4):
    im=Image.open(f'{K}/renkli_{i+1}.png').convert('RGB').resize((960,540),Image.LANCZOS);x,y=(i%2)*968,(i//2)*548;s.paste(im,(x,y));d.text((x+16,y+8),str(i+1),font=f,fill=(255,255,255),stroke_width=4,stroke_fill=(24,20,34))
s.save(f'{K}/renkli_karsilastirma.png')
