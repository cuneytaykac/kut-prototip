"""Yeni koşunun kabul kanıtları. Kredisiz, oyuna dokunmaz; Godot açılmaz.

python -B tools/demirci_kosu3_kabul.py <ortak not klasörü> <manken kare klasörü (960 piksel)> [film numaraları]
1 demirci_kosu3_kabul_1_video_manken.gif : ham video | manken, aynı saniyede, videonun kendi hızında
2 demirci_kosu3_kabul_2_video_oyun.gif   : videonun seçilen turu | oyun boyunda (renksiz) | oyundaki bugünkü boyayla; 2,4 kat yavaş, tur dikişi filmin kendi başa dönüşüdür
3 demirci_kosu3_kabul_3_eski_yeni.gif    : aynı tuşlar, aynı sahne, oyunun hızı; üstte bugünkü koşu, altta yeni koşu
4 demirci_kosu3_kabul_4_ayak.gif         : basan ayağın 7 kat yavaş yakın çekimi, kırmızı çizgi ayağın ilk bastığı nokta
"""
import math, os, sys
sys.dont_write_bytecode = True
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); NOT = sys.argv[1]
sys.path[:0] = [NOT + "/geri_bildirim", NOT + "/geri_bildirim_2", os.path.dirname(os.path.abspath(__file__))]
from PIL import Image, ImageChops, ImageDraw
import sahne as sh
import kosu as K0
from cirak import cirak, klip
from gif_yaz import gif_yaz
from kontrast import yazi
from demirci_kosu3_kare import TUR, KOK, S, TABAN, KALCA, KALCA_X
import demirci_kosu3_kayma as Y

SARI, ACIK, ZEMIN = (255, 214, 150), (236, 230, 220), (22, 21, 26); N = len(TUR); BIRIM_KARE = 130 / 60
GIRIS = 11                                                      # run_start'ın son karesinden sonra en az sıçrayan yeni kare (giris_ara)


def yeni(klasor="demirci_kosu3_al", i=0, sol=False, onbellek={}):
    """Yeni koşunun karesi oyundaki boyda (yarı ölçek), kökün resimdeki yeri"""
    k = (klasor, i, sol)
    if k not in onbellek:
        f = Image.open(f"{A}/{klasor}/birlikte/{i:02d}.png").convert("RGBA"); ox = KOK[0]
        if sol: f = f.transpose(Image.FLIP_LEFT_RIGHT); ox = f.width - ox
        onbellek[k] = f.convert("RGBa").resize((f.width // 2, f.height // 2), Image.BOX).convert("RGBA"), (ox // 2, KOK[1] // 2)
    return onbellek[k]


def giris_ara():
    """Bugünkü geçişin (run_start) son karesine gölgesi en yakın yeni kare"""
    f, (a, b) = cirak("run_start", len(klip("run_start")["ms"]) - 1); g = Image.new("L", (300, 200)); g.paste(f.getchannel("A"), (150 - a, 180 - b)); o = []
    for i in range(N): q, (c, d) = yeni(i=i); h = Image.new("L", (300, 200)); h.paste(q.getchannel("A"), (150 - c, 180 - d)); o.append((sum(ImageChops.difference(g, h).histogram()[128:]), i))
    return sorted(o)


def film1():
    N1 = 86; P = 420; F = []; ic = Image.new("RGB", (2 * P + 12, P + 44), ZEMIN); d = ImageDraw.Draw(ic)
    for i, t in enumerate(("Üretilen video, olduğu gibi", "Hareket örneği (manken)")): d.text((i * (P + 12) + P // 2, 22), t, font=yazi(22), fill=SARI, anchor="mm")
    for n in range(N1):
        o = ic.copy()
        for i, y in enumerate((f"{A}/demirci_kosu3_v1_frames/{n:03d}.png", f"{sys.argv[2]}/{n:02d}.png")): o.paste(Image.open(y).convert("RGB").resize((P, P), Image.BOX if i else Image.LANCZOS), (i * (P + 12), 44))
        F.append(o)
    yol = f"{A}/demirci_kosu3_kabul_1_video_manken.gif"; gif_yaz(F, yol, (0, 30, 60), (SARI, ACIK), 40); return yol, F


def film2():
    kat, w, h = 3, 134, 160; W, H = w * kat, h * kat; F = []; s = 147 * kat / (294 * S)         # videodaki pikselden bu panele
    ic = Image.new("RGB", (3 * W + 24, H + 44), ZEMIN); d = ImageDraw.Draw(ic)
    for i, t in enumerate(("Video", "Oyun boyunda", "Oyundaki bugünkü boyayla")): d.text((i * (W + 12) + W // 2, 22), t, font=yazi(22), fill=SARI, anchor="mm")
    for i in range(N):
        o = ic.copy(); v = Image.open(f"{A}/demirci_kosu3_v1_frames/{TUR[i]:03d}.png").convert("RGB"); kx, ky = KALCA + (KOK[0] - KALCA_X) * S, TABAN         # kökün videodaki yeri; video kaydırılmadan, olduğu gibi
        x0, y0 = kx - 70 * kat / s, ky - 152 * kat / s; p = v.transform((W, H), Image.AFFINE, (1 / s, 0, x0, 0, 1 / s, y0), Image.BICUBIC); o.paste(p, (0, 44))
        for j, kl in enumerate(("demirci_kosu3_katman", "demirci_kosu3_al")):
            f, (a, b) = yeni(kl, i); q = Image.new("RGB", (w, h), (226, 190, 128)); dd = ImageDraw.Draw(q); dd.rectangle((0, 152, w, h), fill=(92, 72, 58)); q.paste(f, (70 - a, 152 - b), f); o.paste(q.resize((W, H), Image.NEAREST), ((j + 1) * (W + 12), 44))
        F.append(o)
    yol = f"{A}/demirci_kosu3_kabul_2_video_oyun.gif"; gif_yaz(F, yol, (0, 9, 18, 28), (SARI, ACIK), 40); return yol, F


def yeni_iz(iz):
    """Aynı gövde, aynı geçiş kareleri; koşarken kare gidilen yola bağlı: her 2,1667 birimde bir kare"""
    o = []; yol = 0.0; once = K0.SOL; kosuyor = False
    for z, x, yon, clip, kare, toz in iz:
        if clip == "run":
            yol = yol + abs(x - once) if kosuyor else 0.0; kosuyor = True; kare = (GIRIS + int(yol / BIRIM_KARE + .5)) % N; clip = "yeni"
        else: kosuyor = False
        once = x; o.append((z, x, yon, clip, kare, toz))
    return o


def film3():
    KU = (K0.YER, 240 - K0.TAVAN - 170); K = sh.K; arka = sh.arka_plan(K0.YER, 6.0); arka.alpha_composite(sh.zemin(sh.oda("Steppe1_Fight"), KU)); ot = sh.bos(); zy = (240 - KU[1]) * K
    sh.kuru_ot(ot, [("ot_3", 402, 240), ("ot_5", 470, 240), ("ot_2", 512, 240), ("ot_3", 566, 240)], KU); arka.alpha_composite(ot); arka = arka.crop((0, zy - K0.TAVAN * K, K0.GEN * K, zy + K0.TABAN * K))
    eski = K0.oynat(1)[0]; IZ = [eski, yeni_iz(eski)]; W, H = arka.width, 2 * (arka.height + 44); ic = Image.new("RGB", (W, H), ZEMIN); d = ImageDraw.Draw(ic); F = []
    for i, (a, b) in enumerate((("Bugünkü koşu", "dakikada 276 adım, adım 0,77 boy"), ("Yeni koşu", "dakikada 189 adım, adım 1,12 boy"))): y = i * (arka.height + 44) + 22; d.text((12, y), a, font=yazi(26), fill=SARI, anchor="lm"); d.text((W - 12, y), b, font=yazi(20, False), fill=ACIK, anchor="rm")
    for n in range(round(K0.SURE * 50)):
        o = ic.copy(); t = min(int(n / 50 / K0.DT + 1e-6), len(eski) - 1)
        for i, iz in enumerate(IZ):
            s = iz[t]
            if s[3] != "yeni": p = K0.panel(arka, s)
            else:
                p = K0.panel(arka, (s[0], -500, *s[2:3], "idle", 0, s[5])).convert("RGBA"); f, (a, b) = yeni(i=s[4], sol=s[2] < 0); sh.koy(p, f, round(s[1] * K / 2) * 2 - a, K0.TAVAN * K - b); p = p.convert("RGB")
            o.paste(p, (0, i * (arka.height + 44) + 44))
        F.append(o)
    yol = f"{A}/demirci_kosu3_kabul_3_eski_yeni.gif"; gif_yaz(F, yol, (40, 84, 120), (SARI, ACIK)); return yol, F


def yeni_kareler(): return [Image.open(f"{A}/demirci_kosu3_al/birlikte/{i:02d}.png").convert("RGBA") for i in range(N)]


def film4():
    import demirci_kosu3_ayak_gif as G
    F, kok, taban, ms = Y.oyun_kareleri(NOT); F2 = yeni_kareler(); ms2 = [1000 / 60] * N
    sol = G.cekim(F, kok, taban, Y.basislar(F, taban, 48 / 1000 * 68 * Y.BIRIM), ms, 68.0, False, (0, 3, 5)); sag = G.cekim(F2, KOK[0], KOK[1], Y.basislar(F2, KOK[1], G.ADIM), ms2, Y.HIZ, True, (0, 1, 0)); R = []; W2 = 2 * G.W * G.KAT + 12
    for a, b in zip(sol, sag):
        yol = [[], []]
        for p in zip(a, b):
            o = Image.new("RGB", (W2, G.H * G.KAT + 2 * G.BAS), ZEMIN); d = ImageDraw.Draw(o)
            for i, ((im, kay), ad) in enumerate(zip(p, ("Bugünkü koşu", "Yeni koşu"))):
                x = i * (G.W * G.KAT + 12); o.paste(im.resize((G.W * G.KAT, G.H * G.KAT), Image.NEAREST), (x, G.BAS)); d.text((x + G.W * G.KAT // 2, G.BAS // 2), ad, font=yazi(22), fill=SARI, anchor="mm")
                if kay is not None: yol[i].append(kay)
                en = max(yol[i]) - min(yol[i]) if yol[i] else 0.0; d.text((x + G.W * G.KAT // 2, G.BAS + G.H * G.KAT + G.BAS // 2), "ayak basarken %.0f piksel oynadı" % en if en >= .5 else "ayak yerinde", font=yazi(18, False), fill=ACIK, anchor="mm")
            R.append(o)
    yol = f"{A}/demirci_kosu3_kabul_4_ayak.gif"; gif_yaz([g for g in R for _ in range(6)], yol, (4, 40, 100), (SARI, ACIK, (214, 40, 40))); return yol, R


if __name__ == "__main__":
    sec = [int(a) for a in sys.argv[3:] if a.isdigit()] or [1, 2, 3, 4]; print("koşuya girişte gölgesi en yakın yeni kareler (fark, kare):", giris_ara()[:4])
    for s in sec:
        yol, F = {1: film1, 2: film2, 3: film3, 4: film4}[s](); print(os.path.basename(yol), F[0].size, len(F), "kare", os.path.getsize(yol) // 1024, "KB")
        cik = os.environ.get("SAYFA")
        if cik:
            k = [round(j * (len(F) - 1) / 11) for j in range(12)]; w, h = F[0].width * 2 // 3, F[0].height * 2 // 3; o = Image.new("RGB", (3 * w, 4 * h)); [o.paste(F[n].resize((w, h), Image.LANCZOS), (j % 3 * w, j // 3 * h)) for j, n in enumerate(k)]; o.save(f"{cik}/kabul_{s}.png")
