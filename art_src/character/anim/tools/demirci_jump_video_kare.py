"""Zıplama videosunun karelerini oyun boyuna sadık indirir (demirci_video_kare.py'nin yöntemi): zemin silinir, hücrenin orta rengi, bekleme ve koşunun ortak paleti.

Ölçek tek ve sabittir (kamera sabit): başlangıç karesindeki figür, oyundaki beklemeyle aynı boya iner. Kareler tuvale sığsın diye her karenin düşey yeri klip.json'a yazılır.
Çıktı: demirci_jump_video_kare/NNN.png (tuval 320x400; NNN video karesi), klip.json: her kare için ust (figürün videodaki üst satırı, oyun pikseli), alt, sol, sag, kor
Çalıştır (anim klasöründe):  python tools/demirci_jump_video_kare.py
"""
import glob, json, os
from multiprocessing import Pool
from PIL import Image
import demirci_resim_kare as K
from demirci_resim_kare import A, zemin, paletler, indir
K.H = 400                                              # düşmede bacaklar uzanır, önlük ve kuşak kalkar: 330 yetmiyor (işçi süreçler de bu satırı çalıştırır)
V = f"{A}/demirci_jump_v1_frames"; D = f"{A}/demirci_jump_video_kare"; UST = 20      # figür tuvalde hep 20. satırdan başlar
OYUN_BOY = 722 / 2.4                                  # başlangıç karesinin kaynağı: demirci_idle_v1 karesi 45, 722 px, oyunda 2,4'e bölünüyor


def kutu(m):
    s = m.point(lambda v: 255 - v); return s.getbbox()


def olc(f): return kutu(buyuk(zemin(Image.open(f).convert("RGB"), 90)))


def buyuk(m):
    """Yalnız en büyük bağlı parça (zemin lekesi ve toz dışarıda); 60 pikselden büyük yakın parça (saç, kuşak ucu) kalır."""
    w, h = m.size; d = bytearray(255 - v for v in m.tobytes()); ob = []
    for n0 in range(w * h):
        if not d[n0]: continue
        d[n0] = 0; g = [n0]
        for n in g:
            x, y = n % w, n // w
            for a in (-1, 0, 1):
                for b in (-1, 0, 1):
                    if 0 <= x + a < w and 0 <= y + b < h and d[n + a + b * w]: d[n + a + b * w] = 0; g.append(n + a + b * w)
        ob.append(g)
    t = bytearray(b"\xff" * (w * h))
    for n in max(ob, key=len): t[n] = 0
    return Image.frombytes("L", (w, h), bytes(t))


def is_(a):
    f, S, X0, g, k = a; im = Image.open(f).convert("RGB"); m = buyuk(zemin(im, 90)); b = kutu(m); p = im.load()
    kor = [(x, y) for y in range(b[1] + round(72 * S), b[1] + round(130 * S)) for x in range(b[0], b[2]) if p[x, y][0] > 235 and p[x, y][1] > 130 and p[x, y][0] - p[x, y][2] > 140]      # göğüs hizasında; kol örtünce yok
    kx, ky = (sum(x for x, _ in kor) / len(kor), sum(y for _, y in kor) / len(kor)) if len(kor) > 5 else (-99, -99)
    y0 = b[1] - UST * S; o = indir(im, m, S, X0, y0, [(kx - X0) / S, (ky - y0) / S], g, k); n = os.path.basename(f)[:3]; o.save(f"{D}/{n}.png"); c = o.getbbox()
    return {"video": int(n), "y0": round(y0 / S, 2), "kutu": c, "kor": [round((kx - X0) / S, 1), round((ky - y0) / S, 1)], "kesik": c[3] >= K.H - 1 or c[0] <= 0 or c[2] >= K.W - 1, "kenar": b[0] < 3 or b[1] < 3 or b[2] > im.width - 3}


if __name__ == "__main__":
    F = sorted(glob.glob(f"{V}/*.png")); os.makedirs(D, exist_ok=True); g, k = paletler(); b = olc(F[0]); S = (b[3] - b[1]) / OYUN_BOY; X0 = (b[0] + b[2]) / 2 - 158 * S
    print("video", Image.open(F[0]).size, len(F), "kare; ilk figür", b, "ölçek", round(S, 3))
    with Pool(8) as po: R = po.map(is_, [(f, S, X0, g, k) for f in F], chunksize=2)
    json.dump({"olcek": S, "yer": round(b[3] / S, 2), "kareler": R}, open(f"{D}/klip.json", "w"), indent=0)
    for r in R: print(r["video"], "ayak yerden", round(b[3] / S - r["y0"] - r["kutu"][3], 1), "boy", r["kutu"][3] - r["kutu"][1], "x", r["kutu"][0], r["kutu"][2], "KENARDA" if r["kenar"] else "", "KESİK" if r["kesik"] else "")
