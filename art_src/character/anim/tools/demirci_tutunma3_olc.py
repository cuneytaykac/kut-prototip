"""Tutunmanın üç klibinin ölçüleri. Birim: dünya (8 kaynak pikseli), köke göre; x sağa, YUKARI artı.
wall_catch ve wall_hold'da duvar sağda (+7), wall_kick'te solda (-7).
Çalıştır (anim klasöründe):  python tools/demirci_tutunma3_olc.py [tablo: yalnız kod notunun tablosu]"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image
import demirci_tutunma3_klip as T
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); C, H, K = (T.KLIP[a][0] for a in ("wall_catch", "wall_hold", "wall_kick"))
ten = lambda c: c[0] > 150 and c[0] > 1.25 * c[2]
_b = {}


def katman(k, i, *ad):
    if k not in _b: _b[k] = json.load(open(f"{A}/{k}/klip.json", encoding="utf-8"))
    ax, ay = _b[k]["ayak"][:2]; o = {}
    for t in ad:
        f = f"{A}/{k}/{t}/{i:02d}.png"
        if os.path.exists(f): m = Image.open(f).convert("RGBA"); p = m.load(); o.update({(x - ax, y - ay): p[x, y][:3] for y in range(m.height) for x in range(m.width) if p[x, y][3]})
    return o


def ort(g): g = list(g); return (sum(x for x, _ in g) / len(g) / 8, -sum(y for _, y in g) / len(g) / 8) if g else (0, 0)
def bas(k, i): return ort(katman(k, i, "bas"))
def kutu(g): return min(x for x, _ in g) / 8, max(x for x, _ in g) / 8 + .125, -min(y for _, y in g) / 8, -max(y for _, y in g) / 8 - .125
def f(q): return "(" + ", ".join(f"{v:+.1f}" for v in q) + ")"
def fark(a, b): return ((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2) ** .5


def parca(g):
    """Bağlı parçalar, büyükten küçüğe."""
    g = set(g); o = []
    while g:
        y = [g.pop()]
        for a, b in y:
            for i in (-1, 0, 1):
                for j in (-1, 0, 1):
                    q = (a + i, b + j)
                    if q in g: g.remove(q); y.append(q)
        o.append(y)
    return sorted(o, key=len, reverse=True)


def el(k, i, yon=1, t="uzak_kol"):
    """Duvardaki el: yumruğun ortası ve duvara en yakın noktası."""
    g = katman(k, i, t); ust = min(y for _, y in g); y = [q for q, c in g.items() if q[1] < ust + 30 and ten(c)]; return ort(y), max(y, key=lambda q: yon * q[0])


def tabanlar(k, i, yon=1):
    """İki çizme: her birinin duvara en yakın noktası (x, y) ve değdiği yükseklik aralığı."""
    o = []
    for p in parca(katman(k, i, "cizme"))[:2]:
        m = max(yon * x for x, _ in p); d = [y for x, y in p if yon * x >= m - 6]; o.append((yon * (m + 1) / 8, -sum(d) / len(d) / 8, -max(d) / 8, -min(d) / 8))
    return sorted(o, key=lambda q: -q[1])


def tablo():
    """Kod notundaki tablo: el ve tabanlar, köke göre birim, yukarı artı."""
    v = lambda x: f"{x:+.1f}".replace(".", ",").replace("-", "−"); n = lambda x: f"{x:.1f}".replace(".", ",").replace("-", "−")
    for k in (C, H, K):
        yon = -1 if k == K else 1; b = json.load(open(f"{A}/{k}/klip.json", encoding="utf-8"))
        for i, u in enumerate(b["video_kareleri"]):
            if k == H and i not in (0, 5, 9): continue
            (ex, ey), _ = el(k, i, yon); t = tabanlar(k, i, yon); q = bas(k, i); ms = " + ".join(str(m) for c, m in zip(b["dizi"], b["ms"]) if c == i); deger = lambda a: f"{v(a[0])}; {n(a[1])}"
            print(f"| {i + 1} | {'eski 16' if u == T.UZAN else u} | {ms} | {v(ex)}; {n(ey)} | {deger(t[0])} | {deger(t[1]) if len(t) > 1 else '–'} | {v(q[0])}; {n(q[1])} |")
        print()


if "tablo" in sys.argv: tablo(); sys.exit()
if __name__ == "__main__":
    print("== wall_catch ve wall_hold: duvar +7")
    for k in (C, H):
        for i, n in enumerate(_b.get(k, json.load(open(f"{A}/{k}/klip.json", encoding="utf-8")))["video_kareleri"]):
            e, u = el(k, i); print(k[8:18], i, n, "baş", f(bas(k, i)), "el ortası", f(e), "elin duvar yanı", f"{(u[0] + 1) / 8:+.1f}", "tabanlar", [f"x {a:+.1f} y {b:.1f} ({c:.1f}..{d:.1f})" for a, b, c, d in tabanlar(k, i)], "kor", f(ort(katman(k, i, "kor"))), "bel", f(ort(q for q in katman(k, i, "kusak") if q[1] < -145)))
    print("== wall_kick: duvar -7")
    for i, n in enumerate(json.load(open(f"{A}/{K}/klip.json", encoding="utf-8"))["video_kareleri"]):
        e, u = el(K, i, -1); print("kick", i, n, "baş", f(bas(K, i)), "el ortası", f(e), "elin duvar yanı", f"{u[0] / 8:+.1f}", "tabanlar", [f"x {a:+.1f} y {b:.1f} ({c:.1f}..{d:.1f})" for a, b, c, d in tabanlar(K, i, -1)], "kor", f(ort(katman(K, i, "kor"))))
    print("== baş atlaması (birim)")
    c0 = bas(C, 0); R, F = "demirci_jump_rise_katman", "demirci_jump_fall_katman"
    for k in (R, F): print(k[8:-7], [f"{i}: {f(bas(k, i))} → wall_catch 0: {fark(bas(k, i), c0):.1f}" for i in range(6)])
    print("wall_catch içinde", [round(fark(bas(C, i), bas(C, i + 1)), 1) for i in range(6)], "→ wall_hold", round(fark(bas(C, 6), bas(H, 0)), 1))
    print("wall_hold içinde", [round(fark(bas(H, i), bas(H, i + 1)), 1) for i in range(9)], "uçtan uca", round(fark(bas(H, 0), bas(H, 9)), 1))
    a = [bas(H, i) for i in range(10)]; b = bas(K, 0); print("wall_hold → wall_kick 0 (yön döner, kök 1 adım gider)", [round(fark((-x, y), (b[0] + T.yol(1)[0], b[1] + T.yol(1)[1])), 1) for x, y in a])
    # kopuş: ekrandaki baş = kökün yolu + başın köke göre yeri
    ad = []; h = 1
    for i, m in enumerate(T.dizi("wall_kick")[3]): n = round(m / (1000 / 60)); ad += [(K, i)] * n
    j = json.load(open(f"{A}/{R}/klip.json")); ad += [(R, d) for d, m in zip(j["dizi"], j["ms"]) for _ in range(round(m / (1000 / 60)))]; on = (-a[0][0], a[0][1])
    for h, (k, i) in enumerate(ad[:16], 1): x, y = T.yol(h); q = bas(k, i); q = (q[0] + x, q[1] + y); print("  adım", h, k[8:-7], i, "baş ekranda", f(q), "bir adımda gittiği", round(fark(q, on), 1), "kök yolu", f((x, y))); on = q
    print("== baş ve gövde boyu (kaynak pikseli)")
    for k, n in ((F, (0, 2, 5)), (R, (0, 5)), ("demirci_idle_katman", (0,)), ("demirci_run_katman", (0, 4)), (T.UZAN_KLASOR, (0,)), (C, (1, 2, 6)), (H, (0, 9)), (K, (0, 1, 3, 4))):
        for i in n:
            g = parca(katman(k, i, "bas"))[0]; y = parca(katman(k, i, "yuz"))[0]; b = kutu(g); v = kutu(y); print(f"  {k[8:-7]} {i}: baş {8 * (b[1] - b[0]):.0f} x {8 * (b[2] - b[3]):.0f}, alan {len(g)}; yüz {8 * (v[1] - v[0]):.0f} x {8 * (v[2] - v[3]):.0f}, alan {len(y)}")
