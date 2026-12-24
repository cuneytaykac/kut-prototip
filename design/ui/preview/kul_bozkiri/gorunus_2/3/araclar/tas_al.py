# UI/UX'in sıçrama nesnesini katmana alır (gövde ve bez ayrı, tuval 330x320, ayak 120,304). python tas_al.py <1|2|3> [açıklık]
# Biçim onundur; yalnız kaya olan (3) bu sahnenin kaya rampasına (palet.kaya) çevrilir, ip ve ot olduğu gibi kalır.
import json, sys
from PIL import Image, ImageChops
from renk import rampa
T = "C:/Users/User/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0/gorunus/tas/"; K = "../katman/"
hx = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)); n = sys.argv[1]; KZ = float(sys.argv[2]) if len(sys.argv) > 2 else 1.0
g = Image.open(f"{T}tas_{n}_yirtik.png").convert("RGBA"); b = Image.open(f"{T}tas_{n}_yirtik_bez.png").convert("RGBA")
if n == "3":
    r = rampa(g, [(0, hx("#2b2e2f")), (26, hx("#403f3b")), (44, hx("#57513f")), (60, hx("#6f634f")), (82, hx("#8a7a60")), (110, hx("#a8936f")), (150, hx("#cbb286")), (255, hx("#fbe6b4"))], kazanc=KZ)
    R, G, B, A = g.split(); ip = ImageChops.subtract(R, B).point(lambda v: 255 if v > 44 else 0); m = ImageChops.invert(ip); m.paste(0, (0, 299, g.width, g.height)); g = Image.composite(r, g, m)
if n == "2" and KZ != 1: A = g.getchannel("A"); g = g.convert("RGB").point(lambda v: min(255, round(v * KZ))).convert("RGBA"); g.putalpha(A)
g.save(K + "sicrama_ui.png"); b.save(K + "sicrama_ui_bez.png"); q = b.getbbox(); json.dump({"sicrama_ui": [120, 304], "sicrama_ui_bez": [120, 304], "bez": q}, open(K + "sicrama_ayak.json", "w")); print(n, q)
