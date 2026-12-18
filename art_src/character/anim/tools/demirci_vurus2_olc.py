"""2. vuruşta kılıcın karakter köküne (ayak) göre yeri ve klip geçişlerinde sıçrama; pakete giren katmanlardan. Birim: taban pikseli (kaynak / 8), x öne, y aşağı artı."""
import json, math, os
from PIL import Image
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".")+"/.."; FX, FY = 232, 542
def nok(k, i, t): p = Image.open(f"{A}/demirci_{k}_katman/{t}/{i:02d}.png").getchannel("A"); d = p.load(); return [(x, y) for y in range(p.height) for x in range(p.width) if d[x, y]]
def ort(g): return sum(x for x, _ in g) / len(g), sum(y for _, y in g) / len(g)
def kilic(k, i):
    n = nok(k, i, "namlu"); g = nok(k, i, "kilic"); m = ort(n); s = [q for q in g if min(math.dist(q, r) for r in n[::5]) < 14]; sp = ort(s); uc = max(n, key=lambda q: math.dist(q, sp)); u = math.dist(uc, sp); ek = lambda q: ((q[0] - sp[0]) * (uc[0] - sp[0]) + (q[1] - sp[1]) * (uc[1] - sp[1])) / u
    return uc, sp, min(g, key=ek), m, ort(nok(k, i, "yuz"))
if __name__ == "__main__":
    f = lambda q: "(%.1f, %.1f)" % ((q[0] - FX) / 8, (q[1] - FY) / 8); son = None
    for k in ("attack_1_rec", "attack_2", "attack_2_rec", "attack_3"):
        c = json.load(open(f"{A}/demirci_{k}_katman/klip.json"))
        for i, v in enumerate(c["video_kareleri"]):
            uc, sp, top, m, y = kilic(k, i); print(k, i, "video", v, c["ms"][i], "ms  uç", f(uc), "siper", f(sp), "topuz", f(top), "" if not son else " öncekinden ekran px: kılıç %d baş %d" % (math.dist(m, son[0]) / 2, math.dist(y, son[1]) / 2)); son = m, y
