"""Yeni okçunun kareleri: kaynak (design/dusman_gorunus/okcu_sahne) → oyun için ham kareler.

Ölçek KLİP BAŞINA SABİT: yeni_okcu_film.py'deki değerler (kare kare normalleştirilmez; karakter büyüyüp küçülmez).
Çıktı `kare_otomatik/` altında, her çalıştırmada bu klasör yeniden yazılır. Elle düzeltilen kareler `kare_elle/`'e
konur, bu betik ona dokunmaz. Kaynak klasöre yazılmaz.
Çalıştırma (proje kökünden): python -W ignore art_src/enemies/kul_bozkiri/okcu_yeni/hazirla.py
"""
import json
import math
import os
import random
import shutil
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
SRC = os.path.join(ROOT, "design", "dusman_gorunus", "okcu_sahne")
sys.path.insert(0, SRC)
import yeni_okcu_film as film  # noqa: E402  (kes, GER, SON, VUR, SAK: tek kaynak)

KOK = (300, 430)                 # tuvalde ayağın hizası (taban çizgisi) ve x ortası
TUVAL = (640, 460)
ATIS_O = 170 / 307.5
BEKLE_O = 170 / 311
VUR_O = 170 / 317


def gif_kare(yol, kare):
    """GIF'in bir karesi; film betiğindeki gibi iki kenar kutusu arka plan rengine boyanır"""
    im = Image.open(os.path.join(SRC, yol))
    im.seek(kare)
    fr = im.convert("RGB")
    d = fr.getpixel((15, 15))
    for kutu in ((0, 0, 60, 360), (470, 0, 640, 360)):
        fr.paste(d, kutu)
    return fr


def yerlestir(q, ax):
    tuval = Image.new("RGBA", TUVAL, (0, 0, 0, 0))
    tuval.alpha_composite(q, (KOK[0] - ax, KOK[1] - q.height))
    return tuval


def ton_of(liste):
    toplam = [0.0, 0.0, 0.0]
    adet = 0
    for tv in liste:
        for p in tv.convert("RGBA").getdata():
            if p[3] > 200:
                for j in range(3):
                    toplam[j] += p[j]
                adet += 1
    return [round(t / max(adet, 1), 2) for t in toplam]


def tone(tv, kazanc):
    out = tv.convert("RGBA").copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a > 0:
                px[x, y] = (min(255, round(r * kazanc[0])), min(255, round(g * kazanc[1])), min(255, round(b * kazanc[2])), a)
    return out


# ---- kiriş: kaynakta kesik kesik; piksellerden silinir, ayrı bir çizgi olarak yeniden çizilir ----
KIRIS = (196, 190, 172, 255)
ARTIK_PX = 200                   # bundan küçük kopuk parça silinir (yay ucu kalıntısı, tekil pikseller)


def kiris_mi(p):
    r, g, b, a = p
    return a > 0 and g - b >= 10 and g >= r - 4 and r + g + b >= 370      # kiriş yeşile çalar; zırh ve ok maviye


def dogru_bul(noktalar, en_az):
    """En çok pikselin 3 px içinde dizildiği doğru parçası: (iki uç, üstündeki pikseller) ya da None"""
    zar = random.Random(7)
    en_iyi = []
    for _ in range(600):
        if len(noktalar) < 2:
            return None
        (x1, y1), (x2, y2) = zar.sample(noktalar, 2)
        boy = math.hypot(x2 - x1, y2 - y1)
        if boy < 30:
            continue
        ux, uy = (x2 - x1) / boy, (y2 - y1) / boy
        ic = [q for q in noktalar if abs((q[0] - x1) * uy - (q[1] - y1) * ux) <= 3.0]
        if len(ic) > len(en_iyi):
            iz = sorted(ic, key=lambda q: q[0] * ux + q[1] * uy)
            obek = [[iz[0]]]                         # aynı doğru üstündeki uzak bir leke parçaya katılmasın
            for q in iz[1:]:
                if math.hypot(q[0] - obek[-1][-1][0], q[1] - obek[-1][-1][1]) > 45:
                    obek.append([])
                obek[-1].append(q)
            ic = max(obek, key=len)
            if len(ic) > len(en_iyi):
                en_iyi = ic
    if len(en_iyi) < en_az:
        return None
    uclar = max(((a, b) for a in en_iyi for b in en_iyi), key=lambda c: math.hypot(c[0][0] - c[1][0], c[0][1] - c[1][1]))
    return uclar, en_iyi


def kirisi_ayir(tv):
    """(kirişsiz kare, kiriş parçaları). Gövdenin üstündeki kiriş pikseli komşu rengiyle dolar."""
    out = tv.copy()
    px = out.load()
    bb = out.getchannel("A").getbbox()
    aday = [(x, y) for y in range(bb[1], bb[3]) for x in range(bb[0], bb[2]) if kiris_mi(px[x, y])]
    parcalar, kalan = [], aday
    for en_az in (40, 28):
        bulunan = dogru_bul(kalan, en_az)
        if bulunan is None:
            break
        (a, b), ic = bulunan
        if math.hypot(a[0] - b[0], a[1] - b[1]) < 45:
            break
        parcalar.append((a, b))
        kullanilan = set(ic)
        kalan = [q for q in kalan if q not in kullanilan]
    sil = []
    for (x, y) in aday:
        for (ax, ay), (bx, by) in parcalar:
            dx, dy = bx - ax, by - ay
            t = max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy)))
            if math.hypot(x - ax - t * dx, y - ay - t * dy) <= 4.0:
                sil.append((x, y))
                break
    silinen = set(sil)
    yeni = {}
    for (x, y) in sil:
        komsu = [px[x + i, y + j] for i in (-2, -1, 0, 1, 2) for j in (-2, -1, 0, 1, 2)
                 if (x + i, y + j) not in silinen and px[x + i, y + j][3] > 0 and not kiris_mi(px[x + i, y + j])]
        if len(komsu) >= 14:                          # 25 komşunun çoğu gövde: delik açma, doldur
            komsu.sort(key=lambda p: sum(p[:3]))
            yeni[(x, y)] = komsu[len(komsu) // 2]
        else:
            yeni[(x, y)] = (0, 0, 0, 0)
    for q, renk in yeni.items():
        px[q] = renk
    return out, parcalar


def artik_sil(tv):
    """ARTIK_PX'ten küçük kopuk parçaları siler; (kare, silinen parça boyları)"""
    px = tv.load()
    w, h = tv.size
    gorulen, silinen = set(), []
    bb = tv.getchannel("A").getbbox()
    for y in range(bb[1], bb[3]):
        for x in range(bb[0], bb[2]):
            if px[x, y][3] == 0 or (x, y) in gorulen:
                continue
            parca = [(x, y)]
            gorulen.add((x, y))
            i = 0
            while i < len(parca):
                cx, cy = parca[i]
                i += 1
                for nx in (cx - 1, cx, cx + 1):
                    for ny in (cy - 1, cy, cy + 1):
                        if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in gorulen and px[nx, ny][3]:
                            gorulen.add((nx, ny))
                            parca.append((nx, ny))
            if len(parca) < ARTIK_PX:
                silinen.append(len(parca))
                for q in parca:
                    px[q] = (0, 0, 0, 0)
    return tv, silinen


# Elle işaretlenen kalıntılar: (klip, kare adı) → silinecek kutu (tuval pikseli)
KALINTI = {("vurulma", "v16"): (236, 309, 270, 334)}       # yayın etek arkasından çıkan kopuk ucu


# Otomatik bulmanın yanıldığı ya da kaynakta kiriş olmayan kareler: (klip, kare adı) → kırık çizgi (tuval pikseli).
# Gövdenin ardında kalan uç figürün içinde biter (kiriş figürün arkasına çizilir).
ELLE_KIRIS = {
    ("atis", "01"): [(427, 246), (330, 268)],
    ("atis", "02"): [(437, 240), (335, 262)],
    ("atis", "03"): [(446, 202), (345, 268)],
    ("atis", "05"): [(433, 138), (370, 225), (340, 306)],
    ("atis", "06"): [(408, 103), (370, 198), (357, 320)],
    ("atis", "07"): [(391, 92), (362, 193), (370, 310)],
    ("atis", "08"): [(389, 100), (326, 184), (377, 287)],     # 08-14 düz oklu gerili kareler: uçlar yayda, orta çeken elde
    ("atis", "09"): [(385, 98), (318, 184), (375, 285)],
    ("atis", "10"): [(384, 98), (312, 183), (372, 277)],
    ("atis", "11"): [(381, 102), (308, 183), (378, 281)],
    ("atis", "12"): [(379, 102), (306, 183), (377, 279)],
    ("atis", "13"): [(378, 104), (305, 183), (370, 275)],
    ("atis", "14"): [(372, 104), (305, 183), (370, 275)],
    ("vurulma", "v04"): [(412, 136), (340, 262)],
    ("vurulma", "a01"): [(427, 246), (330, 268)],
    ("bekleme", "03"): [(434, 221), (335, 245)],
}


def kiris_ciz(tv, parcalar, elle=None):
    """Kirişi iç ölçekte (320x230) çizip figürün ARKASINA koyar. İki parça varsa (gerili yay) tepede birleşir."""
    if not parcalar and not elle:
        return tv, []
    cizim = Image.new("RGBA", (TUVAL[0] // 2, TUVAL[1] // 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(cizim)
    yari = lambda q: (q[0] // 2, q[1] // 2)
    if elle:
        yol = list(elle)
    elif len(parcalar) == 2:
        (a, b), (c, e) = parcalar
        ic1, ic2 = min(((i, j) for i in (a, b) for j in (c, e)), key=lambda t: math.hypot(t[0][0] - t[1][0], t[0][1] - t[1][1]))
        dis1, dis2 = (b if ic1 == a else a), (e if ic2 == c else c)
        tepe = ((ic1[0] + ic2[0]) // 2, (ic1[1] + ic2[1]) // 2)
        yol = [dis1, tepe, dis2]
    else:
        yol = list(parcalar[0])
    if yol[0][1] > yol[-1][1]:
        yol.reverse()                                  # üst uç başta
    d.line([yari(q) for q in yol], fill=KIRIS)
    alt = cizim.resize(TUVAL, Image.NEAREST)
    alt.alpha_composite(tv)
    return alt, [list(q) for q in yol]


def klipler():
    """Klip adı → (kare dosyası adı, kaynak görüntü, ölçek, cx, taban, eşik a, eşik b, süre ms)"""
    atis = [(k, t) for _, k, t in film.GER] + [(k, t) for _, k, t in film.SON]
    vur = [(k, t) for _, k, t in film.VUR]
    sak = [(k, t) for _, k, t in film.SAK]
    yol_atis = "kaynak/yeni_okcu_atis_v1.gif"
    yol_bekle = "kaynak/yeni_okcu_bekleme_v1.gif"
    yol_vur = "kaynak/yeni_okcu_vurus_yeme_v1.gif"
    yur = [(f"{no:03d}", Image.open(os.path.join(SRC, "yeni_okcu_yuruyus_renkli", f"{no:03d}.png")).convert("RGB"), 170 / 615, 605, 667, 22, 22, 0)
           for no in range(75, 107)]
    kosu = [(f"{no:03d}", Image.open(os.path.join(SRC, "yeni_okcu_kosu_tam", f"{no:03d}.png")).convert("RGB"), 0.29, 624, 654, 22, 22, 0)
            for no in range(85, 106)]
    return {
        "yuruyus": yur,
        "kosu": kosu,
        "atis": [(f"{k:02d}", gif_kare(yol_atis, k), ATIS_O, 300, 331, 18, 12, ms) for k, ms in atis],
        "bekleme": [(f"{k:02d}", gif_kare(yol_bekle, k), BEKLE_O, 300, 334, 18, 12, ms) for k, ms in sak],
        "vurulma": [(f"v{k:02d}", gif_kare(yol_vur, k), VUR_O, 300, 337, 18, 12, ms) for k, ms in vur[:5]]
        + [("a01", gif_kare(yol_atis, 1), ATIS_O, 300, 331, 18, 12, vur[5][1])],
    }


def main() -> None:
    cikti = os.path.join(HERE, "kare_otomatik")
    if os.path.isdir(cikti):
        shutil.rmtree(cikti)
    meta = {}
    ham = {}
    for klip, liste in klipler().items():
        klasor = os.path.join(cikti, klip)
        os.makedirs(klasor)
        ilk = []
        olcu = []
        for i, (ad, fr, o, cx, taban, a, b, ms) in enumerate(liste):
            q, ax = film.kes(fr, o, cx, taban, a, b)     # sabit ölçek, kare başına normalleştirme yok
            tv = yerlestir(q, ax)
            ilk.append(tv)
            bb = tv.getchannel("A").getbbox()
            olcu.append(bb[3] - bb[1] if bb else 0)
        ham[klip] = (liste, ilk)
        meta[klip] = {"kare": len(liste), "ms": [x[7] for x in liste], "ad": [x[0] for x in liste],
                      "boy_min": min(olcu), "boy_max": max(olcu), "ton_once": ton_of(ilk)}
    # Ton eşitleme: her klip yürüyüşün tonuna çekilir (opak piksellerde çarpan)
    referans = ton_of(ham["yuruyus"][1])
    for klip, (liste, ilk) in ham.items():
        now = ton_of(ilk)
        kazanc = [referans[j] / now[j] for j in range(3)]
        klasor = os.path.join(cikti, klip)
        if klip == "atis":
            os.makedirs(os.path.join(cikti, "atis_kirissiz"))       # nişan betiği kirişi kendi çizer
        rapor, kirisler = [], []
        for i, ((ad, *_), tv) in enumerate(zip(liste, ilk)):
            temiz, parcalar = kirisi_ayir(tone(tv, kazanc))
            if (klip, ad) in KALINTI:
                x0, y0, x1, y1 = KALINTI[(klip, ad)]
                temiz.paste((0, 0, 0, 0), (x0, y0, x1, y1))
            temiz, artik = artik_sil(temiz)
            if klip == "atis":
                temiz.save(os.path.join(cikti, "atis_kirissiz", f"{i:02d}_{ad}.png"))
            cizili, yol = kiris_ciz(temiz, parcalar, ELLE_KIRIS.get((klip, ad)))
            cizili.save(os.path.join(klasor, f"{i:02d}_{ad}.png"))
            kirisler.append(yol)
            rapor.append(f"{ad}:{len(parcalar)}" + (f"(artik {max(artik)})" if artik else ""))
        print(klip, "kiris", " ".join(rapor))
        meta[klip]["kiris"] = kirisler                  # kare sırasıyla kiriş noktaları (üst uç başta); nişan okur
        meta[klip]["kazanc"] = [round(k, 3) for k in kazanc]
        meta[klip]["ton"] = ton_of([tone(tv, kazanc) for tv in ilk])
    with open(os.path.join(cikti, "klipler.json"), "w", encoding="utf8", newline="\n") as f:
        json.dump(meta, f, ensure_ascii=False, indent=1)
    for klip, m in meta.items():
        print(klip, m["kare"], "kare", "boy", m["boy_min"], "-", m["boy_max"], "ton", m["ton"], "kazanc", m["kazanc"])


if __name__ == "__main__":
    main()
