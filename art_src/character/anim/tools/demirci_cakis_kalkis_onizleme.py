"""Yere çakıştan kalkış: ölçü, önizleme sayfası ve GIF (solda şimdiki hâl, sağda kalkışlı). Çalıştır (anim klasöründe): python tools/demirci_cakis_kalkis_onizleme.py"""
import json, math, os
from PIL import Image, ImageDraw, ImageFont
import demirci_hava_video_gif as G
A = G.A; F = lambda b: ImageFont.truetype("arial.ttf", b); Z = G.Z
kare = [("down_land", 5), ("plunge_rec", 0), ("plunge_rec", 1), ("plunge_rec", 2), ("plunge_rec", 3), ("idle", 0)]
AD = ["çakışın son karesi", "1 · kombo 48", "2 · kombo 54", "3 · kombo 56", "4 · darbe 28", "bekleme"]


def bas(ad, i):
    D = f"{A}/demirci_{ad}_katman"; a = json.load(open(f"{D}/klip.json"))["ayak"]; m = Image.open(f"{D}/bas/{i:02d}.png").convert("RGBA").getchannel("A"); p = [(n % m.width, n // m.width) for n, v in enumerate(m.tobytes()) if v]
    return sum(x for x, _ in p) / len(p) - a[0], sum(y for _, y in p) / len(p) - a[1], len(p)


def sayfa():
    cw, ust = 330, 60; p = Image.new("RGB", (cw * 6, ust + 340 + 190 + 200), Z); d = ImageDraw.Draw(p); d.text((12, 10), "Yere çakıştan kalkış: çakışın son karesi → 4 kare (150 ms) → bekleme", font=F(26), fill=(30, 30, 34)); ms = G.klip("plunge_rec")[2]
    for i, ((ad, k), y) in enumerate(zip(kare, AD)):
        R, _, _, a = G.klip(ad); im = R[k]; X = i * cw + 130
        for sc, Y, sil in ((1, ust + 330, 0), (.5, ust + 520, 0), (.5, ust + 710, 1)):
            j = im.resize((round(im.width * sc), round(im.height * sc)), 0)
            if sil: b = Image.new("RGBA", j.size, (20, 20, 24, 255)); b.putalpha(j.getchannel("A")); j = b
            c = Image.new("RGBA", p.size); c.paste(j, (round(X - a[0] * sc), round(Y - a[1] * sc))); p.paste(c, (0, 0), c); d.line([(i * cw, Y + 1), (i * cw + cw, Y + 1)], fill=(150, 152, 158), width=2)
        d.text((i * cw + 12, ust), y + (f" · {ms[k]} ms" if ad == "plunge_rec" else ""), font=F(20), fill=(30, 30, 34))
    p.save(f"{A}/demirci_cakis_kalkis_onizleme.png")


def sahne(yeni):
    f = []; A_ = 10; h0 = G.yuk(.24); ek = lambda ad, t, h, y: f.append((*G.an(ad, t), h, y)); top = lambda ad: sum(G.klip(ad)[2])
    for q in range(0, 200, A_): ek("idle", q, 0, "bekleme")
    for q in range(0, 240, A_): ek("jump_rise", q, G.yuk(q / 1000), "zıplama")
    for q in range(0, 80, A_): ek("down_attack", q * 190 / 80, h0, "aşağı vuruş")
    q = 0
    while h0 - 560 * q / 1000 > 0: ek("down_attack", 191 + q, h0 - 560 * q / 1000, "aşağı vuruş"); q += A_
    for q in range(0, top("down_land"), A_): ek("down_land", q, 0, "çakış")
    if yeni:
        for q in range(0, top("plunge_rec"), A_): ek("plunge_rec", q, 0, "KALKIŞ (yeni)")
    while len(f) < N: ek("idle", 0, 0, "bekleme")
    return f


if __name__ == "__main__":
    b0 = None
    for ad, i in kare:
        x, y, n = bas(ad, i); print(ad, i, f"baş köke göre {x:.0f}, {y:.0f} px | adım {'-' if not b0 else f'{(x - b0[0]) / 2:+.0f}, {(y - b0[1]) / 2:+.0f} ekran px'} | baş alanı {n}"); b0 = (x, y)
    sayfa(); N = 170; S = [sahne(0), sahne(1)]; W, H = 470, 620; R = []
    for t in range(0, N, 2):
        z = Image.new("RGB", (2 * W, H), Z); d = ImageDraw.Draw(z); d.line([(0, H - 19), (2 * W, H - 19)], fill=(150, 152, 158), width=2)
        for k in (0, 1):
            o, a, h, y = S[k][t]; c = Image.new("RGBA", (W, H)); c.paste(o, (round(190 - a[0]), round(H - 20 - a[1] - h * 8))); z.paste(c, (k * W, 0), c); d.text((k * W + 10, 8), ("YENİ: " if k else "ŞİMDİ: ") + y, font=F(22), fill=(30, 30, 34))
        R.append(z)
    b = Image.new("RGB", (W * 8, H * 2)); s = R[-38:]
    for i, z in enumerate(s[:16]): b.paste(z.resize((W, H // 2)), (i % 8 * W, i // 8 * H // 2))
    b = Image.new("RGB", (2 * W * 4, H * 3))
    for i in range(12): b.paste(R[i * len(R) // 12], (i % 4 * 2 * W, i // 4 * H))
    b.save(os.path.join(os.environ["TEMP"], "cakis_sayfa.png")); q = b.quantize(255, dither=0); Q = [z.quantize(palette=q, dither=0) for z in R]
    for ad, ms in (("aday", 20), ("aday_yavas", 80)): Q[0].save(f"{A}/demirci_cakis_kalkis_{ad}.gif", save_all=True, append_images=Q[1:], duration=ms, loop=0, disposal=1); print(ad, len(Q), os.path.getsize(f"{A}/demirci_cakis_kalkis_{ad}.gif") // 1024, "KB")
    s = [S[1][t] for t in range(len(S[1])) if S[1][t][3] in ("KALKIŞ (yeni)",)]; print("kalkış", len(s) * 10, "ms")
