# bir tasarımın kareleri, kesitleri ve ölçüsü: bash bitir.sh <1|3> <notlar klasörü>
python kur.py $1 a "$2/a_dovus.png" && python kur.py $1 b "$2/b_ova.png" && python - "$2" <<'P'
import sys
from PIL import Image
N=sys.argv[1]+'/';a=Image.open(N+'a_dovus.png');b=Image.open(N+'b_ova.png');a.crop((200,440,1160,980)).resize((1920,1080),0).save(N+'yakin.png')
g=Image.new('L',(1920,2170));g.paste(a.convert('L'),(0,0));g.paste(b.convert('L'),(0,1090));g.save(N+'gri.png')
P
PYTHONIOENCODING=utf-8 python olc.py $1 "$2"
