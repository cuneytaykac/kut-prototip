"""26 hareketin yeni boyasını (demirci_boya2/) oyun dosyası biçiminde demirci_boya2_paket/ içine koyar. Oyundaki hiçbir dosyaya yazmaz.

1. Resimler: yalnız oyundakinden farklı çıkanlar; oyunun kendi paketleyicisi (tools/pack_player_demirci.py pack_move) ile.
2. .tres'ler: oyundaki dosya alınır, yalnız hücresi değişen satırın sayıları yenilenir; run_v2 ve run_v3 dahil öteki satırlar bayt bayt kalır.
3. Sağlama: paket oyunun üstüne konmuş gibi birleştirilen her kare demirci_boya2/<klip>/birlikte ile aynı, dış çizgisi bugünküyle aynı.
Çalıştır (anim klasöründe):  python -B tools/demirci_boya_paketle.py <geçici klasör>
"""
import json, re, shutil, sys
from pathlib import Path
A = Path(__file__).resolve().parents[1]; KOK = A.parents[2]; GEC = Path(sys.argv[1]).resolve(); sys.argv = [sys.argv[0], "1"]; sys.path[:0] = [str(KOK / "tools")]
from PIL import Image, ImageChops
import pack_player_layers as base, pack_player_demirci as pk
OYUN, YENI, PAKET = KOK / "assets/character/player_demirci", A / "demirci_boya2", A / "demirci_boya2_paket"; HEDEF = PAKET / "oyun/assets/character/player_demirci"; SIRA = list(pk.LAYERS.values())
duz = lambda im: ImageChops.composite(im, Image.new("RGBA", im.size), im.getchannel("A").point(lambda v: 255 if v else 0))
ayni = lambda a, b: a.size == b.size and ImageChops.difference(duz(a), duz(b)).getbbox() is None and ImageChops.difference(a.getchannel("A"), b.getchannel("A")).getbbox() is None
ham = lambda f: f.read_bytes().decode("utf8")
SATIR = lambda klip: re.compile(rf'(clip_name = &"{klip}"\r?\ntexture = ExtResource\("t_\w+"\)\r?\ncolumns = )(\d+)(\r?\ncell = Rect2i\()([^)]*)(\))')
hucre = lambda s, klip: (lambda m: m and (int(m.group(2)), tuple(int(v) for v in m.group(4).split(","))))(SATIR(klip).search(s))


def kareler(klip, n, boy, ayak, yer):
    """yer(katman) -> (resim, sütun, hücre) ya da None; oyunun çizim sırasıyla birleşen kareler"""
    fx, fy = ayak; O = [Image.new("RGBA", boy) for _ in range(n)]
    for k in SIRA:
        q = yer(k)
        if not q: continue
        r, c, (x, y, w, h) = q
        for i, o in enumerate(O): o.alpha_composite(r.crop((i % c * w, i // c * h, i % c * w + w, i // c * h + h)), (x + fx, y + fy))
    return O


def main():
    shutil.rmtree(PAKET / "oyun", ignore_errors=True); shutil.rmtree(GEC / "ham", ignore_errors=True); base.OUT = GEC / "ham"; T = {k: ham(OYUN / f"base/{k}.tres") for k in SIRA}; Y = dict(T); resim, satir, sayi, kare = [], [], {}, 0
    for klip, (kaynak, _) in pk.MOVES.items():
        info = json.loads((A / kaynak / "klip.json").read_text(encoding="utf8")); boyali = YENI / klip; katman = [d.name for d in boyali.iterdir() if d.is_dir() and d.name != "birlikte"]
        fazla = [k for k in katman if k not in info["sira"] and any(Image.open(f).convert("RGBA").getbbox() for f in (boyali / k).glob("*.png"))]
        if fazla: raise SystemExit(f"{klip}: kaynakta olmayan katman dolu: {fazla}")
        m = pk.pack_move(klip, boyali, info); oyunda = {k for k in SIRA if hucre(T[k], klip)}
        if set(m) != oyunda: raise SystemExit(f"{klip}: katman kümesi değişti, eksik {oyunda - set(m)}, fazla {set(m) - oyunda}")
        for k, s in m.items():
            y, o = Image.open(GEC / f"ham/base/{k}/{klip}.png").convert("RGBA"), Image.open(OYUN / f"base/{k}/{klip}.png").convert("RGBA"); eski = hucre(T[k], klip); yeni = (s["columns"], tuple(s["cell"]))
            if ayni(y, o) and eski == yeni: continue
            (HEDEF / f"base/{k}").mkdir(parents=True, exist_ok=True); shutil.copyfile(GEC / f"ham/base/{k}/{klip}.png", HEDEF / f"base/{k}/{klip}.png"); resim.append(f"base/{k}/{klip}.png"); sayi[klip] = sayi.get(klip, 0) + 1
            if eski != yeni:
                for ad in (klip, "run_stop") if klip == "run_start" else (klip,):      # duruş aynı resmi ters sırayla kullanır
                    Y[k], n = SATIR(ad).subn(lambda q: q.group(1) + str(yeni[0]) + q.group(3) + ", ".join(map(str, yeni[1])) + q.group(5), Y[k]); assert n == 1, (k, ad, n)
                    satir.append((k, ad, eski[1], yeni[1]))
    for k in SIRA:
        if Y[k] != T[k]: (HEDEF / "base").mkdir(parents=True, exist_ok=True); (HEDEF / f"base/{k}.tres").write_bytes(Y[k].encode("utf8"))
    dosya = lambda yol: HEDEF / yol if (HEDEF / yol).exists() else OYUN / yol
    def bak(klip, T_, dosya_):
        def yer(k):
            q = hucre(T_[k], klip); return q and (Image.open(dosya_(f"base/{k}/{'run_start' if klip == 'run_stop' else klip}.png")).convert("RGBA"), *q)
        return yer
    for klip, (kaynak, _) in pk.MOVES.items():
        info = json.loads((A / kaynak / "klip.json").read_text(encoding="utf8")); F = sorted((YENI / klip / "birlikte").glob("*.png")); boy = Image.open(F[0]).size; N = kareler(klip, len(F), boy, info["ayak"], bak(klip, Y, dosya)); B = kareler(klip, len(F), boy, info["ayak"], bak(klip, T, lambda y: OYUN / y)); kare += len(F)
        for i, f in enumerate(F):
            if not ayni(N[i], Image.open(f).convert("RGBA")): raise SystemExit(f"{klip} {i}: paketten birleşen kare boyanan kareyle aynı değil")
            if ImageChops.difference(N[i].getchannel("A"), B[i].getchannel("A")).getbbox(): raise SystemExit(f"{klip} {i}: dış çizgi değişti")
    print("SAĞLAMA:", len(pk.MOVES), "hareket,", kare, "kare: paketten birleşen kare boyananla aynı, dış çizgi bugünküyle aynı"); print("RESİM:", len(resim), "dosya |", sayi); print("  hiç değişmeyen katmanlar:", [k for k in SIRA if not any(f"/{k}/" in r for r in resim)])
    print(".TRES:", sorted({q[0] for q in satir}), "| hücresi değişen satır:", len(satir)); [print("  ", *q) for q in satir]
    for k in SIRA:                                                                     # yalnız bu satırlar değişti; run_v2 ve run_v3 yerinde
        a, b = T[k].splitlines(), Y[k].splitlines(); d = [i for i, (p, q) in enumerate(zip(a, b)) if p != q]; assert len(a) == len(b) and len(d) == sum(q[0] == k for q in satir) and all(a[i].startswith("cell") or a[i].startswith("columns") for i in d), k
        assert all(hucre(Y[k], r) == hucre(T[k], r) for r in ("run_v2", "run_v3"))
    (PAKET / "kopyalanacaklar.txt").write_text("".join(f"assets/character/player_demirci/{y}\n" for y in resim + sorted(f"base/{k}.tres" for k in SIRA if Y[k] != T[k])), encoding="utf8", newline="\n"); print("LİSTE:", PAKET / "kopyalanacaklar.txt", "BİTTİ")


if __name__ == "__main__": main()
