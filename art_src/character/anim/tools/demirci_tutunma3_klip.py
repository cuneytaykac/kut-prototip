"""Duvara tek elle tutunmanın üç klibi: hangi video karesi, ne kadar sürer, kök nerede. Öteki tutunma3 betikleri buradan okur.

Kök: duvar yüzü kökün 7 birim yanında. wall_catch ve wall_hold duvar sağda çizilir (video olduğu gibi).
wall_kick yeni yöne bakar: video aynalanır, duvar solda. Kod kopuşta gövdeyi hemen fırlatır; kökler o uçuşa göre konur: ilk dört çizimde ayaklar duvarda kalır (72 ve 76 bunun için ikişer kez, kökleri ayrı), 78 ve 80'de baş jump_rise'ın başına yaklaşır.
Süreler saniyede 60 karelik ekrana göre. Oyunda Visual, Animator'dan önce işler (player.tscn sırası): klip seçildiği karede süre 0'dır, n. karede (n-1) x 16,7 ms. Bir çizimin tam n kare durması için bitiş anı n x 16,7'nin 2 ms altına konur (sureler()); klip bittiği karede sıradakine geçilir. 120 ve 180 Hz ekranda da aynı: çizim, gövdenin fizik adımıyla birlikte değişir.
Kare kendi içinde değişmez, yalnız bütün hâlinde yerleştirilir. Uçuş sayıları (oyunun kodundan): yana 170, yükseklik 48 (tepeye 0,36 sn), saniyede 60 adım.
"UZAN": yakalamanın ilk karesi; eski tutunma videosunun (demirci_tutunma_v1.mp4) 16. karesi, kılıç katmanları boş.
"""
B = 8                                                          # 1 birim = 8 kaynak pikseli
W = H = 480; KOK = (314, 432)                                  # asılı duruşun kökü, video tuvalinde; duvar yüzü x 370, elin ve ayağın değdiği çizgi x 376
KOK_KICK = (240, 380)                                          # wall_kick tuvalinde (aynalı) kök
HIZ, YUKSEK, TEPE, ADIM = 170, 48, .36, 1 / 60
UZAN, UZAN_KLASOR, UZAN_KAY = "uzan", "demirci_wall_hold_katman", (8, -8)       # eski kare köke göre 1 birim sağa, 1 birim yukarı: eli yeni karelerin yumruğunun yerine gelir


def yol(n):
    """Kopuştan n adım sonra kökün gittiği yol (birim): duvardan uzağa, yukarı."""
    g = 2 * YUKSEK / TEPE ** 2; v = 2 * YUKSEK / TEPE; y = 0
    for _ in range(n): v -= g * ADIM; y += v * ADIM
    return HIZ * ADIM * n, y


def sureler(*kare):
    """Her çizimin ekranda kaç kare duracağı → ms."""
    s = 0; b = [round((s := s + n) * 1000 / 60 - 2) for n in kare]; return [q - p for p, q in zip([0] + b, b)]


# klip: klasör, video kareleri (çizim sırası), oynatma dizisi, süreler (ms), döngü
KLIP = {
    "wall_catch": ("demirci_wall_catch_katman", [UZAN, 4, 60, 66, 58, 55, 53], [0, 1, 2, 3, 4, 5, 6], sureler(2, 1, 1, 3, 2, 2, 2), False),
    "wall_hold": ("demirci_wall_hold_v2_katman", [48, 39, 37, 36, 35, 34, 33, 32, 30, 28], None, None, True),
    "wall_kick": ("demirci_wall_kick_katman", [72, 72, 76, 76, 78, 80], [0, 1, 2, 3, 4, 5], sureler(1, 1, 1, 2, 2, 2), False),
}
KOR_Y = {48: 207.5, 39: 205, 37: 203, 36: 202, 35: 200, 34: 197, 33: 193, 32: 191, 30: 189, 28: 188}      # nefesin ölçüsü: korun yüksekliği


def nefes(yarim=.85, durus=.25):
    """wall_hold: aşağıdan yukarı ve geri, uçlarda duraklama; ara çizimler yumuşak hızlanıp yavaşlar. Döner: dizi, ms."""
    import math
    v = KLIP["wall_hold"][1]; y = [KOR_Y[n] for n in v]; a, b = y[0], y[-1]; f = lambda q: yarim / math.pi * math.acos(1 - 2 * (a - q) / (a - b)); e = [f((p + q) / 2) for p, q in zip(y, y[1:])]
    ara = [round((q - p) * 1000) for p, q in zip(e, e[1:])]; alt, ust = round((durus + 2 * e[0]) * 1000), round((durus + 2 * (yarim - e[-1])) * 1000); n = len(v)
    return list(range(n)) + list(range(n - 2, 0, -1)), [alt] + ara + [ust] + ara[::-1]


def dizi(ad):
    k, v, d, ms, dongu = KLIP[ad]
    if ad == "wall_hold": d, ms = nefes()
    return k, v, d, ms, dongu


# wall_kick çizimlerinin videodaki kökü. İlk dördünde ayaklar duvara sabit: kök, o adımda gövdenin gittiği yol kadar geride. Son ikisinde baştan ölçülür
ADIMLAR = [1, 2, 3, 4]                                         # bu çizimlerin ekrana geldiği fizik adımı (kopuş 1. adım)
BAS = {78: (102.5, 128), 80: (102, 125.5)}                     # başın video tuvalindeki yeri
BAS_HEDEF = {78: (4.4, 26.0), 80: (2.0, 30.9)}                 # başın köke göre yeri (duvardan uzağa, yukarı); 76'nın sonunda (5,2, 21,2), jump_rise'da (-0,6, 34,6)


def kok_kick(i):
    if i < len(ADIMLAR): x, y = yol(ADIMLAR[i]); return round(KOK[0] - x * B), round(KOK[1] - y * B)
    n = KLIP["wall_kick"][1][i]; (a, b), (x, y) = BAS[n], BAS_HEDEF[n]; return round(a + x * B), round(b + y * B)


def yerlestir(im, i, ad):
    """Video tuvalindeki kareyi klibin i. çiziminin tuvaline koyar (yalnız bütün hâlinde kaydırma ve aynalama)."""
    from PIL import Image
    if ad != "wall_kick": return im
    x, y = kok_kick(i); im = im.transpose(Image.FLIP_LEFT_RIGHT); o = Image.new("RGBA", (W, H)); o.paste(im, (KOK_KICK[0] - (W - x), KOK_KICK[1] - y)); return o


if __name__ == "__main__":
    for ad in KLIP: k, v, d, ms, _ = dizi(ad); print(ad, k, "video", v, "dizi", d, "ms", ms, "toplam", sum(ms))
    print("kopuş kökleri", [kok_kick(i) for i in range(len(KLIP["wall_kick"][1]))], "yol", [tuple(round(q, 1) for q in yol(n)) for n in range(11)])
