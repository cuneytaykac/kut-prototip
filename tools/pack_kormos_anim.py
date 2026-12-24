"""Körmös'ün karelerini oyuna paketler: yürüyüş, yürüyüşten duruşa geçiş, balta vuruşu, boşta durma, darbe, parry tepkisi.

Her hareket kendi sayfasında; göz ışığı aynı düzende ayrı sayfa (boştada, darbede ve parry tepkisinde ışık yanmaz, sayfası yok). Bir hareketin bütün kareleri AYNI kaydırmayla konur:
kare kare ayağa hizalamak gövdenin doğal iniş çıkışını kırıyordu. Yalnız geçişte zemin ve gövde ortası, kaynağın
verdiği yumuşak yolla yürüyüşünkinden duruşunkine iner.
Çalıştırma: python tools/pack_kormos_anim.py
"""
import json
from pathlib import Path
from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "art_src/enemies/kul_bozkiri/kormos/anim"
OUT = ROOT / "assets/character/kormos"
DATA = ROOT / "data/enemies"
STANCE_X, WALK_X = 266, 224          # kaynak tuvalde kökün yeri: duruşta, yürüyüşte (baş 42 px solda)
# Geçişte basan ayağın kalan geri kayması (px): Körmös dururken oynadığı için ayak yerinde kalamaz
SLIDE = [106, 91, 67, 50, 27, 16, 0, 0]
# Parry tepkisinde baltanın inişi: balta tepeden tek karede geçer (saldırı hazırlığına benziyordu), en açık kare s2 okunacak kadar kalır (ms)
FAST_THROW = [("s1", 16.7), ("s2", 66.7), ("t1", 16.7), ("t3", 16.7), ("t4", 33.3), ("t5", 33.3), ("t6", 33.3)]
# Doğrulma (kare, 60'ta bir sn): baltayı söker, balta alçakta kaldırır (r2, t4), duruşa en son gelir
RECOVERY = [("r0", 1), ("r1", 2), ("r2", 5), ("t4", 5), ("r3", 4)]
SLIDE_COST = 60                      # bir px kayma, siluette bu kadar farklı piksele bedel
LEG_ROW, LEG_JUMP = 200, 7000        # bacaklar bu satırın altında; en yakın kare bile bundan farklıysa bacak atlar, adım bitirilir


def read(name: str) -> dict:
    return json.loads((SRC / name).read_text(encoding="utf8", errors="replace"))


def pack(name: str, frames: list, columns: int, cell: tuple, root: tuple) -> list:
    """frames: (gövde yolu, ışık yolu ya da None, kök x, zemin y). root: kökün hücredeki yeri. Gövde hücrelerini döndürür."""
    rows = -(-len(frames) // columns)
    sheets = [Image.new("RGBA", (cell[0] * columns, cell[1] * rows)) for _ in range(2)]
    cells = []
    for i, (body, glow, x, ground) in enumerate(frames):
        for sheet, path in zip(sheets, (body, glow)):
            if path is None:
                continue
            image = Image.open(SRC / path).convert("RGBA")
            left, top = x - root[0], ground - root[1]
            part = image.crop((left, top, left + cell[0], top + cell[1]))
            assert part.getchannel("A").histogram()[1:] == image.getchannel("A").histogram()[1:], f"{path} taştı"
            if name in ("attack", "parry_reel"):   # ağız zemine girer: çizginin altı görünmez
                part.paste((0, 0, 0, 0), (0, root[1], cell[0], cell[1]))
            sheet.paste(part, (i % columns * cell[0], i // columns * cell[1]))
            if path == body:
                cells.append(part)
    sheets[0].save(OUT / f"{name}.png")
    if frames[0][1]:
        sheets[1].save(OUT / f"{name}_eye_glow.png")
    return cells


def difference(a: Image.Image, b: Image.Image) -> int:
    """Siluetlerin farklı piksel sayısı"""
    return sum(ImageChops.difference(a.getchannel("A"), b.getchannel("A")).histogram()[128:])


def resource(name: str, kind: str, script: str, lines: list) -> None:
    body = "\n".join(lines)
    (DATA / f"kormos_{name}.tres").write_text(f"""[gd_resource type="Resource" script_class="{kind}" format=3]

[ext_resource type="Script" path="res://scripts/data/{script}.gd" id="1_clip"]

[resource]
script = ExtResource("1_clip")
{body}
""", encoding="utf8", newline="\n")


def seconds(values: list) -> str:
    return "PackedFloat32Array(" + ", ".join(f"{v / 1000:g}" for v in values) + ")"


def body_top(cell: Image.Image) -> int:
    """Gövdenin tepesi: en az 60 px kalın ilk satır (balta ve kollar sayılmaz)"""
    alpha = cell.getchannel("A")
    return next(y for y in range(cell.height) if alpha.crop((0, y, cell.width, y + 1)).histogram()[255] >= 60)


def reel() -> None:
    """Parry tepkisi: savrulma ve tutunma, sersemlik döngüsü, irkilme, toparlanma; kare adları kaynağın"""
    clip = read("parry_tepki/kormos_parry_taslak.json")
    parts = [clip["savrulma"] + clip["tutunma"], clip["sersem"], clip["irkilme"], clip["toparlanma"]]
    frames = [e["kare"] for part in parts for e in part]
    cells = pack("parry_reel", [(f"parry_tepki/kare/{name}.png", None, *clip["kok"]) for name in frames], 5, (616, 528), (314, 509))
    tops = [body_top(c) for c in cells]
    low = tops[frames.index("i0")] - 24    # bundan yukarıda başlayan gövde ayaktadır
    resource("parry_reel", "ReelClip", "reel_clip",
         [f"throw_frames = PackedInt32Array({', '.join(str(frames.index(frame)) for frame, _ in FAST_THROW)})",
          f"throw_times = {seconds([ms for _, ms in FAST_THROW])}", f"daze_start = {len(parts[0])}"]
         + [f"{key} = {seconds([e['sure_ms'] for e in part])}" for key, part in zip(("daze_times", "flinch_times"), parts[1:3])]
         + [f"recover_frames = PackedInt32Array({', '.join(str(frames.index(frame)) for frame, _ in RECOVERY)})",
            f"recover_times = {seconds([round(ticks * 1000 / 60, 1) for _, ticks in RECOVERY])}"]
         + ["resume_frame = 5", f"low_frames = PackedInt32Array({', '.join(str(i) for i, top in enumerate(tops) if top >= low)})"])
    print("parry tepkisi:", dict(zip(frames, tops)))


def main() -> None:
    cell, root = (344, 368), (187, 344)
    walk = read("yurume_v4.json")
    walk_cells = pack("walk", [(f"yurume_kare_v4/{e['kare']:03d}.png", f"yurume_goz_isik_v4/{e['kare']:03d}.png", WALK_X, walk["zemin_y"])
                               for e in walk["kareler"]], 6, cell, root)
    settle = read("gecis_v2.json")["kareler"]
    first = settle[0]["bas"][0]
    settle_cells = pack("settle", [(f"gecis_kare_v2/{e['kare']:03d}.png", f"gecis_goz_isik_v2/{e['kare']:03d}.png",
                                    round(WALK_X + (e["bas"][0] - first) * (STANCE_X - WALK_X) / -first), e["zemin_y"]) for e in settle], 4, cell, root)
    entry = []
    for body in walk_cells:
        legs = [difference(body.crop((0, LEG_ROW, *cell)), other.crop((0, LEG_ROW, *cell))) for other in settle_cells]
        cost = [difference(body, other) + SLIDE_COST * slide for other, slide in zip(settle_cells, SLIDE)]
        entry.append(cost.index(min(cost)) if min(legs) < LEG_JUMP else -1)
    swing = read("vurus.json")
    pack("attack", [(f"vurus_kare/{e['kare']:02d}.png", f"vurus_goz_isik/{e['kare']:02d}.png", STANCE_X + swing["v6_kayma"][0], swing["zemin_y"])
                    for e in swing["kareler"]], 4, (552, 528), (314, 509))

    resource("walk", "WalkCycle", "walk_cycle", [f"distance = {walk['tur_birim']}", f"frame_count = {len(walk_cells)}", "start_frame = 10"])
    resource("settle", "TimedClip", "timed_clip", [f"durations = {seconds([e['sure_ms'] for e in settle])}",
                                                   f"entry_frames = PackedInt32Array({', '.join(map(str, entry))})"])
    times = [e["sure_ms"] for e in swing["kareler"]]
    resource("attack", "TimedClip", "timed_clip", [f"durations = {seconds(times)}", f"lit_frames = {sum(e['goz_isigi'] for e in swing['kareler'])}"])
    for name, source, folder in (("idle", "bosta_v2.json", "bosta_kare_v2"), ("hurt", "darbe_v1.json", "darbe_kare_v1")):
        clip = read(source)
        pack(name, [(f"{folder}/{e['kare']:02d}.png", None, STANCE_X, clip["zemin_y"]) for e in clip["kareler"]], 4, cell, (202, 344))
        resource(name, "TimedClip", "timed_clip", [f"durations = {seconds([e['sure_ms'] for e in clip['kareler']])}"]
                 + ([f"hold_frame = {clip['bekletme_karesi']}"] if "bekletme_karesi" in clip else []))
    reel()
    print("geçişe giriş:", entry, "| vuruş", sum(times[:6]), sum(times[6:8]), sum(times[8:]), "ms")
    ox, oy = STANCE_X + swing["v6_kayma"][0], swing["zemin_y"]
    print("balta izi (sağa bakan, ayağa göre):", [(ox - x, y - oy) for x, y in swing["balta_izi"]["agiz"]])


if __name__ == "__main__":
    main()
