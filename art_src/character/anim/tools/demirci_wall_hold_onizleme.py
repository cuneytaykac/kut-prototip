"""wall_hold önizlemesi: oyundaki boyda (1080p: 1 birim = 4 piksel) oyunun kendi kayasının önünde, siyah gölgesi, zıpla-tutun-kop sırası ve oyun hızında GIF.

Kaya scripts/world/ground_painter.gd ile aynı kuralla dizilir (yan yüz 3 birim taşar). Uçuş sayıları player_movement.gd'den; kopuş Şef'in hesabındaki 170 hız, 48 yükseklik.
Çıktı: demirci_wall_hold_onizleme.png, demirci_wall_hold.gif. Oyundan çekim DEĞİLDİR. Çalıştır (anim klasöründe):  python tools/demirci_wall_hold_onizleme.py
"""
import json, os, sys
from PIL import Image, ImageDraw, ImageFont
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); G = f"{A}/../../../assets/scenery/steppe"; B = 4      # B: birim başına ekran pikseli
TEK, SAL, KILIC = "demirci_wall_hold_katman", "demirci_wall_hold_salinim_katman", ("kilic", "namlu")
OLCU = ["Ölçüler: birim, köke göre, duvar sağdayken", "duvar yüzü +7 · avuç +6,1, −43,1 (kayaya 1,1 girer)", "en üst parmak ucu −47,1", "baş −2,8, −34,7 · bel −4,4 · çizmeler −12,3", "çizme tabanı kökün 3,9 altında · kılıç ucu −21,5, −2,5", "gövde, çarpışma kutusunun ortasından ort. 7,3 geride", "kopuşta baş 3,5 yana (duvara doğru), 0,1 aşağı atlar"]      # demirci_wall_hold_olc.py
yazi = lambda b, k=False: ImageFont.truetype("C:/Windows/Fonts/" + ("segoeuib.ttf" if k else "segoeui.ttf"), b)
KOYU, ACIK, SARI = (30, 34, 46), (238, 238, 240), (240, 214, 130)
_k = {}


def bilgi(klasor):
    if klasor not in _k: _k[klasor] = json.load(open(f"{A}/{klasor}/klip.json", encoding="utf-8"))
    return _k[klasor]


def figur(klasor, cizim, yon=1, gizle=(), buyuk=1):
    """Kare, oyundaki boyda. Döner: resim ve kökün resimdeki yeri. 8 kaynak pikseli = 1 birim, yani yarı boy; buyuk: 2 ise kaynak boyu."""
    ad = (klasor, cizim, yon, gizle, buyuk)
    if ad not in _k:
        j = bilgi(klasor); u = None
        for t in j["sira"]:
            f = f"{A}/{klasor}/{t}/{cizim:02d}.png"
            if t in gizle or not os.path.exists(f): continue
            m = Image.open(f).convert("RGBA"); u = m if u is None else Image.alpha_composite(u, m)
        kx, ky = j["ayak"]; w, h = u.size; X, Y = 600, 700; t = Image.new("RGBA", (1200, 1400)); t.paste(u, (X - kx, Y - ky))
        if yon < 0: t = t.transpose(Image.FLIP_LEFT_RIGHT)
        if buyuk == 1: t = t.convert("RGBa").resize((600, 700), Image.BOX).convert("RGBA"); X, Y = 300, 350
        b = t.getbbox(); _k[ad] = (t.crop(b), (X - b[0], Y - b[1]))
    return _k[ad]


def golge(im, renk=(8, 8, 10)): o = Image.new("RGBA", im.size, renk + (255,)); o.putalpha(im.getchannel("A").point(lambda v: 255 if v > 127 else 0)); return o


class Sahne:
    """hucre: dolu karo mu (16 birimlik); x0, y0: görünen köşe (birim); w, h: birim."""

    def __init__(s, hucre, x0, y0, w, h, gunes=(300, 60)):
        s.x0, s.y0 = x0, y0; W, H = round(w * B), round(h * B); s.zemin = Image.new("RGBA", (W, H)); g = Image.open(f"{G}/sky.png").convert("RGBA"); s.zemin.paste(g.crop((0, 420, W, 420 + H)), (0, 0))
        n = Image.open(f"{G}/sun.png").convert("RGBA"); s.koy(s.zemin, n, gunes[0] - 750, gunes[1] - 560)
        R = {a: Image.open(f"{G}/ground_{a}.png").convert("RGBA") for a in ("body", "left", "right", "top", "bottom", "lip_left_1", "lip_right_2")}; C = range(int(y0 // 16) - 1, int((y0 + h) // 16) + 2); D = range(int(x0 // 16) - 1, int((x0 + w) // 16) + 2)

        def ser(ad, x, y, w_, h_, ax, ay):                         # resmi döndürerek serer; hepsi birim
            r = R[ad]; p = Image.new("RGBA", (round(w_ * B), round(h_ * B))); ox, oy = round(ax * B) % r.width, round(ay * B) % r.height
            for j in range(-oy, p.height, r.height):
                for i in range(-ox, p.width, r.width): p.paste(r, (i, j))
            s.koy(s.zemin, p, round((x - x0) * B), round((y - y0) * B))
        for c in C:
            for d in D:
                if not hucre(d, c): continue
                sol, sag, ust, alt = (hucre(d - 1, c), hucre(d + 1, c), hucre(d, c - 1), hucre(d, c + 1)); y, yy = c * 16 + (0 if ust else 2), c * 16 + 16 - (0 if alt else 4); x, xx = d * 16 + (0 if sol else 3.5), d * 16 + 16 - (0 if sag else 3.5)
                ser("body", x, y, xx - x, yy - y, x, y)
        for c in C:
            for d in D:
                if not hucre(d, c): continue
                y, yy = c * 16 + (0 if hucre(d, c - 1) else 2), c * 16 + 16 - (0 if hucre(d, c + 1) else 4)
                if not hucre(d - 1, c): ser("left", d * 16 - 3, y, 14, yy - y, 0, y)
                if not hucre(d + 1, c): ser("right", d * 16 + 16 + 3 - 14, y, 14, yy - y, 0, y)
        for c in C:
            for d in D:
                if hucre(d, c) and not hucre(d, c + 1): ser("bottom", d * 16, c * 16 + 6, 16, 13, d * 16, 0)
        for c in C:
            for d in D:
                if not hucre(d, c) or hucre(d, c - 1): continue
                ser("top", d * 16, c * 16, 16, 16, d * 16, 0)
        for c in C:
            for d in D:
                if not hucre(d, c) or hucre(d, c - 1): continue
                if not hucre(d - 1, c): s.koy(s.zemin, R["lip_left_1"], round((d * 16 - 3 - x0) * B), round((c * 16 - y0) * B))
                if not hucre(d + 1, c): s.koy(s.zemin, R["lip_right_2"], round((d * 16 + 16 + 3 - 8.5 - x0) * B), round((c * 16 - y0) * B))

    @staticmethod
    def koy(z, im, x, y):
        k = Image.new("RGBA", z.size); k.paste(im, (x, y)); z.alpha_composite(k)

    def yer(s, x, y): return round((x - s.x0) * B), round((y - s.y0) * B)

    def ciz(s, resim, f, x, y, siyah=False):
        im, (kx, ky) = f; X, Y = s.yer(x, y); s.koy(resim, golge(im) if siyah else im, X - kx, Y - ky)


# ---------------- Uçuş: çıkıntıdan zıpla, duvara tutun, karşı basamağa kop (birim, saniye) ----------------
YUZ = 720; dolu = lambda x, y: x >= YUZ // 16 or (y == 20 and 40 <= x) or (y == 16 and 36 <= x <= 39)      # duvar, altta çıkıntı, karşıda basamak
KLIP = {"kos": "demirci_run_katman", "yuk": "demirci_jump_rise_katman", "dus": "demirci_jump_fall_katman", "in": "demirci_jump_land_katman", "bek": "demirci_idle_katman"}


def cizim(klasor, ms, dongu=False):
    j = bilgi(klasor); ms = ms % sum(j["ms"]) if dongu else ms
    for d, m in zip(j["dizi"], j["ms"]):
        if ms < m: return d
        ms -= m
    return j["dizi"][-1]


def ucus(tutunma, bekle=.7, dt=1 / 100):
    """Her 10 ms için (zaman, klasör, çizim, yön, kök x, kök y, olay)."""
    yc, zh = 2 * 48 / .36 ** 2, 2 * 48 / .36; o = []; x, y, t = 654., 320., 0.; vx, vy = 130., 0.; hal = "kos"; h0 = 0.; yon = 1
    while t < 3.4:
        s = (t - h0) * 1000; K = {"tut": tutunma}.get(hal) or KLIP[hal]; olay = ""
        o.append((t, K, cizim(K, s * (72 and 130 / 68 if hal == "kos" else 1.6 if hal == "in" else 1), hal in ("kos", "bek")), yon, x, y, hal)); t += dt
        if hal == "kos":
            x += vx * dt
            if x >= 674: hal, h0, vy = "yuk", t, -zh
        elif hal in ("yuk", "dus"):
            vy = min(vy + yc * (1 if vy < 0 else 1.6) * dt, 380); yy = y + vy * dt; x = min(x + vx * dt, YUZ - 7)
            if hal == "yuk" and vy >= 0: hal, h0 = "dus", t
            if yon > 0 and x >= YUZ - 7 and vy >= 0: hal, h0 = "tut", t; continue
            if yon < 0 and vy > 0 and y <= 256 <= yy and 576 <= x <= 640: y, hal, h0 = 256., "in", t; continue
            y = yy
        elif hal == "tut" and s >= bekle * 1000: hal, h0, yon, vx, vy = "yuk", t, -1, -170., -zh
        elif hal == "in" and s * 1.6 > 240: hal, h0 = "bek", t
        elif hal == "bek" and s > 450: break
    return o


def gif():
    s = Sahne(dolu, 570, 176, 178, 156, gunes=(330, 330)); UST = 30; W, H = s.zemin.width, s.zemin.height; kareler = []
    for ad, K, sakla in (("1 · tek kare (pakette)", TEK, ()), ("2 · tutununca kısa salınım", SAL, ()), ("3 · tek kare, kılıç gizli", TEK, KILIC)):
        u = ucus(K); g = Image.new("RGB", (W, UST), KOYU); ImageDraw.Draw(g).text((8, 4), ad + " · oyun boyu, gerçek hız (oyundan çekim değil)", font=yazi(15, True), fill=ACIK)
        for i in range(0, len(u), 2):
            _, k, c, yon, x, y, _h = u[i]; r = s.zemin.copy(); s.ciz(r, figur(k, c, yon, sakla if _h == "tut" else ()), x, y); o = Image.new("RGB", (W, H + UST)); o.paste(g, (0, 0)); o.paste(r.convert("RGB"), (0, UST)); kareler.append(o)
    orn = kareler[::24]; F = [figur(TEK, 0)[0], figur(KLIP["yuk"], 0)[0], figur(KLIP["bek"], 0)[0]]; m = Image.new("RGB", (W, (H + UST) * len(orn) + 1200), (214, 190, 130))      # palet: sahneler ve ağırlığı artsın diye çok sayıda figür
    for i, o in enumerate(orn): m.paste(o, (0, i * (H + UST)))
    for i in range(42): e = F[i % 3]; m.paste(e, (i % 7 * 100, (H + UST) * len(orn) + i // 7 * 200), e)
    p = m.quantize(colors=255, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE); q = [k.quantize(palette=p, dither=Image.Dither.NONE) for k in kareler]
    q[0].save(f"{A}/demirci_wall_hold.gif", save_all=True, append_images=q[1:], duration=20, loop=0, disposal=1, optimize=False); print("gif", len(q), "kare", os.path.getsize(f"{A}/demirci_wall_hold.gif") // 1024, "KB")


# ---------------- Sayfa ----------------
def sayfa():
    ara = 14; P = Image.new("RGB", (1500, 1760), KOYU); d = ImageDraw.Draw(P); f1, f2, f3 = yazi(26, True), yazi(18), yazi(17, True)
    d.text((ara, 8), "wall_hold · duvara tek elle tutunma", font=f1, fill=ACIK)
    d.text((ara, 46), "Oyundaki boyda (1080p), oyunun kendi kayasının önünde. Bilgisayarda birleştirildi, oyundan çekim değil. Kare: tutunma videosunun 16. karesi; yeni çizim yok.", font=f2, fill=(205, 206, 212))
    yuz = lambda x, y: x >= 0; j = bilgi(TEK); kok = (-7, 0)
    # 1. satır: oyun boyu, gölge, iki kat ölçülü
    s = Sahne(yuz, -72, -58, 100, 78, gunes=(150, 250)); y0 = 84; d.text((ara, y0), "oyun boyu", font=f3, fill=SARI); r = s.zemin.copy(); s.ciz(r, figur(TEK, 0), *kok); P.paste(r.convert("RGB"), (ara, y0 + 26)); w = r.width
    X = ara * 2 + w; d.text((X, y0), "siyah gölge", font=f3, fill=SARI); r = Image.new("RGBA", s.zemin.size, (222, 206, 160, 255)); k = ImageDraw.Draw(r); fx = s.yer(0, 0)[0]
    a = Image.open(f"{G}/ground_left.png").convert("RGBA").getchannel("A").load(); kenar = [next(x for x in range(56) if a[x, y] > 127) - 12 for y in range(256)]
    for yy in range(r.height): k.line((fx + kenar[(yy + round(s.y0 * B)) % 256], yy, r.width, yy), fill=(140, 131, 110, 255))      # kayanın kendi kenarı, içi düz renk
    s.ciz(r, figur(TEK, 0), *kok, siyah=True); P.paste(r.convert("RGB"), (X, y0 + 26))
    q = y0 + 26 + r.height + 12; d.text((ara, q), "kılıç gizli (öneri)", font=f3, fill=SARI); T = Sahne(yuz, -48, -49.5, 62, 53.5, gunes=(150, 260)); r = T.zemin.copy(); T.ciz(r, figur(TEK, 0, 1, KILIC), *kok); P.paste(r.convert("RGB"), (ara, q + 26))
    for n, t in enumerate(OLCU): d.text((ara * 2 + r.width, q + 24 + n * 26), t, font=f3 if n == 0 else f2, fill=ACIK if n == 0 else (205, 206, 212))
    X += w + ara; d.text((X, y0), "2 kat büyük · kök, çarpışma kutusu, duvar yüzü", font=f3, fill=SARI); r = s.zemin.resize((s.zemin.width * 2, s.zemin.height * 2), Image.NEAREST); im, (kx, ky) = figur(TEK, 0, buyuk=2); rx, ry = [v * 2 for v in s.yer(*kok)]; s.koy(r, im, rx - kx, ry - ky); e = ImageDraw.Draw(r)
    e.line((rx + 56, 0, rx + 56, r.height), fill=(255, 70, 70, 255), width=2); e.rectangle((rx - 56, ry - 240, rx + 56, ry), outline=(120, 230, 255, 255), width=2); e.line((rx - 12, ry, rx + 12, ry), fill=(255, 240, 90, 255), width=3); e.line((rx, ry - 12, rx, ry + 12), fill=(255, 240, 90, 255), width=3)
    r = r.crop((130, 60, 130 + 640, 60 + 564)); P.paste(r.convert("RGB"), (X, y0 + 26)); y0 += 26 + 564 + ara
    # 2. satır: zıpla, tutun, kop
    d.text((ara, y0), "zıpla → tutun → karşıya kop (1. ve 3. kare tutunmadan 100 ms önce ve kopuştan 100 ms sonra)", font=f3, fill=SARI); y0 += 26; u = ucus(TEK); it = next(i for i, v in enumerate(u) if v[6] == "tut"); ik = next(i for i, v in enumerate(u) if i > it and v[6] == "yuk"); S = Sahne(dolu, 624, 206, 120, 132, gunes=(150, 190))
    for n, i in enumerate((it - 10, it, ik + 10)):
        _, k, c, yon, x, y, _h = u[i]; r = S.zemin.copy(); S.ciz(r, figur(k, c, yon), x, y); P.paste(r.convert("RGB"), (ara + n * (r.width + ara), y0))
        d.text((ara + n * (r.width + ara) + 8, y0 + 6), f"{n + 1}", font=f1, fill=ACIK)
    y0 += S.zemin.height + ara
    # 3. satır: 2. seçenek ve kılıcın geçişi
    d.text((ara, y0), "2. seçenek · salınım: 50 → 60 → 110 ms, sonra 2. karede durur", font=f3, fill=SARI); d.text((820, y0), "kopuş anı: tutunma → jump_rise 1. kare", font=f3, fill=SARI); y0 += 26; T = Sahne(yuz, -50, -52, 62, 62, gunes=(150, 250))
    for n, (c, t) in enumerate(((0, "video 18"), (1, "video 16"), (2, "video 15"))):
        r = T.zemin.copy(); T.ciz(r, figur(SAL, c), *kok); P.paste(r.convert("RGB"), (ara + n * (r.width + ara), y0)); d.text((ara + n * (r.width + ara) + 8, y0 + 4), t, font=f2, fill=(40, 34, 26))
    for n, (k, c, yon) in enumerate(((TEK, 0, 1), ("demirci_jump_rise_katman", 0, -1))):
        r = T.zemin.copy(); T.ciz(r, figur(k, c, yon), *kok); P.paste(r.convert("RGB"), (820 + n * (r.width + ara), y0))
    y0 += T.zemin.height + ara; P = P.crop((0, 0, 1500, y0)); P.save(f"{A}/demirci_wall_hold_onizleme.png"); print("sayfa", P.size)


if __name__ == "__main__":
    if "gif" not in sys.argv: sayfa()
    if "sayfa" not in sys.argv: gif()
