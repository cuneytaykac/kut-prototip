# olcum.sh ["1920 1080"] : üç odada kare bedeli
. "$(dirname "$0")/yer.sh"; cek measure_look_cost $S/bak/olcum.avi "${1:-1920 1080}" 100; grep -aE "OLCUM|kart|ERROR" $S/bak/olcum.avi.log | sort -u | head -20
