"""Darbe ve ölüm videosunun (demirci_darbe_olum_v1.mp4) karelerini oyun boyuna sadık indirir; yöntem ve ölçek kombo videosununkiyle aynı (aynı başlangıç karesi).

Tuval 680x600: yerde yatan beden sola, yerdeki kılıç aşağı taştığı için geniş; ayak yeri (310, 540); kök (312, 542).
Çıktı: demirci_darbe_video_kare/NNN.png, klip.json
Çalıştır (anim klasöründe):  python tools/demirci_darbe_video_kare.py
"""
import glob, json, os
from multiprocessing import Pool
import demirci_kombo_video_kare as K
from demirci_yesil_kare import paletler
K.V = f"{K.A}/demirci_darbe_olum_v1_frames"; K.D = f"{K.A}/demirci_darbe_video_kare"; K.W, K.H, K.AX = 680, 600, 310

if __name__ == "__main__":
    F = sorted(glob.glob(f"{K.V}/*.png")); os.makedirs(K.D, exist_ok=True); g, k = paletler()
    with Pool(6) as po: R = po.map(K.is_, [(f, g, k) for f in F], chunksize=2)
    json.dump(R, open(f"{K.D}/klip.json", "w"))
    for r in R: print(r["video"], "kutu", r["kutu"], "namlu", [(a, b) for a, b, *_ in r["namlu"]], "parça", r["parca"])
