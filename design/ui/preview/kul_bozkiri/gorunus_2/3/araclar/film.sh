#!/bin/bash
# İki sahnenin döngüsü: film.sh <renk> <kare> <klasör> <çıktı klasörü>
cd "$(dirname "$0")"; for s in b a; do node film.js $s $1 $3/$5$s $2 0 2 & node film.js $s $1 $3/$5$s $2 1 2; wait; python gif3.py $3/$5$s $4/${s}_hareket.gif 7; done; date +%H:%M
