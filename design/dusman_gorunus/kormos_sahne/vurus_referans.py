# Vuruş için ek resim: yürüyüş ekindeki figür %84 boyda ve aşağıda; balta başın üstüne kalkınca kadraja sığsın.
from PIL import Image
a=Image.open("yuruyus_referans.png").convert("RGB"); z=a.getpixel((5,5)); f=a.crop((400,120,880,660)); f=f.resize((round(480*.84),round(540*.84)),Image.LANCZOS)
o=Image.new("RGB",(1280,720),z); o.paste(f,(400,round(684-520*.84))); o.save("vurus_referans.png"); print(z,f.size)
