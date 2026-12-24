# Her düşman göğün önünde olsaydı: düşmanın b karesindeki pikselleri, a karesinde okçunun çevresindeki göğe karşı. python olc5.py
import json
from PIL import Image
from renk import lab, de76
G = "C:/Users/User/AppData/Local/Temp/claude/s/537372608083/scratchpad/gor/"; K = "../katman/"; A = json.load(open(K + "kr.json"))
g = [lab(*p) for p in Image.open(G + "bos_a.png").convert("RGB").crop((640, 100, 760, 225)).resize((40, 40), 1).get_flattened_data()]; o = tuple(sum(q[i] for q in g) / len(g) for i in range(3)); print("gök", [round(v) for v in o])
b = Image.open(G + "o_b_uyum.png").convert("RGB").load()
for h, x, y in (("idle", 1052, 952), ("walk", 1806, 824), ("domuz", 1300, 952)):
    m = Image.open(f"{K}kr_uyum_{h}.png").convert("RGBA"); k = A[f"kr_uyum_{h}"]; M = m.load(); D = [de76(lab(*b[round(x - k[0]) + u, round(y - k[1]) + v]), o) for v in range(m.height) for u in range(m.width) if M[u, v][3] > 200]
    print(h, "piksel", round(sum(D) / len(D)), "25 üstü %", 100 * sum(v > 25 for v in D) // len(D))
