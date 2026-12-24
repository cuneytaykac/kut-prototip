"""Kodlama'nın alacağı parçaları projedeki yollarıyla teslim klasörüne koyar. python -B parca.py 1"""
import glob, os, shutil, subprocess, sys
import oyuna_al as o
T = "C:/Users/User/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0/gorunus/1/oyun/"
def koy(parca, yollar):
    for y in yollar:
        h = f"{T}{parca}/{y}"; os.makedirs(os.path.dirname(h), exist_ok=True); shutil.copyfile(o.OYUN + y, h)
    print(parca, len(yollar), "dosya")
if sys.argv[1] == "1":
    h = T + "parca_1/data/scenery/"; os.makedirs(h, exist_ok=True); res, sh = o.gorunus(h + "steppe_dusk_look.tres")
    ortak = ("dither.gdshaderinc",); eski = {"plain_sway", "plain_glint", "grass_sway", "grass_field"}
    koy("parca_1", [f"assets/scenery/steppe_dusk/{a}.png" for a in res] + [f"assets/scenery/shaders/{a}.gdshader" for a in sh if a not in eski] + [f"assets/scenery/shaders/{a}" for a in ortak])
if sys.argv[1] == "2":
    # güvenli dosyalar: resim ve gölgelendirici, koda dokunmaz
    bir = {os.path.basename(f) for f in glob.glob(T + "parca_1/assets/scenery/steppe_dusk/*.png")}
    koy("parca_2", [f"assets/scenery/steppe_dusk/{a}" for a in sorted(os.path.basename(f) for f in glob.glob(o.OYUN + "assets/scenery/steppe_dusk/*.png")) if a not in bir] + [f"assets/scenery/shaders/{a}.gdshader" for a in ("cloth_wave", "hang_sway", "sparks", "floor_ash")])
    # haritayla görünüş birlikte takılır; kodu Kodlama yazdı (01.48), örnek kod artık yenilenmez
    koy("parca_2_kod_ister", ["data/scenery/steppe_dusk_look.tres", "data/scenery/leap_tree.tres", "data/scenery/leap_bow.tres", "levels/kul_bozkiri.ldtk", "data/trial/grass.tres"])
if sys.argv[1] == "3":
    P = os.path.abspath(o.A + "../../../../../../../").replace("\\", "/") + "/"; K = "assets/character/"
    ay = lambda y: open(P + y, "rb").read() != open(o.OYUN + y, "rb").read()
    dus = [f"{K}kormos/{a}.png" for a in ("idle", "walk", "attack", "hurt", "settle", "parry_reel")] + [f"{K}kormos_archer/{a}.png" for a in ("idle", "walk", "attack", "hurt", "attack_arms", "attack_belly", "attack_legs")] + [f"{K}domuz/{a}.png" for a in ("body", "bare_face", "bare_death")]
    cir = [y for y in (f.replace("\\", "/").split("gorunus_1/")[1] for f in glob.glob(o.OYUN + K + "player_demirci/base/*/*.png")) if ay(y)]
    golge = [f"{K}player/character_body.gdshader", f"{K}domuz/boar_body.gdshader", "assets/effects/cap_bone.gdshaderinc", "assets/effects/ash_dissolve.gdshader"]
    koy("parca_3/dusman", dus); koy("parca_3/cirak", cir); koy("parca_3/golgelendirici", golge); koy("ornek_kod", ["scripts/components/ash_dissolve.gd", "scenes/kormos_archer.tscn"])
    print("asıl projeyle aynı kalan düşman sayfası:", [y for y in dus if not ay(y)])
if sys.argv[1] == "4":
    # zıplama nesnesinin yeni biçimleri (sicrama_cesit.js). leap_bow.tres değişmedi, pakette yok
    koy("parca_4", [f"assets/scenery/steppe_dusk/leap_{t}_{i}{k}.png" for t in ("tree_b", "tree_c", "bow_b") for i in (1, 2, 3) for k in ("", "_cloth")] + [f"data/scenery/{a}.tres" for a in ("leap_tree", "leap_tree_b", "leap_tree_c", "leap_bow_b", "steppe_dusk_look")])
