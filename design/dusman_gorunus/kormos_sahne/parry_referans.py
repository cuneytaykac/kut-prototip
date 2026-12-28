# Parry için ek resim: vuruşun 46. karesi (balta önde, silahların değdiği yükseklikte), izsiz; %84 boyda ve aşağıda, geri tepen balta kadraja sığsın.
from PIL import Image
k=Image.open("vurus_temiz/046.png"); b=k.getbbox(); k=k.crop(b); k=k.resize((round(k.width*.84),round(k.height*.84)),Image.LANCZOS); o=Image.new("RGB",(1280,720),(88,144,89)); o.paste(k,(430,686-k.height),k); o.save("parry_referans.png"); print(b,k.size)
