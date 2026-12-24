"""Okçu Körmös'ün karelerini ve okunu oyuna paketler (kaynak: art_src/.../okcu_kormos/anim: okcu_kod_notu.json,
saldırı okcu_kod_notu_v4.json, nişana dönen katmanlar saldiri_v5_nisan/okcu_kod_notu_v5.json).

Saldırının tuvali büyük (kol ve ok başın üstüne çıkar), kökü ve hücresi ayrı; ötekiler aynı hücrede. Betik her
klibin Sprite2D offset'ini yazar: scenes/kormos_archer.tscn onunla aynı olmalı. Göz ışığı saldırının ayrı sayfası (yerleri notta, kodla boyanır).
Okun koyu dış çizgisi ayrı resimdir: kaynağa gömülmez.
Nişanın katmanları (B yolu: yarısı belden, yarısı omuzdan) döndükleri yere göre kesilir: offset her karede aynıdır, dönme
noktaları data/enemies/kormos_archer_aim.tres'te. 0°'de üst üste gelince attack.png'nin karesi birebir çıkar.
Çalıştırma: python tools/pack_archer_anim.py
"""
import json
from pathlib import Path
from typing import NamedTuple

from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "art_src/enemies/kul_bozkiri/okcu_kormos"
OUT = ROOT / "assets/character/kormos_archer"
DATA = ROOT / "data/enemies"
STEP = 14                            # bir adım (birim): ayaklar en açıkken ölçülen aralık; döngü iki adım
GLOW, GLOW_LIGHT = (38, 190, 196), (190, 255, 250)
EDGE, EDGE_WIDTH = (14, 18, 20), 2   # okun dış çizgisi; 2 kaynak px = 1080p'de 1 px
ARROWS = {"ok_ucan": "arrow", "ok_kirik_on": "arrow_broken_front", "ok_kirik_arka": "arrow_broken_back"}
UNIT = 8                             # bir oyun birimi kaç kaynak px
AIM = "saldiri_v5_nisan"
DRAWN = "11"                         # gerili kare: okun ucu ondan ölçülür



class Canvas(NamedTuple):
    """Bir klibin kaynak tuvali ve ondan kesilen hücre (kaynak px)"""
    size: tuple
    root: tuple
    corner: tuple
    cell: tuple

    def offset(self) -> tuple:
        return self.corner[0] - self.root[0], self.corner[1] - self.root[1]


def read(name: str) -> dict:
    return json.loads((SRC / f"anim/{name}.json").read_text(encoding="utf8", errors="replace"))


note, shot_note, aim_note = read("okcu_kod_notu"), read("okcu_kod_notu_v4"), read(f"{AIM}/okcu_kod_notu_v5")
BODY = Canvas(tuple(note["tuval"]), (note["kok_x"], note["zemin_y"]), (0, 27), (404, 346))
SHOT = Canvas(tuple(shot_note["tuval"]), (shot_note["kok_x"], shot_note["zemin_y"]), (2, 8), (460, 502))


def pack(name: str, images: list, columns: int, canvas: Canvas = BODY) -> None:
    rows = -(-len(images) // columns)
    (left, top), (width, height) = canvas.corner, canvas.cell
    sheet = Image.new("RGBA", (width * columns, height * rows))
    for i, image in enumerate(images):
        assert image.size == canvas.size, f"{name} {i}: tuval {image.size}"
        part = image.crop((left, top, left + width, top + height))
        assert part.getchannel("A").histogram()[1:] == image.getchannel("A").histogram()[1:], f"{name} {i} taştı"
        sheet.paste(part, (i % columns * width, i // columns * height))
    sheet.save(OUT / f"{name}.png")
    print(f"{name}: {columns} x {rows}, offset {canvas.offset()}")


def frames(folder: str, names: list) -> list:
    return [Image.open(SRC / folder / name).convert("RGBA") for name in names]


def glow(eye: dict | None) -> Image.Image:
    """Göz: açık çekirdek, turkuaz halka; yanmadığı karede boş"""
    image = Image.new("RGBA", SHOT.size)
    if eye is None:
        return image
    spot = eye["tuval_px"]
    for dx in range(-9, 10):
        for dy in range(-6, 7):
            far = (dx / 9) ** 2 + (dy / 5.5) ** 2
            if far <= 1:
                image.putpixel((spot[0] + dx, spot[1] + dy), (GLOW_LIGHT if far < 0.3 else GLOW) + (255,))
    return image


def eye_dot() -> Image.Image:
    """Nişanda göz ışığı: aynı ışık, ortası (9, 5)'te; yeri karede bir AimPose.eye'dan"""
    return glow({"tuval_px": SHOT.root}).crop((SHOT.root[0] - 9, SHOT.root[1] - 5, SHOT.root[0] + 10, SHOT.root[1] + 6))


def pack_turning(name: str, folder: str, cell: list, pivots: list) -> None:
    """Dönen katman: her karede kendi dönme noktasına göre aynı hücre"""
    left, top, width, height = cell
    columns = 5
    sheet = Image.new("RGBA", (width * columns, -(-len(pivots) // columns) * height))
    for i, (frame, (x, y)) in enumerate(pivots):
        image = Image.open(SRC / f"anim/{AIM}/{folder}/{frame}.png").convert("RGBA")
        assert image.size == SHOT.size, f"{name} {frame}: tuval {image.size}"
        part = image.crop((x + left, y + top, x + left + width, y + top + height))
        assert part.getchannel("A").histogram()[1:] == image.getchannel("A").histogram()[1:], f"{name} {frame} taştı"
        sheet.paste(part, (i % columns * width, i // columns * height))
    sheet.save(OUT / f"{name}.png")
    print(f"{name}: {columns} x {sheet.height // height}, offset ({left}, {top})")


def pack_aim() -> None:
    frames = aim_note["kareler"]
    cells = aim_note["hucre_donme_noktasina_gore_px"]
    pack_turning("attack_legs", "bacak", cells["bacak (köke göre)"], [(name, SHOT.root) for name in frames])
    pack_turning("attack_belly", "B_govde", cells["B_govde (P)"], [(name, one["bel_P_tuval"]) for name, one in frames.items()])
    pack_turning("attack_arms", "B_kol_bas", cells["B_kol_bas (S)"], [(name, one["omuz_S_tuval"]) for name, one in frames.items()])
    eye_dot().save(OUT / "attack_eye_dot.png")
    waist, shoulder = frames[DRAWN]["bel_P_koke_gore"], frames[DRAWN]["omuz_S_bele_gore"]
    muzzle = aim_note["kare_11_aciya_gore_birim"]["B"]["0"]["ok_ucu"]
    up = -waist[1] / UNIT
    joint = (-shoulder[0] / UNIT, -shoulder[1] / UNIT)      # resim sola bakar: önü eksi x
    eyes = [(one["goz_tuval"][0] - one["omuz_S_tuval"][0], one["goz_tuval"][1] - one["omuz_S_tuval"][1]) for one in frames.values() if one["goz_tuval"]]
    lowest = [(one["alt_sinir"] or {}).get("B") for one in frames.values()]
    resource("aim", "AimPose", "aim_pose", [
        f"first_frame = {int(next(iter(frames)))}",
        points("waist", [one["bel_P_koke_gore"] for one in frames.values()]),
        points("shoulder", [one["omuz_S_bele_gore"] for one in frames.values()]),
        points("eye", eyes),
        "lowest = PackedFloat32Array(" + ", ".join(f"{-90 if one is None else one:g}" for one in lowest) + ")",
        f"waist_height = {up:g}",
        f"joint = Vector2({joint[0]:g}, {joint[1]:g})",
        f"tip = Vector2({muzzle[0] - joint[0]:g}, {muzzle[1] - up - joint[1]:g})",
    ])


def points(name: str, places: list) -> str:
    return f"{name} = PackedVector2Array(" + ", ".join(f"{x:g}, {y:g}" for x, y in places) + ")"


def resource(name: str, kind: str, script: str, lines: list) -> None:
    body = "\n".join(lines)
    (DATA / f"kormos_archer_{name}.tres").write_text(f"""[gd_resource type="Resource" script_class="{kind}" format=3]

[ext_resource type="Script" path="res://scripts/data/{script}.gd" id="1_clip"]

[resource]
script = ExtResource("1_clip")
{body}
""", encoding="utf8", newline="\n")


def seconds(values: list) -> str:
    return "durations = PackedFloat32Array(" + ", ".join(f"{v / 1000:g}" for v in values) + ")"


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    shot = shot_note["kareler"]
    pack("attack", frames("anim", [e["dosya"] for e in shot]), 6, SHOT)
    pack("attack_eye_glow", [glow(e["goz"]) for e in shot], 6, SHOT)
    resource("attack", "TimedClip", "timed_clip", [seconds([e["ms"] for e in shot])])
    pack_aim()
    pack("idle", frames("anim/bekleme_v2_339", [f"{i:02d}.png" for i in range(8)]), 4)
    resource("idle", "TimedClip", "timed_clip", [seconds(note["bekleme"]["ms"])])
    pack("hurt", frames("anim/darbe_v2_339", [f"{i:02d}.png" for i in range(4)]), 4)
    resource("hurt", "TimedClip", "timed_clip", [seconds(note["darbe"]["ms"]), f"hold_frame = {note['darbe']['bekletme_karesi']}"])
    walk = note["yurume"]["kareler"]
    pack("walk", frames("anim/yurume_v1b_339", [f"{i:03d}.png" for i in walk]), 7)
    resource("walk", "WalkCycle", "walk_cycle", [f"distance = {STEP * 2:g}", f"frame_count = {len(walk)}", f"start_frame = {walk.index(note['yurume']['bekleme_sonrasi_baslangic'])}"])
    for source, name in ARROWS.items():
        image = Image.open(SRC / f"ok_efekt/{source}.png").convert("RGBA")
        image.save(OUT / f"{name}.png")
        if name == "arrow":
            wide = Image.new("L", (image.width + EDGE_WIDTH * 2, image.height + EDGE_WIDTH * 2))
            wide.paste(image.getchannel("A").point(lambda a: 255 * (a > 40)), (EDGE_WIDTH, EDGE_WIDTH))
            edge = Image.new("RGBA", wide.size, EDGE + (0,))
            edge.putalpha(wide.filter(ImageFilter.MaxFilter(EDGE_WIDTH * 2 + 1)))
            edge.save(OUT / "arrow_edge.png")


if __name__ == "__main__":
    main()
