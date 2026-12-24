# cesit.sh: beş biçim 1. odada yan yana, üç karesiyle → $S/bak/cesit_1..3.png; ardından aynı biçimin yan yana düşme payı
. "$(dirname "$0")/yer.sh"; cp $D/sahne/look_leaps.* $G/tools/; cek look_leaps $S/bak/y.avi "$S/bak" 100
grep -aE "BICIM|SAYIM|ERROR|SCRIPT|DURDU" $S/bak/y.avi.log | head -40; ls $S/bak/cesit_*.png
