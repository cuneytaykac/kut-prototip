"""Kanıt, soldan sağa: önceki duruş (yükselmede reddedilen _v2_red, düşmede _v1), üretilen görsel, OYUNA PAKETLENMİŞ katmanlardan kurulan yeni duruş; en sağda bekleme ve iniş.
Üst sıra yükselme, alt sıra düşme.

Çıktı: demirci_jump_resim_oyun.png. Ayrıca baş ve boy farkını ekran pikseliyle yazar (kaynak pikseli × 0,5).
"""
import json, os, re
from PIL import Image, ImageChops
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); R = os.path.join(A, "../../..", "assets/character/player_demirci")
SIRA = ["arm_far", "scabbard", "boots", "trousers", "head", "face", "shirt", "apron", "sword", "sash", "ember", "arm"]; W, H = 270, 400; FX, FY = 128, 385


def oyun(klip, n, katmanlar=SIRA):
    o = Image.new("RGBA", (W, H))
    for t in katmanlar:
        s = open(f"{R}/base/{t}.tres", encoding="utf-8").read()
        if f'id="s_{klip}"' not in s: continue
        b = s[s.index(f'id="s_{klip}"'):]; kol = int(re.search(r"columns = (\d+)", b)[1]); x, y, w, h = map(int, re.search(r"Rect2i\((.*?)\)", b)[1].split(","))
        o.alpha_composite(Image.open(f"{R}/base/{t}/{klip}.png").convert("RGBA").crop((n % kol * w, n // kol * h, n % kol * w + w, n // kol * h + h)), (x + FX, y + FY))
    return o


ayar = json.load(open(f"{A}/demirci_jump_resim.json")); z = (167, 172, 181); sira = []


def yerlestir(dosya, ayak):
    k = Image.open(dosya).convert("RGBA"); b = k.getbbox(); e = Image.new("RGBA", (W, H)); e.alpha_composite(k.crop(b), (b[0] - ayak[0] + FX, b[1] - ayak[1] + FY)); return e


for a in ayar:
    S = a["olcek"]; o = oyun(a["ad"], 0); assert yerlestir(f"{A}/demirci_{a['ad']}_katman/birlikte/00.png", a["ayak"]).tobytes() == o.tobytes(), a["ad"]
    if a["ad"] == "jump_land": continue
    src = Image.open(f"{A}/{a['gorsel']}").convert("RGB"); x0, y0, x1, y1 = a["kutu"]; k = Image.new("RGB", (round(W * S), round(H * S)), src.getpixel((8, 8)))
    k.paste(src.crop((x0 - 12, y0 - 12, x1 + 12, y1 + 12)), (round(x0 - 12 - a["kaynak"][0] + (a["tuval"][0] - a["ayak"][0] + FX) * S), round(y0 - 12 - a["kaynak"][1] + (a["tuval"][1] - a["ayak"][1] + FY) * S)))
    v1 = f"{A}/demirci_{a['ad']}_katman_" + ("v2_red" if a["ad"] == "jump_rise" else "v1"); sira += [yerlestir(f"{v1}/birlikte/00.png", json.load(open(f"{v1}/klip.json"))["ayak"]), k.resize((W * 2, H * 2), Image.LANCZOS), o, oyun("idle", 0) if a["ad"] == "jump_rise" else oyun("jump_land", 0)]
p = Image.new("RGB", (W * 2 * 4, H * 2 * 2), z)
for i, k in enumerate(sira):
    if k.mode == "RGBA": k = k.resize((W * 2, H * 2), 0)
    p.paste(k, (i % 4 * W * 2, i // 4 * H * 2), k if k.mode == "RGBA" else None)
p.save(f"{A}/demirci_jump_resim_oyun.png")
def olcu(klip, n):
    b = oyun(klip, n, ["head", "face"]).getbbox(); f = oyun(klip, n).getbbox(); return {"bas_x": (b[0] + b[2]) / 2 - FX, "bas_ust": b[1] - FY, "bas_en": b[2] - b[0], "boy": f[3] - f[1], "alt": f[3] - FY}
def ton(klip, n, t):
    v = [c for c in oyun(klip, n, [t]).get_flattened_data() if c[3] and sum(c[:3]) > 130]; return round(sum(sum(c[:3]) / 3 for c in v) / len(v))
M = {k: olcu(*k) for k in (("idle", 0), ("idle", 17), ("run", 0), ("run", 3), ("jump_rise", 0), ("jump_fall", 0), ("jump_land", 0))}
for k, v in M.items(): print(k, v, "parlaklık", {t: ton(*k, t) for t in ("face", "shirt", "apron", "boots", "sash")})
for a, b in ((("idle", 0), ("jump_rise", 0)), (("run", 3), ("jump_rise", 0)), (("jump_rise", 0), ("jump_fall", 0)), (("jump_fall", 0), ("jump_land", 0)), (("jump_land", 0), ("idle", 0)), (("jump_fall", 0), ("run", 3))):
    print(a[0], "→", b[0], "baş ekranda yatay", (M[b]["bas_x"] - M[a]["bas_x"]) / 2, "dikey", (M[b]["bas_ust"] - M[a]["bas_ust"]) / 2)
