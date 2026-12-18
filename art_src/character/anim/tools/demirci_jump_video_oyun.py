"""Kanıt: solda ham video karesi, sağda OYUNA PAKETLENMİŞ katmanlardan kurulan kare; aynı boy, aynı an, oyundaki zıplama yayı.

Kare akışı başsız sınamadan (demirci_sinama_ziplama.gd, dik zıplama; 60 kare/sn). Çıktı: demirci_jump_video_oyun.gif. Ayrıca geçişlerde başın ekrandaki yer değişimini yazar (kaynak pikseli × 0,5).
"""
import json, os, re
from functools import lru_cache
from PIL import Image, ImageDraw, ImageFont
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); R = os.path.join(A, "../../..", "assets/character/player_demirci")
KAT = ["arm_far", "scabbard", "boots", "trousers", "head", "face", "shirt", "apron", "sword", "sash", "ember", "arm"]; W, H, FX, FY = 320, 400, 161, 370
AKIS = [("idle", 0, 12)] + [("jump_rise", i, n) for i, n in enumerate((3, 2, 4, 4, 4, 5))] + [("jump_fall", i, n) for i, n in enumerate((3, 2, 3, 3, 3, 4))] + [("jump_land", i, n) for i, n in enumerate((2, 1, 2, 2, 2))] + [("idle", 0, 16)]
YUKSEK, CIK, DUS = 50.3 * 8, 22, 18                   # sınamada ölçülen yükseklik (kaynak pikseli), yükselme ve düşme süresi (kare)
video = json.load(open(f"{A}/demirci_jump_video_kare/klip.json")); VR = {r["video"]: r for r in video["kareler"]}; VS = video["olcek"]


@lru_cache(None)
def oyun(klip, n, katmanlar=tuple(KAT)):
    o = Image.new("RGBA", (W, H))
    for t in katmanlar:
        s = open(f"{R}/base/{t}.tres", encoding="utf-8").read()
        if f'id="s_{klip}"' not in s: continue
        b = s[s.index(f'id="s_{klip}"'):]; kol = int(re.search(r"columns = (\d+)", b)[1]); x, y, w, h = map(int, re.search(r"Rect2i\((.*?)\)", b)[1].split(","))
        o.alpha_composite(Image.open(f"{R}/base/{t}/{klip}.png").convert("RGBA").crop((n % kol * w, n // kol * h, n % kol * w + w, n // kol * h + h)), (x + FX, y + FY))
    return o


@lru_cache(None)
def ham(klip, n):
    """Ham video karesi, oyundaki kareyle aynı yere ve boya getirilmiş."""
    v = 0 if klip == "idle" else json.load(open(f"{A}/demirci_{klip}_katman/klip.json"))["video_kareleri"][n]
    im = Image.open(f"{A}/demirci_jump_v1_frames/{v:03d}.png").convert("RGB"); r = VR[v]; b = oyun(klip, n).getbbox()
    im = im.resize((round(im.width / VS), round(im.height / VS)), Image.LANCZOS); o = Image.new("RGB", (W, H), im.getpixel((4, 4)))
    o.paste(im, (round(-X0 / VS) + FX - 161, round(b[1] - (r["y0"] + r["kutu"][1])))); return o


import demirci_jump_video_kare as VK
_b = VK.olc(f"{A}/demirci_jump_v1_frames/000.png"); X0 = (_b[0] + _b[2]) / 2 - 158 * VS
if __name__ == "__main__":
    for ad in ("jump_rise", "jump_fall", "jump_land"):
        k = json.load(open(f"{A}/demirci_{ad}_katman/klip.json")); fx, fy = k["ayak"]
        for n in k["dizi"]:
            e = Image.new("RGBA", (W, H)); s = Image.open(f"{A}/demirci_{ad}_katman/birlikte/{n:02d}.png"); b = s.getbbox(); e.alpha_composite(s.crop(b), (b[0] - fx + FX, b[1] - fy + FY)); assert e.tobytes() == oyun(ad, n).tobytes(), (ad, n)
    print("paketteki 17 kare kaynak katmanlarla birebir aynı")
    an = [(k, n) for k, n, s in AKIS for _ in range(s)]; kare = []; TH = H + round(YUKSEK) + 24; z = ham("idle", 0).getpixel((4, 4)); f = ImageFont.truetype("arial.ttf", 18)
    for i in range(0, len(an)):
        t = i - 12; h = 0 if t < 0 else YUKSEK * (1 - (1 - t / CIK) ** 2) if t <= CIK else max(0, YUKSEK * (1 - ((t - CIK) / DUS) ** 2)); y = TH - H - round(h)
        g = Image.new("RGB", (W * 2, TH), z); g.paste(ham(*an[i]).crop((0, 0, W, FY + 22)), (0, y)); s = oyun(*an[i]); g.paste(s, (W, y), s); d = ImageDraw.Draw(g); d.line((0, TH - H + FY, W * 2, TH - H + FY), fill=(110, 112, 118)); d.text((10, 8), "video", font=f, fill=(30, 30, 30)); d.text((W + 10, 8), "oyun", font=f, fill=(30, 30, 30)); kare.append(g)
    kare = [k.crop((0, 0, W * 2, TH)) for k in kare]; pal = Image.new("RGB", (W * 2, TH * 3)); [pal.paste(kare[i], (0, TH * j)) for j, i in enumerate((14, 45, 55))]; pal = pal.quantize(255)
    sure = [round((i + 1) * 100 / 60) * 10 - round(i * 100 / 60) * 10 for i in range(len(kare))]; g = [k.quantize(palette=pal, dither=0) for k in kare]
    g[0].save(f"{A}/demirci_jump_video_oyun.gif", save_all=True, append_images=g[1:], duration=sure, loop=0); print(len(g), "kare", sum(sure), "ms")
    def bas(k, n): b = oyun(k, n, ("head", "face")).getbbox(); return (b[0] + b[2]) / 4, b[1] / 2
    for a, b in ((("idle", 0), ("jump_rise", 0)), (("run", 3), ("jump_rise", 0)), (("jump_rise", 5), ("jump_fall", 0)), (("jump_rise", 3), ("jump_fall", 0)), (("jump_fall", 5), ("jump_land", 0)), (("jump_land", 4), ("idle", 0)), (("jump_fall", 5), ("run", 0)), (("jump_fall", 5), ("run", 8))):
        (ax, ay), (bx, by) = bas(*a), bas(*b); print(*a, "→", *b, "baş ekranda yatay", bx - ax, "dikey", by - ay)
    for k, n in (("jump_rise", 6), ("jump_fall", 6), ("jump_land", 5)): v = [bas(k, i) for i in range(n)]; print(k, "içinde en çok", max(abs(a[0] - b[0]) for a, b in zip(v, v[1:])), max(abs(a[1] - b[1]) for a, b in zip(v, v[1:])))
