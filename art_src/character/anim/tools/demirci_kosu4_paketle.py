"""Koşu 4'ü (run_v3) oyun dosyası biçiminde demirci_kosu4_paket/ içine koyar. Oyundaki hiçbir dosyaya yazmaz.

1. Kanıt: aynı yol bugünkü oyun dosyalarını veriyor mu (run_v2 dahil): .tres'ler bayt bayt, iki koşunun resimleri piksel piksel.
2. Paket: klip kendi adıyla (run_v3) eklenir; oyundaki .tres'lere yalnız onun satırları gelir, run ve run_v2 yanında durur.
3. Sağlama: paketten geri birleştirilen her kare demirci_kosu4_al2/birlikte ile aynı mı.
4. Tablolar: basan ayak (data/trial/run_v3_foot_plant.tres) ve Damga işaretinin tutunduğu kılıç yeri (data/damga/sword_pose.tres);
   check_damga.gd'nin "işaret kabzanın üstünde" denetimi burada da koşar, elin örttüğü kareleri o verir.
Çalıştır (anim klasöründe):  python -B tools/demirci_kosu4_paketle.py <geçici klasör>
"""
import json, re, shutil, sys
from pathlib import Path
A = Path(__file__).resolve().parents[1]; KOK = A.parents[2]; GEC = Path(sys.argv[1]).resolve(); sys.argv = [sys.argv[0], "1"]
sys.path[:0] = [str(KOK / "tools"), str(KOK / "design/ui/preview/kul_bozkiri/gorunus_2/1/araclar")]
from PIL import Image, ImageChops
import pack_player_layers as base, pack_player_demirci as pk
from boya import cirak_kat
AD, ONCE, OYUN, PAKET = "run_v3", "run_v2", KOK / "assets/character/player_demirci", A / "demirci_kosu4_paket"
KAYNAK = {ONCE: ("demirci_kosu3_al2", "demirci_kosu3_katman"), AD: ("demirci_kosu4_al2", "demirci_kosu4_katman")}   # klip: (boyalı kareler, klip.json'un yeri)
HIZ = round(82.3333 / 38 / 17 * 1000, 2)           # kare 17 ms; bu hızda kare başına 2,1667 birim
KALKIS, GIRIS = (-2.122, -5.310), 9
GIRISLER = {"dash": 6, "attack_1_rec": 32, "attack_2_rec": 25, "attack_3_rec": 12, "heavy_rec": 13, "plunge_rec": 12}     # koşuya giriş: bacağı ve gövdenin dönüşünü en az sıçratan basış karesi
BOYALI = ("shirt", "sash", "boots", "trousers", "apron", "scabbard", "arm", "arm_far", "head"); SIRA = list(pk.LAYERS.values())
duz = lambda im: ImageChops.composite(im, Image.new("RGBA", im.size), im.getchannel("A").point(lambda v: 255 if v else 0))
ayni = lambda a, b: a.size == b.size and ImageChops.difference(duz(a), duz(b)).getbbox() is None and ImageChops.difference(a.getchannel("A"), b.getchannel("A")).getbbox() is None
oku = lambda f: f.read_text(encoding="utf8").replace("\r\n", "\n")
bilgi = lambda ad: json.loads((A / KAYNAK[ad][1] / "klip.json").read_text(encoding="utf8"))


def yenisiz(s):
    """Oyuna girmiş run_v3 satırlarını düşürür: kanıt ve eksik satır denetimi eski kliplere bakar."""
    s = re.sub(rf'(?m)^\[ext_resource [^\n]*{AD}[^\n]*\n', "", s); s = re.sub(rf'(?s)\[sub_resource type="Resource" id="s_{AD}"\]\n.*?\n\n', "", s)
    return re.sub(rf', (?:Sub|Ext)Resource\("[sc]_{AD}"\)', "", s)


def yaz(hedef, kosular):
    """Eski kliplerin ölçüleriyle verilen koşuların .tres'leri; koşuların resimleri de hedefe"""
    moves = {}; base.OUT = GEC / "cop"
    for clip, (kaynak, _) in pk.MOVES.items():
        moves[clip] = pk.pack_move(clip, pk.ANIM / kaynak, json.loads((pk.ANIM / kaynak / "klip.json").read_text(encoding="utf8")))
        if clip == "run_start": moves["run_stop"] = {k: s | {"texture": clip} for k, s in moves[clip].items()}
    for ad in kosular:
        base.OUT = hedef if ad == kosular[-1] else GEC / "cop"; info = bilgi(ad); moves[ad] = pk.pack_move(ad, A / KAYNAK[ad][0], info); base.OUT = hedef
        base.write_clip({"name": ad, "loop": True, "ms": info["ms"], "reference_speed": HIZ, "cells": [], "orders": [SIRA] * len(info["ms"]), "bounds": pk.bounds([s["cell"] for s in moves[ad].values()])})
    for k in SIRA:
        if any(k in moves[ad] for ad in kosular): pk.write_skin(k, {c: m[k] for c, m in moves.items() if k in m})
    base.write_set(["idle", "run", "run_start", "run_stop", "jump_rise", "jump_fall", "jump_land", "dash", *pk.ATTACKS, *pk.AIR, *pk.HURT, *pk.CLIMB, *pk.HOLD, *kosular], SIRA)
    return moves


def kanit():
    B = GEC / "bugun"; shutil.rmtree(B, ignore_errors=True); sys.argv = ["paket", "--out", str(B)]; pk.main(); yaz(B, [ONCE]); fark = 0; n = 0
    for f in sorted(B.rglob("*.tres")):
        o = OYUN / f.relative_to(B); n += 1
        if yenisiz(oku(o)) != oku(f): fark += 1; print("  .tres farklı:", o.relative_to(OYUN))
    for f in sorted((B / "base").glob("*/run.png")) + sorted((B / "base").glob(f"*/{ONCE}.png")):
        im = Image.open(f).convert("RGBA"); k = f.parent.name; o = Image.open(OYUN / "base" / k / f.name).convert("RGBA"); n += 1
        if not ayni(cirak_kat(k, im) if k in BOYALI and f.name == "run.png" else im, o): fark += 1; print("  resim farklı:", k, f.name)
    print("KANIT:", f"bugünkü oyun dosyaları aynen çıkıyor ({n} dosya, {ONCE} dahil)" if not fark else f"{fark} fark var"); return fark


def paketle():
    hedef = PAKET / "oyun/assets/character/player_demirci"; shutil.rmtree(PAKET / "oyun", ignore_errors=True); moves = yaz(hedef, [ONCE, AD]); (hedef / f"clips/{ONCE}.tres").unlink()
    sinir = pk.bounds([s["cell"] for s in moves[AD].values()]); print("PAKET:", len(moves[AD]), "katman", sorted(moves[AD]), "görünmeyen:", sorted(set(SIRA) - set(moves[AD])), "sınır", sinir)
    hepsi = [tuple(int(v) for v in re.search(r"bounds = Rect2i\(([^)]*)\)", oku(f)).group(1).split(",")) for f in (OYUN / "clips").glob("*.tres") if f.stem != AD]
    x0, y0, x1, y1 = min(b[0] for b in hepsi), min(b[1] for b in hepsi), max(b[0] + b[2] for b in hepsi), max(b[1] + b[3] for b in hepsi)
    print("  bütün kliplerin sınırı", (x0, y0, x1, y1), "yeni klip içinde" if x0 <= sinir[0] and y0 <= sinir[1] and sinir[0] + sinir[2] <= x1 and sinir[1] + sinir[3] <= y1 else "YENİ KLİP TAŞIYOR")
    for f in sorted(hedef.rglob("*.tres")):                                     # eski satırların hepsi yerinde, eklenen her satır yeni koşunun
        if AD in f.name: continue
        e, y = yenisiz(oku(OYUN / f.relative_to(hedef))), yenisiz(oku(f))
        if e != y: raise SystemExit(f"{f.name}: run_v3 satırları çıkınca bugünkü dosya kalmıyor")
    print("  üstüne yazılan .tres'ler: run_v3 satırları çıkınca bugünkülerle bayt bayt aynı"); return hedef, moves[AD], bilgi(AD)


def saglama(hedef, hucre, info):
    fx, fy = info["ayak"]; F = sorted((A / KAYNAK[AD][0] / "birlikte").glob("*.png"))
    for i, f in enumerate(F):
        k = Image.open(f).convert("RGBA"); im = Image.new("RGBA", k.size)
        for ad in SIRA:
            if ad not in hucre: continue
            c, (x, y, w, h) = hucre[ad]["columns"], hucre[ad]["cell"]; s = Image.open(hedef / "base" / ad / f"{AD}.png").convert("RGBA").crop((i % c * w, i // c * h, i % c * w + w, i // c * h + h)); im.alpha_composite(s, (x + fx, y + fy))
        if not ayni(im, k): raise SystemExit(f"kare {i}: paketten geri birleşen kare kaynakla aynı değil")
    print("SAĞLAMA:", len(F), "kare paketten geri birleşince kaynakla aynı")


def ayak():
    """Basışlar demirci_kosu3_kayma.py'nin ölçtüğü tablodan (ayak_tablosu.json). Kalkışın iki sayısı (KALKIS): tools/measure_foot_plant.py'nin izleme
    işleviyle ölçülen adımlar (-3,188 ve -1,250), bu tablonun 11. karesine bağlandı. O araç tabloyu yazmaz: ikinci basışı ikiye böler."""
    b = json.loads((PAKET / "ayak_tablosu.json").read_text(encoding="utf8"))["basislar"]; c, x = [-1] * 38, [0.0] * 38
    for n, q in enumerate(b):
        for k, v in zip(q["kareler"], q["ayak_x_birim"]): c[k], x[k] = n, v
    dizi = lambda tur, v: f"Packed{tur}Array({', '.join(v)})"; y = PAKET / f"oyun/data/trial/{AD}_foot_plant.tres"; y.parent.mkdir(parents=True, exist_ok=True)
    y.write_text("\n".join(['[gd_resource type="Resource" script_class="FootPlant" format=3]', "", '[ext_resource type="Script" path="res://scripts/data/foot_plant.gd" id="1"]', "", "[resource]", 'script = ExtResource("1")', f'clip = &"{AD}"',
        "frame_way = " + dizi("Float32", ["2.1667"] * 38), "contact = " + dizi("Int32", map(str, c)), "foot_x = " + dizi("Float32", (f"{v:.3f}" for v in x)), 'lead_clip = &"run_start"', "lead_x = " + dizi("Float32", (f"{v:.3f}" for v in KALKIS)), "lead_frame = 11",
        f"entry_frame = {GIRIS}", "entry_from = Dictionary[StringName, int]({" + ", ".join(f'&"{k}": {v}' for k, v in GIRISLER.items()) + "})", ""]), encoding="utf8", newline="\n")
    o, n = oku(KOK / f"data/trial/{ONCE}_foot_plant.tres"), oku(y); degisen = [(p.split(" = ")[0]) for p, q in zip(o.splitlines(), n.splitlines()) if p != q]
    print("AYAK: basışlar", [(q["kareler"][0], q["kareler"][-1]) for q in b], "run_v2 tablosundan farklı satırlar:", degisen, "satır sayısı", len(o.splitlines()), len(n.splitlines()))


def isaret(v, hedef, hucre, ad):
    """check_damga.gd _check_mark: kabzanın iç ucunun 4 piksel çevresinde katmanın dolu pikseli var mı"""
    c, (x, y, w, h) = hucre[ad]["columns"], hucre[ad]["cell"]; s = Image.open(hedef / "base" / ad / f"{AD}.png").convert("RGBA").getchannel("A"); r = []
    for i, q in enumerate(v):
        if q[:2] == q[2:]: r.append(None); continue
        X, Y = int(q[0] - x), int(q[1] - y); r.append(any(0 <= X + a < w and 0 <= Y + b < h and s.getpixel((i % c * w + X + a, i // c * h + Y + b)) > 127 for a in range(-4, 5) for b in range(-4, 5)))
    return r


def kilic(hedef, hucre, elle=()):
    """tools/pack_sword_pose.py oyunun geçici kopyasında koşar; oyundaki tabloya yalnız run_v3 satırı eklenir. Elin kabzayı örttüğü karelerde (elle + çok kısa ölçü) komşulardan ara değer alınır."""
    import pack_sword_pose as ps
    K = GEC / "agac"; shutil.rmtree(K, ignore_errors=True); shutil.copytree(OYUN, K / "assets/character/player_demirci", ignore=shutil.ignore_patterns("*.import")); shutil.copytree(PAKET / "oyun/assets/character/player_demirci", K / "assets/character/player_demirci", dirs_exist_ok=True)
    ps.ROOT, ps.BASE, ps.OUT = K, K / "assets/character/player_demirci", GEC / "sword_pose_olculen.tres"; ps.main(); olculen = oku(ps.OUT); bugun = oku(KOK / "data/damga/sword_pose.tres")
    satir = lambda s, ad: re.search(rf'(?m)^&"{ad}": PackedVector2Array\(([^)]*)\)(,?)\n', s); at = lambda s, ad: re.sub(rf'(?m)^&"{ad}": [^\n]*\n', "", s)
    if at(at(olculen, AD), ONCE) != at(at(bugun, AD), ONCE): raise SystemExit("sword_pose.tres: başka satır da değişti")      # run_v2 satırı elle ara değerlidir, oyundaki hâliyle kalır
    v = [float(q) for q in satir(olculen, AD).group(1).split(",")]; v = [v[i:i + 4] for i in range(0, len(v), 4)]; ham = [list(q) for q in v]
    boy = lambda q: ((q[2] - q[0]) ** 2 + (q[3] - q[1]) ** 2) ** .5; orta = sorted(boy(q) for q in v)[19]; kisa = sorted({i for i, q in enumerate(v) if any(q) and boy(q) < orta * .8} | set(elle)); saglam = [i for i, q in enumerate(v) if any(q) and i not in kisa]
    for i in kisa:
        a, b = max(q for q in saglam if q < i), min(q for q in saglam if q > i); v[i] = [round(p + (r - p) * (i - a) / (b - a), 1) for p, r in zip(v[a], v[b])]
    yeni = f'&"{AD}": PackedVector2Array({", ".join(f"{q:.1f}" for k in v for q in k)})'; eski = satir(at(bugun, AD), ONCE); s = at(bugun, AD).replace(eski.group(0), eski.group(0).rstrip("\n").rstrip(",") + ",\n" + yeni + eski.group(2) + "\n")
    y = PAKET / "oyun/data/damga/sword_pose.tres"; y.parent.mkdir(parents=True, exist_ok=True); y.write_text(s, encoding="utf8", newline="\n")
    k, e = isaret(v, hedef, hucre, "sword"), isaret(v, hedef, hucre, "arm"); ortulu = [i for i, q in enumerate(k) if q is False]
    print("KILIÇ: tek satır eklendi; ara değer alınan kareler", kisa, "| kabza hiç görünmeyen", [i for i, q in enumerate(v) if not any(q)]); print("  işaretin altında kabza pikseli yok (COVERED):", ortulu, "| oralarda el var mı:", [e[i] for i in ortulu])
    return ham, v, ortulu


if __name__ == "__main__":
    bozuk = kanit(); hedef, hucre, info = paketle(); saglama(hedef, hucre, info); shutil.copyfile(A / KAYNAK[AD][1] / "klip.json", PAKET / "klip.json")
    ayak(); kilic(hedef, hucre, (10, 26))          # 9 kendiliğinden kısa çıkar; 10 ve 26'da el kabzanın önünde, ölçülen çizgi yan yatıyor
    sys.exit(1 if bozuk else 0)
