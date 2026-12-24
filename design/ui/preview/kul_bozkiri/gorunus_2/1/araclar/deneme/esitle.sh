# asıl projede değişen dosyaları kopyaya alır, gösteri sahnelerini koyar, içe aktarır. Hiçbir şey silmez, asıl projeye yazmaz
. "$(dirname "$0")/yer.sh"; cd $P || exit 1; n=0
while read f; do cmp -s "$f" "$G/$f" || { mkdir -p "$(dirname "$G/$f")"; cp "$f" "$G/$f"; n=$((n+1)); }; done < <(find assets data levels scenes scripts tools project.godot -type f -not -path "tools/tmp/*")
cp $D/sahne/* $G/tools/; echo "$n dosya alindi"
APPDATA="$V" timeout 110 nice -n 10 "C:/Godot/Godot_v4.8-stable_win64_console.exe" --headless --path $G --import 2>&1 | grep -aE "ERROR|error" | sort | uniq -c | head -5
