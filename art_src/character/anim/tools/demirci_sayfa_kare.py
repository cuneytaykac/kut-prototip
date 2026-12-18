"""Zıplama kare sayfasını (6 ara kare) ayırır, başa göre eşitler, oyun boyuna indirir; önizleme PNG ve GIF yazar. Oyuna paketlemez.

Ayar : demirci_jump_sayfa.json: gorsel, figur: [{olcek, bas:[baş orta x, saç üstü y] kaynak pikseli, kor:[x,y], yer:[baş x, baş üstü y] (ayak noktasına göre)}]
Çıktı: demirci_jump_sayfa_kare/NN.png (tuval 320x330, ayak noktası 158,325), demirci_jump_sayfa_onizleme.png ve .gif
Çalıştır (anim klasöründe):  python tools/demirci_sayfa_kare.py
"""
import json, math, os
from PIL import Image
from demirci_resim_kare import A, zemin, paletler, indir
from demirci_ortak import N8
D = f"{A}/demirci_jump_sayfa_kare"; AY = (158, 325); Z = (167, 172, 181)


def ayir(m):
    """Figür başına maske: en büyük altı bağlı parça, soldan sağa. Kopuk küçük parça (saç teli, kuşak ucu) kutusu en yakın figüre gider."""
    w, h = m.size; d = bytearray(255 - v for v in m.tobytes()); ob = []
    for n0 in range(w * h):
        if not d[n0]: continue
        d[n0] = 0; g = [n0]
        for n in g:
            x, y = n % w, n // w
            for a, b in N8:
                if 0 <= x + a < w and 0 <= y + b < h and d[n + a + b * w]: d[n + a + b * w] = 0; g.append(n + a + b * w)
        if len(g) > 40: xs = [n % w for n in g]; ys = [n // w for n in g]; ob.append((g, (min(xs), min(ys), max(xs), max(ys))))
    ob.sort(key=lambda o: -len(o[0])); ana = sorted(ob[:6], key=lambda o: o[1][0] + o[1][2]); print("parça", [(len(g), k) for g, k in ana], "kopuk", [(len(g), k) for g, k in ob[6:]])
    uz = lambda a, b: math.hypot(max(a[0] - b[2], b[0] - a[2], 0), max(a[1] - b[3], b[1] - a[3], 0)); M = [bytearray(b"\xff" * (w * h)) for _ in ana]
    for g, k in ob:
        t = M[next((i for i in range(6) if ana[i][0] is g), None) if any(o[0] is g for o in ana) else min(range(6), key=lambda i: uz(k, ana[i][1]))]
        for n in g: t[n] = 0
    return [Image.frombytes("L", (w, h), bytes(t)) for t in M]


def yerlestir(dosya, ayak, en, boy, x, y):
    """Oyundaki karenin ayak noktası (x, y)'ye gelir."""
    k = Image.open(dosya).convert("RGBA"); o = Image.new("RGBA", (en, boy)); b = k.getbbox(); o.alpha_composite(k.crop(b), (x + b[0] - ayak[0], y + b[1] - ayak[1])); return o


def kareler():
    ayar = json.load(open(f"{A}/demirci_jump_sayfa.json")); im = Image.open(f"{A}/{ayar['gorsel']}").convert("RGB"); mask = ayir(zemin(im)); g, k = paletler(); os.makedirs(D, exist_ok=True)
    for n, (a, tek) in enumerate(zip(ayar["figur"], mask)):
        S = a["olcek"]; sol = a["bas"][0] - (AY[0] + a["yer"][0]) * S; ust = a["bas"][1] - (AY[1] + a["yer"][1]) * S
        o = indir(im, tek, S, sol, ust, [(a["kor"][0] - sol) / S, (a["kor"][1] - ust) / S], g, k); b = o.getbbox(); o.save(f"{D}/{n:02d}.png")
        assert b[0] > 0 and b[1] > 0 and b[2] < o.width and b[3] < o.height, ("tuvale sığmadı", n, b)
        print(n + 1, "ölçek", S, "boy", b[3] - b[1], "ayak altı", b[3] - AY[1], "en", b[2] - b[0])


def onizleme():
    ek = lambda t: (f"{A}/demirci_{t}_katman/birlikte/00.png", json.load(open(f"{A}/demirci_{t}_katman/klip.json"))["ayak"]); hep = [(f"{D}/{n:02d}.png", AY) for n in range(6)]
    en, boy = 250, 350; p = Image.new("RGB", (en * 8, boy), Z)
    for i, (f, ay) in enumerate([ek("idle")] + hep + [ek("jump_land")]): q = yerlestir(f, ay, en, boy, 120, 340); p.paste(q, (i * en, 0), q)
    p.save(f"{A}/demirci_jump_sayfa_onizleme.png")
    # Oyundaki fizik: 48 birim = 384 kaynak pikseli, tepe 0,36 sn, düşüş 1,6 kat çekim. Her adım 20 ms (GIF'in güvenli en küçük süresi).
    H_, T = 384, .36; TD = T / math.sqrt(1.6); en, boy = 400, 760; kare = []
    def ekle(f, ay, yuk):
        z = Image.new("RGB", (en, boy), Z); z.paste((120, 124, 132), (0, 740, en, boy)); q = yerlestir(f, ay, en, boy, 180, 740 - round(yuk)); z.paste(q, (0, 0), q); kare.append(z.resize((en // 2, boy // 2), Image.BOX))
    b, l = ek("idle"), ek("jump_land")
    for _ in range(20): ekle(*b, 0)
    t = 0
    while t < T: ekle(*hep[min(2, int(t / T * 3))], H_ * (1 - (1 - t / T) ** 2)); t += .02
    t = 0
    while t < TD: ekle(*hep[3 + min(2, int(t / TD * 3))], H_ * (1 - (t / TD) ** 2)); t += .02
    for _ in range(8): ekle(*l, 0)
    for _ in range(20): ekle(*b, 0)
    pal = Image.new("RGB", (en * 8, 350)); pal.paste(p, (0, 0)); pal.paste((120, 124, 132), (0, 0, en * 8, 20)); pal = pal.quantize(255, dither=0); kare = [k.quantize(palette=pal, dither=0) for k in kare]
    kare[0].save(f"{A}/demirci_jump_sayfa_onizleme.gif", save_all=True, append_images=kare[1:], duration=20, loop=0, disposal=1)


if __name__ == "__main__": kareler(); onizleme()
