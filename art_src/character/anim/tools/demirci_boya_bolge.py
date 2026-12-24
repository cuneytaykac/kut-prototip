"""Yeni boyanın küçük bölge sayfası: hareket başına üç şerit (omuz askısı ve boyun, yakın bileklik, uzak bileklik), her kare 2 kat yakından.
Koşunun sayfasıyla (demirci_kosu4_kanit.bolgeler) aynı düzen. Bölgenin yeri katmanlardan bulunur; bileklik görünmüyorsa hücre boş kalır.
python -B tools/demirci_boya_bolge.py  → demirci_boya2/kucuk_bolgeler_1.png, _2.png, ...
"""
import os, sys
sys.dont_write_bytecode = True
T_ = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, T_); sys.argv = sys.argv[:1] + ["yok"]
import demirci_boya_klip as Q
from PIL import Image, ImageDraw
H, GEN, SAT = 134, 2516, 4                                       # hücre, sayfa eni, sayfada kaç bant
SIRALI = "idle run_start dash jump_rise jump_fall jump_land attack_1 attack_1_rec attack_2 attack_2_rec attack_3 attack_3_rec heavy_windup heavy heavy_rec air_attack plunge plunge_land plunge_rec hurt death wall_catch wall_hold wall_kick ledge_climb run".split()
BOLGE = (("aski", "askı ve boyun"), ("yakin", "yakın bileklik"), ("uzak", "uzak bileklik"))


def orta(N): N = list(N); return (sum(x for x, _ in N) / len(N), sum(y for _, y in N) / len(N)) if N else None


def yerler(ad, k, i):
    K = {t: Image.open(f"{Q.A}/{k}/{t}/{i:02d}.png").convert("RGBA") for t in Q.SIRA if os.path.exists(f"{Q.A}/{k}/{t}/{i:02d}.png")}
    K, _ = Q.duzelt(ad, i, K); ust = {}
    for t in Q.SIRA:
        b = K[t].getbbox() if t in K else None
        if not b: continue
        p = K[t].load()
        for y in range(b[1], b[3]):
            for x in range(b[0], b[2]):
                if p[x, y][3]: ust[x, y] = t
    R = {}; bas = orta(n for n, t in ust.items() if t in ("bas", "yuz")); L = {t: Q.etiket(K[t], t == "uzak_kol", ad == "run", (), "bekleme" if ad == "idle" and t == "uzak_kol" else Q.D.get(f"{ad}:{i}{'U' if t == 'uzak_kol' else 'Y'}", ()))[0] if t in K else {} for t in ("kol", "uzak_kol")}
    gov = orta([n for n, t in ust.items() if t == "gomlek"] + [n for n, m in L["kol"].items() if m == "al" and ust.get(n) == "kol"])
    if bas and gov: q = .80; R["aski"] = (bas[0] + (gov[0] - bas[0]) * q, bas[1] + (gov[1] - bas[1]) * q)
    for ad_, t in (("yakin", "kol"), ("uzak", "uzak_kol")):
        N = [n for n, m in L[t].items() if m == "deri" and ust.get(n) == t]
        if len(N) >= 40: R[ad_] = orta(N)
    return R


def main():
    KL = dict(Q.KLIP); blok = []
    for ad in SIRALI:
        n = max(Q.bilgi(KL[ad])["dizi"]) + 1; blok += [(ad, a, min(a + 18, n), n) for a in range(0, n, 18)]
    bant, x = [[]], 0
    for b in blok:
        w = (b[2] - b[1]) * H + 14
        if x + w > GEN: bant.append([]); x = 0
        bant[-1].append((x, b)); x += w
    for s0 in range(0, len(bant), SAT):
        B = bant[s0:s0 + SAT]; bh = 34 + 3 * (H + 2) + 8; im = Image.new("RGB", (GEN, len(B) * bh + 34), (46, 42, 48)); d = ImageDraw.Draw(im); g = (H - 2) // 2
        d.text((8, 4), "Yeni boya, küçük bölgeler. Her harekette üstten alta: " + ", ".join(y for _, y in BOLGE) + ". Boş hücre: bileklik o karede görünmüyor.", font=Q.yazi(20), fill=(200, 190, 180))
        for r, S in enumerate(B):
            for x0, (ad, a, z, n) in S:
                y0 = 34 + r * bh; d.text((x0 + 6, y0 + 3), ad if n <= 18 else f"{ad} {a}-{z - 1}", font=Q.yazi(20), fill=(240, 220, 190))
                for i in range(a, z):
                    f = Image.open(f"{Q.A}/demirci_boya2/{ad}/birlikte/{i:02d}.png").convert("RGBA"); z_ = Image.new("RGBA", f.size, (150, 175, 180, 255)); z_.alpha_composite(f); Y = yerler(ad, KL[ad], i)
                    for j, (b, _) in enumerate(BOLGE):
                        X, V = x0 + 4 + (i - a) * H, y0 + 30 + j * (H + 2)
                        if b not in Y: d.rectangle((X, V, X + 2 * g - 1, V + 2 * g - 1), fill=(58, 54, 60)); d.text((X + 3, V + 1), str(i), font=Q.yazi(15), fill=(150, 140, 140)); continue
                        u, v = round(Y[b][0] - g / 2), round(Y[b][1] - g / 2); c = Image.new("RGB", (g, g), (150, 175, 180)); c.paste(z_.convert("RGB"), (-u, -v)); im.paste(c.resize((2 * g, 2 * g), 0), (X, V)); d.text((X + 3, V + 1), str(i), font=Q.yazi(15), fill=(20, 20, 60))
        yol = f"{Q.A}/demirci_boya2/kucuk_bolgeler_{s0 // SAT + 1}.png"; im.save(yol); print(yol, im.size, flush=True)


if __name__ == "__main__": main()
