"""Oyuncu karakterinin katmanlarını art_src'den oyuna paketler.

Kullanım (proje kökünden):  python tools/pack_player_layers.py

Her klip ve her katman için ayrı sprite sheet, ayrıca Godot veri dosyaları üretir:
  assets/character/player/base/<katman>/<klip>.png  katmanın kareleri
  assets/character/player/base/<katman>.tres        CharacterLayerSkin (katmanın takılı görseli)
  assets/character/player/clips/<klip>.tres         CharacterClip (süreler, kare kare çizim sırası)
  assets/character/player/player_sprites.tres       CharacterSpriteSet (hepsinin listesi)

Yeni hareket eklemek: CLIPS listesine bir satır ekle, betiği çalıştır, Godot'yu aç (içe aktarır).
Katmanlar birleştirilmez; "birlikte" kareleri yalnız çizim sırasını doğrulamak için okunur.
"""
from __future__ import annotations

import json
import sys
from dataclasses import dataclass, field
from pathlib import Path

from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "art_src/character/anim"
OUT = ROOT / "assets/character/player"
RES = "res://assets/character/player"
SKIN_SET = "base"
COLUMNS = 6
UNITS_PER_PIXEL = 0.125  # kaynak pikseli → dünya birimi (player_visual.tscn'deki pixel_scale ile aynı)

# Kaynaktaki katman adı → oyundaki adı
LAYERS = {
    "kilic": "sword", "cizme": "boots", "pantolon": "trousers", "bas": "head", "yuz": "face",
    "kaftan": "robe", "el": "hands", "kulah": "hat", "kusak": "sash", "kor": "ember",
    "isik": "glow", "kalkan": "shield", "efekt": "effect",
}


@dataclass
class ClipSpec:
    name: str
    source: str
    foot_x: int                     # Oyuncunun orijinine gelen sütun (gövde ekseni)
    foot_y: int | None              # Zemin satırı; None: her karede çizmenin altı (yüksekliği oyun verir)
    frames: range | None = None     # None: bütün kareler
    loop: bool = False
    ms: dict[int, int] = field(default_factory=dict)  # kare → süre düzeltmesi
    ground_px_per_ms: float = 0.0   # Basan ayağın kaynakta geriye gidiş hızı (0: hıza bağlı değil)


CLIPS = [
    ClipSpec("idle", "idle_katman2", 222, 333, loop=True),
    # Basan ayak kare başına ort. 40 px geri gider (80 ms). Kareler arası fark eşit olmadığı için
    # süreler yarı yarıya düzeltildi; toplam yine 880 ms.
    ClipSpec("run", "run_katman", 162, 321, loop=True, ms={2: 84, 3: 102, 7: 54, 8: 94, 9: 66},
             ground_px_per_ms=40 / 80),
    ClipSpec("jump_rise", "jump_katman", 226, None, range(6, 11)),
    ClipSpec("jump_fall", "jump_katman", 226, None, range(11, 14)),
    ClipSpec("jump_land", "jump_katman", 226, 371, range(14, 20)),
]


def draw_order(base: list[str], frame: dict) -> list[str]:
    """Karedeki çizim sırası, arkadan öne (kaynaktaki move_layers.py ile aynı kural)."""
    order = list(base)
    if not frame["kalkan_onde"]:
        order.remove("kalkan")
        order.insert(0, "kalkan")
    if frame.get("kilic_onde"):
        order.remove("kilic")
        order.insert(order.index("kaftan") + 1, "kilic")
    return order


def load(path: Path) -> Image.Image:
    return Image.open(path).convert("RGBA")


def union(boxes: list[tuple[int, int, int, int]]) -> tuple[int, int, int, int]:
    return (min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes))


def pack_clip(spec: ClipSpec) -> tuple[dict, dict[str, dict]]:
    """Bir hareketi paketler; (klip verisi, katman adı → sheet verisi) döner."""
    folder = SOURCE / spec.source
    info = json.loads((folder / "kalkan.json").read_text(encoding="utf-8"))
    base: list[str] = info["sira"]
    if set(base) != set(LAYERS):
        sys.exit(f"{spec.source}: beklenmeyen katmanlar {sorted(set(base) ^ set(LAYERS))}")
    indices = list(spec.frames or range(len(info["kareler"])))

    frames: list[dict[str, Image.Image]] = []
    feet: list[tuple[int, int]] = []
    orders: list[list[str]] = []
    for i in indices:
        images = {name: load(folder / name / f"{i:02}.png") for name in base}
        order = draw_order(base, info["kareler"][i])
        stacked = Image.new("RGBA", images[base[0]].size)
        for name in order:
            stacked.alpha_composite(images[name])
        reference = folder / "birlikte" / f"{i:02}.png"
        if reference.exists() and ImageChops.difference(stacked, load(reference)).getbbox(alpha_only=False):
            sys.exit(f"{spec.source} kare {i}: katmanlar 'birlikte' ile uyuşmuyor, çizim sırası yanlış")
        foot_y = spec.foot_y if spec.foot_y is not None else images["cizme"].getbbox()[3]
        frames.append(images)
        feet.append((spec.foot_x, foot_y))
        orders.append([LAYERS[name] for name in order])

    sheets: dict[str, dict] = {}
    for name in base:
        # Ayak noktasına göre bütün kareleri içine alan hücre
        boxes = []
        for images, (fx, fy) in zip(frames, feet):
            box = images[name].getbbox()
            if box:
                boxes.append((box[0] - fx, box[1] - fy, box[2] - fx, box[3] - fy))
        if not boxes:
            continue  # bu harekette boş katman (ör. efekt)
        x0, y0, x1, y1 = union(boxes)
        w, h = x1 - x0, y1 - y0
        columns = min(COLUMNS, len(frames))
        sheet = Image.new("RGBA", (w * columns, h * -(-len(frames) // columns)))
        for n, (images, (fx, fy)) in enumerate(zip(frames, feet)):
            cell = images[name].crop((x0 + fx, y0 + fy, x1 + fx, y1 + fy))
            sheet.paste(cell, (n % columns * w, n // columns * h))
        layer = LAYERS[name]
        path = OUT / SKIN_SET / layer / f"{spec.name}.png"
        path.parent.mkdir(parents=True, exist_ok=True)
        sheet.save(path, optimize=True)
        sheets[layer] = {"clip": spec.name, "columns": columns, "cell": (x0, y0, w, h)}

    b = union([(c[0], c[1], c[0] + c[2], c[1] + c[3]) for c in (s["cell"] for s in sheets.values())])
    clip = {
        "name": spec.name,
        "loop": spec.loop,
        "ms": [spec.ms.get(i, info["kareler"][i]["ms"]) for i in indices],
        "orders": orders,
        "bounds": (b[0], b[1], b[2] - b[0], b[3] - b[1]),
        "reference_speed": spec.ground_px_per_ms * 1000 * UNITS_PER_PIXEL,
    }
    return clip, sheets


# ---------------- Godot veri dosyaları ----------------

def write_text(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")


def write_clip(clip: dict) -> None:
    unique: list[list[str]] = []
    for order in clip["orders"]:
        if order not in unique:
            unique.append(order)
    orders = ", ".join("PackedStringArray(" + ", ".join(f'"{n}"' for n in o) + ")" for o in unique)
    write_text(OUT / "clips" / f"{clip['name']}.tres", "\n".join([
        '[gd_resource type="Resource" script_class="CharacterClip" format=3]', "",
        '[ext_resource type="Script" path="res://scripts/data/character_clip.gd" id="1_clip"]', "",
        "[resource]", 'script = ExtResource("1_clip")',
        f'clip_name = &"{clip["name"]}"',
        f"loop = {str(clip['loop']).lower()}",
        "frame_ms = PackedInt32Array(" + ", ".join(map(str, clip["ms"])) + ")",
        f"draw_orders = Array[PackedStringArray]([{orders}])",
        "frame_orders = PackedInt32Array(" + ", ".join(str(unique.index(o)) for o in clip["orders"]) + ")",
        *(["frame_cells = PackedInt32Array(" + ", ".join(map(str, clip["cells"])) + ")"] if clip.get("cells") else []),
        "bounds = Rect2i(" + ", ".join(map(str, clip["bounds"])) + ")",
        f"reference_speed = {clip['reference_speed']}", ""]))


def write_skin(layer: str, sheets: list[dict]) -> None:
    lines = ['[gd_resource type="Resource" script_class="CharacterLayerSkin" format=3]', "",
             '[ext_resource type="Script" path="res://scripts/data/character_layer_skin.gd" id="1_skin"]',
             '[ext_resource type="Script" path="res://scripts/data/character_layer_sheet.gd" id="2_sheet"]']
    for s in sheets:
        lines.append(f'[ext_resource type="Texture2D" path="{RES}/{SKIN_SET}/{layer}/{s["clip"]}.png" id="t_{s["clip"]}"]')
    for s in sheets:
        lines += ["", f'[sub_resource type="Resource" id="s_{s["clip"]}"]', 'script = ExtResource("2_sheet")',
                  f'clip_name = &"{s["clip"]}"', f'texture = ExtResource("t_{s["clip"]}")',
                  f'columns = {s["columns"]}', "cell = Rect2i(" + ", ".join(map(str, s["cell"])) + ")"]
    refs = ", ".join(f'SubResource("s_{s["clip"]}")' for s in sheets)
    lines += ["", "[resource]", 'script = ExtResource("1_skin")', f'layer = &"{layer}"',
              f'sheets = Array[ExtResource("2_sheet")]([{refs}])', ""]
    write_text(OUT / SKIN_SET / f"{layer}.tres", "\n".join(lines))


def write_set(clips: list[str], layers: list[str]) -> None:
    lines = ['[gd_resource type="Resource" script_class="CharacterSpriteSet" format=3]', "",
             '[ext_resource type="Script" path="res://scripts/data/character_sprite_set.gd" id="1_set"]',
             '[ext_resource type="Script" path="res://scripts/data/character_clip.gd" id="2_clip"]',
             '[ext_resource type="Script" path="res://scripts/data/character_layer_skin.gd" id="3_skin"]']
    lines += [f'[ext_resource type="Resource" path="{RES}/clips/{c}.tres" id="c_{c}"]' for c in clips]
    lines += [f'[ext_resource type="Resource" path="{RES}/{SKIN_SET}/{n}.tres" id="l_{n}"]' for n in layers]
    clip_refs = ", ".join(f'ExtResource("c_{c}")' for c in clips)
    skin_refs = ", ".join(f'ExtResource("l_{n}")' for n in layers)
    lines += ["", "[resource]", 'script = ExtResource("1_set")',
              f'clips = Array[ExtResource("2_clip")]([{clip_refs}])',
              f'skins = Array[ExtResource("3_skin")]([{skin_refs}])', ""]
    write_text(OUT / "player_sprites.tres", "\n".join(lines))


def main() -> None:
    by_layer: dict[str, list[dict]] = {layer: [] for layer in LAYERS.values()}
    for spec in CLIPS:
        clip, sheets = pack_clip(spec)
        write_clip(clip)
        for layer, sheet in sheets.items():
            by_layer[layer].append(sheet)
        print(f"{spec.name}: {len(clip['ms'])} kare, {sum(clip['ms'])} ms, {len(sheets)} dolu katman, sınır {clip['bounds']}")
    for layer, sheets in by_layer.items():
        write_skin(layer, sheets)
    write_set([s.name for s in CLIPS], list(by_layer))


if __name__ == "__main__":
    main()
