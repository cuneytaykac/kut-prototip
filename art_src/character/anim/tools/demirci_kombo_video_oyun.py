"""Kanıt: solda ham video karesi, sağda OYUNA PAKETLENMİŞ katmanlardan kurulan kare; aynı boy, aynı an, oyundaki süreler.

Sıra: bekleme, 1., 2., 3. vuruş (kod süreleri), bekleme, ağır vuruş (ana oyunda yok; deneme sahnesinin süreleri). Paketin kaynak katmanlarla birebir aynı olduğunu da denetler.
Çıktı: demirci_kombo_video_oyun.gif. GIF süreleri 10 ms basamaklıdır. Çalıştır (anim klasöründe):  python tools/demirci_kombo_video_oyun.py
"""
import json, os, re
from functools import lru_cache
from PIL import Image, ImageDraw, ImageFont
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); R = os.path.join(A, "../../..", "assets/character/player_demirci")
KAT = ["arm_far", "scabbard", "boots", "trousers", "head", "face", "shirt", "apron", "sword", "blade", "sash", "ember", "arm"]; W, H, FX, FY = 600, 560, 232, 542; KIRP = (50, 150, 520, 556)
VIDEO = 640; OLCEK = 7.833 * .573 / 2560; GX, GY = .156 + .573 * 1230 / 2560, .407 + .573 * 2404 / 2560      # demirci_kombo_video_kare.py ile aynı
SIRA = [("idle", 500, "bekleme")] + [(f"attack_{i}{s}", 0, f"{i}. vuruş" + (" (toparlanma)" if s else "")) for i in (1, 2, 3) for s in ("", "_rec")] + [("idle", 500, "bekleme"), ("heavy_windup", 0, "ağır: hazırlık"), ("heavy", 0, "ağır: iniş"), ("heavy_rec", 0, "ağır: toparlanma"), ("idle", 500, "bekleme")]


@lru_cache(None)
def oyun(klip, n):
    o = Image.new("RGBA", (W, H))
    for t in KAT:
        s = open(f"{R}/base/{t}.tres", encoding="utf-8").read()
        if f'id="s_{klip}"' not in s: continue
        b = s[s.index(f'id="s_{klip}"'):]; kol = int(re.search(r"columns = (\d+)", b)[1]); x, y, w, h = map(int, re.search(r"Rect2i\((.*?)\)", b)[1].split(","))
        o.alpha_composite(Image.open(f"{R}/base/{t}/{klip}.png").convert("RGBA").crop((n % kol * w, n // kol * h, n % kol * w + w, n // kol * h + h)), (x + FX, y + FY))
    return o


def ham(v):
    """Ham video karesi, oyundaki kareyle aynı yere ve boya getirilmiş."""
    im = Image.open(f"{A}/demirci_kombo_v1_frames/{v:03d}.png").convert("RGB"); k = 1 / (OLCEK * VIDEO); im2 = im.resize((round(VIDEO * k), round(VIDEO * k)), Image.LANCZOS)
    o = Image.new("RGB", (W, H), im.getpixel((4, 4))); o.paste(im2, (round(230 - GX / OLCEK), round(540 - GY / OLCEK))); return o


if __name__ == "__main__":
    f = ImageFont.truetype("arial.ttf", 18); kare = []; sure = []; say = 0; kalan = 0; zemin = (148, 136, 135); w, h = KIRP[2] - KIRP[0], KIRP[3] - KIRP[1]
    for klip, ms, ad in SIRA:
        k = None if klip == "idle" else json.load(open(f"{A}/demirci_{klip}_katman/klip.json"))
        for n in range(1 if k is None else len(k["ms"])):
            if k:
                assert oyun(klip, n).tobytes() == Image.open(f"{A}/demirci_{klip}_katman/birlikte/{n:02d}.png").convert("RGBA").tobytes(), (klip, n); say += 1
            v = k["video_kareleri"][n] if k else 0; g = Image.new("RGB", (w * 2, h), zemin); g.paste(ham(v).crop(KIRP), (0, 0)); s = oyun(klip, n).crop(KIRP); g.paste(s, (w, 0), s); d = ImageDraw.Draw(g)
            vur = k and n == k["isabet_karesi"]
            for x, t in ((10, f"video {v}"), (w + 10, "oyun: " + ad + ("  İSABET" if vur else ""))): d.text((x, 8), t, font=f, fill="white", stroke_width=2, stroke_fill="black")
            gercek = (k["ms"][n] if k else ms) + kalan; yuvar = int(gercek / 10 + .5) * 10; kalan = gercek - yuvar; kare.append(g); sure.append(yuvar)
    pal = Image.new("RGB", (w * 2, h * 4)); [pal.paste(kare[i], (0, h * j)) for j, i in enumerate((1, 3, 13, -6))]; pal = pal.quantize(255); g = [x.quantize(palette=pal, dither=0) for x in kare]
    g[0].save(f"{A}/demirci_kombo_video_oyun.gif", save_all=True, append_images=g[1:], duration=sure, loop=0, disposal=1); print(say, "kare kaynak katmanlarla birebir aynı;", len(g), "kare", sum(sure), "ms")
    import sys
    if len(sys.argv) > 1:
        p = Image.new("RGB", (5 * w, -(-len(kare) // 5) * h // 2)); [p.paste(x.resize((w, h // 2)), (i % 5 * w, i // 5 * (h // 2))) for i, x in enumerate(kare)]; p.save(sys.argv[1])
