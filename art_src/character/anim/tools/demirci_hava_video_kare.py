"""Hava vuruşu videosunun (demirci_hava_v1.mp4) karelerini oyun boyuna sadık indirir; yöntem, ölçek ve tuval kombo videosununkiyle aynı (aynı başlangıç karesi).

Çıktı: demirci_hava_video_kare/NNN.png (tuval 600x560; ayak yeri sabit), klip.json
Çalıştır (anim klasöründe):  python tools/demirci_hava_video_kare.py
"""
import glob, json, os
from multiprocessing import Pool
import demirci_kombo_video_kare as K
from demirci_yesil_kare import paletler
K.V = f"{K.A}/demirci_hava_v1_frames"; K.D = f"{K.A}/demirci_hava_video_kare"

if __name__ == "__main__":
    F = sorted(glob.glob(f"{K.V}/*.png")); os.makedirs(K.D, exist_ok=True); g, k = paletler()
    with Pool(6) as po: R = po.map(K.is_, [(f, g, k) for f in F], chunksize=2)
    json.dump(R, open(f"{K.D}/klip.json", "w"))
    for r in R: print(r["video"], "kutu", r["kutu"], "namlu", [(a, b) for a, b, *_ in r["namlu"]], "parça", r["parca"])
