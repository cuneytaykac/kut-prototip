"""Yere çakıştan ayağa kalkış (plunge_rec): 3. vuruşun toparlanma kareleri (kombo videosu 48, 54, 56) + darbe videosunun 28. karesi, 13 katman.

48, 54 ve 56 daha önce ayrılmış katmanlardır, olduğu gibi alınır. 28 burada ayrılır ve BÜTÜN hâlinde kaydırılır: basan ayağı beklemedeki yakın ayağın yerine gelir.
Katmanlar üst üste gelince kare birebir aynıdır; denetlenir. Çıktı: demirci_plunge_rec_katman/, demirci_cakis_kalkis_etiket.png
Çalıştır (anim klasöründe): python tools/demirci_cakis_kalkis_katman.py
"""
import json, os
from PIL import Image
import demirci_darbe_video_katman as DV
from demirci_kombo_video_katman import A, SIRA
W, H, AYAK = 600, 560, (232, 542); D = f"{A}/demirci_plunge_rec_katman"; KOMBO = [48, 54, 56]; MS = [35, 35, 35, 45]; DX = -35      # kökler 312 → 232 olduğundan köke göre 45 px öne
DV.KOR[28] = (286, 351)
DV.B[28] = dict(bel=(228, 384, 300, 398),
 namlu=[[(311,390),(311,385),(318,384),(340,373),(372,350),(392,339),(404,337),(412,340),(408,350),(400,360),(380,370),(350,387),(322,406),(318,398)]],
 kabza=[[(300,381),(304,379),(309,379),(314,388),(319,398),(326,412),(323,416),(316,408),(311,397),(307,388),(301,386)]],
 kol=[[(241,372),(261,372),(263,377),(272,380),(285,390),(291,396),(308,394),(312,404),(310,414),(303,421),(277,421),(262,410),(251,400),(246,392),(241,381)]],
 uzak_kol=[[(312,399),(318,408),(324,416),(331,415),(340,422),(343,430),(333,441),(320,441),(318,432),(303,421),(310,414),(312,406)]],
 bas=[[(250,278),(262,264),(282,259),(304,259),(318,266),(323,288),(316,308),(304,326),(300,326),(290,319),(286,332),(289,345),(284,345),(282,330),(276,320),(264,319),(258,312),(258,300),(250,297)]],
 yuz=[[(272,295),(290,290),(316,290),(315,308),(304,326),(290,319),(284,330),(274,318)]],
 cizme=[[(236,490),(262,492),(262,514),(270,522),(268,536),(264,543),(230,543),(229,524),(236,512)], [(262,492),(276,487),(288,490),(276,500),(262,508)]],
 kin=[[(189,418),(226,390),(234,400),(230,416),(214,420),(200,429),(189,429)]],
 kusak=[[(227,378),(240,383),(250,392),(264,402),(264,406),(250,405),(249,414),(238,430),(214,445),(206,446),(195,441),(193,433),(222,419),(236,404),(227,396)]])

GOGUS = [(262,360),(293,362),(292,374),(283,386),(272,380),(262,377)]      # önlüğün göğüs parçası (boz kahve çıktığı için gömlek sanılıyor)
_etiket = DV.V.etiket
def etiket(*a):
    L, yuz = _etiket(*a)
    for q in DV.O.poly(GOGUS):
        if L.get(q) == "gomlek": L[q] = "onluk"
    return L, yuz
DV.V.etiket = etiket

if __name__ == "__main__":
    rec = json.load(open(f"{A}/demirci_attack_3_rec_katman/klip.json"))["video_kareleri"]; T = []
    _, im, sil, say, L = DV.kare(28); print("28 silinen", sil, say)
    for i, n in enumerate(KOMBO + [28]):
        top = Image.new("RGBA", (W, H))
        for t in SIRA:
            if n == 28:
                q = Image.new("RGBA", (W, H)); k = im[t].getbbox()
                if k: q.paste(im[t].crop(k), (k[0] + DX, k[1]))
            else: q = Image.open(f"{A}/demirci_attack_3_rec_katman/{t}/{rec.index(n):02d}.png").convert("RGBA")
            os.makedirs(f"{D}/{t}", exist_ok=True); q.save(f"{D}/{t}/{i:02d}.png"); top.alpha_composite(q)
        s = Image.open(f"{A}/demirci_{'darbe' if n == 28 else 'kombo'}_video_kare/{n:03d}.png").convert("RGBA"); s = s.crop(s.getbbox()); b = top.crop(top.getbbox())
        fark = sum(x != y for x, y in zip(s.get_flattened_data(), b.get_flattened_data())) if s.size == b.size else (s.size, b.size); print(i, n, "videonun karesinden farklı piksel:", fark)
        os.makedirs(f"{D}/birlikte", exist_ok=True); top.save(f"{D}/birlikte/{i:02d}.png")
    json.dump({"sira": SIRA, "video": "demirci_kombo_v1.mp4 (48, 54, 56), demirci_darbe_olum_v1.mp4 (28)", "video_kareleri": KOMBO + [28], "dizi": [0, 1, 2, 3], "ms": MS, "kayma": [[0, 0]] * 3 + [[DX, 0]], "ayak": AYAK}, open(f"{D}/klip.json", "w"), indent=1)
    R = {"uzak_kol": (90, 200, 255), "kin": (255, 140, 0), "cizme": (140, 90, 40), "pantolon": (100, 160, 60), "bas": (255, 220, 120), "gomlek": (200, 150, 255), "onluk": (110, 110, 110), "kilic": (255, 0, 255), "namlu": (255, 255, 255), "kusak": (220, 30, 30), "kor": (255, 255, 0), "kol": (0, 110, 255)}
    e = Image.new("RGBA", (DV.W, DV.H)); z = e.load()
    for q, t in L.items(): z[q] = R[t] + (255,)
    k = im["birlikte"].getbbox(); p = Image.new("RGB", (940, 600), (40, 60, 50))
    for i, j in enumerate((im["birlikte"], e)): j = j.crop(k); j = j.resize((j.width * 2, j.height * 2), 0); p.paste(j, (10 + i * 470, 20), j)
    p.save(f"{A}/demirci_cakis_kalkis_etiket.png")
