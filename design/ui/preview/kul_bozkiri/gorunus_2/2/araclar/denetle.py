# python denetle.py <çıktı klasörü> : a_dovus'u kurar, ölçer, denetim kareleri çizer (gri, 480 px, siyah siluet, kızıl denemesi)
import math, random, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter
import kur as Q, karakter as C, sahne as G, renk as R
cik = sys.argv[1] + "/"; im, L = Q.a_dovus(True); rgb = im.convert("RGB"); rgb.save(cik + "a_dovus.png")
px = lambda im, k=None, adim=3: [p[:3] for n, p in enumerate((im.crop(k) if k else im).convert("RGBA").get_flattened_data()) if p[3] > 200 and n % adim == 0]
def ince(im, k):
    """İnce doku: açıklığın 9 piksellik ortalamasından sapması (0-255)"""
    g = im.convert("L").crop(k); b = g.filter(ImageFilter.BoxBlur(4)); d = [abs(x - y) for x, y in zip(g.get_flattened_data(), b.get_flattened_data())]; return (sum(v * v for v in d) / len(d)) ** .5
O = {}  # bugünkü oyun: aynı oda, aynı kamera, oyunun kendi resimleri
S0 = G.P + "assets/scenery/steppe/"; T0 = G.S; G.S = S0; G.res.cache_clear(); a0 = dict(G.AYAK); G.AYAK.update({"balbal_1": (68, 198), "balbal_2": (50, 172)})
ova0 = G.arka_plan(320); ze0 = G.zemin(G.oda("Steppe3_Climb"), (320, 201)); h0 = G.bos(); G.esya(h0, "balbal_1", 632, 256, (320, 201)); d0 = G.kormos("idle", 0)[0]; import cirak as CK; c0 = CK.cirak("attack_1", 0)[0]; G.S = T0; G.AYAK.update(a0); G.res.cache_clear()
yer = {"yeni": dict(dusman=px(L["dusman"], (1370, 560, 1540, 790)), okcu=px(L["dusman"], (440, 96, 590, 280)), cirak=px(L["cirak"]), duvar=px(L["zemin"], (1480, 560, 1720, 800), 5), kaya=px(L["zemin"], (300, 828, 1900, 1060), 11), ova=px(L["arka"], (0, 664, 1460, 730), 7), gok=px(L["arka"], (400, 0, 1700, 300), 13), heykel=px(L["sus"], (1595, 400, 1665, 515)), sicrama=px(L["esya"], (1215, 20, 1300, 255))),
       "bugün": dict(dusman=px(d0), okcu=px(d0), cirak=px(c0), duvar=px(ze0, (1480, 512, 1720, 752), 5), kaya=px(ze0, (300, 780, 1900, 1060), 11), ova=px(ova0, (0, 640, 1460, 700), 7), gok=px(ova0, (400, 0, 1700, 300), 13), heykel=px(h0), sicrama=px(h0))}
dz0 = G.kare('assets/character/domuz/body.png', 8, 9, 36, (-230, -343), False); yer['yeni']['domuz'] = px(C.domuz(dz0)[0]); yer['bugün']['domuz'] = px(dz0[0])
im2, L2 = Q.b_ova(True); yer['yeni']['ova'] = px(L2['arka'], (0, 640, 1920, 950), 23); yer['bugün']['ova'] = px(ova0, (0, 640, 1920, 950), 23); rgb2 = im2.convert('RGB'); rgb2.save(cik + 'b_ova.png')
o = {k: {a: R.ort(p) for a, p in v.items()} for k, v in yer.items()}
print("dE76 / dE2000 (bugün -> yeni)")
for a, b in (("dusman", "kaya"), ("dusman", "duvar"), ("dusman", "ova"), ("dusman", "gok"), ("dusman", "heykel"), ("dusman", "cirak"), ("dusman", "sicrama"), ("domuz", "ova"), ("domuz", "kaya"), ("cirak", "kaya"), ("cirak", "ova"), ("okcu", "gok"), ("sicrama", "heykel"), ("kaya", "ova")):
    e, y = [(R.de76(o[k][a], o[k][b]), R.de00(o[k][a], o[k][b])) for k in ("bugün", "yeni")]; print(f"  {a:8s} {b:8s} {e[0]:5.0f}/{e[1]:3.0f} -> {y[0]:5.0f}/{y[1]:3.0f}")
print("açıklık L*: " + "  ".join(f"{a} {o['bugün'][a][0]:.0f}->{o['yeni'][a][0]:.0f}" for a in o["yeni"]))
g = rgb.convert("L"); print("kare ortalaması", round(sum(i * n for i, n in enumerate(g.histogram())) / (1920 * 1080)))
g2 = rgb2.convert("L"); print("b_ova ortalaması", round(sum(i * n for i, n in enumerate(g2.histogram())) / (1920 * 1080)), " b_ova dövüş arkası ince doku %.1f" % ince(L2["arka"], (960, 700, 1500, 950)))
print("ince doku: dövüşün arkası %.1f, ova şeridi %.1f, gök %.1f, kaya %.1f | bugün ova %.1f, gök %.1f, kaya %.1f" % (ince(L["arka"], (1130, 670, 1400, 780)), ince(L2["arka"], (0, 640, 1920, 950)), ince(L["arka"], (700, 0, 1700, 280)), ince(L["zemin"], (300, 828, 1900, 1060)), ince(ova0, (0, 640, 1460, 1000)), ince(ova0, (700, 0, 1700, 280)), ince(ze0, (300, 780, 1900, 1060))))
tk = (37, 196, 214); uy = [p[:3] for p in G.kormos_goz(5)[0].get_flattened_data() if p[3] > 150]; u = R.ort(uy) if uy else R.lab(*tk)
def ana(im):   # figürün en renkli üçte biri: göz 'hangi taraf' kararını buradan verir
    P = [(max(p[:3]) - min(p[:3]), p[:3]) for p in im.get_flattened_data() if p[3] > 200]; P.sort(reverse=True); return R.ort([p for _, p in P[:len(P) // 3]])
A1, A2, A3 = ana(L["dusman"].crop((1370, 560, 1480, 790))), ana(L["cirak"]), ana(C.domuz(dz0)[0]); print("en renkli üçte bir, dE76: düşman-çırak %.0f, düşman-kaya %.0f, domuz-kaya %.0f, düşman-can kutusu %.0f" % (R.de76(A1, A2), R.de76(A1, o["yeni"]["kaya"]), R.de76(A3, o["yeni"]["kaya"]), R.de76(A1, R.lab(219, 140, 61))))
doku = lambda q, k: (lambda c: (lambda f: sum(i * v for i, v in enumerate(f)) / sum(f))(ImageChops.difference(c, c.filter(ImageFilter.BoxBlur(3))).histogram()))(q.convert("L").crop(k))
print("ortak/olc.py ölçüsüyle ince doku: b_ova dövüş arkası %.1f, a_dovus dövüş arkası %.1f, ova uzak/orta/yakın %.1f/%.1f/%.1f | bugün ova %.1f" % (doku(L2["arka"], (960, 700, 1500, 950)), doku(L["arka"], (1130, 670, 1400, 780)), doku(L2["arka"], (0, 610, 1920, 700)), doku(L2["arka"], (0, 700, 1920, 800)), doku(L2["arka"], (0, 800, 1920, 950)), doku(ova0, (0, 640, 1460, 1000))))
print("uyarı turkuazı dE00: " + "  ".join(f"{a} {R.de00(u, o['yeni'][a]):.0f}" for a in ("dusman", "gok", "ova", "kaya")))
kor = R.lab(255, 107, 31)
print("turuncu (Kor/işaret) dE00: " + "  ".join(f"{a} {R.de00(kor, o['yeni'][a]):.0f}" for a in ("dusman", "cirak", "sicrama")), " can kutusu-düşman %.0f" % R.de00(R.lab(219, 140, 61), o["yeni"]["dusman"]))
# ---- denetim kareleri
siyah = lambda im, L: [s := im.copy(), [(kr := Image.new("RGBA", im.size, (0, 0, 0, 255))).putalpha(L[k].getchannel("A")) or s.alpha_composite(kr) for k in ("dusman", "cirak")]][0]
u = Q.a_dovus(halkali=True).convert("RGB"); y = lambda q: q.resize((960, 540), Image.BOX)
D = Image.new("RGB", (1920, 1080)); D.paste(y(g.convert("RGB")), (0, 0)); D.paste(y(g2.convert("RGB")), (960, 0)); D.paste(y(siyah(im, L).convert("RGB")), (0, 540)); D.paste(y(siyah(im2, L2).convert("RGB")), (960, 540)); D.save(cik + "gri.png")
D = Image.new("RGB", (1920, 1080), (30, 30, 34)); m = lambda q: q.resize((480, 270), Image.BOX)
for n, q in enumerate((rgb, rgb2, u, u.convert("L").convert("RGB"))): D.paste(m(q), (n * 480, 0))
D.paste(u.crop((760, 178, 1400, 448)), (0, 270)); D.paste(u.crop((760, 178, 1400, 448)).resize((320, 135), Image.BOX), (650, 270))
for q, x in ((rgb.crop((740, 590, 1000, 800)), 980), (rgb.crop((550, 70, 730, 280)), 1250), (rgb2.crop((1060, 740, 1380, 950)), 1440)): D.paste(q, (x, 300))
yk = Image.new("RGB", (1920, 1080)); yk.paste(rgb.crop((960, 460, 1600, 820)).resize((1280, 720), 0), (0, 0)); yk = rgb.crop((760, 380, 1720, 920)).resize((1920, 1080), 0); yk.save(cik + "yakin.png")
# ---- kızıl denemesi: alev, işaret, can kutusu, turkuaz; açık ova ve koyu kaya önünde, kızıl düşman üstünde
def alev(w, h, s):
    r = random.Random(s); K = [(1, .95, .66), (1, .77, .26), (1, .48, .09), (.83, .22, .05), (.43, .07, .05)]; t = Image.new("RGBA", (w, h)); p = t.load(); n = w // 10 + 1; B = [r.uniform(.45, 1) for _ in range(n + 1)]
    for x in range(w):
        for yy in range(h):
            u = (h - yy) / h; c = 0
            for k in range(n):
                cx = (k + .5) * w / n + math.sin(u * 5 + k * 2 + s) * 3; ww = 6.5 * (1 - u / B[k]) if u < B[k] else 0
                if ww > 0: c = max(c, (1 - abs(x - cx) / ww) * (1 - u / B[k] * .55))
            if c > .06: i = 0 if c > .72 else 1 if c > .52 else 2 if c > .32 else 3 if c > .16 else 4; p[x, yy] = tuple(round(255 * v) for v in K[i]) + (255,)
    return t
t = Image.new("RGBA", (480, 270)); t.paste(im.crop((960, 608, 1200, 878)), (0, 0)); t.paste(im.crop((1500, 688, 1740, 958)), (240, 0)); t.paste(L2["arka"].crop((960, 690, 1200, 960)), (0, 0))
for x in (0, 240):
    for j, (dx, f) in enumerate(((62, Q.DI(C.dusman(G.kormos("idle", 0), maske=("idle", 0)))), (178, Q.DI(C.dusman(G.kormos("attack", 5), maske=("attack", 5)))))):
        q, kk = f; G.koy(t, q, x + dx - kk[0], 240 - kk[1])
        if j: q2, k2 = G.kormos_goz(5); G.koy(t, q2, x + dx - k2[0], 240 - k2[1])
        else:
            for ax, ay, w, h in ((6, -96, 46, 54), (-26, -128, 34, 44), (-14, -40, 32, 34)): G.koy(t, alev(w, h, ax + 50), x + dx + ax - w // 2, 240 + ay - h // 2)
    d = ImageDraw.Draw(t)
    for i in range(5): d.rectangle((x + 10 + i * 13, 8, x + 19 + i * 13, 17), fill=(219, 140, 61))
D.paste(t.convert("RGB").resize((960, 540), 0), (960, 540))
# boya kuralı karelerde titriyor mu: 6 yürüyüş, 5 saldırı karesi
D.paste(L2["arka"].convert("RGB").crop((0, 620, 960, 960)).resize((960, 540)), (0, 540))
for n, (h, i) in enumerate([("walk", v) for v in (0, 4, 8, 12, 16, 20)] + [("attack", v) for v in (0, 2, 4, 5, 9)]):
    q = Q.DI(C.dusman(G.kare("assets/character/kormos/%s.png" % h, *((6, 4) if h == "walk" else (4, 4)), i, (-187, -344) if h == "walk" else (-314, -509), False)))[0]; q = q.crop(q.getbbox()); D.paste(q, (4 + (n % 6) * 158, 800 + 272 * (n // 6) - q.height), q)
D.save(cik + "denetim.png")
