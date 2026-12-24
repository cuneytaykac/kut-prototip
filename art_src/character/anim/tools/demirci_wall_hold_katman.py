"""Duvara tek elle tutunma (wall_hold), 13 katman. Tutunma videosunun gerçek kareleri; yeni çizim yok.

1. seçenek: 16. kare, tek kare. Katmanları demirci_ledge_climb_katman_v1/<katman>/00.png'dendir; kök yeniden seçildi, parmak ucunun 19 pikseli gömlekten ele geçti.
2. seçenek (salınım): 18, 16, 15, 16. İlk üçü bir kez oynar, sonra 1. seçeneğin karesinde durur. 15 ve 18 burada ayrıldı: sınırlar 16'nınkilerdir,
   her köşesi iki kare arasındaki gerçek kaymayla taşındı (tasi).
Kare bütün hâlinde yerleştirilir: avuç hepsinde aynı yerde. Parça oynatılmadı, boyanmadı, silinmedi; katmanlar üst üste gelince kare birebir aynıdır, denetlenir.
Çıktı: demirci_wall_hold_katman/, demirci_wall_hold_salinim_katman/, demirci_wall_hold_etiket.png. Çalıştır (anim klasöründe):  python tools/demirci_wall_hold_katman.py
"""
import json, os
from PIL import Image, ImageDraw
import demirci_tutunma_video_katman as T
from demirci_ortak import N8
from demirci_tutunma_video_katman import A, SIRA, W, H
from demirci_tutunma_video_sinir import B, KOR

KOK = (214, 637)            # 16. karenin tuvalinde. x: duvar yüzü kök + 56 px (7 birim). y: baş jump_rise'ın ilk karesindeki yükseklikte
AVUC = {16: (0, 0), 18: (-12, 4), 15: (3, -1)}                 # kare bütün hâlinde bu kadar yerleştirilir: avuç 16'daki yerine gelir
TEK, SALINIM = ([16], [0], [100]), ([18, 16, 15], [0, 1, 2, 1], [50, 60, 110, 100])      # (çizimler, kare sırası, süre ms)


def oku(n): m = Image.open(f"{A}/demirci_tutunma_video_kare/{n:03d}.png").convert("RGBA"); return m.load()


def kayma(a, b, x, y, ox, oy, r, g):
    """a'daki (x, y) çevresi b'de nerede: (ox, oy) çevresinde r piksel aranır, g yarı pencere."""
    en = None
    for dy in range(oy - r, oy + r + 1):
        for dx in range(ox - r, ox + r + 1):
            t = .15 * (abs(dx - ox) + abs(dy - oy)) * (2 * g + 1)
            for j in range(-g, g + 1, 2):
                for i in range(-g, g + 1, 2):
                    p, q = (x + i, y + j), (x + i + dx, y + j + dy)
                    u = a[p] if 0 <= p[0] < W and 0 <= p[1] < H else (0, 0, 0, 0); v = b[q] if 0 <= q[0] < W and 0 <= q[1] < H else (0, 0, 0, 0)
                    if u[3] != v[3]: t += 200
                    elif u[3]: t += abs(u[0] - v[0]) + abs(u[1] - v[1]) + abs(u[2] - v[2])
            if en is None or t < en[0]: en = (t, dx, dy)
    return en[1], en[2]


def tasi(n):
    """16'nın elle okunan sınırlarını n. kareye taşır. Köşe önce yakınındaki ızgara noktasının kaymasını alır, sonra kendi çevresinde düzeltilir."""
    a, b = oku(16), oku(n); ox, oy = -AVUC[n][0], -AVUC[n][1]; IZ = {}
    for y in range(264, 672, 24):
        for x in range(36, 292, 24):
            if a[x, y][3]: k = (y - 260) / 410; IZ[x, y] = kayma(a, b, x, y, round(ox * (1 - k)), round(oy + (-7 if n == 18 else 1) * k * .6), 7, 8)      # ayak yerinde kalır, el kayar

    def yer(p):
        v = sorted(IZ, key=lambda q: (q[0] - p[0]) ** 2 + (q[1] - p[1]) ** 2)[:5]; X = sorted(IZ[q][0] for q in v)[2]; Y = sorted(IZ[q][1] for q in v)[2]      # yakın beş noktanın ortancası
        dx, dy = kayma(a, b, *p, X, Y, 2, 6); return p[0] + dx, p[1] + dy
    B[n] = {t: tuple(yer(v[:2]) + yer(v[2:])) if t == "bel" else [[yer(p) for p in c] for c in v] for t, v in B[16].items()}; KOR[n] = yer(KOR[16])
    return IZ


def adalar(K):
    """Gömlek ve önlükte kalan 40 pikselden küçük kopuk parça, değdiği katmana geçer (parmak ucu gömlekte kalmıştı). Yalnız etiket değişir, görünen kare aynıdır."""
    tasinan = {}
    for t in ("gomlek", "onluk"):
        a = K[t].load(); kalan = {(x, y) for y in range(H) for x in range(W) if a[x, y][3]}
        while kalan:
            g = [kalan.pop()]
            for x, y in g:
                for i, j in N8:
                    if (x + i, y + j) in kalan: kalan.remove((x + i, y + j)); g.append((x + i, y + j))
            if len(g) >= 40: continue
            v = [q for x, y in g for i, j in N8 for q in SIRA if q not in (t, "yuz") and K[q].getpixel((x + i, y + j))[3]]
            if not v: continue
            m = max(sorted(set(v)), key=v.count); b = K[m].load(); tasinan[f"{t} > {m}"] = tasinan.get(f"{t} > {m}", 0) + len(g)
            for q in g: b[q] = a[q]; a[q] = (0, 0, 0, 0)
    return tasinan


def yerlestir(im, n): o = Image.new("RGBA", (W, H)); o.paste(im, AVUC[n]); return o


def yaz(klasor, kareler, S, secenek):
    cizim, dizi, ms = kareler; D = f"{A}/{klasor}"
    for i, n in enumerate(cizim):
        for t, j in S[n][1].items(): os.makedirs(f"{D}/{t}", exist_ok=True); yerlestir(j, n).save(f"{D}/{t}/{i:02d}.png")
        u = Image.new("RGBA", (W, H))
        for t in SIRA: u.alpha_composite(Image.open(f"{D}/{t}/{i:02d}.png").convert("RGBA"))
        k = Image.open(f"{A}/demirci_tutunma_video_kare/{n:03d}.png").convert("RGBA"); asil = Image.new("RGBA", (W, H)); asil.paste(k, AVUC[n], k)
        assert u.tobytes() == asil.tobytes(), (klasor, n, "katmanlar kareyle aynı değil"); assert sum(p > 0 for p in u.getchannel("A").tobytes()) == sum(p > 0 for p in k.getchannel("A").tobytes()), (klasor, n, "tuvale sığmadı")
    json.dump({"sira": SIRA, "video": "demirci_tutunma_v1.mp4", "secenek": secenek, "video_kareleri": cizim, "yerlestirme": [AVUC[n] for n in cizim], "dizi": dizi, "ms": ms, "ayak": KOK, "duvar_yuzu_x": KOK[0] + 56}, open(f"{D}/klip.json", "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    print(klasor, "tamam:", cizim, "sıra", dizi, "süre", ms)


if __name__ == "__main__":
    for n in (15, 18): z = tasi(n); print(n, "kor", KOR[n], "bel", B[n]["bel"], "ızgara kayması: el", z.get((252, 288)), "baş", z.get((180, 360)), "bel", z.get((180, 480)), "ayak", z.get((84, 648)))
    S = {n: T.kare(n) for n in (16, 18, 15)}
    for t in SIRA: assert S[16][1][t].tobytes() == Image.open(f"{A}/demirci_ledge_climb_katman_v1/{t}/00.png").convert("RGBA").tobytes(), (t, "16. karenin hazır katmanı değişmiş")
    for n in S: print(n, "taşınan pikseller", adalar(S[n][1]))
    yaz("demirci_wall_hold_katman", TEK, S, 1); yaz("demirci_wall_hold_salinim_katman", SALINIM, S, 2)
    R = {"uzak_kol": (90, 200, 255), "kin": (255, 140, 0), "cizme": (140, 90, 40), "pantolon": (100, 160, 60), "bas": (255, 220, 120), "gomlek": (200, 150, 255), "onluk": (110, 110, 110), "kilic": (255, 0, 255), "namlu": (255, 255, 255), "kusak": (220, 30, 30), "kor": (255, 255, 0), "kol": (0, 110, 255)}
    p = Image.new("RGB", (3 * 540, 850), (40, 60, 50)); d = ImageDraw.Draw(p)
    for i, n in enumerate((18, 16, 15)):
        e = Image.new("RGBA", (W, H)); z = e.load()
        for q, t in S[n][3].items(): z[q] = R[t] + (255,)
        b = S[n][1]["birlikte"].getbbox(); print(n, {t: v for t, v in S[n][2].items()})
        for k, j in enumerate((S[n][1]["birlikte"], e)): j = j.crop(b); p.paste(j, (i * 540 + k * 270 + 4, 20), j)
        for t, (k, j) in zip(SIRA, enumerate(S[n][1][t] for t in SIRA)): j = j.crop(b).resize(((b[2] - b[0]) // 2, (b[3] - b[1]) // 2), 0); p.paste(j, (i * 540 + k % 7 * 76 - 10, 440 + k // 7 * 205), j); d.text((i * 540 + k % 7 * 76 + 4, 436 + k // 7 * 205), t, fill="white")
        d.text((i * 540 + 5, 2), str(n), fill="white")
    p.save(f"{A}/demirci_wall_hold_etiket.png")
