# bak.sh "<oda:kx:ky:ox:oy[:kare]> ..." : kameradan duran kareler, $S/bak/bNN.png. kx:ky kameranın sol üstü, ox:oy oyuncu (birim); oda "3d" ise düşman açık
. "$(dirname "$0")/yer.sh"; rm -f "${S:?}"/bak/b[0-9][0-9].png; cek look_shots $S/bak/x.avi "$S/bak $1" 80
grep -aE "ERROR|SCRIPT|WARN" $S/bak/x.avi.log | sort | uniq -c | head -8; ls $S/bak/b*.png
