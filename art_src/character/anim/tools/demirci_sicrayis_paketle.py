"""Ağaçtan ve yaydan sıçrayışı (leap_tree, leap_bow) oyuna girecek biçimde paketler.

python -B tools/demirci_sicrayis_paketle.py paketle <geçici klasör>
    demirci_sicrayis_paket/ kurulur, oyundaki hiçbir dosyaya yazılmaz. Denemesi geçici iki kopyada yapılır: oyunun bugünkü hâli ve üstüne
    demirci_boya2_paket (26 klibin yeni boyası) konmuş hâli. İkisinde de eklenen satırlar çıkarılınca eski dosya bayt bayt kalmalı,
    paketten geri birleşen her kare demirci_sicrayis_{agac,yay}_al/birlikte ile aynı olmalı.
python -B tools/demirci_sicrayis_paketle.py ekle <proje kökü>
    Yeni resimleri ve iki klibi koyar; var olan .tres'lere YALNIZ iki klibin satırlarını ekler. Satır zaten varsa dokunmaz: yeniden
    çalıştırmak güvenli. Oyuna bununla Kodlama alır, sonra --import.
"""
import json, re, shutil, sys
from pathlib import Path
A = Path(__file__).resolve().parents[1]; KOK = A.parents[2]; KIP, YER = sys.argv[1], Path(sys.argv[2]).resolve(); sys.argv = [sys.argv[0]]; sys.dont_write_bytecode = True
sys.path[:0] = [str(KOK / "tools")]
from PIL import Image, ImageChops
AD, PAKET, G = {"leap_tree": "agac", "leap_bow": "yay"}, A / "demirci_sicrayis_paket", "assets/character/player_demirci"


def oku(f): return f.read_bytes().decode("utf8")


def yaz(f, s): f.parent.mkdir(parents=True, exist_ok=True); f.write_bytes(s.encode("utf8"))


# ---------------- Satır ekleme ve geri çıkarma ----------------
def liste(s, ad, ref):
    """`<ad> = Array[...]([...])` satırının sonuna"""
    y, n = re.subn(rf'(?m)^({ad} = Array\[[^\n]*?\]\(\[)([^\n]*)(\]\))', lambda m: m.group(1) + ", ".join(filter(None, [m.group(2), ref])) + m.group(3), s); assert n == 1, ad; return y


def sonra(s, kalip, satir):
    m = list(re.finditer(kalip, s)); assert m, kalip; return s[:m[-1].end()] + satir + s[m[-1].end():]


def katmana(s, k, ad, v):
    if f'id="t_{ad}"' in s: return s
    s = sonra(s, r'(?m)^\[ext_resource type="Texture2D"[^\n]*\n', f'[ext_resource type="Texture2D" path="res://{G}/base/{k}/{ad}.png" id="t_{ad}"]\n'); i = s.index("\n[resource]\n") + 1
    s = s[:i] + f'[sub_resource type="Resource" id="s_{ad}"]\nscript = ExtResource("2_sheet")\nclip_name = &"{ad}"\ntexture = ExtResource("t_{ad}")\ncolumns = {v["columns"]}\ncell = Rect2i({", ".join(map(str, v["cell"]))})\n\n' + s[i:]
    return liste(s, "sheets", f'SubResource("s_{ad}")')


def listeye(s, ad):
    if f'id="c_{ad}"' in s: return s
    return liste(sonra(s, r'(?m)^\[ext_resource type="Resource" path="[^"]*/clips/[^\n]*\n', f'[ext_resource type="Resource" path="res://{G}/clips/{ad}.tres" id="c_{ad}"]\n'), "clips", f'ExtResource("c_{ad}")')


def kilica(s, ad, v):
    """hilt tablosuna, adı sıradaki yerine"""
    i = s.index("hilt = {\n") + 9; j = s.index("\n}", i); R = s[i:j].split(",\n")
    if any(r.startswith(f'&"{ad}"') for r in R): return s
    n = next((k for k, r in enumerate(R) if r.split('"')[1] > ad), len(R)); R.insert(n, f'&"{ad}": PackedVector2Array({", ".join(f"{q:.1f}" for q in v)})'); return s[:i] + ",\n".join(R) + s[j:]


def cikar(s, ad):
    s = re.sub(rf'(?m)^\[ext_resource [^\n]*id="[tc]_{ad}"\]\n', "", s); s = re.sub(rf'(?s)\[sub_resource type="Resource" id="s_{ad}"\]\n.*?\n\n', "", s); s = re.sub(rf'(?m)^&"{ad}": [^\n]*\n', "", s); return re.sub(rf', (?:Sub|Ext)Resource\("[sc]_{ad}"\)', "", s)


def ekle(kok, sessiz=False):
    S = json.loads(oku(PAKET / "satirlar.json")); n = d = 0
    if not (kok / G / "player_sprites.tres").exists(): raise SystemExit(f"{kok}: burada {G} yok")
    for f in sorted((PAKET / "yeni").rglob("*")):
        if f.is_file(): h = kok / f.relative_to(PAKET / "yeni"); h.parent.mkdir(parents=True, exist_ok=True); shutil.copyfile(f, h); n += 1
    def isle(f, is_):
        nonlocal d; ham = oku(f); crlf = "\r\n" in ham; e = ham.replace("\r\n", "\n"); y = is_(e)
        if y != e: yaz(f, y.replace("\n", "\r\n") if crlf else y); d += 1
    def hepsi(is_):
        def g(s):
            for ad in AD: s = is_(s, ad)
            return s
        return g
    for k, v in S["katman"].items(): isle(kok / G / f"base/{k}.tres", hepsi(lambda s, ad: katmana(s, k, ad, v[ad]) if ad in v else s))
    isle(kok / G / "player_sprites.tres", hepsi(listeye)); isle(kok / "data/damga/sword_pose.tres", hepsi(lambda s, ad: kilica(s, ad, S["kabza"][ad])))
    if not sessiz: print(f"{n} yeni dosya yerinde, {d} dosyaya satır eklendi" + (" (hepsi zaten vardı)" if not d else ""))
    return d


# ---------------- Paket ----------------
def ayni(a, b):
    duz = lambda im: ImageChops.composite(im, Image.new("RGBA", im.size), im.getchannel("A").point(lambda v: 255 if v else 0)); return a.size == b.size and ImageChops.difference(duz(a), duz(b)).getbbox(alpha_only=False) is None


def kabza(kok):
    """tools/pack_sword_pose.py geçici kopyada koşar; yalnız iki klibin satırı alınır"""
    import pack_sword_pose as ps; ps.ROOT, ps.BASE, ps.OUT = kok, kok / G, YER / "olculen.tres"; import io, contextlib
    with contextlib.redirect_stdout(io.StringIO()): ps.main()
    s = oku(ps.OUT); eski = oku(KOK / "data/damga/sword_pose.tres").replace("\r\n", "\n"); R = {}
    for ad in AD: s2 = re.search(rf'(?m)^&"{ad}": PackedVector2Array\(([^)]*)\)', s[s.index("hilt = {"):]); q = [float(v) for v in s2.group(1).split(",")]; R[ad] = [q[i:i + 4] for i in range(0, len(q), 4)]
    return R


def isaret(kok, ad, q, i, katman="sword"):
    """check_damga.gd: işaretin (kının ağzı) 4 piksel çevresinde katmanın dolu pikseli var mı"""
    s = oku(kok / G / f"base/{katman}.tres"); m = re.search(rf'clip_name = &"{ad}"\n[^\n]*\ncolumns = (\d+)\ncell = Rect2i\(([^)]*)\)', s); c = int(m.group(1)); x, y, w, h = map(int, m.group(2).split(",")); im = Image.open(kok / G / f"base/{katman}/{ad}.png").convert("RGBA").getchannel("A"); X, Y = int(q[0] - x), int(q[1] - y)
    return any(0 <= X + a < w and 0 <= Y + b < h and im.getpixel((i % c * w + X + a, i // c * h + Y + b)) > 127 for a in range(-4, 5) for b in range(-4, 5))


def birlestir(kok, ad, sira, n, tuval, ayak):
    im = Image.new("RGBA", tuval)
    for k in sira:
        s = oku(kok / G / f"base/{k}.tres").replace("\r\n", "\n"); m = re.search(rf'clip_name = &"{ad}"\ntexture = ExtResource\("([^"]*)"\)\ncolumns = (\d+)\ncell = Rect2i\(([^)]*)\)', s)
        if not m: continue
        yol = re.search(rf'path="res://([^"]*)" id="{m.group(1)}"', s).group(1); c = int(m.group(2)); x, y, w, h = map(int, m.group(3).split(",")); im.alpha_composite(Image.open(kok / yol).convert("RGBA").crop((n % c * w, n // c * h, n % c * w + w, n // c * h + h)), (x + ayak[0], y + ayak[1]))
    return im


def paketle():
    import pack_player_layers as base, pack_player_demirci as pk
    SIRA = list(pk.LAYERS.values()); shutil.rmtree(PAKET / "yeni", ignore_errors=True); base.OUT = PAKET / "yeni" / G; moves, bil = {}, {}
    for ad, k in AD.items():
        bil[ad] = i = json.loads(oku(A / f"demirci_sicrayis_{k}_katman/klip.json")); moves[ad] = pk.pack_move(ad, A / f"demirci_sicrayis_{k}_al", i); b = pk.bounds([s["cell"] for s in moves[ad].values()])
        base.write_clip({"name": ad, "loop": False, "ms": i["ms"], "reference_speed": 0.0, "cells": [], "orders": [SIRA] * len(i["ms"]), "bounds": b}); print(ad, len(i["ms"]), "kare", sum(i["ms"]), "ms,", len(moves[ad]), "katman; görünmeyen:", sorted(set(SIRA) - set(moves[ad])), "sınır", b)
    S = {"katman": {k: {ad: m[k] for ad, m in moves.items() if k in m} for k in SIRA if any(k in m for m in moves.values())}, "kabza": {ad: [0.0] * 4 * len(bil[ad]["ms"]) for ad in AD}}; kaydet = lambda: yaz(PAKET / "satirlar.json", json.dumps(S, ensure_ascii=False, indent=1) + "\n"); kaydet()
    T = {"bugün": YER / "bugun", "bugün + yeni boya": YER / "boyali"}
    for ad, t in T.items():
        shutil.rmtree(t, ignore_errors=True); shutil.copytree(KOK / G, t / G, ignore=shutil.ignore_patterns("*.import")); (t / "data/damga").mkdir(parents=True); shutil.copyfile(KOK / "data/damga/sword_pose.tres", t / "data/damga/sword_pose.tres")
        if "boya" in ad: shutil.copytree(A / "demirci_boya2_paket/oyun", t, dirs_exist_ok=True)
    once = {ad: {f.relative_to(t): f.read_bytes() for f in t.rglob("*.tres")} for ad, t in T.items()}; t0 = T["bugün"]; ekle(t0, True); olcu = kabza(t0)
    for ad, v in olcu.items():                          # kabzanın yeri. Hiç görünmüyorsa ölçü aracı gibi sıfır (işaret o karede çizilmez); yalnız bir parçası görünüyorsa komşulardan ara değer, o yerde kabza pikseli yoksa parçanın kendi ölçüsü
        boy = lambda q: ((q[2] - q[0]) ** 2 + (q[3] - q[1]) ** 2) ** .5; orta = sorted(boy(q) for q in v if any(q)); orta = orta[len(orta) // 2]; saf = [i for i, q in enumerate(v) if .8 * orta < boy(q) < 1.25 * orta]; ara, parca = [], []
        for i, q in enumerate(v):
            if i in saf or not any(q): continue
            a, b = max((k for k in saf if k < i), default=None), min((k for k in saf if k > i), default=None); y = [round(p + (r - p) * (i - a) / (b - a), 1) for p, r in zip(v[a], v[b])] if a is not None and b is not None and b - a <= 4 else None
            if y and isaret(t0, ad, y, i): v[i] = y; ara.append(i)
            else: parca.append(i)
        S["kabza"][ad] = [q for k in v for q in k]; kotu = [i for i, q in enumerate(v) if any(q) and not isaret(t0, ad, q, i)]
        print(ad, "kabza boyu ortanca", round(orta), "| hiç görünmeyen", [i for i, q in enumerate(v) if not any(q)], "| ara değer", ara, "| yalnız parçası", parca, "| işaretin altında kabza pikseli olmayan (check_damga.gd bunu ister, boş olmalı):", kotu)
        if kotu: raise SystemExit("kabza yeri tutmuyor")
    kaydet()
    for ad, t in T.items():
        for f, b in once[ad].items(): (t / f).write_bytes(b)
        for k in AD: (t / G / f"clips/{k}.tres").unlink(missing_ok=True)
        d = ekle(t, True); tekrar = ekle(t, True); fark = 0
        for f, b in once[ad].items():
            s = oku(t / f)
            for k in AD: s = cikar(s, k)
            if s.encode("utf8") != b: fark += 1; print("   FARK:", f)
        kare = 0
        for k, kisa in AD.items():
            for n in range(len(bil[k]["ms"])):
                e = Image.open(A / f"demirci_sicrayis_{kisa}_al/birlikte/{n:02d}.png").convert("RGBA"); kare += 1
                if not ayni(birlestir(t, k, SIRA, n, e.size, bil[k]["ayak"]), e): raise SystemExit(f"{ad}: {k} {n} paketten geri birleşince kaynakla aynı değil")
        if fark or tekrar: raise SystemExit("eski satırlar değişti ya da ikinci ekleme bir şey yaptı")
        print(f"{ad}: {d} dosyaya satır eklendi, {len(once[ad])} .tres'in eski satırları bayt bayt yerinde, ikinci ekleme hiçbir şey değiştirmiyor, {kare} kare geri birleşince kaynakla aynı")
    B = [tuple(int(v) for v in re.search(r"bounds = Rect2i\(([^)]*)\)", oku(f)).group(1).split(",")) for f in (KOK / G / "clips").glob("*.tres") if f.stem not in AD]; x0, y0, x1, y1 = min(b[0] for b in B), min(b[1] for b in B), max(b[0] + b[2] for b in B), max(b[1] + b[3] for b in B)
    print("bütün eski kliplerin sınırı", (x0, y0, x1, y1), {ad: (b[0], b[1], b[0] + b[2], b[1] + b[3]) for ad, m in moves.items() for b in [pk.bounds([s["cell"] for s in m.values()])]})
    r = sorted((PAKET / "yeni").rglob("*.png")); print(len(r), "resim,", sum(f.stat().st_size for f in r) // 1024, "KB; en büyük", max(Image.open(f).size for f in r))


if __name__ == "__main__": paketle() if KIP == "paketle" else ekle(YER)
