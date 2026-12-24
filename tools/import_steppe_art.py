"""Kül Bozkırı'nın resimlerini oyuna alır ve görünüş verisini yazar.

python tools/import_steppe_art.py [kaynak klasör]
Kaynak: olculer.json'lu katman takımı (varsayılan design/ui/preview/kul_bozkiri/oyun_katman). Yazdıkları:
assets/scenery/steppe/*.png ve data/scenery/steppe_look.tres. Resimler yenilenince yeniden çalıştır; elle ayar burada yapılır.
"""
import json
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SOURCE = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "design/ui/preview/kul_bozkiri/oyun_katman"
OUT = ROOT / "assets/scenery/steppe"
LOOK = ROOT / "data/scenery/steppe_look.tres"
PX = 4                      # 1 birim = 4 piksel
HORIZON = 600               # Ufkun ekrandaki satırı (piksel): en yüksek zemin (176 birim) ayakta dururken de dağ görünsün
VIEW_H = 1080
CLOUD_TOP_Y = -20           # Üst bulut ufka bağlı değil: onaylı sahnedeki yerinde
# Ön ot: (resim, şeritteki x). Seyrek; yalnız ekranın altında, ayağın aşağısında
FRONT_GRASS = [("on_ot_1", 260), ("on_ot_3", 1290), ("on_ot_2", 1450), ("on_ot_1", 2380), ("on_ot_3", 3300)]
FAR_BALBAL_X = 1500
BREATH = 5.1                # Dağın yarığının bir nefesi (sn)
SINK = {"ot": 4}            # Nesne zemine bu kadar piksel gömülür; ötekiler 3
# Kırılan eşya: kırılırken ve parçası yere düşerken çalan ses (assets/audio/smash)
SOUNDS = {"bayrak_direk": ("kir_direk", "parca_tahta"), "kagni_tekeri": ("kir_teker", "parca_tahta"), "catlak_tas_1": ("kir_iri_tas", "parca_tas"),
          "catlak_tas_2": ("kir_yassi_tas", "parca_tas"), "catlak_tas_3": ("kir_dik_tas", "parca_tas")}

m = json.loads((SOURCE / "olculer.json").read_text(encoding="utf8"))
textures: dict[str, str] = {}      # dosya adı → kaynak kimliği
blocks: list[str] = []
shaders: set[str] = set()


def read(name: str) -> Image.Image:
    return Image.open(SOURCE / name).convert("RGBA")


def texture(name: str, image: Image.Image) -> str:
    image.save(OUT / f"{name}.png", optimize=True)
    textures[name] = f"tex_{name}"
    return f'ExtResource("tex_{name}")'


def sub(kind: str, name: str, fields: dict) -> str:
    lines = [f'[sub_resource type="Resource" id="{kind}_{name}"]', f'resource_name = "{name}"', f'script = ExtResource("{kind}")']
    blocks.append("\n".join(lines + [f"{key} = {value}" for key, value in fields.items()]))
    return f'SubResource("{kind}_{name}")'


def material(name: str, shader: str, params: dict) -> str:
    shaders.add(shader)
    lines = [f'[sub_resource type="ShaderMaterial" id="material_{name}"]', f'shader = ExtResource("shader_{shader}")']
    blocks.append("\n".join(lines + [f"shader_parameter/{key} = {value}" for key, value in params.items()]))
    return f'SubResource("material_{name}")'


def vec(x: float, y: float) -> str:
    return f"Vector2({x / PX:g}, {y / PX:g})"


def build_layers() -> list[str]:
    mountain = m["dag"]
    centre = mountain["onayli_sahnede_x"]
    on_mountain = (centre - mountain["merkez_x"], HORIZON - mountain["ufuk_y"])
    far = read(m["uzak_ova"]["dosya"])
    stone = m["nesne"]["balbal_uzak"]
    far.alpha_composite(read(stone["dosya"]), (FAR_BALBAL_X - stone["yer"][0], 60 - stone["yer"][1]))
    grass = Image.new("RGBA", (3840, 90))
    for name, x in FRONT_GRASS:
        part = read(m["nesne"][name]["dosya"])
        grass.alpha_composite(part, (x, 90 - part.height))
    sky_y = HORIZON - m["gok"]["ufuk_y"]
    haze = read(m["gok"]["dosya"])          # ufkun altı düz pus: ekranın dibine kadar uzatılır
    sky = Image.new("RGBA", (haze.width, VIEW_H - sky_y), haze.getpixel((0, haze.height - 1)))
    sky.paste(haze, (0, 0))
    mountain_glow = (centre - mountain["hale_merkez"][0], HORIZON - mountain["hale_merkezi_ufuktan_yukari"] - mountain["hale_merkez"][1])
    height_map = texture("plain_grass_height", read(m["orta_ova"]["ot_boy"]))
    plain_sway = material("plain_sway", "plain_sway", {"height_map": height_map})
    front_sway = material("front_sway", "grass_sway", {"strength": 0.7})
    # ad, resim, x, y, kayma oranı, sürüklenme (birim/sn), yana döner, nefes (dinlenirken ve kabarınca opaklık), gölgelendirici
    table = [
        ("sky", sky, 0, sky_y, 0, 0, False, None, ""),
        ("sun", read(m["gunes"]["dosya"]), centre + m["gunes"]["dag_merkezine_gore_x"] - m["gunes"]["merkez"][0], HORIZON - m["gunes"]["ufuk_y"], .05, 0, False, None, ""),
        ("clouds_low", read(m["bulut_ufuk"]["dosya"]), 0, HORIZON - m["bulut_ufuk"]["ufuk_y"], .04, .83, True, None, ""),
        ("clouds", read(m["bulut_ust"]["dosya"]), 0, CLOUD_TOP_Y, .03, 2.5, True, None, ""),
        ("ash_curtain", read(m["kul_perdesi"]["dosya"]), 0, HORIZON - m["kul_perdesi"]["ufuk_y"], .03, 2.5, True, None, ""),
        ("mountain", read(mountain["dosya"]), *on_mountain, .05, 0, False, None, ""),
        ("mountain_dim", read(mountain["sonuk"]), *on_mountain, .05, 0, False, (.7, 0), ""),
        ("mountain_light", read(mountain["isik"]), *on_mountain, .05, 0, False, (.3, 1), ""),
        ("mountain_glow", read(mountain["hale"]), *mountain_glow, .05, 0, False, (0, .55), ""),
        ("hills", read(m["tepeler"]["dosya"]), 0, HORIZON - m["tepeler"]["ufuk_y"], .1, 0, True, None, ""),
        ("plain_far", far, 0, HORIZON - m["uzak_ova"]["ufuk_y"], .2, 0, True, None, ""),
        ("plain_mid", read(m["orta_ova"]["dosya"]), 0, HORIZON - m["orta_ova"]["ufuk_y"], .5, 0, True, None, ""),
        ("plain_grass", read(m["orta_ova"]["ot"]), 0, HORIZON - m["orta_ova"]["ufuk_y"], .5, 0, True, None, plain_sway),
        ("plain_light", read(m["ova_isigi"]["dosya"]), centre - m["ova_isigi"]["merkez_x"], HORIZON - m["ova_isigi"]["ufuk_y"], .05, 0, False, (.545, 1), ""),
        ("grass_front", grass, 0, VIEW_H - 90, 1.15, 0, True, None, front_sway),
    ]
    layers = []
    for i, (name, image, x, y, follow, drift, repeats, breath, shader) in enumerate(table):
        fields = {"texture": texture(name, image), "spot": vec(x, y), "follow": f"{follow:.3g}" if follow % 1 else f"{follow}.0"}
        if drift:
            fields["drift"] = float(drift)
        if not repeats:
            fields["repeats"] = "false"
        if breath:
            fields |= {"breath": BREATH, "breath_low": float(breath[0]), "breath_high": float(breath[1])}
        if shader:
            fields["material"] = shader
        fields["order"] = 2 if name == "grass_front" else i - len(table) - 3
        layers.append(sub("layer", name, fields))
    return layers


def build_ground() -> str:
    lit, dark, back = read(m["zemin"]["acik"]), read(m["zemin"]["koyu"]), read(m["zemin"]["arka"])

    def cut(sheet: Image.Image, box: list[int]) -> Image.Image:
        x, y, w, h = box
        return sheet.crop((x, y, x + w, y + h))

    parts, behind, shift = m["zemin"]["parca"], m["zemin"]["arka_parca"], m["zemin"]["kayma"]

    def several(prefix: str, name: str) -> str:
        keys = [key for key in parts if key.startswith(prefix)]
        return "Array[Texture2D]([" + ", ".join(texture(f"ground_{name}_{i + 1}", cut(lit, parts[key])) for i, key in enumerate(keys)) + "])"

    return sub("ground", "ground", {
        "top": texture("ground_top", cut(lit, parts["ust"])),
        "body": texture("ground_body", cut(lit, parts["dolgu"])),
        "body_dark": texture("ground_body_dark", cut(dark, parts["dolgu"])),
        "rise": 0.0,
        "cracked_top": texture("ground_cracked", cut(lit, parts["ust_catlak"])),
        "left": texture("ground_left", cut(lit, parts["sol"])),
        "right": texture("ground_right", cut(lit, parts["sag"])),
        "left_dark": texture("ground_left_dark", cut(dark, parts["sol"])),
        "right_dark": texture("ground_right_dark", cut(dark, parts["sag"])),
        "side_inset": 14 / PX,
        "top_inset": 8 / PX,
        "bottom_inset": 16 / PX,
        "bottom": texture("ground_bottom", cut(lit, parts["alt"])),
        "left_lips": several("dudak_sol", "lip_left"),
        "right_lips": several("dudak_sag", "lip_right"),
        "left_heaps": several("kose_sol", "heap_left"),
        "right_heaps": several("kose_sag", "heap_right"),
        "back": texture("back_wall", cut(back, behind["duvar"])),
        "back_lip": texture("back_lip", cut(back, behind["dudak"])),
        "overhang": -shift["sol"][0] / PX,
        "heap_spot": vec(*shift["kose_sol"]),
        "bottom_rise": -shift["alt"][1] / PX,
        "back_lip_rise": -shift["arka_dudak"][1] / PX,
    })


def build_props() -> list[str]:
    names = {"flag": ["bayrak_direk"], "wheel": ["kagni_tekeri"], "balbal": ["balbal_1", "balbal_2"], "grass": ["ot_2", "ot_3", "ot_5", "ot_4"],
             "ash_heap": ["kul_yigini_1", "kul_yigini_2"], "stone": ["catlak_tas_1", "catlak_tas_2", "catlak_tas_3"]}

    sway = material("grass_sway", "grass_sway", {"strength": 1.0})

    def prop(key: str, kind: str, extra: str = "") -> str:
        entry = m["nesne"][key]
        fields = {"kind": f'"{kind}"', "texture": texture(key, read(entry["dosya"])), "foot": f"Vector2({entry['yer'][0]}, {entry['yer'][1] - SINK.get(key[:2], 3)})"}
        if "kare" in entry:
            fields |= {"frames": entry["kare"], "frame_time": entry["kare_ms"] / 1000}
        if kind == "grass":
            fields["material"] = sway
        if extra:
            fields["extra"] = extra
        if key in SOUNDS:
            fields |= {"sound": f'&"{SOUNDS[key][0]}"', "piece_sound": f'&"{SOUNDS[key][1]}"'}
        return sub("prop", key, fields)

    cloth = prop("bayrak_bez", "")
    return [prop(key, kind, cloth if kind == "flag" else "") for kind, keys in names.items() for key in keys]


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    layers, ground, props = build_layers(), build_ground(), build_props()
    head = ['[gd_resource type="Resource" script_class="RoomLook" format=3]', ""]
    head += [f'[ext_resource type="Script" path="res://scripts/data/{file}.gd" id="{key}"]' for key, file in
             (("look", "room_look"), ("layer", "backdrop_layer"), ("ground", "ground_look"), ("prop", "prop_look"))]
    head += [f'[ext_resource type="Texture2D" path="res://assets/scenery/steppe/{name}.png" id="{key}"]' for name, key in textures.items()]
    head += [f'[ext_resource type="Shader" path="res://assets/scenery/shaders/{name}.gdshader" id="shader_{name}"]' for name in sorted(shaders)]
    tail = ["[resource]", 'script = ExtResource("look")', f'layers = Array[ExtResource("layer")]([{", ".join(layers)}])',
            f"ground = {ground}", f'props = Array[ExtResource("prop")]([{", ".join(props)}])']
    LOOK.write_text("\n".join(head) + "\n\n" + "\n\n".join(blocks) + "\n\n" + "\n".join(tail) + "\n", encoding="utf8", newline="\n")
    for old in OUT.glob("*.png"):
        if old.stem not in textures:
            print("kullanılmıyor:", old.name)
    print(len(textures), "resim,", len(layers), "kat,", len(props), "nesne")


main()
