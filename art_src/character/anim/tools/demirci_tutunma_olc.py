"""ledge_climb ölçüleri: baş ve namlu boyu öteki kliplerle, her karede gövde kökü (başın yerinden) ve temas noktaları. Birim: dünya (kaynak / 8), bloğun köşesine göre; x öne, y aşağı artı."""
import json, math, os
from PIL import Image
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
def yer(k): return f"demirci_{k}_katman".replace("_v1_katman", "_katman_v1")      # eski klipler: ..._katman_v1
def klip(k): return json.load(open(f"{A}/{yer(k)}/klip.json"))
def nok(k, i, t): p = Image.open(f"{A}/{yer(k)}/{t}/{i:02d}.png").getchannel("A"); d = p.load(); return [(x, y) for y in range(p.height) for x in range(p.width) if d[x, y]]
def ort(g): return sum(x for x, _ in g) / len(g), sum(y for _, y in g) / len(g)
def boy(g): a = max(g, key=lambda q: math.dist(q, g[0])); b = max(g, key=lambda q: math.dist(q, a)); return math.dist(a, b)
def bas_kok(k, i): b = ort(nok(k, i, "bas")); a = klip(k)["ayak"]; return b[0] - a[0], b[1] - a[1]      # başın ortası, köke göre
if __name__ == "__main__":
    ref = math.sqrt(sum(len(nok("attack_1", i, "bas")) for i in range(4)) / 4); ix, iy = bas_kok("idle", 0); j = klip("ledge_climb_v1"); kx, ky = j["blok_kosesi"]; ax, ay = j["ayak"]
    print("bekleme: baş köke göre %.1f %.1f, baş alanı kökü %.1f; 1. vuruş %.1f" % (ix / 8, iy / 8, math.sqrt(len(nok("idle", 0, "bas"))), ref)); print("kök (klip boyunca sabit) köşeye göre %.1f %.1f" % ((ax - kx) / 8, (ay - ky) / 8)); t = 0
    for i, n in enumerate(j["video_kareleri"]):
        s = nok("ledge_climb_v1", i, "bas"); b = ort(s); g = nok("ledge_climb_v1", i, "namlu"); c = nok("ledge_climb_v1", i, "cizme"); u = nok("ledge_climb_v1", i, "uzak_kol"); e = max(u, key=lambda q: q[0])
        print(i, "video", n, "t", t, "ms | baş köşeye göre %.1f %.1f | gövde kökü %.1f %.1f | baş alanı %+.0f%% | namlu %.0f | en alt ayak %.1f | boş elin ucu %.1f %.1f" % ((b[0] - kx) / 8, (b[1] - ky) / 8, (b[0] - ix - kx) / 8, (b[1] - iy - ky) / 8, 100 * (math.sqrt(len(s)) / ref - 1), boy(g), (max(y for _, y in c) + 1 - ky) / 8, (e[0] - kx) / 8, (e[1] - ky) / 8)); t += j["ms"][i]
    for k in ("attack_1", "attack_3", "heavy", "hurt"): print(k, "namlu", [round(boy(nok(k, i, "namlu"))) for i in klip(k)["dizi"]])
    for k, i in (("jump_rise", -1), ("jump_fall", 0), ("jump_fall", -1)): m = klip(k); q = m["dizi"][i]; b = bas_kok(k, q); print(k, q, "baş köke göre %.1f %.1f" % (b[0] / 8, b[1] / 8))
