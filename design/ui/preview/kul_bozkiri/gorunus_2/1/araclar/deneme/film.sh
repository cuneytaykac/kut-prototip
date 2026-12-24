# film.sh <ad> "<ek>" [sahne] : 60 karelik film, kareleri $S/film/<ad>/. ek: "kosu 7 12" ya da "dovus 7 12"; sahne demo_parkur ise "oyna <oda> <tohum> [bacadan]"
. "$(dirname "$0")/yer.sh"; mkdir -p $S/film/$1; rm -f "${S:?}/film/${1:?}"/*.jpg; cek ${3:-demo_dusk} $S/film/$1.avi "$2"
grep -aE "ERROR|SCRIPT|WARN|at:|SONUC" $S/film/$1.avi.log | sort | uniq -c | sort -rn | head -12
python -B - $S/film/$1.avi $S/film/$1 <<'P'
import struct,sys
d=open(sys.argv[1],"rb"); d.seek(12); n=0
def gez(son):
    global n
    while d.tell()<son-8:
        h=d.read(8)
        if len(h)<8: return
        k,b=h[:4],struct.unpack("<I",h[4:])[0]; bas=d.tell()
        if k in (b"LIST",b"RIFF"): d.read(4); gez(bas+b)
        elif k in (b"00dc",b"00db"): open("%s/%04d.jpg"%(sys.argv[2],n),"wb").write(d.read(b)); n+=1
        d.seek(bas+b+(b&1))
import os; gez(os.path.getsize(sys.argv[1])); print(n,"kare",os.path.getsize(sys.argv[1])//1000000,"MB")
P
