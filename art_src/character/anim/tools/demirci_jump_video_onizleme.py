"""Zıplama videosunun önizlemesi (oyuna paketlemez): seçme kareler yan yana + yüz karşılaştırması (PNG), oyundaki süre ve yükseklikle hareket (GIF).

Çalıştır (anim klasöründe):  python tools/demirci_jump_video_onizleme.py
"""
import json, math
from PIL import Image, ImageDraw, ImageFont
from demirci_resim_kare import A
Z = (167, 172, 181); D = f"{A}/demirci_jump_video_kare"; B = {r["video"]: r for r in json.load(open(f"{D}/klip.json"))["kareler"]}
CIK, DUS, INIS = [22, 23, 24, 26, 28, 31], [42, 44, 46, 48, 50, 52], [62, 66, 70, 74, 77, 80, 83]; INIS_MS = 40      # videodaki kareler; 17-21 hayaletli ya da kol yüzü örtüyor


def kare(n):
    """Kare ve ayak noktası. Havada baş, bekleme boyunun altına inmez; bacak uzayınca taban ayak noktasında kalır."""
    k = Image.open(f"{D}/{n:03d}.png"); x0, y0, x1, y1 = B[n]["kutu"]; return k, (158, y1 if n >= 60 else y0 + max(303, y1 - y0))


def ekli(t): return Image.open(f"{A}/demirci_{t}_katman/birlikte/00.png").convert("RGBA"), json.load(open(f"{A}/demirci_{t}_katman/klip.json"))["ayak"]


def koy(zem, ka, x, y): k, ay = ka; b = k.getbbox(); q = k.crop(b); zem.paste(q, (x + b[0] - ay[0], y + b[1] - ay[1]), q)


def png():
    sec = [("bekleme", ekli("idle"))] + [(f"yükselme {n}", kare(n)) for n in (22, 24, 28)] + [("tepe 36", kare(36))] + [(f"düşme {n}", kare(n)) for n in (44, 48, 52)] + [(f"iniş {n}", kare(n)) for n in (62, 70, 78)]
    en = 290; p = Image.new("RGB", (en * len(sec), 420 + 420), Z); d = ImageDraw.Draw(p); d.font = ImageFont.truetype("arial.ttf", 18)
    for i, (ad, k) in enumerate(sec): koy(p, k, i * en + 130, 400); d.text((i * en + 8, 6), ad, fill="black")
    def bas(k): b = k.getbbox(); s = min(x for y in range(b[1], b[1] + 40) for x in range(b[0], b[2]) if k.getpixel((x, y))[3]); return k.crop((s - 8, b[1] - 4, s + 92, b[1] + 96)).resize((400, 400), 0)
    yuz = [("oyun: koşu 0", bas(Image.open(f"{A}/demirci_run_katman/birlikte/00.png").convert("RGBA"))), ("oyun: koşu 8", bas(Image.open(f"{A}/demirci_run_katman/birlikte/08.png").convert("RGBA")))] + [(f"zıplama {n}", bas(Image.open(f"{D}/{n:03d}.png"))) for n in (24, 31, 44, 50, 70)]
    for i, (ad, q) in enumerate(yuz): p.paste(q, (i * 440 + 10, 436), q); d.text((i * 440 + 14, 412), ad + " (4 kat)", fill="black")
    p.save(f"{A}/demirci_jump_video_onizleme.png")


def gif():
    H_, T = 384, .36; TD = T / math.sqrt(1.6); en, boy = 440, 760; F = []; adim = .02      # oyundaki fizik: 48 birim = 384 kaynak pikseli, düşüş 1,6 kat çekim
    def ekle(k, yuk): z = Image.new("RGB", (en, boy), Z); z.paste((120, 124, 132), (0, 740, en, boy)); koy(z, k, 190, 740 - round(yuk)); F.append(z.resize((en // 2, boy // 2), Image.BOX))
    bek = ekli("idle"); [ekle(bek, 0) for _ in range(15)]; t = 0
    while t < T: ekle(kare(CIK[min(len(CIK) - 1, int(t / T * len(CIK)))]), H_ * (1 - (1 - t / T) ** 2)); t += adim
    t = 0
    while t < TD: ekle(kare(DUS[min(len(DUS) - 1, int(t / TD * len(DUS)))]), H_ * (1 - (t / TD) ** 2)); t += adim
    for n in INIS: [ekle(kare(n), 0) for _ in range(INIS_MS // 20)]
    [ekle(bek, 0) for _ in range(20)]
    pal = Image.new("RGB", (en // 2 * 8, boy // 2 * 5)); [pal.paste(f, (i % 8 * en // 2, i // 8 * boy // 2)) for i, f in enumerate(F[14:54])]; pal = pal.quantize(255, dither=0); F = [f.quantize(palette=pal, dither=0) for f in F]
    F[0].save(f"{A}/demirci_jump_video_onizleme.gif", save_all=True, append_images=F[1:], duration=20, loop=0, disposal=1); print(len(F), "adım")


if __name__ == "__main__": png(); gif()
