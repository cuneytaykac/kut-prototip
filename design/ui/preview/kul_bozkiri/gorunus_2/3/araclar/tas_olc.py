# Sıçrama işaretinin düşmandan, domuzdan ve süs heykelden farkı: python tas_olc.py <b karesi> <renk>
import json, sys
from PIL import Image
from renk import lab, de76
K = "../katman/"; A = {**json.load(open(K + "tas_ayak.json")), **json.load(open(K + "esya_ayak.json")), **json.load(open(K + "siper_ayak.json")), **json.load(open(K + "kr.json")), "sicrama_ui": [120, 304]}; b = Image.open(sys.argv[1]).convert("RGB"); r = sys.argv[2]
def ort(ad, x, y, kirp=None):
    m = Image.open(K + ad + ".png").convert("RGBA"); k = A[ad]; q, a = b.load(), m.load(); P = [lab(*q[round(x - k[0]) + u, round(y - k[1]) + v]) for v in range(m.height) for u in range(m.width) if a[u, v][3] > 200 and (not kirp or v < kirp) and round(y - k[1]) + v < 1080]; return tuple(sum(p[i] for p in P) / len(P) for i in range(3))
t, d, z, h, i = ort("sicrama_ui", 1500, 952, 292), ort(f"kr_{r}_idle", 1052, 952), ort(f"kr_{r}_domuz", 1300, 952), ort("siper", 556, 824), ort("cadir", 62, 956)
print(r, "L", round(t[0]), "düşman", round(de76(t, d)), "domuz", round(de76(t, z)), "siper", round(de76(t, h)), "çadır", round(de76(t, i)))
