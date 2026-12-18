"""Kombo başlangıcı v2'nin belindeki siper kalıntısını ve uzak koldaki lekeyi komşu renkle kapatır (Şef'in bu resme verdiği istisna), videonun kadrajına koyar.

Akıştaki kırpma düğümünün yerel eşi: aynı kutular, aynı yerleşim. --tarif düğümün ops listesini yazar.
Çıktı: demirci_kombo_baslangic_v2_temiz.png (2560), demirci_kombo_baslangic_v2_kadraj.png (1440)
"""
import json, sys
from PIL import Image
from demirci_yesil_kare import A
N = 2560; RENK = {"yesil": (1474, 1190, 1484, 1200), "kara": (1342, 1262, 1352, 1268)}       # komşu düz alanlar
KUTU = [("yesil", (1432, 1180, 1470, 1204)), ("yesil", (1441, 1203, 1470, 1214)), ("yesil", (1456, 1213, 1469, 1225)),
        ("kara", (1331, 1279, 1348, 1325)), ("kara", (1342, 1305, 1357, 1338)), ("kara", (1349, 1320, 1365, 1349)), ("kara", (1354, 1333, 1375, 1363)), ("kara", (1366, 1355, 1383, 1378))]
C, B, X, Y = 1440, .573, .156, .407                  # tuval, resmin payı ve yeri


def tarif(bg):
    r = lambda v: round(v, 6); o = [{"type": "crop", "input": "source", "output": k, "left": r(a / N), "top": r(b / N), "right": r(1 - c / N), "bottom": r(1 - d / N)} for k, (a, b, c, d) in RENK.items()]
    o.append({"type": "place", "asset": "source", "x": X, "y": Y, "width": B, "height": B, "fit": "stretch"})
    return {"canvas": {"width": C, "height": C, "background": bg}, "ops": o + [{"type": "place", "asset": k, "x": r(X + B * a / N), "y": r(Y + B * b / N), "width": r(B * (c - a) / N), "height": r(B * (d - b) / N), "fit": "stretch"} for k, (a, b, c, d) in KUTU]}


if __name__ == "__main__":
    im = Image.open(f"{A}/demirci_kombo_baslangic_v2.png").convert("RGB"); t = im.copy()
    for k, b in KUTU: t.paste(im.crop(RENK[k]).resize((1, 1), Image.BOX).getpixel((0, 0)), b)
    kn = [im.getpixel((i, j)) for i in range(0, N, 16) for j in (2, N - 3)] + [im.getpixel((j, i)) for i in range(0, N, 16) for j in (2, N - 3)]; bg = tuple(sorted(c[i] for c in kn)[len(kn) // 2] for i in range(3))
    t.save(f"{A}/demirci_kombo_baslangic_v2_temiz.png"); n = round(B * C); z = Image.new("RGB", (C, C), bg); z.paste(t.resize((n, n), Image.LANCZOS), (round(X * C), round(Y * C))); z.save(f"{A}/demirci_kombo_baslangic_v2_kadraj.png")
    print("zemin", bg); print(json.dumps(tarif("#%02x%02x%02x" % bg)))
