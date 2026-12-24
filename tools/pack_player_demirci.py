"""Demirci çırağının beklemesini, koşusunu, zıplamasını, atılmasını ve vuruşlarını katmanlarıyla oyuna paketler.

Kullanım (proje kökünden):  python tools/pack_player_demirci.py [--out KLASÖR]
        --out verilirse oyuna değil o klasöre yazar; ağaç aynıdır, olduğu gibi kopyalanır (.tres içindeki yollar hep oyundaki yeri gösterir)

Kaynak: art_src/character/anim/demirci_{idle,run,gecis}_katman/ (demirci_video_katman.py üretir),
        demirci_jump_{rise,fall,land}_katman/ (demirci_jump_video_katman.py üretir),
        demirci_dash_katman/ (demirci_dash_katman.py üretir),
        demirci_{attack_1,attack_2,attack_3,heavy}*_katman/ (demirci_kombo_video_katman.py üretir)
        demirci_{air_attack,down_attack,down_land}_katman/ (demirci_hava_video_katman.py üretir)
        demirci_{hurt,death}_katman/ (demirci_darbe_video_katman.py üretir)
        demirci_ledge_climb_katman/ (demirci_tutunma2_katman.py üretir)
        demirci_wall_{catch,hold_v2,kick}_katman/ (demirci_tutunma3_katman.py üretir)
Çıktı:  assets/character/player_demirci/ (katman görselleri, klipler, player_sprites.tres)
Zıplama, düşme ve iniş zıplama videosundandır; yükselme ve düşme son karesinde durur. Eski kam çırağına dokunmaz.
"""
from __future__ import annotations

import argparse
import json

import pack_player_layers as base

ANIM = base.ROOT / "art_src/character/anim"
base.OUT = base.ROOT / "assets/character/player_demirci"
base.RES = "res://assets/character/player_demirci"

# Kaynaktaki katman adı → oyundaki adı; sıra arkadan öne çizim sırasıdır
# kilic: kabza; namlu ayrı katman ki ısı rengi yalnız ona uygulanabilsin (vuruş dışındaki hareketlerde kılıç kında, namlu yok)
# uzak_kol ayrı: gövdenin arkasında kalan kol, öndeki kolla aynı katmanda olamaz
LAYERS = {
    "uzak_kol": "arm_far",
    "kin": "scabbard", "cizme": "boots", "pantolon": "trousers", "bas": "head", "yuz": "face", "gomlek": "shirt",
    "onluk": "apron", "kilic": "sword", "namlu": "blade", "kusak": "sash", "kor": "ember", "kol": "arm",
}
# Klipler: ad → (kaynak klasör, ayağın kaymadığı hız; 0: hıza bağlı değil).
# Koşuda basan ayağın burnu kaynakta ortalama 0,58 px/ms geri gider: ortalama kayma olmaması için 72 gerekir. 68 ile oyuncu
# 130 hızında koşarken tur 425 ms (eski çırağınki 423); ayak ortalama %6, tek tek kareler arasında -%16 ile +%24 sapar.
MOVES = {"idle": ("demirci_idle_katman", 0.0), "run": ("demirci_run_katman", 68.0),
         "run_start": ("demirci_gecis_katman", 0.0),      # durmadan koşuya kalkış
         "jump_rise": ("demirci_jump_rise_katman", 0.0), "jump_fall": ("demirci_jump_fall_katman", 0.0),
         "jump_land": ("demirci_jump_land_katman", 0.0),
         "dash": ("demirci_dash_katman", 0.0)}      # tek kare, atılma boyunca durur
# Vuruşlar: hazırlık + isabet bir klip, toparlanma (_rec) ayrı klip. Ağır vuruş üç kliptir: kaldırış, isabet, toparlanma
ATTACKS = ["attack_1", "attack_1_rec", "attack_2", "attack_2_rec", "attack_3", "attack_3_rec", "heavy_windup", "heavy", "heavy_rec"]
MOVES |= {clip: (f"demirci_{clip}_katman", 0.0) for clip in ATTACKS}
# Havadaki vuruşlar: havada vuruş, tepeden iniş (son kare düşüş boyunca durur), yere çarpış
AIR = {"air_attack": "demirci_air_attack_katman", "plunge": "demirci_down_attack_katman", "plunge_land": "demirci_down_land_katman",
       "plunge_rec": "demirci_plunge_rec_katman"}      # çakıştan ayağa kalkış (demirci_cakis_kalkis_kod_notu.md)
MOVES |= {clip: (source, 0.0) for clip, source in AIR.items()}
# Darbe alma ve ölüm (ölümün son karesi tutulur; yere düşen kılıç sword ve blade katmanlarındadır)
HURT = ["hurt", "death"]
MOVES |= {clip: (f"demirci_{clip}_katman", 0.0) for clip in HURT}
# Tutunup çıkma: tek klip. Kök klip boyunca bloğun üstündeki son duruş noktasıdır (demirci_tutunma2_kod_notu.md)
CLIMB = ["ledge_climb"]
MOVES |= {clip: (f"demirci_{clip}_katman", 0.0) for clip in CLIMB}
# Duvara tek elle tutunma: yakalama, asılı durma (döngü), kopuş. Kopuş yeni yöne bakar (demirci_tutunma3_kod_notu.md).
# İlk, tek kareli tutunma "demirci_wall_hold_katman" içinde durur, kullanılmaz
HOLD = {"wall_catch": "demirci_wall_catch_katman", "wall_hold": "demirci_wall_hold_v2_katman", "wall_kick": "demirci_wall_kick_katman"}
MOVES |= {clip: (source, 0.0) for clip, source in HOLD.items()}

LOOPS = ("idle", "run", "wall_hold")


def save(image: base.Image.Image, layer: str, name: str) -> None:
    path = base.OUT / "base" / layer / f"{name}.png"
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, optimize=True)


def pack_move(clip: str, folder: base.Path, info: dict) -> dict[str, dict]:
    """Hareketin kareleri: her katman için tek sheet; hücre ayak noktasına göre."""
    fx, fy = info["ayak"]
    sheets = {}
    for source in info["sira"]:
        frames = [base.load(folder / source / f"{i:02}.png") for i in range(max(info["dizi"]) + 1)]
        if not any(f.getbbox() for f in frames):
            continue      # katman bu harekette hiç görünmüyor (inişte kın): oyunda gizli kalır
        x0, y0, x1, y1 = base.union([f.getbbox() for f in frames if f.getbbox()])
        w, h = x1 - x0, y1 - y0
        columns = min(base.COLUMNS, len(frames))
        sheet = base.Image.new("RGBA", (w * columns, h * -(-len(frames) // columns)))
        for n, frame in enumerate(frames):
            sheet.paste(frame.crop((x0, y0, x1, y1)), (n % columns * w, n // columns * h))
        save(sheet, LAYERS[source], clip)
        sheets[LAYERS[source]] = {"columns": columns, "cell": (x0 - fx, y0 - fy, w, h)}
    return sheets


def write_skin(layer: str, moves: dict[str, dict]) -> None:
    sheets = [(clip, s.get("texture", clip), s["columns"], s["cell"]) for clip, s in moves.items()]
    lines = ['[gd_resource type="Resource" script_class="CharacterLayerSkin" format=3]', "",
             '[ext_resource type="Script" path="res://scripts/data/character_layer_skin.gd" id="1_skin"]',
             '[ext_resource type="Script" path="res://scripts/data/character_layer_sheet.gd" id="2_sheet"]']
    lines += [f'[ext_resource type="Texture2D" path="{base.RES}/base/{layer}/{t}.png" id="t_{t}"]'
              for t in dict.fromkeys(s[1] for s in sheets)]
    for clip, texture, columns, cell in sheets:
        lines += ["", f'[sub_resource type="Resource" id="s_{clip}"]', 'script = ExtResource("2_sheet")',
                  f'clip_name = &"{clip}"', f'texture = ExtResource("t_{texture}")', f"columns = {columns}",
                  "cell = Rect2i(" + ", ".join(map(str, cell)) + ")"]
    refs = ", ".join(f'SubResource("s_{s[0]}")' for s in sheets)
    lines += ["", "[resource]", 'script = ExtResource("1_skin")', f'layer = &"{layer}"',
              f'sheets = Array[ExtResource("2_sheet")]([{refs}])', ""]
    base.write_text(base.OUT / "base" / f"{layer}.tres", "\n".join(lines))


def bounds(cells: list[tuple[int, int, int, int]]) -> tuple[int, int, int, int]:
    b = base.union([(c[0], c[1], c[0] + c[2], c[1] + c[3]) for c in cells])
    return b[0], b[1], b[2] - b[0], b[3] - b[1]


def main() -> None:
    args = argparse.ArgumentParser(description="Demirci çırağını katmanlarıyla oyuna paketler")
    args.add_argument("--out", type=base.Path, default=base.OUT, help="çıktı klasörü (verilmezse assets/character/player_demirci)")
    base.OUT = args.parse_args().out.resolve()
    moves: dict[str, dict[str, dict]] = {}
    for clip, (source, speed) in MOVES.items():
        folder = ANIM / source
        info = json.loads((folder / "klip.json").read_text(encoding="utf-8"))
        if info["sira"] != [n for n in LAYERS if n in info["sira"]]:
            raise SystemExit(f"{source}: katman sırası LAYERS ile uyuşmuyor")
        moves[clip] = pack_move(clip, folder, info)
        repeated = info["dizi"] != list(range(len(info["dizi"])))      # aynı çizim döngüde birden çok geçiyor
        base.write_clip({"name": clip, "loop": clip in LOOPS, "ms": info["ms"], "reference_speed": speed,
                         "cells": info["dizi"] if repeated else [],
                         "orders": [list(LAYERS.values())] * len(info["ms"]),
                         "bounds": bounds([s["cell"] for s in moves[clip].values()])})
        if clip == "run_start":      # duruş: aynı iki çizim ters sırayla
            moves["run_stop"] = {layer: s | {"texture": clip} for layer, s in moves[clip].items()}
            base.write_clip({"name": "run_stop", "loop": False, "ms": info["ms"][::-1], "reference_speed": speed,
                             "cells": info["dizi"][::-1], "orders": [list(LAYERS.values())] * len(info["ms"]),
                             "bounds": bounds([s["cell"] for s in moves[clip].values()])})
    for layer in LAYERS.values():
        write_skin(layer, {c: m[layer] for c, m in moves.items() if layer in m})
    order = list(LAYERS.values())
    base.write_set(["idle", "run", "run_start", "run_stop", "jump_rise", "jump_fall", "jump_land", "dash", *ATTACKS, *AIR, *HURT, *CLIMB, *HOLD], order)
    print(len(LAYERS), "katman; hareketler", list(moves))
    print(base.OUT)


if __name__ == "__main__":
    main()
