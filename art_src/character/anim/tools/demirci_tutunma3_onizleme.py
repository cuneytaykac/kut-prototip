"""Tutunmanın üç klibi (yakala, asıl, it) oyunun fiziğiyle: 1/60 sn adımlarla, oyunun kendi kayasının önünde. Oyundan çekim DEĞİLDİR.

Katman klasörü yoksa taslak: kareler demirci_tutunma3_kare'den olduğu gibi. Fizik ve kurallar scripts/player/player_wall_hold.gd, player_movement.gd: tutununca durur (kaymaz), kopuşta yana 170, yükseklik 48.
Çalıştır (anim klasöründe):  python tools/demirci_tutunma3_onizleme.py serit | gif | sayfa
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw
import demirci_wall_hold_onizleme as O
import demirci_tutunma3_klip as T
A = O.A; HAM = f"{A}/demirci_tutunma3_kare"; YUZ = O.YUZ; ESKI = "eski"; _k = {}
KLASOR = {**{k: O.KLIP[k] for k in ("kos", "yuk", "dus", "in", "bek")}, **{ad: T.KLIP[ad][0] for ad in T.KLIP}}
TASLAK = {T.KLIP[ad][0]: ad for ad in T.KLIP if "taslak" in sys.argv or not os.path.exists(f"{A}/{T.KLIP[ad][0]}/klip.json")}


def bilgi(k):
    if k in TASLAK: _, v, d, ms, _d = T.dizi(TASLAK[k]); return {"dizi": d, "ms": ms, "ayak": T.KOK_KICK if TASLAK[k] == "wall_kick" else T.KOK, "video_kareleri": v}
    return O.bilgi(k)


def ham(k, i):
    """Bütün kare (katmanlar üst üste) ve kökü."""
    if (k, i) in _k: return _k[k, i]
    j = bilgi(k); a = tuple(j["ayak"][:2])
    if k in TASLAK:
        n = j["video_kareleri"][i]
        if n == T.UZAN: u, b = eski(T.UZAN_KLASOR, 0, ("kilic", "namlu")); o = Image.new("RGBA", (T.W, T.H)); o.paste(u, (a[0] - b[0] + T.UZAN_KAY[0], a[1] - b[1] + T.UZAN_KAY[1]))
        else: o = T.yerlestir(Image.open(f"{HAM}/{n:03d}.png").convert("RGBA"), i, TASLAK[k])
    else: o, a = eski(k, i)
    _k[k, i] = o, a; return _k[k, i]


def eski(k, i, gizle=()):
    j = O.bilgi(k); u = None
    for t in j["sira"]:
        f = f"{A}/{k}/{t}/{i:02d}.png"
        if t in gizle or not os.path.exists(f): continue
        m = Image.open(f).convert("RGBA"); u = m if u is None else Image.alpha_composite(u, m)
    return u, tuple(j["ayak"][:2])


def figur(k, i, yon=1, buyuk=1):
    """O.figur gibi: oyundaki boy (buyuk 2: kaynak boyu) ve kökün resimdeki yeri."""
    q = (k, i, yon, buyuk)
    if q not in _k:
        u, (kx, ky) = ham(k, i); X, Y = 600, 700; t = Image.new("RGBA", (1200, 1400)); t.paste(u, (X - kx, Y - ky))
        if yon < 0: t = t.transpose(Image.FLIP_LEFT_RIGHT)
        if buyuk == 1: t = t.convert("RGBa").resize((600, 700), Image.BOX).convert("RGBA"); X, Y = 300, 350
        b = t.getbbox(); _k[q] = (t.crop(b), (X - b[0], Y - b[1]))
    return _k[q]


class Gorsel:
    """Klip oynatma, scripts/player/player_visual.gd ile aynı kural: süre her ekran karesinde ilerler, döngüsüz klip sonunda durur ve bitti der. Oyundaki sıra: önce ilerler, sonra Animator klibi seçer."""
    def __init__(s): s.k = None; s.i = s.t = 0; s.bitti = False; s.hiz = 1

    def oynat(s, k, hiz=1, bas=0):
        s.hiz = hiz
        if s.k != k: s.k, s.i, s.t, s.bitti = k, bas, 0., False

    def ilerle(s):
        ms = bilgi(s.k)["ms"]; s.t += 1000 / 60 * s.hiz * (not s.bitti)
        while s.t >= ms[s.i] and not s.bitti:
            if s.i == len(ms) - 1 and s.k not in DONGU: s.bitti = True
            else: s.t -= ms[s.i]; s.i = (s.i + 1) % len(ms)

    def cizim(s): return bilgi(s.k)["dizi"][s.i]


DONGU = [KLASOR[a] for a in ("kos", "bek", "wall_hold")]


def ucus(yeni=True, bekle=3.0, son=.7, tutunma=O.TEK, atla=0):
    """Her fizik adımı (1/60 sn) için: (klasör, çizim, yön, kök x, kök y, hâl). yeni False: bugünkü tek kare. atla: kopuştan sonra jump_rise kaçıncı çizimden başlasın."""
    dt = 1 / 60; yc = 2 * 48 / .36 ** 2; zh = 2 * 48 / .36; o = []; x, y, vx, vy = 654., 320., 130., 0.; hal, t, yon = "kos", 0., 1; g = Gorsel()
    while len(o) < 900:
        # fizik
        t += dt; once = hal
        if hal == "kos":
            x += vx * dt
            if x >= 674: hal, vy = "hava", -zh
        elif hal == "hava":
            vy = min(vy + yc * (1 if vy < 0 else 1.6) * dt, 380); yy = y + vy * dt; x = min(x + vx * dt, YUZ - 7)
            if yon > 0 and x >= YUZ - 7 and vy >= 0: hal, vy = "tut", 0
            elif yon < 0 and vy > 0 and y <= 256 <= yy and 576 <= x <= 640: y, hal = 256., "in"
            else: y = yy
        elif hal == "tut" and t >= bekle: hal, yon, vx, vy = "hava", -1, -170., -zh; vy += yc * dt; x += vx * dt; y += vy * dt
        elif hal == "in" and g.bitti: hal = "bek"
        elif hal == "bek" and t > son: break
        if hal != once: t = 0.
        # görünüş: önce ilerler, sonra klip seçilir
        if g.k: g.ilerle()
        if hal == "kos": g.oynat(KLASOR["kos"], 130 / 68)
        elif hal == "in": g.oynat(KLASOR["in"], 1.6)
        elif hal == "bek": g.oynat(KLASOR["bek"])
        elif hal == "tut": g.oynat(tutunma if not yeni else KLASOR["wall_catch"] if t == 0 or g.k == KLASOR["wall_catch"] and not g.bitti else KLASOR["wall_hold"])
        elif yeni and yon < 0 and once == "tut": g.oynat(KLASOR["wall_kick"])
        elif not (g.k == KLASOR["wall_kick"] and not g.bitti): g.oynat(KLASOR["yuk" if vy < 0 else "dus"], 1, atla if g.k == KLASOR["wall_kick"] and vy < 0 else 0)
        ad = next(a for a, k in KLASOR.items() if k == g.k) if g.k != tutunma else "eski"; o.append((g.k, g.cizim(), yon, x, y, ad if hal == "hava" else hal))
    return o


def serit(cikti, yeni=True, on=2, ark=16, zoom=1.6, sut=8, atla=0, yalniz=""):
    """Kopuş ve yakalama anlarını fizik adımı adımı gösterir. yalniz: "it" ise yalnız kopuş."""
    u = ucus(yeni, 1.0, atla=atla); a = next(i for i, q in enumerate(u) if q[5] == "tut"); k = next(i for i, q in enumerate(u) if i > a and q[5] != "tut"); S = O.Sahne(O.dolu, 640, 200, 100, 122, gunes=(150, 190))
    I = ([] if yalniz else list(range(a - on, a + 14)) + [a + 30]) + list(range(k - 1, k + ark)); w, h = (int(100 * 4 * zoom / 2), int(122 * 4 * zoom / 2)); P = Image.new("RGB", (sut * (w + 3), -(-len(I) // sut) * (h + 3)), (20, 20, 20)); d = ImageDraw.Draw(P)
    for n, i in enumerate(I):
        K, c, yon, x, y, hal = u[i]; r = S.zemin.copy(); S.ciz(r, figur(K, c, yon), x, y); P.paste(r.convert("RGB").resize((w, h), Image.LANCZOS), (n % sut * (w + 3), n // sut * (h + 3))); d.text((n % sut * (w + 3) + 4, n // sut * (h + 3) + 3), f"{i - a if i < k - 1 else 'it ' + str(i - k + 1)} {K[8:-7]} {c}", fill=(20, 20, 20))
    P.save(cikti); print(cikti, P.size)


def buyut(S):
    """Sahnenin 2 kat büyük hâli: kaya her pikseli iki kat, karakter kendi çizim boyunda."""
    z = S.zemin.resize((S.zemin.width * 2, S.zemin.height * 2), Image.NEAREST); return z, lambda r, f, x, y: S.koy(r, f[0], round((x - S.x0) * 8) - f[1][0], round((y - S.y0) * 8) - f[1][1])


def ornekle(*akis):
    """60 adımlık akıştan 50 karelik GIF'e: toplam süre aynı kalır, fazla adımlar atlanır; çizimi değişen adım hiç atlanmaz."""
    o = []; s = 0
    for n in range(min(map(len, akis))):
        ilk = n == 0 or any(u[n][:2] != u[n - 1][:2] for u in akis[-1:])
        if s - n * 1000 / 60 > 8 and not ilk: continue
        o.append(n); s += 20
    return o


def gif(cikti, kutu, bas, son, kat=1, ms=20, bekle=3.0, orta=None, yazi=("BUGÜN · tek kare", "YENİ · yakala, asıl, it")):
    """Solda bugünkü tek kare, sağda yeni üç klip; aynı uçuş, aynı an. bas/son: yakalamadan önce, kopuştan sonra kaç adım. ms 20: oyun hızı; büyüğü yavaş (her adım bir kare). orta: asılı kalınan sürenin gösterilecek adımı."""
    E, Y = (ucus(q, bekle, atla=3) for q in (False, True)); a = next(i for i, q in enumerate(Y) if q[5] == "tut"); k = next(i for i, q in enumerate(Y) if i > a and q[5] != "tut"); A0, B0 = max(0, a - bas), min(k + son, len(E), len(Y)); E, Y = E[A0:B0], Y[A0:B0]; a -= A0; k -= A0
    N = ornekle(E, Y) if ms == 20 else [n for n in range(len(Y)) if orta is None or n < a + orta or n >= k - 3]
    S = O.Sahne(O.dolu, *kutu, gunes=(150, 200)); zemin, koy = buyut(S) if kat == 2 else (S.zemin, lambda r, f, x, y: S.ciz(r, f, x, y)); W, H = zemin.size; UST = 34; f = O.yazi(17, True); kareler = []; onb = {}
    baslik = Image.new("RGB", (W * 2 + 4, H + UST), O.KOYU); d = ImageDraw.Draw(baslik)
    for x, t in ((10, yazi[0]), (W + 14, yazi[1])): d.text((x, 5), t, font=f, fill=O.ACIK if x == 10 else O.SARI)
    d.text((W * 2 - 6, 8), "bilgisayarda birleştirildi, oyundan çekim değil", font=O.yazi(13), fill=(170, 172, 182), anchor="ra")
    for n in N:
        q = (E[n][:5], Y[n][:5])
        if q not in onb:
            o = baslik.copy()
            for x, (K, c, yon, kx, ky) in zip((0, W + 4), q): r = zemin.copy(); koy(r, figur(K, c, yon, kat), kx, ky); o.paste(r.convert("RGB"), (x, UST))
            onb[q] = len(kareler); kareler.append(o)
        else: kareler.append(kareler[onb[q]])
    F = [figur(K, c, y, kat)[0] for K, c, y, *_ in {(q[0], q[1], q[2]): q for q in Y[a:]}.values()]; fw, fh = max(i.width for i in F), max(i.height for i in F); o1 = kareler[0]; m = Image.new("RGB", (max(o1.width, fw * 8), o1.height + -(-len(F) * 3 // 8) * fh), (214, 190, 130)); m.paste(o1, (0, 0))      # palet: sahne + figürler (ağırlığı artsın diye üçer kez)
    for i in range(len(F) * 3): e = F[i % len(F)]; m.paste(e, (i % 8 * fw, o1.height + i // 8 * fh), e)
    p = m.quantize(colors=255, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE); pal = {}; q = []
    for e in kareler:
        if id(e) not in pal: pal[id(e)] = e.quantize(palette=p, dither=Image.Dither.NONE)
        q.append(pal[id(e)])
    sure = [ms] * len(q); sure[-1] = 700
    q[0].save(cikti, save_all=True, append_images=q[1:], duration=sure, loop=0, disposal=1, optimize=False); print(cikti, q[0].size, len(q), "kare", sum(sure), "ms; akış", round((B0 - A0) * 1000 / 60), "ms;", os.path.getsize(cikti) // 1024, "KB")


BOZUK = {57: "yüz bulanık", 73: "yüz ve el bulanık", 74: "yüz ve kol bulanık", 77: "bel ve kabza bozuk", 79: "kolun yarısı yok"}


def sayfa(cikti):
    """Seçilen çizimler (2 kat ve oyun boyu), siyah gölge, kullanılamayan kareler."""
    ara = 12; P = Image.new("RGB", (1900, 2700), O.KOYU); d = ImageDraw.Draw(P); f1, f2, f3 = O.yazi(26, True), O.yazi(16), O.yazi(18, True); gri = (190, 192, 202)
    d.text((ara, 8), "Duvara tutunma: yakala, asıl, it", font=f1, fill=O.ACIK); d.text((ara, 46), "Karakter Seedance videosundan (demirci_tutunma3_v1.mp4); kaya oyunun kendi kayası. Bilgisayarda birleştirildi, oyundan çekim değil. Kırıntı ve toz çizilmedi, onları oyun kendi çizer.", font=f2, fill=gri)
    C, H, K = (KLASOR[a] for a in ("wall_catch", "wall_hold", "wall_kick")); y = 82

    def kesit(k, i, w, h, sol, buyuk, siyah=False, kay=(0, 0)):
        """Kök (0, 0); duvar yüzü +7. wall_kick'te kök, o adımda gittiği yerdedir (kay)."""
        S = _s.setdefault((w, h, sol), O.Sahne(lambda x, _y: x >= 0, sol - 7, -h + 5 - 32, w, h, gunes=(-400, 900))); z, koy = buyut(S) if buyuk == 2 else (S.zemin, lambda r, f, x, q: S.ciz(r, f, x, q)); f = figur(k, i, -1 if k == K else 1, buyuk); r = z.copy()
        if siyah: r = Image.new("RGBA", z.size, (226, 212, 170, 255)); e = O.golge(Image.new("RGBA", (1, 1))); m = _s.setdefault(("kenar", w, h, sol), kenar(S)); r.paste((126, 118, 100, 255), (0, 0), m); f = (O.golge(f[0]), f[1])
        koy(r, f, -7 + kay[0], -32 + kay[1]); return r.convert("RGB")
    _s = {}

    def kenar(S):
        a = Image.open(f"{O.G}/ground_left.png").convert("RGBA").getchannel("A").load(); m = Image.new("L", S.zemin.size); e = ImageDraw.Draw(m); fx = S.yer(0, 0)[0]
        for q in range(m.height): e.line((fx + next(x for x in range(56) if a[x, (q + round(S.y0 * 4)) % 256] > 127) - 12, q, m.width, q), fill=255)
        return m
    kay = lambda k, i: (-T.yol(T.ADIMLAR[i])[0], -T.yol(T.ADIMLAR[i])[1]) if k == K and i < len(T.ADIMLAR) else (-T.yol(5 + 2 * (i - 3))[0], -T.yol(5 + 2 * (i - 3))[1]) if k == K else (0, 0)

    def satir(ad, L, w, h, sol, buyuk, siyah=False, yazili=True):
        nonlocal y
        d.text((ara, y), ad, font=f3, fill=O.SARI); y += 26; x = ara
        for k, i in L:
            r = kesit(k, i, w, h, sol, buyuk, siyah, kay(k, i)); P.paste(r, (x, y)); j = bilgi(k); t = {}
            for c, m in zip(j["dizi"], j["ms"]): t.setdefault(c, []).append(m)
            es = [c for c in t if j["video_kareleri"][c] == j["video_kareleri"][i]] if k == K else [i]      # kopuşta aynı kare iki ayrı kökle
            if yazili: d.text((x + 2, y + r.height + 2), f"{' ve '.join(str(c + 1) for c in es)}. çizim · {' + '.join(str(m) for c in es for m in t[c])} ms", font=O.yazi(14), fill=gri)
            x += r.width + 6
        y += r.height + (26 if yazili else 8)
    satir("wall_catch · yakalama · 215 ms (13 kare) · kol uzanır, yumruk kapanır, iki ayak kayaya basar, dizler yükü alır, gövde toparlanır (2 kat büyük)", [(C, i) for i in range(7)], 32.5, 54, -18.5, 2)
    satir("wall_hold · asılı · 2,2 sn döngü: nefes verince gövde iner, alınca kalkar; el ve ayaklar yerinde (2 kat büyük)", [(H, i) for i in (0, 3, 5, 7, 9)], 32.5, 54, -18.5, 2)
    satir("wall_kick · kopuş · 148 ms (9 kare) · dizler sıkışır (2 kare), bacaklar açılır ve iki ayak hâlâ kayada (2 kare), ayrılır, döner, toplanır; ardından jump_rise (2 kat büyük)", [(K, 0), (K, 2), (K, 4), (K, 5)], 57, 73, -43, 2)
    HEP = [(C, i) for i in range(7)] + [(H, 0), (H, 9)] + [(K, 0), (K, 2)]
    for ad, siyah in (("oyundaki boy (147 piksel)", False), ("siyah gölge, oyundaki boy: kayaya tek elle asılı, ayaklarıyla dayanmış mı okunuyor?", True)):
        satir(ad, HEP, 41, 54, -27, 1, siyah, False)
    d.text((ara, y), "bugünkü tek kare (reddedildi), karşılaştırma için", font=f3, fill=O.SARI); d.text((560, y), "videoda kullanılmayan kareler ve nedeni (oyun boyu)", font=f3, fill=O.SARI); y += 26; x = ara
    for siyah in (False, True): r = kesit(O.TEK, 0, 41, 54, -27, 1, siyah); P.paste(r, (x, y)); x += r.width + 6
    x = 560
    for n, t in BOZUK.items():
        im = Image.open(f"{HAM}/{n:03d}.png").convert("RGBA"); im = im.crop(im.getbbox()); im = im.convert("RGBa").resize((im.width // 2, im.height // 2), Image.BOX).convert("RGBA"); P.paste((90, 120, 130), (x, y, x + 190, y + 190)); P.paste(im, (x + 95 - im.width // 2, y + 4), im); d.text((x + 2, y + 192), f"{n} · {t}", font=O.yazi(14), fill=gri); x += 196
    y += 54 * 4 + 10; P = P.crop((0, 0, 1900, y)); P.save(cikti); print(cikti, P.size)


if __name__ == "__main__":
    if "serit" in sys.argv: serit(sys.argv[-1] if sys.argv[-1].endswith(".png") else f"{A}/demirci_tutunma3_serit.png")
    if "sayfa" in sys.argv: sayfa(f"{A}/demirci_tutunma3_onizleme.png")
    if "gif" in sys.argv:
        gif(f"{A}/demirci_tutunma3.gif", (590, 184, 144, 142), 34, 60)
        gif(f"{A}/demirci_tutunma3_2kat.gif", (650, 200, 78, 86), 10, 13, kat=2)
        gif(f"{A}/demirci_tutunma3_yavas.gif", (650, 200, 78, 86), 3, 13, kat=2, ms=70, bekle=.6, orta=17, yazi=("BUGÜN · 4 kat yavaş", "YENİ · 4 kat yavaş"))
