"""wall_hold ölçüleri. Birim: dünya (8 kaynak pikseli), köke göre, duvar sağdayken; x sağa, y aşağı artı. Çalıştır (anim klasöründe):  python tools/demirci_wall_hold_olc.py"""
import json, os
from PIL import Image
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); G = f"{A}/../../../assets/scenery/steppe"; YUZ = 56      # duvar yüzü: kök + 56 px
ten = lambda c: c[0] > 150 and c[0] > 1.25 * c[2]


def katman(k, i, *ad):
    """Verilen katmanların pikselleri, köke göre (kaynak pikseli): {(x, y): renk}"""
    ax, ay = json.load(open(f"{A}/{k}/klip.json", encoding="utf-8"))["ayak"]; o = {}
    for t in ad:
        f = f"{A}/{k}/{t}/{i:02d}.png"
        if os.path.exists(f): m = Image.open(f).convert("RGBA"); p = m.load(); o.update({(x - ax, y - ay): p[x, y][:3] for y in range(m.height) for x in range(m.width) if p[x, y][3]})
    return o


def ort(g): return sum(x for x, _ in g) / len(g) / 8, sum(y for _, y in g) / len(g) / 8
def bas(k, i): return ort(katman(k, i, "bas"))
def yaz(ad, q): print(f"  {ad}: {q[0]:+.1f}, {q[1]:+.1f}")


if __name__ == "__main__":
    for K, n in (("demirci_wall_hold_katman", 1), ("demirci_wall_hold_salinim_katman", 3)):
        for i in range(n):
            el = {q: c for q, c in katman(K, i, "uzak_kol").items() if q[1] < -330}; eld = [q for q, c in el.items() if not ten(c) and -355 <= q[1] < -332]; c = katman(K, i, "cizme"); nam = katman(K, i, "namlu"); uc = max(nam, key=lambda q: q[1])
            print(K, i); yaz("avuç ortası", ort(eld)); print(f"  avucun duvar yanı: {(max(x for x, y in eld if y >= -346) + 1) / 8:+.1f} (yüz +7,0)"); yaz("parmak ucu, en sağ", max(((x + 1) / 8, y / 8) for x, y in el)); print(f"  parmak ucu, en üst: {min(y for _, y in el) / 8:+.1f}")
            sol = [q for q in c if q[0] < -80]; yaz("çizmeler, ortası", ort(c)); print(f"  çizme tabanı: {(max(y for _, y in c) + 1) / 8:+.1f}; çizmelerin duvara en yakını {(max(x for x, _ in c) + 1) / 8:+.1f}, en uzağı {min(x for x, _ in c) / 8:+.1f}")
            yaz("kılıç ucu", (uc[0] / 8, (uc[1] + 1) / 8)); yaz("baş", bas(K, i)); yaz("kor", ort(katman(K, i, "kor"))); yaz("kuşak", ort([q for q in katman(K, i, "kusak") if q[1] < -153]))
    K = "demirci_wall_hold_katman"; h = bas(K, 0); print("komşu karelerin başı, köke göre (duvar sağda); fark: tutunmanın başı eksi o")
    for k, i in (("demirci_idle_katman", 0), ("demirci_jump_rise_katman", 5), ("demirci_jump_fall_katman", 0), ("demirci_jump_fall_katman", 5)): b = bas(k, i); print(f"  {k} {i}: {b[0]:+.1f}, {b[1]:+.1f} | fark {h[0] - b[0]:+.1f}, {h[1] - b[1]:+.1f}")
    for i in range(3):      # kopuş: yön döner, kare aynalanır
        b = bas("demirci_jump_rise_katman", i); ku = ort([q for q in katman("demirci_jump_rise_katman", i, "kusak")]); c = ort(katman("demirci_jump_rise_katman", i, "cizme")); hk = ort([q for q in katman(K, 0, "kusak") if q[1] < -153]); hc = ort(katman(K, 0, "cizme"))
        print(f"  kopuş jump_rise {i} (aynalı) baş {-b[0]:+.1f}, {b[1]:+.1f} | atlama: baş {-b[0] - h[0]:+.1f}, {b[1] - h[1]:+.1f}; bel {-ku[0] - hk[0]:+.1f}; çizmeler {-c[0] - hc[0]:+.1f}, {c[1] - hc[1]:+.1f}")
    # gövde (kılıç ve kalkık kol dışında) çarpışma ve hasar kutusuna göre nerede
    g = [(x / 8, y / 8) for x, y in katman(K, 0, "cizme", "pantolon", "bas", "gomlek", "onluk", "kusak", "kol", "kin")]; print(f"gövdenin ortası {sum(x for x, _ in g) / len(g):+.1f}; çarpışma kutusunun (-7..7) solunda kalan {100 * sum(x < -7 for x, _ in g) / len(g):.0f}%")
    ic = lambda dx, dy: 100 * sum(dx - 6 <= x <= dx + 6 and dy - 14 <= y <= dy + 14 for x, y in g) / len(g); en = max((ic(dx / 2, dy / 2), dx / 2, dy / 2) for dx in range(-30, 7) for dy in range(-48, -20)); print(f"hasar kutusu 12x28: bugünkü yerinde (0, -15) gövdenin {ic(0, -15):.0f}%'ini örter; en iyi ({en[1]:+.1f}, {en[2]:+.1f}): {en[0]:.0f}%; yalnız x kayarsa " + ", ".join(f"{dx}: {ic(dx, -15):.0f}%" for dx in (-4, -5, -6, -7, -8)))
    # el, kayanın çizili kenarına her yükseklikte değiyor mu (kaya resmi 256 satırda döner, 4 px = 1 birim)
    L, R = (Image.open(f"{G}/ground_{a}.png").convert("RGBA").getchannel("A").load() for a in ("left", "right")); EL = [next(x for x in range(56) if L[x, y] > 127) - 12 for y in range(256)]; ER = [43 - next(x for x in range(55, -1, -1) if R[x, y] > 127) for y in range(256)]
    el = [q for q in katman(K, 0, "uzak_kol") if q[1] < -330]
    for ad, E in (("sola bakan yüz", EL), ("sağa bakan yüz", ER)):
        b = [max((x + 1 - YUZ) / 2 - E[((y + 377) // 2 + s) % 256] for x, y in el) for s in range(256)]; print(f"{ad}: çizili kenar yüzden {min(E) / 4:+.2f} ile {max(E) / 4:+.2f} birim içeride; el kayaya en az {min(b) / 4:+.2f}, en çok {max(b) / 4:+.2f}, ortalama {sum(b) / 1024:+.2f} birim biniyor; değmediği yükseklik {sum(v <= 0 for v in b) / 2.56:.0f}%")
