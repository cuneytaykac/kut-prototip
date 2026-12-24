"""Sıçrayış videosunun (demirci_sicrayis_v1.mp4, Seedance 2.0 Mini) seçilen karelerini oyun boyuna sadık indirir: ağaç ve yay, 34'er kare. Kredisiz, oyuna dokunmaz.

SEC: klibin her karesine, duruşu mankendeki yerine en yakın olan TEMİZ video karesi. Yayın son 4 karesi aynı videonun ağaç inişinden (55-59): video yayın sonunda kolu indirmeden donmuş, 115 ile 55'in duruşu el ve ayakta en çok 6 ekran pikseli farklı. Bulanık olanlar (14, 17, 29, 33, 37, 43, 49, 57 | 78, 86, 87, 89-91, 93, 101, 109, 113) ve havada yabancı ok geçenler (61-74) alınmadı.
Videoda kalça sabit durur; oyundaki yeri mankenin yolundan gelir (demirci_sicrayis_manken.coz: köke göre kalça). KAY: ayak ipe otursun diye karenin BÜTÜN hâlinde kayması (piksel). Parçalar birbirine göre oynatılmaz.
Temizlik yalnız tasarımda olmayan şeye: kının ucundaki kırmızı leke (yayda 92-101), zeminden kalan kırıntı. Silinen yere bir şey çizilmez.
Çıktı: demirci_sicrayis_{agac,yay}_kare/NN.png (tuval 440x500, kök (200,390)), klip.json. Tek işlemle çalışır.
Çalıştır (anim klasöründe):  python -B tools/demirci_sicrayis_kare.py agac | yay
"""
import json, os, sys
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image
from demirci_yesil_kare import A, parcalar, indir, paletler
import demirci_sicrayis_manken as Y

V, W, H, KOK, S, ESIK = f"{A}/demirci_sicrayis_v1_frames", 440, 500, (200, 390), 1.6, 38
BOY, YER, ORTA = 529.5 * 640 / 720, 636 * 640 / 720, 369 * 640 / 720                 # ham videoda çırağın boyu, taban çizgisi, kalçanın x'i (piksel)
SEC = {"agac": [12, 20, 26, 28, 30, 30, 31, 32, 32, 34, 34, 35, 36, 38, 39, 40, 42, 44, 45, 46, 48, 50, 50, 51, 52, 53, 54, 54, 55, 56, 56, 58, 58, 59],
       "yay": [75, 79, 80, 81, 82, 82, 83, 84, 84, 85, 88, 92, 94, 96, 97, 98, 98, 99, 100, 100, 102, 103, 104, 105, 106, 108, 110, 112, 114, 115, 55, 56, 58, 59]}
KAY = {"agac": {0: (0, -8)}, "yay": {}}                                               # klip karesi: (x, y) piksel. Ağaç 0: basan ayak yerin 8 piksel (1 birim) altındaydı; iten çizme de ipin bükümüne ortalandı


def kose(ad, n):
    """Tuvalin sol üst köşesi ham karede nereye düşüyor"""
    z = Y.coz(ad, n); dx, dy = KAY[ad].get(n, (0, 0)); hx, hy = KOK[0] + round(z["kx"] * BOY / S) + dx, KOK[1] - round(z["ky"] * BOY / S) + dy      # kalçanın tuvaldeki yeri
    return ORTA - hx * S, YER - Y.KALCA * BOY - hy * S, (hx, hy)


def bul_kor(ad, n, p, w):
    J = Y.M.eklem(Y.sabit(Y.coz(ad, n))); o = (ORTA + J["omuz"][0] * BOY, YER - J["omuz"][1] * BOY)
    q = [(x, y) for y in range(round(o[1]) - 10, round(o[1]) + 75) for x in range(round(o[0]) - 25, round(o[0]) + 65) if 0 <= x < w and p[x, y][0] > 235 and p[x, y][1] > 165 and p[x, y][0] - p[x, y][2] > 128]
    if q: c = max(q, key=lambda a: sum((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 < 25 for b in q)); q = [b for b in q if (c[0] - b[0]) ** 2 + (c[1] - b[1]) ** 2 < 36]
    return (sum(x for x, _ in q) / len(q), sum(y for _, y in q) / len(q), len(q)) if len(q) > 3 else None


def leke(p, t, w, h):
    """Kının ucuna eklenmiş kırmızı üçgen: kendisi ve dış çizgisi zemin olur. Alt sınırı kının üst kenarıdır (lekenin alt piksellerinden geçen doğru); kına dokunulmaz"""
    al = lambda c: c[0] > 95 and c[0] > 1.9 * c[1] and c[0] > 1.7 * c[2]; S_ = {(x, y) for y in range(300, 480) for x in range(150, 262) if not t[y * w + x] and al(p[x, y])}; ob = []
    while S_:
        q = [S_.pop()]
        for x, y in q:
            for a in (-1, 0, 1):
                for b in (-1, 0, 1):
                    if (x + a, y + b) in S_: S_.remove((x + a, y + b)); q.append((x + a, y + b))
        if len(q) >= 20: ob.append(q)
    if not ob: return 0
    q = min(ob, key=lambda q: min(x for x, _ in q)); X = {}
    for x, y in q: X[x] = max(y, X.get(x, 0))
    a, b = min(X), max(X); xs = list(X); mx, my = sum(xs) / len(xs), sum(X.values()) / len(xs); m = sum((x - mx) * (X[x] - my) for x in xs) / max(1, sum((x - mx) ** 2 for x in xs)); n = 0
    for x in range(a - 6, b + 2):
        for y in range(min(y for _, y in q) - 6, round(my + m * (x - mx)) + 1):
            if not t[y * w + x]: t[y * w + x] = 255; n += 1
    return n


def is_(ad, n, g, k):
    v = SEC[ad][n]; im = Image.open(f"{V}/{v:03d}.png").convert("RGB"); w, h = im.size; d = im.tobytes(); x0, y0, kal = kose(ad, n); p = im.load(); kor = bul_kor(ad, n, p, w)
    t = bytearray(255 if d[i + 1] - max(d[i], d[i + 2]) > ESIK else 0 for i in range(0, len(d), 3))
    if kor:                                                     # korun zemine taşan halesi: yeşille turuncunun karışımı. Zeminden başlayıp içeri yürür, gövdenin rengine (kırmızısı yeşilinden belirgin çok) girmez
        cx, cy = kor[:2]; yer = lambda c: c[1] >= 104 and c[0] < min(185, 1.3 * c[1]) and c[2] < .72 * c[1]; q = [(x, y) for y in range(round(cy) - 46, round(cy) + 47) for x in range(round(cx) - 46, round(cx) + 47) if t[y * w + x]]
        for x, y in q:
            for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                e = (x + a, y + b)
                if (e[0] - cx) ** 2 + (e[1] - cy) ** 2 < 46 ** 2 and not t[e[1] * w + e[0]] and yer(p[e]): t[e[1] * w + e[0]] = 255; q.append(e)
    sil = leke(p, t, w, h) if ad == "yay" and 92 <= v <= 101 else 0
    ob = parcalar(Image.frombytes("L", (w, h), bytes(t)), 12); t = bytearray(b"\xff" * (w * h))
    for q in ob:
        for j in q: t[j] = 0
    kx, ky = ((kor[0] - x0) / S, (kor[1] - y0) / S) if kor else (-999, -999)
    return indir(im, Image.frombytes("L", (w, h), bytes(t)), S, x0, y0, W, H, (kx, ky), g, k), {"video": v, "kalca": kal, "parca": [len(q) for q in ob[:5]], "kor": (round(kx, 1), round(ky, 1)), "korda": kor[2] if kor else 0, "leke": sil}


if __name__ == "__main__":
    g, k = paletler()
    for ad in sys.argv[1:] or ("agac", "yay"):
        D = f"{A}/demirci_sicrayis_{ad}_kare"; os.makedirs(D, exist_ok=True); R = []
        for n in range(Y.KARE):
            o, b = is_(ad, n, g, k); o.save(f"{D}/{n:02d}.png"); b["kutu"] = o.getbbox(); R.append(b); print(ad, n, b, flush=True)
        json.dump({"tuval": (W, H), "kok": KOK, "kareler": R}, open(f"{D}/klip.json", "w"))
