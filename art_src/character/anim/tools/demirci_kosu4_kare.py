"""Koşu 4 videosunun (demirci_kosu4_v1.mp4, yeni kollar) seçilen turunu oyun boyuna sadık indirir. Yöntem ve ölçüler demirci_kosu3_kare ile aynı; yalnız video ve kare listesi değişir.

Tur: 54-84, sonra 47-53 (38 kare). 57, 61 ve 62'de uzak el bozuk (bulanık, yarı silik, hayalet leke): aynı evrenin ilk turdaki temiz BÜTÜN karesi kondu (20, 24, 25). Dikiş 84 → 47: sıradan bir adım kadar (yüzde 22,8'e 23).
Kare BÜTÜN hâlinde yatay kayar (KAY): basan ayak her karede tam 17,33 piksel (2,1667 birim) geri gitsin. KAY'ı demirci_kosu4_kilit.py hesaplar (demirci_kosu4_kilit.json); yoksa 0.
Çıktı: demirci_kosu4_kare/NN.png (tuval 320x330, kök (158,320)), klip.json. Kredisiz, oyuna dokunmaz.
Çalıştır (anim klasöründe):  python -B tools/demirci_kosu4_kare.py [ham: kaydırmasız, demirci_kosu4_kare_ham/]
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import demirci_kosu3_kare as E
from demirci_kosu3_kare import A, W, H, KOK, S, YER, TABAN, KALCA, KALCA_X, is_, paletler
E.V = f"{A}/demirci_kosu4_v1_frames"
TUR = list(range(54, 85)) + list(range(47, 54)); TUR[3], TUR[7], TUR[8] = 20, 24, 25

if __name__ == "__main__":
    ham = "ham" in sys.argv; kj = f"{A}/demirci_kosu4_kilit.json"; K = json.load(open(kj))["kay"] if os.path.exists(kj) and not ham else [0] * len(TUR); D = f"{A}/demirci_kosu4_kare" + ("_ham" if ham else ""); os.makedirs(D, exist_ok=True); g, k = paletler(); R = []
    for i, n in enumerate(TUR):
        o, b = is_(n, D, K[i], g, k); o.save(f"{D}/{i:02d}.png"); b["kutu"] = o.getbbox(); R.append(b); print(i, b, flush=True)
    json.dump(R, open(f"{D}/klip.json", "w"))
