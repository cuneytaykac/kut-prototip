import sys
from PIL import Image
K="../katman/"; b=Image.open(K+"ground_body.png").crop((0,0,1900,700)); t=Image.open(K+"ground_top.png"); b.alpha_composite(t.crop((0,0,1900,64)),(0,0)); b.convert("RGB").save(sys.argv[1])
