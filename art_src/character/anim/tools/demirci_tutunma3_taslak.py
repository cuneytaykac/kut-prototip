"""Asılı duruşun kredisiz TASLAĞI: duruşu anlatır ve B videosunun başlangıç karesi olur. Oyuna girmez.

Kendi karelerimizin parçaları döndürülüp birleştirilir (gövde, ön bacak, boş kol ve kın koşunun 02. karesinden;
baş boşta 00 aynalı; uzak uyluk iniş 00; uzak bacağın altı darbe 01; ön kol eski tutunma 00; yumruk koşu 02).
Oyun karesi değildir: parça birleştirme ve ton yalnız taslakta ve videonun başlangıç karesinde serbest.

    cd art_src/character/anim
    python tools/demirci_tutunma3_taslak.py [çıktı sayfası.png]
"""
import sys, math, os, json
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from demirci_yesil_kare import A, paletler

W, H, OX, OY = 420, 520, 80, 140            # tuval; koşu karesinin (0, 0)'ı burada (OX, OY); 1 birim = 8 piksel
R, KN, EL = "demirci_run_katman", "02", 44  # EL: avucun köke göre yüksekliği (birim); koddaki hand_height ile aynı
YASLA = 6                                   # figür duvara bu kadar piksel yaslanır: kayanın çizilen kenarı yer yer 2,75 birim içeride
BEL, KALCA = (158, 166), (160, 176)
kat = lambda k, n, t: Image.open(f"{A}/{k}/{t}/{n}.png").convert("RGBA")
_G, _K = paletler(); _G = sorted({tuple(c) for c in _G} | {tuple(c) for c in _K}); _b = {}


def en(c):
    if c not in _b: _b[c] = min(_G, key=lambda v: 2 * (v[0] - c[0]) ** 2 + 4 * (v[1] - c[1]) ** 2 + 3 * (v[2] - c[2]) ** 2)
    return _b[c]


def kes(im, cokgen):
    m = Image.new("L", im.size, 0); ImageDraw.Draw(m).polygon(cokgen, fill=255)
    o = Image.new("RGBA", im.size); o.paste(im, (0, 0), m); a = Image.new("L", im.size); a.paste(im.getchannel("A"), (0, 0), m); o.putalpha(a); return o


def ust_(*g):
    u = g[0]
    for m in g[1:]: u = Image.alpha_composite(u, m)
    return u


def donuk(p, m, a):
    r = math.radians(a); x, y = p[0] - m[0], p[1] - m[1]; return m[0] + x * math.cos(r) - y * math.sin(r), m[1] + x * math.sin(r) + y * math.cos(r)


def koy(im, p, q, aci=0, k=4):
    """im'i p çevresinde aci derece (artı: saat yönünde) döndürür, p'yi tuvalde q'ya koyar, palete oturtur."""
    if not aci: o = Image.new("RGBA", (W, H)); o.paste(im, (round(q[0] - p[0] + OX), round(q[1] - p[1] + OY))); return o
    b = im.getbbox(); s = im.crop(b); s = s.convert("RGBa").resize((s.width * k, s.height * k), Image.NEAREST); r = math.radians(aci); c, n = math.cos(r), math.sin(r)
    X, Y, px, py = (q[0] + OX) * k, (q[1] + OY) * k, (p[0] - b[0]) * k, (p[1] - b[1]) * k
    t = s.transform((W * k, H * k), Image.AFFINE, (c, n, px - c * X - n * Y, -n, c, py + n * X - c * Y), Image.BILINEAR).resize((W, H), Image.BOX).convert("RGBA"); a = t.load()
    for y in range(H):
        for x in range(W):
            v = a[x, y]
            if v[3]: a[x, y] = en(v[:3]) + (255,) if v[3] > 127 else (0, 0, 0, 0)
    return t


def tonla(im, k):
    o = im.copy(); b = o.load()
    for y in range(im.height):
        for x in range(im.width):
            v = b[x, y]
            if v[3]: b[x, y] = en(tuple(round(c * k) for c in v[:3])) + (255,)
    return o


def cizgi(im, yer=lambda x, y: True, renk=(24, 16, 18)):
    """Kesilen yerde çıplak kalan kenara karelerdeki gibi ince koyu kenar."""
    a = im.load(); o = im.copy(); b = o.load(); w, h = im.size
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            if a[x, y][3] and yer(x, y) and any(not a[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))) and sum(a[x, y][:3]) > 90: b[x, y] = renk + (255,)
    return o


def temiz(im, en_az=14):
    """Kopuk küçük adacıkları siler."""
    a = im.load(); w, h = im.size; gor = set(); o = im.copy(); b = o.load()
    for y in range(h):
        for x in range(w):
            if a[x, y][3] and (x, y) not in gor:
                g = [(x, y)]; gor.add((x, y))
                for p, q in g:
                    for i in (-1, 0, 1):
                        for j in (-1, 0, 1):
                            n = (p + i, q + j)
                            if 0 <= n[0] < w and 0 <= n[1] < h and n not in gor and a[n][3]: gor.add(n); g.append(n)
                if len(g) < en_az:
                    for n in g: b[n] = (0, 0, 0, 0)
    return o


def ort(m):
    a = m.getchannel("A").load(); p = [(x - OX, y - OY) for y in range(m.height) for x in range(m.width) if a[x, y]]; return sum(x for x, _ in p) / len(p), sum(y for _, y in p) / len(p)


def kur(ust=-3, alt=2, incik=22, dizy=128, kolboy=121, yumruk=100, omuz_yuk=6, ton=0.70, kin=-10, kusak=-24):
    """ust/alt: gövdenin üstü ve bacak kısmının dönüşü; incik: yukarıdaki ayağın dönüşü; döner: (resim, ölçüler)."""
    U = lambda m: koy(m, BEL, BEL, ust); L = lambda m: koy(m, KALCA, KALCA, alt)
    burun = donuk((246, 284), KALCA, alt); duvar = burun[0] - 7; r = math.radians(incik); diz = (duvar + 8 - 62 * math.cos(r) + 27 * math.sin(r), dizy)
    omuz = donuk((184, 106 - omuz_yuk), BEL, ust); dx = duvar + 2 - omuz[0]; el = (duvar + 2, omuz[1] - math.sqrt(kolboy ** 2 - dx ** 2)); u = math.atan2(el[1] - omuz[1], el[0] - omuz[0]); k = math.degrees(u)
    yon = lambda d: (omuz[0] + d * math.cos(u), omuz[1] + d * math.sin(u)); T_ = Image.FLIP_LEFT_RIGHT
    # uzak kol
    K = kat(R, KN, "kol").transpose(T_); w = K.width - 1
    yen = koy(cizgi(kes(K, [(w - 168, 86), (w - 108, 86), (w - 109, 104), (w - 118, 126), (w - 168, 126)]), lambda x, y: y > 108), (w - 158, 105), yon(2), k + 2)
    onk = koy(kes(kat("demirci_wall_hold_katman", "00", "uzak_kol"), [(234, 350), (232, 322), (244, 300), (250, 287), (268, 284), (268, 300), (262, 340), (250, 358)]), (246, 342), yon(57), k + 72)
    yum = koy(kes(kat(R, KN, "uzak_kol"), [(221, 137), (214, 124), (214, 106), (245, 106), (245, 131), (233, 146)]), (229, 121), yon(kolboy), k + yumruk)
    # uzak bacak
    kal = (KALCA[0] + 6, KALCA[1] + 2)
    but = koy(cizgi(tonla(kes(kat("demirci_jump_land_katman", "00", "pantolon"), [(124, 262), (139, 263), (158, 270), (174, 286), (182, 302), (172, 312), (150, 304), (130, 292)]), ton)), (133, 274), kal, math.degrees(math.atan2(diz[1] - kal[1], diz[0] - kal[0])) - 34)
    inc = koy(kes(ust_(kat("demirci_hurt_katman", "01", "cizme"), kat("demirci_hurt_katman", "01", "pantolon")), [(290, 430), (385, 430), (385, 520), (290, 520)]), (312, 455), diz, incik)
    # gövde
    pan = cizgi(kes(kat(R, KN, "pantolon"), [(133, 160), (260, 160), (260, 320), (175, 320), (178, 250), (160, 226), (146, 214), (134, 204), (129, 192)]), lambda x, y: x < 176 and y > 186)
    ciz = kes(kat(R, KN, "cizme"), [(160, 220), (260, 220), (260, 330), (160, 330)]); onl = kat(R, KN, "onluk")
    alt_on = kes(kes(onl, [(120, 168), (260, 168), (260, 262), (170, 262), (164, 232), (142, 196), (120, 196)]), [(120, 168), (200, 168), (222, 232), (214, 240), (196, 240), (180, 250), (168, 250)]); ust_on = kes(onl, [(120, 60), (260, 60), (260, 170), (120, 170)])
    ks = kat(R, KN, "kusak"); uc = temiz(kes(ks, [(138, 176), (156, 170), (158, 190), (130, 228), (106, 222)]), 60); bant = kes(ks, [(126, 150), (175, 150), (175, 178), (156, 178), (150, 182), (140, 178), (126, 172)])
    bas = koy(ust_(kat("demirci_idle_katman", "00", "bas"), kat("demirci_idle_katman", "00", "yuz")).transpose(T_), (172, 88), donuk((179, 92), BEL, ust))
    gom = kat(R, KN, "gomlek"); kp = [(108, 162), (143, 160), (143, 196), (108, 196)]; kese = cizgi(kes(gom, kp), lambda x, y: y > 184); mm = Image.new("L", gom.size, 0); ImageDraw.Draw(mm).polygon(kp, fill=255); a_ = gom.getchannel("A"); a_.paste(0, (0, 0), mm); gom.putalpha(a_)
    dugum, orta = (148, 178), (ust + alt) / 2; bant = koy(bant, BEL, BEL, orta)
    f = Image.new("RGBA", (W, H))
    for m in (onk, yum, yen, koy(kat(R, KN, "kin"), (120, 192), donuk((133, 186), KALCA, alt), kin), but, inc, L(ciz), L(pan), bas, koy(kese, KALCA, (KALCA[0] + 4, KALCA[1] - 3), alt), U(gom), L(alt_on), U(ust_on), L(kat(R, KN, "kilic")),
              koy(uc, dugum, donuk(dugum, BEL, orta), kusak), bant, U(kat(R, KN, "kor")), U(kat(R, KN, "kol"))): f.alpha_composite(m)
    f = temiz(f); a = f.getchannel("A").load(); kok = (duvar - 56 - YASLA, el[1] + EL * 8); br = lambda p: (round((p[0] - kok[0]) / 8, 1), round((kok[1] - p[1]) / 8, 1))
    sag = lambda y0, y1: max((x, y) for y in range(int(y0) + OY, int(y1) + OY) for x in range(W) if a[x, y]); uclar = {}
    for ad, (y0, y1) in dict(yumruk=(el[1] - 20, el[1] + 16), ust_ayak=(dizy + 20, dizy + 80), alt_ayak=(burun[1] - 20, burun[1] + 25)).items(): x, y = sag(y0, y1); uclar[ad] = br((x - OX, y - OY))
    olcu = dict(duvar_piksel=round(duvar + OX, 2), birim="köke göre; x artı = duvara doğru, y artı = yukarı; duvar yüzü x = 7", avuc=br(el), kol_acisi=round(-k), uclar=uclar, bas=br(ort(bas)), kusak=br(ort(bant)))
    return f, (kok[0] + OX, kok[1] + OY), olcu


def sayfa(sutun, cikti, alt_yazi=""):
    """sutun: [(başlık, alt satır, (8 piksel/birim resim, kök), taslak mı)]: 2 kat büyük, siyah gölge, oyundaki gerçek boy."""
    import demirci_tutunma3_resim as S, demirci_wall_hold_onizleme as O
    s = O.Sahne(lambda x, y: x >= 0, -40, -52, 60, 58, gunes=(120, 235)); b = 16; w, h = s.zemin.width * 2, s.zemin.height * 2; n = len(sutun)
    P = Image.new("RGB", (b + n * (w + b), 96 + 2 * (h + 34) + h // 2 + (74 if alt_yazi else 40)), O.KOYU); d = ImageDraw.Draw(P)
    for i, (ad, alt, f, taslak) in enumerate(sutun):
        x = b + i * (w + b); y = 80; d.text((x, 10), ad, font=O.yazi(28, True), fill=O.SARI if taslak else O.ACIK); d.text((x, 48), alt, font=O.yazi(18), fill=(205, 206, 212))
        for siyah in (False, True):
            m = S.pano(s, f, 2, siyah)
            if taslak: q = ImageDraw.Draw(m); q.rectangle([8, 8, 128, 44], fill=(30, 34, 46)); q.text((18, 10), "TASLAK", font=O.yazi(24, True), fill=O.SARI)
            P.paste(m, (x, y)); y += h + 6; d.text((x, y - 2), "siyah gölge" if siyah else "2 kat büyük", font=O.yazi(17), fill=O.SARI); y += 28
        P.paste(S.pano(s, f, 1), (x, y)); P.paste(S.pano(s, f, 1, True), (x + w // 2, y)); d.text((x, y + h // 2 + 4), "oyundaki gerçek boy", font=O.yazi(17), fill=O.SARI)
    if alt_yazi: d.text((b, P.height - 40), alt_yazi, font=O.yazi(18), fill=O.ACIK)
    P.save(cikti); print(cikti, P.size)


if __name__ == "__main__":
    import demirci_wall_hold_onizleme as O
    f, kok, olcu = kur(); f.save(f"{A}/demirci_tutunma3_taslak_v1.png"); json.dump(dict(kok=[round(v, 2) for v in kok], **olcu), open(f"{A}/demirci_tutunma3_taslak_v1.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1); print(kok, olcu)
    sayfa([("Bugünkü", "oyundaki tek kare", O.figur(O.TEK, 0, buyuk=2), False), ("Yeni duruş, taslak", "duruşu anlatır, oyuna bu çizim girmez", (f, kok), True)], sys.argv[1] if len(sys.argv) > 1 else f"{A}/demirci_tutunma3_taslak_onizleme.png",
          "Tek eliyle asılı, iki ayağının ucu kayada, bir dizi bükük. Başı sıçrayacağı yana bakıyor, kılıcı kında.")
