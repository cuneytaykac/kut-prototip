"""Basan ayağın yavaşlatılmış yakın çekimi: yer SABİT durur, ayağın ilk bastığı nokta kırmızı çizgiyle işaretlenir; ayak o çizgiden oynamamalıdır. Kredisiz.

python -B tools/demirci_kosu3_ayak_gif.py <ortak not klasörü> <manken kare klasörü>   → demirci_kosu3_ayak.gif
Solda bugünkü koşu (oyunun kareleri ve bugünkü süre kuralı), sağda yeni videonun mankeni (kare gidilen yola bağlı). Oyunun hızı 130 birim/sn, saniyede 60 gövde adımı; film 7 kat yavaş.
Yeni video gelince sağ taraf onun kareleriyle değişir: kabul kanıtı budur.
"""
import os, sys
sys.dont_write_bytecode = True
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); NOT = sys.argv[1]
sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), NOT + "/geri_bildirim", NOT + "/geri_bildirim_2"]
from PIL import Image, ImageDraw
import demirci_kosu3_kayma as K, demirci_kosu3_manken as M
from gif_yaz import gif_yaz
from kontrast import yazi

W, H, YERY, KAT, BAS = 240, 104, 88, 2, 40                    # panel (kaynak piksel), taban çizgisi, büyütme, başlık şeridi
ADIM = K.HIZ / 60 * K.BIRIM                                   # bir fizik adımında gövdenin yolu (kaynak piksel)


def cekim(F, kok, taban, B, ms, ref, yola, sec):
    """Her basış için kareler: (resim, basan ayağın ilk noktadan uzaklığı ya da None)"""
    son_t = [sum(ms[:i + 1]) for i in range(len(ms))]; tur = son_t[-1]; yer = {i: (no, x) for no, b in enumerate(B) for i, x, _ in b}; kare = lambda k: next(i for i, v in enumerate(son_t) if (k / 60 * 1000 * K.HIZ / ref + .5) % tur < v)
    O = []
    for no in sec:
        k = 2                                                 # bu basışın ilk fizik adımı
        while not (yer.get(kare(k), (None,))[0] == no and yer.get(kare(k - 1), (None,))[0] != no): k += 1
        ilk = k * ADIM + yer[kare(k)][1]; grup = []
        for j in range(k - 2, k + 13):
            i = kare(j); f = F[i]; im = Image.new("RGB", (W, H), (226, 190, 128)); d = ImageDraw.Draw(im); d.rectangle((0, YERY, W, H), fill=(92, 72, 58)); d.rectangle((0, YERY, W, YERY + 1), fill=(140, 108, 78))
            for q in range(-3, 12): d.rectangle((q * 30 + 9, YERY + 7, q * 30 + 14, YERY + 9), fill=(120, 96, 76))
            im.paste(f, (round(j * ADIM - ilk + W * .56), YERY - taban), f); d.line((round(W * .56), YERY - 30, round(W * .56), YERY + 14), fill=(214, 40, 40)); q = yer.get(i); grup.append((im, (j * ADIM + q[1] - ilk) / 2 if q and q[0] == no else None))
        O.append(grup)
    return O


if __name__ == "__main__":
    F, kok, taban, ms = K.oyun_kareleri(NOT); F2, kok2, taban2 = K.video_kareleri(sys.argv[2], M.BOY, M.YER, M.ORTA, range(16, 16 + M.TUR)); ms2 = [M.TC * 1000 / M.TUR] * M.TUR
    sol = cekim(F, kok, taban, K.basislar(F, taban, 48 / 1000 * 68 * K.BIRIM), ms, 68.0, False, (0, 3, 5)); sag = cekim(F2, kok2, taban2, K.basislar(F2, taban2, ADIM), ms2, K.HIZ, True, (0, 1, 0))
    G = []; W2 = 2 * W * KAT + 12
    for a, b in zip(sol, sag):
        yol = [[], []]                                        # ayağın o ana kadar dünyada durduğu yerler: oynama = en sağ - en sol
        for p in zip(a, b):
            o = Image.new("RGB", (W2, H * KAT + 2 * BAS), (22, 21, 26)); d = ImageDraw.Draw(o)
            for i, ((im, kay), ad) in enumerate(zip(p, ("Bugün", "Hedef hareket (manken)"))):
                x = i * (W * KAT + 12); o.paste(im.resize((W * KAT, H * KAT), Image.NEAREST), (x, BAS)); d.text((x + W * KAT // 2, BAS // 2), ad, font=yazi(22), fill=(255, 214, 150), anchor="mm")
                if kay is not None: yol[i].append(kay)
                en = max(yol[i]) - min(yol[i]) if yol[i] else 0.0
                d.text((x + W * KAT // 2, BAS + H * KAT + BAS // 2), "ayak basarken %.0f piksel oynadı" % en if en >= .5 else "ayak yerinde", font=yazi(18, False), fill=(236, 230, 220), anchor="mm")
            G.append(o)
    # gif_yaz saniyede 50 kare yazar: her fizik adımı 6 kare = 120 ms (7 kat yavaş)
    gif_yaz([g for g in G for _ in range(6)], f"{A}/demirci_kosu3_ayak.gif", (4, 40, 100), ((255, 214, 150), (236, 230, 220), (214, 40, 40))); print(G[0].size, len(G), "adım", os.path.getsize(f"{A}/demirci_kosu3_ayak.gif") // 1024, "KB")
    s = Image.new("RGB", (3 * W2 // 2, 5 * G[0].height // 2)); [s.paste(G[k].resize((W2 // 2, G[0].height // 2), Image.LANCZOS), (j % 3 * (W2 // 2), j // 3 * (G[0].height // 2))) for j, k in enumerate((2, 5, 8, 11, 13, 17, 20, 23, 26, 28, 32, 35, 38, 41, 43))]; s.save(sys.argv[3] if len(sys.argv) > 3 else f"{A}/_ayak.png")
