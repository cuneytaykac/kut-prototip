"""2. vuruş için aday kare dizileri: kılıcın oyundaki vuruş alanıyla örtüşmesi, geçişlerde baş/kılıç/ayak sıçraması. Oyuna paketlemez.

Alan data/player_combo.tres'ten okunur (2. adım). Örtüşme: kılıcın çelik piksellerinin (namlu, siper) alan içinde kalan payı. Kareler: demirci_kombo_video_kare/.
Çıktı: demirci_vurus2_adaylar.png, demirci_vurus2_aday.gif (solda şimdiki, sağda aday A; 1 → 2 → 3). Çalıştır (anim klasöründe):  python tools/demirci_vurus2_aday.py
"""
import json, math, os, re
from PIL import Image, ImageDraw, ImageFont
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); FX, FY = 232, 542; KARE = 8      # 1 dünya birimi = 8 kaynak pikseli
t = open(f"{A}/../../../data/player_combo.tres", encoding="utf-8").read().split('id="Step_2"')[1].split("[sub_resource")[0]; v2 = lambda k: [float(x) for x in re.search(k + r" = Vector2\((.*?)\)", t)[1].split(",")]
(bw, bh), (ox, oy) = v2("hitbox_size"), v2("hitbox_offset"); ALAN = [FX + (ox - bw / 2) * KARE, FY + (oy - bh / 2) * KARE, FX + (ox + bw / 2) * KARE, FY + (oy + bh / 2) * KARE]
ADAY = {"şimdiki": [(29, 50), (30, 40), (31, 40), (33, 50), (37, 90)], "A: alçaktan öne savuruş": [(112, 20), (109, 30), (110, 40), (111, 40), (113, 60), (115, 80)],
        "B: 3. vuruşun dönüşü": [(53, 25), (54, 25), (55, 40), (56, 40), (57, 60), (59, 80)], "C: A'nın tersi, aşağı": [(112, 50), (111, 40), (110, 40), (109, 60), (108, 80)]}
isabet = lambda d: next(i for i in range(len(d)) if sum(m for _, m in d[:i]) >= 50)
kare = lambda n: Image.open(f"{A}/demirci_kombo_video_kare/{n:03d}.png").convert("RGBA")


def obek(P, r):
    en = []
    while P:
        g = [P.pop()]
        for x, y in g:
            for a in range(-r, r + 1):
                for b in range(-r, r + 1):
                    if (x + a, y + b) in P: P.remove((x + a, y + b)); g.append((x + a, y + b))
        en = max(en, g, key=len)
    return en


def olc(n):
    im = kare(n); p = im.load(); W, H = im.size; D = [(x, y) for y in range(H) for x in range(W) if p[x, y][3]]
    k = obek({q for q in D if min(p[q][:3]) > 100 and max(p[q][:3]) - min(p[q][:3]) < 26}, 3); ic = [q for q in k if ALAN[0] <= q[0] < ALAN[2] and ALAN[1] <= q[1] < ALAN[3]]
    yuz = obek({q for q in D if p[q][0] > 190 and p[q][0] - p[q][2] > 60}, 1); m = lambda g: (sum(x for x, _ in g) / len(g), sum(y for _, y in g) / len(g)); kx, ky = m(k)
    sxx = sum((x - kx) ** 2 for x, _ in k); syy = sum((y - ky) ** 2 for _, y in k); sxy = sum((x - kx) * (y - ky) for x, y in k); aci = -math.degrees(.5 * math.atan2(2 * sxy, sxx - syy))
    return {"ort": round(100 * len(ic) / len(k)), "en": round(100 * len({x for x, _ in ic}) / (ALAN[2] - ALAN[0])), "yuz": m(yuz), "kilic": (kx, ky), "aci": aci, "arka": min(x for x, y in D if y > FY - 12)}


if __name__ == "__main__":
    print("alan: dünya x %g..%g, y %g..%g; açık %s sn" % (ox - bw / 2, ox + bw / 2, oy - bh / 2, oy + bh / 2, re.search(r"active = (\S+)", t)[1])); M = {n: olc(n) for d in ADAY.values() for n, _ in d} | {n: olc(n) for n in (28, 37)}
    for ad, d in ADAY.items():
        i = isabet(d); N = [n for n, _ in d]; print(ad, sum(m for _, m in d[:]), "ms", {n: (f"{M[n]['ort']}%", f"en {M[n]['en']}%", "açı %d" % M[n]["aci"]) for n in N})
        print("   klip içinde kılıç ekran px", [round(math.dist(M[a]["kilic"], M[b]["kilic"]) / 2) for a, b in zip(N, N[1:])])
        for a, b, q in ((28, N[0], "1→2"), (N[-1], 37, "2→3")): x, y = M[a], M[b]; print("  ", q, a, "→", b, "ekran px: baş %d/%d, kılıç %d, arka ayak %d" % ((y["yuz"][0] - x["yuz"][0]) / 2, (y["yuz"][1] - x["yuz"][1]) / 2, math.dist(x["kilic"], y["kilic"]) / 2, (y["arka"] - x["arka"]) / 2))
    f = ImageFont.truetype("arial.ttf", 20); B = ImageFont.truetype("arialbd.ttf", 24); kir = (60, 180, 540, 560); w, h = 300, 238; sut = max(map(len, ADAY.values())); P = Image.new("RGB", (w * sut + 20, (h + 66) * len(ADAY)), (150, 151, 156)); d = ImageDraw.Draw(P); s = w / 480
    for r, (ad, dz) in enumerate(ADAY.items()):
        Y = r * (h + 66); i = isabet(dz); d.text((10, Y + 4), f"{ad}   isabet karesinde (video {dz[i][0]}) örtüşme %{M[dz[i][0]]['ort']}", font=B, fill=(20, 20, 20))
        for c, (n, ms) in enumerate(dz):
            im = kare(n).crop(kir).resize((w, h), Image.BOX); X = 10 + c * w; P.paste(im, (X, Y + 34), im); acik = sum(m for _, m in dz[:c]) in range(50, 130)
            if acik: d.rectangle([X + (ALAN[0] - kir[0]) * s, Y + 34 + (ALAN[1] - kir[1]) * s, X + (ALAN[2] - kir[0]) * s, Y + 34 + (ALAN[3] - kir[1]) * s], outline=(225, 30, 30) if c == i else (240, 150, 60), width=3)
            d.text((X + 60, Y + 34 + h + 4), f"{n}: %{M[n]['ort']}, {ms} ms" + ("  İSABET" if c == i else ""), font=f, fill=(190, 20, 20) if acik else (20, 20, 20))
    P.save(f"{A}/demirci_vurus2_adaylar.png")
    kat = lambda ad: [(Image.open(f"{A}/demirci_{ad}_katman/birlikte/{i:02d}.png").convert("RGBA"), ms) for i, ms in enumerate(json.load(open(f"{A}/demirci_{ad}_katman/klip.json"))["ms"])]
    bek = Image.new("RGBA", (600, 560)); bek.alpha_composite(Image.open(f"{A}/demirci_idle_katman/birlikte/00.png").convert("RGBA"), (FX - 154, FY - 324))
    def dizi(ad):
        an = []; 
        for im, ms in [(bek, 400)] + kat("attack_1") + kat("attack_1_rec") + [(kare(n), ms) for n, ms in ADAY[ad]] + kat("attack_3") + kat("attack_3_rec") + [(bek, 400)]: an += [im] * round(ms / 5)
        return an
    L, R = dizi("şimdiki"), dizi("A: alçaktan öne savuruş"); assert len(L) == len(R); G = []; S = []; kir = (50, 150, 520, 556); cw, ch = 470, 406; son = None; gec = 0
    for i, (a, b) in enumerate(zip(L, R)):
        if son == (id(a), id(b)): S[-1] += 5; continue
        son = (id(a), id(b)); g = Image.new("RGB", (cw * 2, ch), (150, 151, 156)); [g.paste(q.crop(kir), (X, 0), q.crop(kir)) for q, X in ((a, 0), (b, cw))]; e = ImageDraw.Draw(g); e.text((10, 8), "şimdiki", font=B, fill=(20, 20, 20)); e.text((cw + 10, 8), "aday A", font=B, fill=(20, 20, 20)); G.append(g); S.append(5)
    yu = []; k = 0
    for s_ in S: v = int((s_ + k) / 10 + .5) * 10; k += s_ - v; yu.append(v)
    pal = Image.new("RGB", (cw * 2, ch * 3)); [pal.paste(G[j], (0, ch * q)) for q, j in enumerate((3, 8, 14))]; pal = pal.quantize(255); G = [g.quantize(palette=pal, dither=0) for g in G]; G[0].save(f"{A}/demirci_vurus2_aday.gif", save_all=True, append_images=G[1:], duration=yu, loop=0, disposal=1); print("gif", len(G), "kare", sum(yu), "ms, gerçek", len(L) * 5)
