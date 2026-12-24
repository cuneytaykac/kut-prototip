"""Yeni koşu videosunun (demirci_kosu3_v1.mp4) seçilen turunu oyun boyuna sadık indirir: iki tonlu yeşil zemin silinir, hücrenin orta rengi, ortak palet.

Tur: 54-91, 38 kare, kesintisiz (video 42 ile 43 arasında bir kare atlamış; o yüzden ilk tur kullanılmadı). Ölçek: 640 piksellik karede 1,6 = 1 oyun pikseli (eski koşuyla aynı: 960'ta 2,4).
DEGIS: iki karede (85, 86) uzak el kabzanın arkasında yarı saydam çıkmış; yerine önceki turun aynı adım anındaki BÜTÜN karesi kondu (fark komşu kareler arasındaki kadar, sıçrama yok). 62 değiştirilmedi: 25 konunca önlüğün ucu tek kare düşüyordu.
Kare BÜTÜN hâlinde yatay kayar (KAY): basan ayak her karede tam 17,33 piksel (2,167 birim) geri gitsin. Parçalar birbirine göre oynatılmaz. KAY'ı demirci_kosu3_kilit.py hesaplar, demirci_kosu3_kilit.json'dan okunur; yoksa 0.
Çıktı: demirci_kosu3_kare/NN.png (tuval 320x330, kök (158,320)), klip.json. Tek işlemle çalışır.
Çalıştır (anim klasöründe):  python tools/demirci_kosu3_kare.py [ham: kaydırmasız, demirci_kosu3_kare_ham/]
"""
import json, os, sys
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from demirci_yesil_kare import A, parcalar, indir, paletler
V = f"{A}/demirci_kosu3_v1_frames"; DEGIS = {85: 47, 86: 48}; TUR = [DEGIS.get(n, n) for n in range(54, 92)]; W, H = 320, 330; KOK = (158, 320); S = 1.6
YER = 848 / 1.5; TABAN = YER + 1.6; KALCA = 492 / 1.5                              # videoda taban çizgisi ve kalçanın x'i (piksel, 640'lık karede); TABAN: çizmenin konturu eski koşudaki gibi yalnız 1 piksel altta kalsın
KALCA_X = 148                                                   # kalçanın tuvaldeki yeri: baş köke göre eski koşudaki yerinde dursun
ESIK = (38, 27)                                                 # yeşil fazlası: zeminin ve yer şeridinin yarısı. Yarıdan çok yeşil olan piksel zemindir; böylece kontur ve saç uçları eski kareler kadar kalın kalır
KORDA = (160, 100, 225, 155)                                    # korun aranacağı yer (tuvalde): yüzün ve elin parlak teni kor sanılmasın


def is_(n, D, kay, g, k):
    im = Image.open(f"{V}/{n:03d}.png").convert("RGB"); w, h = im.size; d = im.tobytes()
    m = Image.frombytes("L", (w, h), bytes(255 if d[i + 1] - max(d[i], d[i + 2]) > ESIK[i // 3 // w >= int(YER)] else 0 for i in range(0, len(d), 3))); ob = parcalar(m, 12); t = bytearray(b"\xff" * (w * h))
    for q in ob:
        for j in q: t[j] = 0
    m = Image.frombytes("L", (w, h), bytes(t)); p = im.load(); x0, y0 = KALCA - (KALCA_X + kay) * S, TABAN - KOK[1] * S
    a, b, c, e = (round(v) for v in (x0 + KORDA[0] * S, y0 + KORDA[1] * S, x0 + KORDA[2] * S, y0 + KORDA[3] * S))
    kor = [(x, y) for y in range(b, e) for x in range(a, c) if t[y * w + x] == 0 and p[x, y][0] > 235 and p[x, y][1] > 165 and p[x, y][0] - p[x, y][2] > 128]
    if kor: c0 = max(kor, key=lambda a: sum((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 < 25 for b in kor)); kor = [b for b in kor if (c0[0] - b[0]) ** 2 + (c0[1] - b[1]) ** 2 < 36]
    kx, ky = ((sum(x for x, _ in kor) / len(kor) - x0) / S, (sum(y for _, y in kor) / len(kor) - y0) / S) if kor else (-999, -999)
    return indir(im, m, S, x0, y0, W, H, (kx, ky), g, k), {"video": n, "kay": kay, "parca": [len(q) for q in ob[:5]], "kor": (round(kx, 1), round(ky, 1)), "korda": len(kor)}


if __name__ == "__main__":
    ham = "ham" in sys.argv; kj = f"{A}/demirci_kosu3_kilit.json"; K = json.load(open(kj))["kay"] if os.path.exists(kj) and not ham else [0] * len(TUR); D = f"{A}/demirci_kosu3_kare" + ("_ham" if ham else ""); os.makedirs(D, exist_ok=True); g, k = paletler(); R = []
    for i, n in enumerate(TUR):
        o, b = is_(n, D, K[i], g, k); o.save(f"{D}/{i:02d}.png"); b["kutu"] = o.getbbox(); R.append(b); print(i, b, flush=True)
    json.dump(R, open(f"{D}/klip.json", "w"))
