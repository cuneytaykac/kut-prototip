"""Koşu 4: karenin BÜTÜN hâlinde ne kadar kayacağını bulur; yöntem demirci_kosu3_kilit ile aynı. Girdi demirci_kosu4_kare_ham/, çıktı demirci_kosu4_kilit.json.
python -B tools/demirci_kosu4_kilit.py
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from demirci_kosu3_kilit import bul, ADIM
from demirci_kosu4_kare import A

if __name__ == "__main__":
    B, kay = bul(f"{A}/demirci_kosu4_kare_ham"); tam = [round(v) for v in kay]
    json.dump({"kay": tam, "kay_olculen": kay, "basislar": [[i for i, *_ in b] for b in B], "adim_kaynak_piksel": ADIM}, open(f"{A}/demirci_kosu4_kilit.json", "w"), indent=1)
    for b in B: print("basış", b[0][0], "-", b[-1][0], "| ayağın adımları (ekran pikseli)", " ".join("%.1f" % ((c[1] - a[1]) / 2) for a, c in zip(b, b[1:])), "| olması gereken -8.7")
    print("kayma (kaynak piksel)", tam); print("en çok %.1f ekran pikseli; kareden kareye en çok %.1f" % (max(map(abs, tam)) / 2, max(abs(a - b) for a, b in zip(tam, tam[1:] + tam[:1])) / 2))
