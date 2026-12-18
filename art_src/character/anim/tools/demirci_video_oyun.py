"""Kanıt: solda ham video karesi, sağda OYUNA PAKETLENMİŞ katmanlardan kurulan kare; aynı boy, aynı hız.

Çıktı: demirci_{idle,run}_video_oyun.gif ve kare kare denetim: demirci_{idle,run}_video_oyun.png
"""
import json, os, re
from PIL import Image
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); R = os.path.join(A, "../../..", "assets/character/player_demirci")
AD = {"uzak_kol": "arm_far", "kin": "scabbard", "cizme": "boots", "pantolon": "trousers", "bas": "head", "yuz": "face", "gomlek": "shirt", "onluk": "apron", "kilic": "sword", "kusak": "sash", "kor": "ember", "kol": "arm"}
for tur, src, kutu in (("idle", "demirci_idle_v1_frames", (70, 10, 230, 330)), ("run", "demirci_run_v2_frames", (40, 10, 256, 330))):
    K = json.load(open(f"{A}/demirci_{tur}_katman/klip.json")); fx, fy = K["ayak"]; cift = []
    adlar = sorted(os.listdir(f"{A}/{src}"))
    for n, v in [(d, K["video_kareleri"][d]) for d in K["dizi"]]:
        o = Image.new("RGBA", (320, 340))
        for t in K["sira"]:
            s = open(f"{R}/base/{AD[t]}.tres", encoding="utf-8").read(); b = s[s.index(f'id="s_{tur}"'):]
            kol = int(re.search(r"columns = (\d+)", b)[1]); x, y, w, h = map(int, re.search(r"Rect2i\((.*?)\)", b)[1].split(","))
            c = Image.open(f"{R}/base/{AD[t]}/{tur}.png").convert("RGBA").crop((n % kol * w, n // kol * h, n % kol * w + w, n // kol * h + h)); o.alpha_composite(c, (x + fx, y + fy))
        ham = Image.open(f"{A}/{src}/{[a for a in adlar if int(re.findall(r'(\d+)', a)[-1]) == v][0]}").convert("RGB")
        x0, y0, x1, y1 = kutu; k = 2; W, H = (x1 - x0) * k, (y1 - y0) * k
        sol = ham.crop((96 + x0 * 2.4, 82 + y0 * 2.4, 96 + x1 * 2.4, 82 + y1 * 2.4)).resize((W, H), Image.LANCZOS)
        zemin = Image.new("RGBA", o.size, ham.getpixel((20, 20)) + (255,)); zemin.alpha_composite(o)
        f = Image.new("RGB", (W * 2, H)); f.paste(sol, (0, 0)); f.paste(zemin.convert("RGB").crop(kutu).resize((W, H), 0), (W, 0)); cift.append(f)
    pal = Image.new("RGB", (cift[0].width, cift[0].height * 3))
    for i in range(3): pal.paste(cift[i * 5], (0, cift[0].height * i))
    pal = pal.quantize(255); ms = [round(sum(K["ms"][:i + 1]), -1) - round(sum(K["ms"][:i]), -1) for i in range(len(cift))]
    g = [f.quantize(palette=pal, dither=0) for f in cift]
    g[0].save(f"{A}/demirci_{tur}_video_oyun.gif", save_all=True, append_images=g[1:], duration=ms, loop=0)
    ilk = sorted({d: i for i, d in reversed(list(enumerate(K["dizi"])))}.items()); ozgun = [cift[i] for _, i in ilk]; sut = 5 if tur == "idle" else 8; w, h = cift[0].size; w //= 2; h //= 2
    p = Image.new("RGB", (sut * w, -(-len(ozgun) // sut) * h))
    for i, f in enumerate(ozgun): p.paste(f.resize((w, h), Image.BOX), (i % sut * w, i // sut * h))
    p.save(f"{A}/demirci_{tur}_video_oyun.png"); print(tur, len(cift), "kare", sum(ms), "ms", p.size)
