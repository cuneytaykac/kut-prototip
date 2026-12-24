# gif.sh <film adı> <çıktı.gif> [en=960] : saniyede 12 kare
. "$(dirname "$0")/yer.sh"; g=$S/film/g_$1; mkdir -p $g; rm -f "${g:?}"/*.png
python -B - $S/film/$1 $g ${3:-960} <<'Y'
import glob,sys
from PIL import Image
w=int(sys.argv[3])
for i,f in enumerate(sorted(glob.glob(sys.argv[1]+"/*.jpg"))[::5]): q=Image.open(f).convert("RGB"); q.resize((w,q.height*w//q.width),Image.LANCZOS).save("%s/%04d.png"%(sys.argv[2],i))
Y
KUT_ESIK=9 nice -n 10 python -B $D/../gif.py $g $2 ${3:-960}
