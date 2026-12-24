from PIL import Image
S='../3/steppe/';i=Image.open(S+'sky.png').convert('RGBA').crop((0,224,1920,1200));o=Image.new('RGBA',(1920,1080));o.paste(i,(0,0));s=Image.open(S+'sun.png').convert('RGBA');o.alpha_composite(s,(0,0),(40,224))
for a,y in (('plain_far',604),('plain_mid',640),('plain_grass',640)):
    q=Image.open(S+a+'.png').convert('RGBA');o.alpha_composite(q.crop((300,0,2220,q.height)),(0,y))
o.convert('RGB').resize((1280,720),1).save('C:/Users/User/AppData/Local/Temp/claude/s/537372608083/scratchpad/gor/s.png')
