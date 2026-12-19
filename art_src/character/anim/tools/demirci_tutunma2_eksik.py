"""Kanıt: eldeki tutunma videosunda elle asılma karesi yok. Üst sıra videonun kareleri, alt sıra 16. karenin bütün hâlinde köşeye indirilmiş denemesi (oyuna alınmaz)."""
import os
from PIL import Image, ImageDraw, ImageFont
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); K = (217.6, 502.3); W, H = 440, 620
f = ImageFont.truetype("arial.ttf", 22)
def panel(n, ad, dx=0, dy=0):
    s = Image.new("RGB", (W, H), (214, 208, 196)); d = ImageDraw.Draw(s); oy = -200; ky = K[1] + oy
    d.rectangle([K[0], ky, W, H], fill=(120, 116, 112)); m = Image.open(f"{A}/demirci_tutunma_video_kare/{n:03d}.png").convert("RGBA")
    s.paste(m, (round(dx), round(oy + dy)), m); d.rectangle([0, 0, W, 60], fill=(250, 248, 242))
    d.multiline_text((8, 4), ad, fill=(30, 30, 30), font=f); return s
P = [panel(20, "20: el açık, havada;\nköşeye değmiyor"), panel(22, "22: gövde zaten köşenin\nüstünde"), panel(23, "23: bulanık,\nçift kılıç"), panel(26, "26: ilk temas; göğüs kenarda,\nbaş köşenin üstünde"),
     panel(16, "Deneme: 16 köşeye indirildi;\nel açık, kenarı kavramıyor", K[0] - 284, 223), panel(26, "Sonraki kare yine 26: arada çekiliş\nyok, gövde 18 birim (70 px) atlar")]
S = Image.new("RGB", (W * 4 + 30, H * 2 + 10), "white")
for i, p in enumerate(P): S.paste(p, (i % 4 * (W + 10), i // 4 * (H + 10)))
d = ImageDraw.Draw(S); d.multiline_text((2 * (W + 10) + 20, H + 60), "Karar: eldeki kareler yetmiyor.\n\nEksik olan:\n- iki elle kenarı kavrayan asılı duruş\n- baş köşenin altından üstüne çekiliş\n  (en az 3 kare)\n\nÖlçü (1 birim = ekranda 4 px):\n- çırağın boyu 37 birim\n- uzanan elin ayaktan yüksekliği 44 birim\n- bugünkü tutunma aralığı 10-22 birim", fill=(30, 30, 30), font=ImageFont.truetype("arial.ttf", 28), spacing=10)
S.save(f"{A}/demirci_tutunma2_eksik.png")
