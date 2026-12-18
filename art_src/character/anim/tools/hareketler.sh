#!/bin/sh
# Yedi hareketi baştan katmanlara ayırır. anim/ klasöründe çalıştırılır. *_govde: kalkanı çıkarılmış temiz kareler.
export PYTHONIOENCODING=utf-8
python tools/fall_body.py fall_hd_deneme fall_govde
python tools/move_layers.py idle idle_govde idle_kalkan/kalkanli idle_katman2
python tools/move_layers.py run run_govde run_kalkan/kalkanli run_katman
python tools/move_layers.py attack attack_govde attack_kalkan/kalkanli attack_katman
python tools/move_layers.py jump jump_govde jump_temiz jump_katman
python tools/move_layers.py fall fall_govde fall_hd_deneme fall_katman
# atılma ve yatıştırma (dash_calm_v1): kalkan çıkar, 294 px karelere çevir, hava temizle, hizala, katmanla
for m in dash calm; do
 python tools/dash_body.py $m dash_calm_v1_frames ${m}_ara/bos
 K=$(ls ${m}_ara/bos | sed 's/.png//' | paste -sd,)
 KUT_KORSUZ=1 python tools/convert_frames.py ${m}_ara/bos ${m}_ara/hd $K; python tools/clean_air.py ${m}_ara/hd ${m}_ara/hava
 KUT_KORSUZ=1 python tools/convert_frames.py dash_calm_v1_frames ${m}_ara/kaynak $K
 python tools/dash_govde.py $m ${m}_ara/hava ${m}_govde; python tools/dash_govde.py $m ${m}_ara/kaynak ${m}_kaynak kaydir
 python tools/move_layers.py $m ${m}_govde ${m}_kaynak ${m}_katman
done
python tools/denetim_hareket.py
