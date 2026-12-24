"""Akşam altını'nı oyunun kopyasına taşır: katman resimlerini ve data/scenery/steppe_dusk_look.tres'i yazar. Eski görünüş (steppe, steppe_look.tres) yerinde kalır.
python -B oyuna_al.py resim   → çizimlerden katmanları pişirir ve kopyaya koyar
python -B oyuna_al.py gorunus → yalnız steppe_dusk_look.tres
Asıl projeye dokunmaz; hedef KUT_OYUN (varsayılan: kut_ses/gorunus_1)."""
import json, os, shutil, sys
os.environ["KUT_NO"] = "1"; os.environ["KUT_DAG"] = "1"
from PIL import Image, ImageChops, ImageDraw
A = os.path.dirname(os.path.abspath(__file__)) + "/"
OYUN = os.environ.get("KUT_OYUN", "C:/Users/User/AppData/Local/Temp/kut_ses/gorunus_1") + "/"
OUT = OYUN + "assets/scenery/steppe_dusk/"; S = A + "../steppe/"; PX = 4
SICRAMA = ("leap_tree", "leap_tree_b", "leap_tree_c", "leap_bow", "leap_bow_b")    # toprakta ağaç 3 x 2 pay, yay 2 x 1 pay; tahtada yalnız yaylar
AYAK = json.load(open(A + "ayak.json")); AYAK["siper"] = [65, 100]
rgba = lambda p: Image.open(p).convert("RGBA")


def yaz(ad, im): im.save(OUT + ad + ".png", optimize=True); return im.size


def resimler():
    import canli as c
    os.makedirs(OUT, exist_ok=True)
    # olduğu gibi geçenler
    for ad in ("sky", "sun", "clouds", "clouds_low", "ash_curtain", "hills", "plain_far", "plain_mid", "plain_grass", "plain_grass_height", "plain_light", "grass_front", "back_wall", "back_lip",
               "ground_body", "ground_body_dark", "ground_left", "ground_left_dark", "ground_right", "ground_right_dark", "ground_bottom", "ground_top", "ground_cracked",
               *[f"ground_{t}_{y}_{i}" for t, n in (("lip", 3), ("heap", 2)) for y in ("left", "right") for i in range(1, n + 1)],
               "kagni_tekeri", "catlak_tas_1", "catlak_tas_2", "catlak_tas_3", "balbal_1", "balbal_2", "balbal_3", "balbal_4", "kul_yigini_1", "kul_yigini_2",
               "ot_2", "ot_3", "ot_4", "ot_5", "ot_6", "ot_7", "yikik_cadir", "cadir_iskelet", "kasa", "kazan", "agil", "odun", "koz", "koz_isik", "siper", "ayak_kaya", "ayak_payanda",
               "sahanlik_2", "sahanlik_3", "basamak_alt_2", "basamak_alt_3", "basamak_alt_4", "iz_a1", "iz_a2", "iz_a3", "iz_b1", "iz_b2", "cadir_dumani"):
        shutil.copyfile(S + ad + ".png", OUT + ad + ".png")
    for ek in ("sahanlik_4", "ayak_kol", "ayak_kiris", "ayak_sehpa_1", "ayak_sehpa_2", "kule_duvar", "kule_ayak", "kutuk_duvar", "kutuk_ayak", "ayak_kule", "ayak_sehpa_3", "bayrak_direk", "bayrak_bez"):
        if os.path.exists(S + ek + ".png"): shutil.copyfile(S + ek + ".png", OUT + ek + ".png")
    # dağ: gövde ve dibindeki pus tek resim; yarığın ışığı ve duman arkasında ayrı kat, ocak ışığı önünde ayrı kat
    d = A + "../dag/dag_1_aksam"; g = rgba(d + ".png"); b = g.getbbox(); yer = (245.75 * PX + 236 - (b[0] + b[2]) // 2, 94.5 * PX + 232 - b[3])
    pm = Image.new("L", g.size); pm.putdata([v for j in range(g.height) for v in [round(255 * (.10 + .56 * max(0, min(1, (j - g.height + 178) / 124)) ** 1.35))] * g.width])
    t = Image.new("L", g.size)
    for y in range(0, g.height, 1080): t.paste(c.bayer(18).crop((0, 0, *g.size)), (0, y))
    pm = ImageChops.add(pm, t).point(lambda v: int(v * 18 / 255) * 255 // 18)
    p = Image.new("RGBA", g.size, (240, 178, 128, 255)); p.putalpha(ImageChops.multiply(pm, g.getchannel("A"))); m = g.copy(); m.alpha_composite(p); yaz("mountain", m)
    yaz("mountain_gap", c.yarik_isigi(d + ".png")); yaz("mountain_glow", rgba(d + "_isik.png"))
    r = Image.open(d + "_duman.png").convert("RGBA"); k = Image.new("RGBA", (r.width + 160, r.height + 40)); k.paste(r, (0, 40)); s = Image.new("RGBA", k.size)
    for j in range(k.height): s.paste(k.crop((0, j, k.width, j + 1)), (round(max(0, 262 - j) * .64), j))
    yaz("mountain_smoke", s)
    # közler: uzak ve orta obanın sıcak noktaları, kendi katında; gölgelendirici nefes verir
    for ad, kat, w in (("uzak", "plain_far", 2880), ("orta", "plain_mid", 3840)):
        im = Image.new("RGBA", (w, rgba(S + kat + ".png").height))
        for x, y, r_ in c.KOZ[ad]:
            q = c.isik_topu(max(5, round(r_ * 1.08)), 8)
            for sar in (-w, 0, w): c.koy(im, q, x + sar - q.width // 2, y - q.height // 2)
        yaz("embers_far" if ad == "uzak" else "embers_mid", im)
    # uzaktaki dumanlar, savrulan kül, bulut gölgesi
    shutil.copyfile(S + "ufuk_duman.png", OUT + "smoke_far.png")
    for ad, tohum, w, h, n in (("blown_far", 3, 1920, 90, 40), ("blown_mid", 4, 3840, 110, 60), ("blown_floor", 20, 1920, 44, 18)):
        q = c.savruntu(tohum, w, h, n); k = Image.new("RGBA", (w, h), (240, 220, 188, 255)); k.putalpha(q); yaz(ad, k)
    leke = c.golge_leke(11, 480, 2).crop((0, 72, 480, 135)); q = Image.new("RGBA", leke.size, (124, 78, 66, 255)); q.putalpha(leke.point(lambda v: round(v * .48))); yaz("cloud_shadow", q)   # 1 piksel 2 birim: kenarı kendiliğinden yumuşak
    yaz("blank", Image.new("RGBA", (8, 8), (255, 255, 255, 255)))
    # bayrağın bezi: eski on iki kare, boyanmamış keçe renginde. Al yalnız çırağın ve sıçrama nesnesinin
    eski = rgba(A + "../../../../../../../assets/scenery/steppe/bayrak_bez.png"); q = eski.load()
    renk = {(63, 90, 107): (122, 88, 66), (86, 109, 120): (150, 110, 80), (78, 66, 76): (98, 68, 56), (100, 80, 82): (118, 84, 64), (24, 48, 66): (76, 53, 48), (248, 232, 178): (242, 206, 150), (161, 166, 148): (190, 146, 104), (38, 41, 62): (62, 44, 44), (248, 220, 152): (242, 206, 150), (167, 147, 119): (176, 134, 96), (135, 130, 96): (150, 112, 80), (178, 154, 121): (190, 146, 104), (172, 175, 153): (200, 156, 112)}
    for y in range(eski.height):
        for x in range(eski.width):
            r, g_, b_, a_ = q[x, y]
            if a_ and (r, g_, b_) in renk: q[x, y] = (*renk[(r, g_, b_)], a_)
    yaz("bayrak_bez", eski)
    # kül ılık ve düzensiz: beyazı kar gibi okunuyordu
    for t, o in (("agac", "leap_tree"), ("agac_b", "leap_tree_b"), ("agac_c", "leap_tree_c"), ("yay", "leap_bow"), ("yay_b", "leap_bow_b")):
        for i in (1, 2, 3):
            for e, k in (("", ""), ("_bez", "_cloth")): shutil.copyfile(f"{A}../tas/{t}_kare_{i}_aksam{e}.png", f"{OUT}{o}_{i}{k}.png")
    import kul
    for k, ad in enumerate(kul.KULLU):
        if ad in kul.SICRAMA: continue        # ağaç ve yay yalnız dip() alır
        yol = OYUN + "assets/scenery/steppe_dusk/" + ad + ".png"; im = kul.ilik(rgba(yol)); yaz(ad, kul.tahta(im, 11 + k) if ad.startswith("sahanlik") else im)
    yaz("cadir_iskelet", kul.kece(rgba(OYUN + "assets/scenery/steppe_dusk/cadir_iskelet.png")))
    yaz("plain_mid", kul.ova(rgba(OYUN + "assets/scenery/steppe_dusk/plain_mid.png")))
    for ad in kul.DIPLI: yaz(ad, kul.dip(rgba(OYUN + "assets/scenery/steppe_dusk/" + ad + ".png")))
    for ad in kul.YIGIN: yaz(ad, kul.dip(rgba(OYUN + "assets/scenery/steppe_dusk/" + ad + ".png"), 999, 44))
    yaz("blown_floor", kul.akan(rgba(OYUN + "assets/scenery/steppe_dusk/blown_floor.png")))
    # sehpa sahanlığa değsin: ayakları 6 piksel uzar; dere yatağının üst kenarı kurumuş çamur
    for ad in ("ayak_sehpa_1", "ayak_sehpa_2"):
        im = rgba(S + ad + ".png"); W, Hh = im.size; yeni = Image.new("RGBA", (W, Hh + 6)); yeni.paste(im.crop((0, 0, W, 40)), (0, 0)); yeni.paste(im.crop((0, 40, W, Hh)).resize((W, Hh - 34), Image.NEAREST), (0, 40)); yaz(ad, yeni)
    import dere; dere.ciz()
    kap, sut = rgba(S + "basamak_alt_4.png"), rgba(S + "ayak_kaya.png"); W, Hh = kap.size
    tam = Image.new("RGBA", (340, 36 + sut.height)); tam.paste(sut, (0, 36)); tam.alpha_composite(kap, (29, 0)); yaz("ayak_kaya", tam)
    duz = Image.new("RGBA", kap.size); duz.paste(kap.crop((0, 0, W, 58)), (0, 0)); p = duz.load()
    for x in range(W):
        for y in range(58):
            if p[x, y][3] and y > 53 + (x // 9 * 5 % 7) // 3: p[x, y] = (0, 0, 0, 0)
        alt = max([y for y in range(58) if p[x, y][3]], default=-1)
        for k in range(3):
            if alt - k >= 40: p[x, alt - k] = (58, 38, 36, 255)
    yaz("basamak_alt_4", duz)
    # toprağa gömülü kemik ve kök: yalnız topraktan farklı pikselleri kalır, kutusu görünmez. Birinci odanın zemini koyu olduğundan oradakiler aynı oranda koyulur
    acik, koyu = rgba(S + "ground_body.png"), rgba(S + "ground_body_dark.png"); ort = lambda im: [sum(v * n for v, n in enumerate(k.histogram())) / im.width / im.height for k in im.convert("RGB").split()]; oran = [b / a_ for a_, b in zip(ort(acik), ort(koyu))]
    for ad, tur, X0, Y0 in json.load(open(A + "iz_yer.json")):
        im = rgba(S + ad + ".png"); W, Hh = acik.size; tab = Image.new("RGB", im.size)
        for y in range(0, im.height):
            for x0 in range(0, im.width, 1): tab.putpixel((x0, y), acik.getpixel(((X0 + x0) % W, (Y0 + y) % Hh))[:3])
        r = [max(q) for q in zip(*[k.get_flattened_data() for k in ImageChops.difference(im.convert("RGB"), tab).split()])]; m = Image.new("L", im.size); m.putdata([255 if v > 5 else 0 for v in r])
        kalan = sum(1 for v in r if v > 5) / len(r); im.putalpha(ImageChops.multiply(m, im.getchannel("A")))
        if ad.startswith("iz_b"): k = im.split(); im = Image.merge("RGBA", [q.point(lambda v, o_=o_: round(v * o_ ** .7)) for q, o_ in zip(k, oran)] + [k[3]])
        yaz(ad, im); print(ad, "kalan %.0f%%" % (100 * kalan))
    print("dağ yeri", yer, "duman", (yer[0], yer[1] - 40))
    return yer


# ---------------------------------------------------------------- steppe_look.tres
def gorunus(yalniz_kat=None):
    tex, blok, golge = {}, [], {}
    def T(ad): tex[ad] = f"tex_{ad}"; return f'ExtResource("tex_{ad}")'
    def sub(tur, ad, alan):
        blok.append("\n".join([f'[sub_resource type="Resource" id="{tur}_{ad}"]', f'resource_name = "{ad}"', f'script = ExtResource("{tur}")'] + [f"{k} = {v}" for k, v in alan.items()])); return f'SubResource("{tur}_{ad}")'
    def mat(ad, sh, par):
        golge[sh] = 1; blok.append("\n".join([f'[sub_resource type="ShaderMaterial" id="material_{ad}"]', f'shader = ExtResource("shader_{sh}")'] + [f"shader_parameter/{k} = {v}" for k, v in par.items()])); return f'SubResource("material_{ad}")'
    V = lambda x, y: f"Vector2({x:g}, {y:g})"
    b = rgba(A + "../dag/dag_1_aksam.png").getbbox(); dx, dy = 245.75 + (236 - (b[0] + b[2]) // 2) / PX, 94.5 + (232 - b[3]) / PX
    GX, GY = 120 + 748 / PX, -32.5 + 612 / PX     # güneşin merkezi
    R = 760.0                                      # ışın katının eni, boyu (birim); 8 piksellik boş resim gerilir
    isin = lambda ad, guc: mat(ad, "sun_rays", {"size": R, "strength": guc})
    M = dict(sway=mat("plain_sway", "plain_sway", {"height_map": T("plain_grass_height"), "span": 1920.0}), glint=mat("plain_glint", "plain_glint", {"span": 3840.0}), front=mat("front_sway", "grass_sway", {"tip": 4.2}),
             rays=isin("rays", 1.0), rays_front=isin("rays_front", .22), msmoke=mat("mountain_smoke", "smoke", {"travel": "Vector2(32, -50)", "period": 7.0, "bend": 0.0, "gain": 2.0}), smoke=mat("smoke_far", "smoke", {"travel": "Vector2(60, -92)", "period": 9.0, "bend": 10.0, "gain": 2.3}),
             ember=mat("embers", "ember", {}), blown=mat("blown", "blown_ash", {"strength": .62}), ash_far=mat("air_ash_far", "air_ash", {"kind": 0}), ash_mid=mat("air_ash_mid", "air_ash", {"kind": 1}), ash_near=mat("air_ash_near", "air_ash", {"kind": 2}))
    BOS = 480 / 8
    # ad, resim, yer (birim), izleme, dikey, sürüklenme, döner, nefes, gölgelendirici, ek
    L = [("sky", "sky", (0, -56), 0, .2, 0, 0, None, None), ("sun", "sun", (120, -32.5), .05, .2, 0, 0, None, None),
         ("sun_rays", "blank", (GX - R / 2, GY - R / 2), .05, .2, 0, 0, None, "rays", {"pixels_per_unit": f"{8 / R:.8f}"}),
         ("ash_curtain", "ash_curtain", (14, -21), .03, .03, 1.75, 1, None, None), ("clouds", "clouds", (14, -5), .03, .03, 1.25, 1, None, None), ("clouds_low", "clouds_low", (14, 77.5), .04, .2, .5, 1, None, None),
         ("mountain_smoke", "mountain_smoke", (dx, dy - 10), .05, .2, 0, 0, None, "msmoke"), ("mountain_gap", "mountain_gap", (dx, dy), .05, .2, 0, 0, None, None), ("mountain", "mountain", (dx, dy), .05, .2, 0, 0, None, None),
         ("mountain_glow", "mountain_glow", (dx, dy), .05, .2, 0, 0, (4.6, .58, 1.0), None),
         ("sun_rays_front", "blank", (GX - R / 2, GY - R / 2), .05, .2, 0, 0, None, "rays_front", {"pixels_per_unit": f"{8 / R:.8f}"}),
         ("hills", "hills", (0, 124), .1, .2, 0, 1, None, None), ("plain_far", "plain_far", (0, 141), .2, .2, 0, 1, None, "glint"),
         ("plain_mid", "plain_mid", (0, 150), .5, .2, 0, 1, None, None, {"deepens": "true"}), ("plain_grass", "plain_grass", (0, 150), .5, .2, 0, 1, None, "sway", {"deepens": "true"}),
         ("plain_light", "plain_light", (94, 151), .05, .2, 0, 0, (7.0, .68, .9), None), ("cloud_shadow", "cloud_shadow", (0, 144), .3, .2, 34.0, 1, None, None, {"pixels_per_unit": 0.5}),
         ("smoke_far", "smoke_far", (0, 40), .2, .2, 0, 1, None, "smoke"), ("embers_far", "embers_far", (0, 141), .2, .2, 0, 1, None, "ember"), ("embers_mid", "embers_mid", (0, 150), .5, .2, 0, 1, None, "ember"),
         ("blown_far", "blown_far", (0, 180), .2, .2, 26.0, 1, None, "blown"), ("blown_mid", "blown_mid", (0, 203), .5, .2, 58.0, 1, None, "blown"),
         ("air_ash_far", "blank", (0, 0), .3, .1, 0, 1, None, "ash_far", {"pixels_per_unit": f"{1 / BOS:.8f}"}),
         ("air_ash_mid", "blank", (0, 0), .9, .4, 0, 1, None, "ash_mid", {"pixels_per_unit": f"{1 / BOS:.8f}"}), ("air_ash_near", "blank", (0, 0), 1.0, .5, 0, 1, None, "ash_near", {"pixels_per_unit": f"{1 / BOS:.8f}"}),
         ("grass_front", "grass_front", (0, 247.5), 1.15, None, 0, 1, None, "front", {"order": 2})]
    kat = []; n = sum(1 for q in L if not (len(q) > 9 and "order" in q[9]))
    for i, q in enumerate(L):
        ad, rs, yer, iz, dik, sur, don, nef, sh = q[:9]; ek = q[9] if len(q) > 9 else {}; a = {"texture": T(rs), "spot": V(*yer), "follow": float(iz)}
        if dik is not None: a["sink"] = float(dik)
        if sur: a["drift"] = float(sur)
        if not don: a["repeats"] = "false"
        if nef: a |= {"breath": nef[0], "breath_low": nef[1], "breath_high": nef[2]}
        if sh: a["material"] = M[sh]
        a["order"] = i - n - 4     # -4: zeminin arkasındaki eşya, -3 zemin
        kat.append(sub("layer", ad, a | ek))
    if yalniz_kat:                                 # zemin ve nesneler eski dosyadan aynen
        import re
        e = open(A + "../../../../../../../data/scenery/steppe_look.tres", encoding="utf8").read(); bol = e.split("\n\n"); zemin = [q for q in bol if q.startswith("[sub_resource") and "layer_" not in q.split("\n")[0]]
        zemin = [q for q in zemin if not re.search(r'id="(plain|front|glint|sway)', q.split("\n")[0])]; kul = lambda ek: sorted(set(re.findall(ek, "\n".join(zemin) + e.split("[resource]")[1])))
        ot = [q for q in bol if 'id="material_' in q.split("\n")[0] and re.search(r'SubResource\("' + re.search(r'id="([^"]+)"', q).group(1) + r'"\)', "\n".join(x for x in zemin if 'id="prop_' in x))]
        zemin = ot + [q for q in zemin if 'id="material_' not in q.split("\n")[0]]; ihtiyac = set(re.findall(r'ExtResource\("([^"]+)"\)', "\n".join(zemin)))
        eski = [q.replace('id="tex_', 'id="old_') for q in e.split("\n") if q.startswith("[ext_resource") and re.search(r'id="([^"]+)"', q).group(1) in ihtiyac and "script" not in q.lower().split("path")[0]]; eski = [q for q in eski if not re.search(r'id="shader_(' + "|".join(golge) + ')"', q)]
        bas = ['[gd_resource type="Resource" script_class="RoomLook" format=3]', ""] + [f'[ext_resource type="Script" path="res://scripts/data/{f}.gd" id="{k}"]' for k, f in (("look", "room_look"), ("layer", "backdrop_layer"), ("ground", "ground_look"), ("prop", "prop_look"))]
        bas += [f'[ext_resource type="Texture2D" path="res://assets/scenery/steppe_dusk/{a}.png" id="{k}"]' for a, k in tex.items()] + [f'[ext_resource type="Shader" path="res://assets/scenery/shaders/{a}.gdshader" id="shader_{a}"]' for a in sorted(golge)] + eski
        zemin = [q.replace('ExtResource("tex_', 'ExtResource("old_') for q in zemin]; son = e.split("[resource]")[1].strip().split("\n"); son = ["[resource]", 'script = ExtResource("look")', f'layers = Array[ExtResource("layer")]([{", ".join(kat)}])'] + [q for q in son if q.startswith(("ground", "props"))]
        open(yalniz_kat, "w", encoding="utf8", newline="\n").write("\n".join(bas) + "\n\n" + "\n\n".join(blok + zemin) + "\n\n" + "\n".join(son) + "\n"); print("parça 1:", len(tex), "resim", len(L), "kat"); return sorted(tex), sorted(golge)
    dizi = lambda q: "Array[Texture2D]([" + ", ".join(T(a) for a in q) + "])"
    ground = sub("ground", "ground", dict(top=T("ground_top"), body=T("ground_body"), body_dark=T("ground_body_dark"), rise=0.0, cracked_top=T("ground_cracked"), left=T("ground_left"), right=T("ground_right"), left_dark=T("ground_left_dark"), right_dark=T("ground_right_dark"),
        side_inset=3.5, top_inset=2.0, bottom_inset=4.0, bottom=T("ground_bottom"), left_lips=dizi([f"ground_lip_left_{i}" for i in (1, 2, 3)]), right_lips=dizi([f"ground_lip_right_{i}" for i in (1, 2, 3)]), left_heaps=dizi([f"ground_heap_left_{i}" for i in (1, 2)]), right_heaps=dizi([f"ground_heap_right_{i}" for i in (1, 2)]),
        back=T("back_wall"), back_lip=T("back_lip"), overhang=3.0, heap_spot=V(-2, -7.25), bottom_rise=10.0, back_lip_rise=3.5,
        rock_steps=dizi(["basamak_alt_2", "basamak_alt_3", "basamak_alt_4"]), rock_step_spot=V(-2, 3), plank_steps=dizi(["sahanlik_2", "sahanlik_3", "sahanlik_4"]), plank_step_spot=V(-AYAK["sahanlik_3"][0] / PX, -AYAK["sahanlik_3"][1] / PX),
        depth_color="Color(0.118, 0.082, 0.149, 0.74)", depth=V(6.5, 75)))
    M["grass"] = mat("grass_sway", "grass_sway", {}); M["hang"] = mat("hang_sway", "hang_sway", {}); M["hearth"] = mat("hearth", "ember", {"rest": .70, "swing": .30, "pace": 2.4}); M["spark"] = mat("spark", "sparks", {})
    M["tent_smoke"] = mat("tent_smoke", "smoke", {"travel": "Vector2(52, -80)", "period": 8.0, "bend": 8.0, "gain": 3.0})
    def P(ad, tur="", rs=None, ayak=None, ek_=None):
        ay = ayak or AYAK[ad]; a = {"kind": f'"{tur or ad}"', "texture": T(rs or ad), "foot": V(*ay)}; return sub("prop", ad, a | (ek_ or {}))
    ark = {"behind": "true"}; H = lambda ad: rgba(S + ad + ".png").height
    bez = P("bayrak_bez", " ", ayak=(-20, 277), ek_={"frames": 12, "frame_time": .1}) if os.path.exists(S + "bayrak_bez.png") else sub("prop", "bayrak_bez", {"kind": '""', "texture": T("bayrak_bez"), "foot": V(-20, 277), "frames": 12, "frame_time": .1})
    ses = lambda a, b_: {"sound": f'&"{a}"', "piece_sound": f'&"{b_}"'}
    kiv = P("koz_kivilcim", " ", rs="blank", ayak=(4, 8), ek_={"pixels_per_unit": f"{8 / 48:.8f}", "material": M["spark"]}); isik = P("koz_isik", " ", ek_={"material": M["hearth"], "extra": kiv})
    N = [P("bayrak_direk", "flag", ek_={"extra": bez, **ses("kir_direk", "parca_tahta")}), P("kagni_tekeri", "wheel", ek_=ses("kir_teker", "parca_tahta"))]
    N += [P(f"balbal_{i}", "balbal") for i in (1, 2, 3, 4)] + [P(f"ot_{i}", "grass", ek_={"material": M["grass"]}) for i in (2, 3, 5, 6, 7)]
    N += [P(f"kul_yigini_{i}", "ash_heap") for i in (1, 2)] + [P(f"catlak_tas_{i}", "stone", ek_=ses(s, "parca_tas")) for i, s in ((1, "kir_iri_tas"), (2, "kir_yassi_tas"), (3, "kir_dik_tas"))]
    duman = P("cadir_dumani", " ", ayak=(20, 344), ek_={"material": M["tent_smoke"]})
    N += [P("yikik_cadir", ek_=ark | {"extra": duman}), P("kasa", ek_=ark), P("kazan", ek_=ark), P("agil", ek_=ark), P("odun", ek_=ark), P("cadir_iskelet", ek_=ark), P("siper", ayak=(65, 98), ek_=ses("kir_teker", "parca_tahta")), P("koz", ek_={"extra": isik})]
    N += [P(ad, ayak=ay, ek_=ark) for ad, ay in (("ayak_kaya", (165, 0)), ("ayak_sehpa_3", (110, 0)), ("ayak_kule", (190, 0)), ("kule_ayak", (200, 0)), ("kutuk_ayak", (280, 0)), ("ayak_payanda", (0, 0)), ("ayak_kol", (0, 0)), ("ayak_kiris", (0, 0)), ("ayak_sehpa_1", (150, 6)), ("ayak_sehpa_2", (150, 6))) if os.path.exists(S + ad + ".png")]
    N += [P(ad, ayak=ay, ek_={"buried": "true"}) for ad, ay in (("iz_a1", (0, 2)), ("iz_a2", (2, 2)), ("iz_a3", (0, 2)), ("iz_b1", (2, 2)), ("iz_b2", (2, 2)))]
    N += [P(ad, ayak=(x, 0), ek_={"buried": "true", "is_log": "true"}) for ad, x in (("kule_duvar", 46), ("kutuk_duvar", 78))]        # duvarı kaplayan kütük; is_log kalmalı: kod orada tahtaya değildiğini bundan bilir (Timber)
    T("blown_floor")
    bas = ['[gd_resource type="Resource" script_class="RoomLook" format=3]', ""] + [f'[ext_resource type="Script" path="res://scripts/data/{f}.gd" id="{k}"]' for k, f in (("look", "room_look"), ("layer", "backdrop_layer"), ("ground", "ground_look"), ("prop", "prop_look"), ("leap", "leap_look"))] + [f'[ext_resource type="Resource" path="res://data/scenery/{k}.tres" id="{k}"]' for k in SICRAMA]
    bas += [f'[ext_resource type="Texture2D" path="res://assets/scenery/steppe_dusk/{a}.png" id="{k}"]' for a, k in tex.items()] + [f'[ext_resource type="Shader" path="res://assets/scenery/shaders/{a}.gdshader" id="shader_{a}"]' for a in sorted(golge)]
    son = ["[resource]", 'script = ExtResource("look")', f'layers = Array[ExtResource("layer")]([{", ".join(kat)}])', f"ground = {ground}", f'props = Array[ExtResource("prop")]([{", ".join(N)}])', f'leaps = Array[ExtResource("leap")]([{", ".join(f'ExtResource("{k}")' for k in SICRAMA)}])', f'floor_ash = {T("blown_floor")}', "foot_shadow = Color(0.227, 0.102, 0.133, 0.5)", "sun_x = 307.0", "sun_follow = 0.05", "rim = Color(1, 0.835, 0.518, 1)"]
    open(OYUN + "data/scenery/steppe_dusk_look.tres", "w", encoding="utf8", newline="\n").write("\n".join(bas) + "\n\n" + "\n\n".join(blok) + "\n\n" + "\n".join(son) + "\n"); print(len(tex), "resim", len(L), "kat", len(N), "nesne")


if __name__ == "__main__":
    for k in sys.argv[1:]: {"resim": resimler, "gorunus": gorunus}[k]()
