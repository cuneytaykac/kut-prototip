import sys
from PIL import Image,ImageDraw
i=Image.open(sys.argv[1]).convert('RGB').resize((1280,1280),Image.BOX); G=(0,240,0); p=i.load()
k=Image.new('L',i.size); d=ImageDraw.Draw(k); d.pieslice((462,124,698,346),180,360,fill=255)
u=Image.new('L',i.size); e=ImageDraw.Draw(u); e.rectangle((0,0,1280,230),fill=255); e.rectangle((704,0,1280,300),fill=255)
y=Image.new('RGB',i.size,(70,78,86)); e=ImageDraw.Draw(y); e.polygon([(612,110),(700,110),(700,232),(640,232)],fill=(52,59,67)); e.polygon([(655,130),(700,130),(700,232),(676,232)],fill=(38,44,51))
h=Image.new('L',i.size); ImageDraw.Draw(h).polygon([(556,120),(700,120),(700,231),(556,231)],fill=255)
o=i.copy(); o.paste(G,(0,0),u); o.paste(i,(0,0),k); z=Image.new('L',i.size); z.paste(h,(0,0),k); o.paste(y,(0,0),z)
d=ImageDraw.Draw(o); d.arc((460,122,700,348),180,360,fill=(14,16,20),width=6); d.polygon([(566,124),(574,78),(586,78),(594,124)],fill=(84,92,100),outline=(14,16,20)); d.rectangle((450,230,706,235),fill=(14,16,20))
q=o.load()
for Y in range(1280):
    for X in range(1280):
        r,g,b=q[X,Y]
        if g-max(r,b)>60: q[X,Y]=G; continue
        if r>b: L=(r*3+g*6+b)/10; q[X,Y]=(int(L*.95),int(L),int(min(255,L*1.07)))
o.save(sys.argv[2])
