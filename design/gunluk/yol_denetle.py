"""gunluk.md içindeki "Eldeki görüntüler" yollarının diskte olup olmadığına bakar.

Kullanım (proje kökünden ya da bu klasörden):  python design/gunluk/yol_denetle.py
Hiçbir dosyayı değiştirmez. Eksik yol varsa listeler ve 1 ile çıkar.

Kurallar:
- Yol proje köküne göredir; "N/" ile başlayan yol notlar klasörüdür.
- "/" içermeyen ad (ör. `okcu_kormos_v10.png`), aynı satırda ondan önce gelen yolun klasöründe aranır.
- "- Görüntü yok" ile başlayan satırlar denetlenmez.
"""
import io
import os
import re
import sys

BURASI = os.path.dirname(os.path.abspath(__file__))
KOK = os.path.normpath(os.path.join(BURASI, "..", ".."))
NOTLAR = ("C:/Users/User/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/"
          "side-session-notes/local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0")


def coz(yol, onceki_klasor):
    if yol.startswith("N/"):
        return os.path.join(NOTLAR, yol[2:])
    if "/" in yol:
        return os.path.join(KOK, yol)
    if onceki_klasor:
        return os.path.join(onceki_klasor, yol)
    return None


def main():
    metin = io.open(os.path.join(BURASI, "gunluk.md"), encoding="utf-8").read()
    gun = ""
    bolumde = False
    toplam = 0
    eksik = []
    gun_sayilari = {}
    for satir in metin.splitlines():
        if satir.startswith("## "):
            gun = satir[3:].strip()
            bolumde = False
            continue
        if satir.startswith("**"):
            bolumde = satir.startswith("**Eldeki görüntüler")
            continue
        if not bolumde or not satir.startswith("- "):
            continue
        if satir.startswith("- Görüntü yok"):
            continue
        klasor = None
        for yol in re.findall(r"`([^`]+)`", satir):
            tam = coz(yol, klasor)
            if tam is None:
                eksik.append((gun, yol, "klasörü belli değil"))
                continue
            toplam += 1
            gun_sayilari[gun] = gun_sayilari.get(gun, 0) + 1
            if os.path.exists(tam):
                klasor = os.path.dirname(tam)
            else:
                eksik.append((gun, yol, "diskte yok"))
    for g, n in gun_sayilari.items():
        print("%-28s %3d yol" % (g, n))
    print("Toplam %d yol, eksik %d" % (toplam, len(eksik)))
    for g, yol, neden in eksik:
        print("EKSIK  %s  |  %s  (%s)" % (g, yol, neden))
    return 1 if eksik else 0


if __name__ == "__main__":
    sys.exit(main())
