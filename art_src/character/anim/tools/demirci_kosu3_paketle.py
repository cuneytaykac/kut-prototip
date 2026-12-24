"""Yeni koşuyu oyun dosyası biçiminde demirci_kosu3_paket/ içine koyar. Oyundaki hiçbir dosyaya yazmaz.

1. Kanıt: aynı yol (tools/pack_player_demirci.py + bugünkü boya) bugünkü oyun dosyalarını veriyor mu; .tres'ler bayt bayt, koşunun resimleri piksel piksel.
2. Paket: yeni klip kendi adıyla (run_v2) eklenir; oyundaki .tres'lere yalnız onun satırları gelir, eski koşu yanında durur.
3. Sağlama: paketten geri birleştirilen her kare demirci_kosu3_al2/birlikte ile aynı mı.
4. Tablolar: basan ayak (data/trial/run_v2_foot_plant.tres) ve Damga işaretinin tutunduğu kılıç yeri (data/damga/sword_pose.tres).
Çalıştır (anim klasöründe):  python -B tools/demirci_kosu3_paketle.py <geçici klasör>
"""
import glob, json, os, re, shutil, sys
from pathlib import Path
A = Path(__file__).resolve().parents[1]; KOK = A.parents[2]; GEC = Path(sys.argv[1]).resolve(); sys.argv = [sys.argv[0], "1"]
sys.path[:0] = [str(KOK / "tools"), str(KOK / "design/ui/preview/kul_bozkiri/gorunus_2/1/araclar")]
from PIL import Image, ImageChops
import pack_player_layers as base, pack_player_demirci as pk
from boya import cirak_kat
AD, OYUN, PAKET = "run_v2", KOK / "assets/character/player_demirci", A / "demirci_kosu3_paket"
HIZ = round(82.3333 / 38 / 17 * 1000, 2)           # kare 17 ms; bu hızda kare başına 2,1667 birim
BOYALI = ("shirt", "sash", "boots", "trousers", "apron", "scabbard", "arm", "arm_far", "head")
duz = lambda im: ImageChops.composite(im, Image.new("RGBA", im.size), im.getchannel("A").point(lambda v: 255 if v else 0))
ayni = lambda a, b: a.size == b.size and ImageChops.difference(duz(a), duz(b)).getbbox() is None and ImageChops.difference(a.getchannel("A"), b.getchannel("A")).getbbox() is None


def yenisiz(s):
    """Oyuna girmiş run_v2 satırlarını düşürür: kanıt ve eksik satır denetimi eski kliplere bakar."""
    s = s.replace("\r\n", "\n"); s = re.sub(rf'(?m)^\[ext_resource [^\n]*{AD}[^\n]*\n', "", s); s = re.sub(rf'(?s)\[sub_resource type="Resource" id="s_{AD}"\]\n.*?\n\n', "", s)
    return re.sub(rf', (?:Sub|Ext)Resource\("[sc]_{AD}"\)', "", s)


def kanit():
    sys.argv = ["paket", "--out", str(GEC / "bugun")]; pk.main(); fark = 0
    for f in sorted((GEC / "bugun").rglob("*.tres")):
        o = OYUN / f.relative_to(GEC / "bugun")
        if yenisiz(o.read_text(encoding="utf8")) != f.read_text(encoding="utf8"): fark += 1; print("  .tres farklı:", o.relative_to(OYUN))
    for f in sorted((GEC / "bugun/base").glob("*/run.png")):
        im = Image.open(f).convert("RGBA"); k = f.parent.name; o = Image.open(OYUN / "base" / k / "run.png").convert("RGBA")
        if not ayni(cirak_kat(k, im) if k in BOYALI else im, o): fark += 1; print("  resim farklı:", k)
    print("KANIT:", "bugünkü oyun dosyaları aynen çıkıyor" if not fark else f"{fark} fark var"); return fark


def paketle():
    hedef = PAKET / "oyun/assets/character/player_demirci"; shutil.rmtree(PAKET / "oyun", ignore_errors=True); info = json.loads((A / "demirci_kosu3_katman/klip.json").read_text(encoding="utf8"))
    moves = {}
    base.OUT = GEC / "cop"                                                     # öteki kliplerin yalnız hücre ölçüleri alınır
    for clip, (kaynak, _) in pk.MOVES.items():
        moves[clip] = pk.pack_move(clip, pk.ANIM / kaynak, json.loads((pk.ANIM / kaynak / "klip.json").read_text(encoding="utf8")))
        if clip == "run_start": moves["run_stop"] = {k: s | {"texture": clip} for k, s in moves[clip].items()}
    base.OUT = hedef; moves[AD] = pk.pack_move(AD, A / "demirci_kosu3_al2", info); sira = list(pk.LAYERS.values())
    sinir = pk.bounds([s["cell"] for s in moves[AD].values()])
    base.write_clip({"name": AD, "loop": True, "ms": info["ms"], "reference_speed": HIZ, "cells": [], "orders": [sira] * len(info["ms"]), "bounds": sinir})
    for k in sira:
        if k in moves[AD]: pk.write_skin(k, {c: m[k] for c, m in moves.items() if k in m})
    base.write_set(["idle", "run", "run_start", "run_stop", "jump_rise", "jump_fall", "jump_land", "dash", *pk.ATTACKS, *pk.AIR, *pk.HURT, *pk.CLIMB, *pk.HOLD, AD], sira)
    print("PAKET:", len(moves[AD]), "katman", sorted(moves[AD]), "görünmeyen:", sorted(set(sira) - set(moves[AD])), "sınır", sinir)
    hepsi = [tuple(int(v) for v in re.search(r"bounds = Rect2i\(([^)]*)\)", f.read_text(encoding="utf8")).group(1).split(",")) for f in (OYUN / "clips").glob("*.tres")]
    x0, y0, x1, y1 = min(b[0] for b in hepsi), min(b[1] for b in hepsi), max(b[0] + b[2] for b in hepsi), max(b[1] + b[3] for b in hepsi)
    print("  bütün kliplerin sınırı", (x0, y0, x1, y1), "yeni klip içinde" if x0 <= sinir[0] and y0 <= sinir[1] and sinir[0] + sinir[2] <= x1 and sinir[1] + sinir[3] <= y1 else "YENİ KLİP TAŞIYOR")
    for f in sorted(hedef.rglob("*.tres")):
        o = OYUN / f.relative_to(hedef); e = yenisiz(o.read_text(encoding="utf8")).splitlines() if o.exists() and AD not in o.name else []; y = f.read_text(encoding="utf8").splitlines()
        kayip = [s for s in e if s not in y and not s.startswith(("sheets =", "clips ="))]
        if kayip: raise SystemExit(f"{f.name}: eski satır kayboldu {kayip[:2]}")
    return hedef, moves[AD], info


def saglama(hedef, hucre, info):
    fx, fy = info["ayak"]; F = sorted((A / "demirci_kosu3_al2/birlikte").glob("*.png"))
    for i, f in enumerate(F):
        k = Image.open(f).convert("RGBA"); im = Image.new("RGBA", k.size)
        for ad in pk.LAYERS.values():
            if ad not in hucre: continue
            c, (x, y, w, h) = hucre[ad]["columns"], hucre[ad]["cell"]; s = Image.open(hedef / "base" / ad / f"{AD}.png").convert("RGBA").crop((i % c * w, i // c * h, i % c * w + w, i // c * h + h)); im.alpha_composite(s, (x + fx, y + fy))
        if not ayni(im, k): raise SystemExit(f"kare {i}: paketten geri birleşen kare kaynakla aynı değil")
    print("SAĞLAMA:", len(F), "kare paketten geri birleşince kaynakla aynı")


def ayak():
    """Basışlar demirci_kosu3_kayma.py'nin ölçtüğü tablodan; kalkışın iki sayısı tools/measure_foot_plant.py ile ölçüldü (-4,062 ve -7,250), bu tablonun noktasına çevrildi.
    O araç bu koşunun ikinci basışını 29 | 30. karede ikiye bölüyor (iki çizme yan yana), bu yüzden tabloyu o yazmaz."""
    b = json.loads((PAKET / "ayak_tablosu.json").read_text(encoding="utf8"))["basislar"]; c, x = [-1] * 38, [0.0] * 38
    for n, q in enumerate(b):
        for k, v in zip(q["kareler"], q["ayak_x_birim"]): c[k], x[k] = n, v
    dizi = lambda tur, v: f"Packed{tur}Array({', '.join(v)})"; y = PAKET / "oyun/data/trial/run_v2_foot_plant.tres"; y.parent.mkdir(parents=True, exist_ok=True)
    y.write_text("\n".join(['[gd_resource type="Resource" script_class="FootPlant" format=3]', "", '[ext_resource type="Script" path="res://scripts/data/foot_plant.gd" id="1"]', "", "[resource]", 'script = ExtResource("1")', f'clip = &"{AD}"',
        "frame_way = " + dizi("Float32", ["2.1667"] * 38), "contact = " + dizi("Int32", map(str, c)), "foot_x = " + dizi("Float32", (f"{v:.3f}" for v in x)), 'lead_clip = &"run_start"', "lead_x = " + dizi("Float32", ("-1.942", "-5.130")), "lead_frame = 11", ""]), encoding="utf8", newline="\n")
    print("AYAK: basışlar", [(q["kareler"][0], q["kareler"][-1]) for q in b])


def kilic():
    """tools/pack_sword_pose.py oyunun geçici kopyasında koşar; yalnız run_v2 satırı eklenmiş olmalı. Elin kabzayı yarı örttüğü karelerde ölçü sıçrar: komşularından ara değer alınır."""
    import pack_sword_pose as ps
    K = GEC / "agac"; shutil.rmtree(K, ignore_errors=True); shutil.copytree(OYUN, K / "assets/character/player_demirci", ignore=shutil.ignore_patterns("*.import")); shutil.copytree(PAKET / "oyun/assets/character/player_demirci", K / "assets/character/player_demirci", dirs_exist_ok=True)
    ps.ROOT, ps.BASE, ps.OUT = K, K / "assets/character/player_demirci", PAKET / "oyun/data/damga/sword_pose.tres"; ps.main()
    s = ps.OUT.read_text(encoding="utf8"); m = re.search(rf'(?m)^&"{AD}": PackedVector2Array\(([^)]*)\),?\n', s); v = [float(q) for q in m.group(1).split(",")]; v = [v[i:i + 4] for i in range(0, len(v), 4)]
    eski = re.sub(rf'(?m)^&"{AD}": [^\n]*\n', "", (KOK / "data/damga/sword_pose.tres").read_text(encoding="utf8").replace("\r\n", "\n"))
    if s.replace(m.group(0), "") != eski: raise SystemExit("sword_pose.tres: başka satır da değişti")
    boy = lambda q: ((q[2] - q[0]) ** 2 + (q[3] - q[1]) ** 2) ** .5; orta = sorted(boy(q) for q in v)[19]; kisa = [i for i, q in enumerate(v) if any(q) and boy(q) < orta * .8]; saglam = [i for i, q in enumerate(v) if any(q) and i not in kisa]
    for i in kisa:
        a, b = max(q for q in saglam if q < i), min(q for q in saglam if q > i); v[i] = [round(p + (r - p) * (i - a) / (b - a), 1) for p, r in zip(v[a], v[b])]
    ps.OUT.write_text(s.replace(m.group(1), ", ".join(f"{q:.1f}" for k in v for q in k)), encoding="utf8", newline="\n")
    print("KILIÇ: tek satır eklendi; ara değer alınan kareler", kisa, "kabza görünmeyen", [i for i, q in enumerate(v) if not any(q)])


if __name__ == "__main__":
    bozuk = kanit(); saglama(*paketle())
    for a, b in (("demirci_kosu3_boya_sayfasi.png", "boya_sayfasi_bugun_yeni.png"), ("demirci_kosu3_katman/klip.json", "klip.json")): shutil.copyfile(A / a, PAKET / b)
    ayak(); kilic()
    sys.exit(1 if bozuk else 0)
