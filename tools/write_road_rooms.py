# -*- coding: utf-8 -*-
"""Kül Bozkırı'nın yol odalarını (zincirin ek odaları) kutularla yazar: levels/kul_bozkiri_yol.ldtk.

Çalıştır (proje kökünden):  python tools/write_road_rooms.py
Dosyayı her seferinde baştan yazar; aynı girdi aynı dosyayı verir. Tanımlar (katmanlar, varlıklar)
levels/kul_bozkiri.ldtk'den alınır: dosya LDtk'de de açılır. Ana oda dosyasına dokunmaz.

Odanın zemini harflerle çizilir (levels/yol_odalari/<oda adı>.txt ya da ROOMS'taki "map"); her harf 16 birimlik bir hücredir:
  .  boş            #  zemin (1)        %  çatlak zemin (2)
  |  arka duvar (3) =  alttan geçilen basamak (4)
Varlıklar ROOMS'ta, AYAĞIN bastığı noktayla yazılır (x, y; y aşağı artar):
  start       oyuncunun girişi
  exit        çıkış (16×64)
  leaps       sıçrama nesneleri; düğüm adları sırayla T1, T2... (Name alanı)
  breakables  kırılan eşya: (resim adı, x, y); resim RoomLook'taki eşyanın adıdır
  walls       çatlak duvar: (ad, x, y, en, boy). Dik perde 16×64, yatay kapak 64×16, yırtık keçe 16×48.
              Adı BOAR_WALLS'ta olan duvarı domuz da kırar (BoarBreaks alanı). Ad, odadaki düğümün adı olur (Name alanı):
              boss alanının perdeleri P1 ve P2 diye bulunur
  scenery     yalnız görünüş: (resim adı, x, y)
  caches      demir yığını: (x, y) ya da (x, y, demir). Demir yazılmazsa FiresideRules.cache_iron (IronCache.amount)
  embers      köz: (x, y) ya da (x, y, True). Can veren köz (scenes/ember.tscn); koşuda kaçının yanık geleceğini köz kendi sayar
              (EmberRules.max_per_run). True: hep yanık gelir, sayıma girmez (AlwaysLit alanı → Ember.always_lit): mezar ve boss alanı
Düşmanlar burada değildir: odanın dövüşü RunRoom.fight'tadır (data/run/).
Ölçülerin kaynağı: Oynanış'ın oda planı (25 Aralık, yerlesim.json); plandan sapılan yer satırın yanında yazar.
"""
import copy
import json
import os
import uuid

GRID = 16
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, "levels", "kul_bozkiri.ldtk")
TARGET = os.path.join(ROOT, "levels", "kul_bozkiri_yol.ldtk")
MAPS = os.path.join(ROOT, "levels", "yol_odalari")
FIRST_UID = 1000                      # ana dosyanın sayılarıyla çakışmasın
BOAR_FIELD_UID = 2000
CACHE_UID = 2001                      # demir yığınının tanımı ve Amount alanı
CACHE_FIELD_UID = 2002
WALL_NAME_UID = 2003                  # Name alanları: yükleyici alanı aynı adlı özelliğe yazar, düğümün adı olur
LEAP_NAME_UID = 2004
EMBER_UID = 2005                      # közün tanımı ve AlwaysLit alanı
EMBER_LIT_UID = 2006
GAP = 64                              # LDtk'de odalar yan yana dursun
BOAR_WALLS = ("B1",)                  # domuzun da kırdığı barikat

CELLS = {".": 0, "#": 1, "%": 2, "|": 3, "=": 4}

FLAT = ["." * 30] * 15 + ["#" * 30] * 2

ROOMS = [
    {"name": "Steppe_Hearth", "map": FLAT, "start": (40, 240), "exit": (472, 240)},      # ara ocak: ateşin başını RoadFireside koyar
    {   # Boss alanı. Zincirlerin dibi: Aldaçı'nın yeri (x 600), daha yok. Giriş üst sahanlıkta; iki perde (P1 solda, P2 sağda) arenayı kapatır,
        # T1 tek sıçrama nesnesi (x 400); x 560'taki T2 kalktı (Oynanış bire indirdi: Aldaçı denemesinde yanındaki dash sıçrayışa dönüyor,
        # savuruştan korumuyordu). y 224'teki iki basamak tahtalar. Zincir kapı (ZK, x 936, kırılmaz) boss'la gelir: şimdi yok, yoksa koşu bitmez
        "name": "Steppe_Boss", "start": (40, 128), "exit": (952, 288),
        "leaps": [(400, 288)],
        "breakables": [("kagni_tekeri", 240, 288), ("siper", 720, 288)],
        "walls": [("P1", 184, 288, 16, 80), ("P2", 776, 288, 16, 80)],
        "embers": [(80, 288, True)],
    },
    {   # Oba 1. Ağıl: domuzu barikata çarptırmayı öğretir
        "name": "Camp1_Pen", "start": (40, 240), "exit": (1272, 240),
        "leaps": [(1008, 240)],
        "breakables": [("agil", 110, 240), ("kagni_tekeri", 336, 240), ("agil", 560, 240), ("kasa", 760, 240), ("siper", 1200, 240)],
        "walls": [("B1", 888, 240, 16, 64)],
    },
    {   # Oba 2. Çadır araları: damdan aşağı çakmayı öğretir
        "name": "Camp2_Alleys", "start": (40, 240), "exit": (1432, 240),
        "leaps": [(560, 176), (1184, 240)],
        "breakables": [("kasa", 160, 240), ("kagni_tekeri", 444, 240), ("kasa", 612, 240), ("siper", 736, 176), ("bayrak_direk", 1040, 176), ("agil", 1300, 240)],
        "walls": [("C1", 712, 240, 16, 48)],
        "embers": [(752, 240)],
    },
    {   # Kurgan 1. İki tümsek: Okçu'ya yetişmeyi öğretir
        "name": "Barrow1_Twins", "start": (40, 304), "exit": (1272, 208),
        "leaps": [(384, 208), (928, 304)],
        "breakables": [("catlak_tas_2", 90, 304), ("catlak_tas_1", 300, 208), ("siper", 566, 208), ("catlak_tas_3", 488, 304), ("kagni_tekeri", 860, 304), ("siper", 1180, 208)],
    },
    {   # Kurgan 2. Mezar tavanı: tavanı çakışla delmeyi öğretir
        "name": "Barrow2_Roof", "start": (40, 176), "exit": (1112, 208),
        "leaps": [(608, 336)],
        "breakables": [("catlak_tas_2", 100, 176), ("bayrak_direk", 464, 176), ("catlak_tas_2", 400, 336), ("catlak_tas_2", 536, 336), ("siper", 660, 336), ("catlak_tas_1", 800, 336)],
        "walls": [("K1", 512, 192, 64, 16), ("P1", 712, 336, 16, 64)],
        "embers": [(360, 336)],
    },
    {   # Oba 3. Gözcü kulesi: ok altında tırman, tepeden damdan dama çakılarak in
        "name": "Camp3_Tower", "start": (40, 512), "exit": (952, 400),
        "leaps": [(480, 256), (704, 272)],
        "breakables": [("kagni_tekeri", 150, 512), ("siper", 428, 256), ("siper", 668, 272), ("siper", 884, 288), ("kagni_tekeri", 600, 400)],
    },
    {   # Oba 4. Meydan (sınav): kalabalıkta domuzu barikata çektir
        "name": "Camp4_Square", "start": (40, 240), "exit": (1272, 240),
        "leaps": [(736, 176), (520, 240)],
        "breakables": [("kasa", 150, 240), ("kagni_tekeri", 436, 240), ("kasa", 600, 208), ("siper", 924, 176), ("agil", 840, 240), ("siper", 1040, 240)],
        "walls": [("B1", 1088, 240, 16, 64)],
    },
    {   # Kurgan 3. Üç katlı yamaç: her katta bir hat (domuzun, okun, baltanın)
        "name": "Barrow3_Slope", "start": (40, 448), "exit": (952, 192),
        "leaps": [(400, 320), (480, 192)],
        "breakables": [("catlak_tas_1", 330, 448), ("catlak_tas_3", 800, 448), ("kagni_tekeri", 560, 320), ("siper", 262, 320), ("catlak_tas_2", 330, 192), ("catlak_tas_1", 620, 192)],
    },
    {   # Kurgan 4. Büyük kurgan (sınav): tepeyi al, kapağı del, mezara in. Mezar isteğe bağlı: içinde demir, köz ve (gelince) Baş Körmös
        "name": "Barrow4_Great", "start": (40, 368), "exit": (1272, 368),
        "leaps": [(1090, 368), (848, 176)],
        "breakables": [("catlak_tas_2", 120, 368), ("catlak_tas_1", 412, 240), ("siper", 524, 176), ("bayrak_direk", 688, 176), ("catlak_tas_2", 740, 368), ("catlak_tas_3", 900, 176)],
        "walls": [("K1", 736, 192, 64, 16), ("P1", 952, 368, 16, 64)],
        "embers": [(560, 368, True)],
        "caches": [(608, 368)],
    },
]


def iid(*parts):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, "kut/" + "/".join(str(p) for p in parts)))


def rows_of(room):
    if "map" in room:
        return room["map"]
    with open(os.path.join(MAPS, room["name"] + ".txt"), encoding="utf-8") as file:
        return [line.rstrip("\r\n") for line in file if line.strip()]


def entity(defs, room, kind, x, y, order, values=None, size=None):
    one = defs[kind]
    width, height = size if size else (one["width"], one["height"])
    values = values or {}
    fields = []
    for field in one["fieldDefs"]:
        value = values.get(field["identifier"])
        kind_of = "V_Bool" if isinstance(value, bool) else "V_Int" if isinstance(value, int) else "V_String"
        shown = [] if value is None else [{"id": kind_of, "params": [value]}]
        fields.append({"__identifier": field["identifier"], "__type": field["__type"], "__value": value, "__tile": None,
                       "defUid": field["uid"], "realEditorValues": shown})
    return {"__identifier": kind, "__grid": [x // GRID, (y - 1) // GRID], "__pivot": [one["pivotX"], one["pivotY"]], "__tags": [], "__tile": None,
            "__smartColor": one["color"], "iid": iid(room["name"], kind, order), "width": width, "height": height, "defUid": one["uid"],
            "px": [x, y], "fieldInstances": fields, "__worldX": room["x"] + x, "__worldY": y}


def things_of(defs, room):
    things = []

    def add(kind, x, y, values=None, size=None):
        things.append(entity(defs, room, kind, x, y, len(things), values, size))

    add("PlayerStart", *room["start"])
    add("Exit", *room["exit"])
    for order, (x, y) in enumerate(room.get("leaps", [])):
        add("LeapStone", x, y, {"Name": "T%d" % (order + 1)})
    for picture, x, y in room.get("breakables", []):
        add("Breakable", x, y, {"Picture": picture})
    for name, x, y, wide, high in room.get("walls", []):
        add("CrackedWall", x, y, {"BoarBreaks": name in BOAR_WALLS, "Name": name}, (wide, high))
    for picture, x, y in room.get("scenery", []):
        add("Scenery", x, y, {"Picture": picture})
    for x, y, *amount in room.get("caches", []):
        add("IronCache", x, y, {"Amount": amount[0]} if amount else None)
    for x, y, *lit in room.get("embers", []):
        add("Ember", x, y, {"AlwaysLit": bool(lit and lit[0])})
    return things


def level(source, defs, room, uid):
    rows = rows_of(room)
    wide, high = len(rows[0]), len(rows)
    assert all(len(row) == wide for row in rows), room["name"] + ": satırlar aynı boyda değil"
    cells = []
    for row in rows:
        for letter in row:
            assert letter in CELLS, "%s: tanınmayan harf '%s'" % (room["name"], letter)
            cells.append(CELLS[letter])
    things = things_of(defs, room)
    for thing in things:
        assert 0 <= thing["px"][0] <= wide * GRID and 0 <= thing["px"][1] <= high * GRID, "%s: %s odanın dışında %s" % (room["name"], thing["__identifier"], thing["px"])
    layers = []
    for layer in source["defs"]["layers"]:
        is_grid = layer["__type"] == "IntGrid"
        layers.append({"__identifier": layer["identifier"], "__type": layer["__type"], "__cWid": wide, "__cHei": high, "__gridSize": GRID,
                       "__opacity": 1, "__pxTotalOffsetX": 0, "__pxTotalOffsetY": 0, "__tilesetDefUid": None, "__tilesetRelPath": None,
                       "iid": iid(room["name"], layer["identifier"]), "levelId": uid, "layerDefUid": layer["uid"], "pxOffsetX": 0, "pxOffsetY": 0,
                       "visible": True, "optionalRules": [], "intGridCsv": cells if is_grid else [], "autoLayerTiles": [], "seed": 1234567,
                       "overrideTilesetUid": None, "gridTiles": [], "entityInstances": [] if is_grid else things})
    return {"identifier": room["name"], "iid": iid(room["name"]), "uid": uid, "worldX": room["x"], "worldY": 0, "worldDepth": 0,
            "pxWid": wide * GRID, "pxHei": high * GRID, "__bgColor": source["defaultLevelBgColor"], "bgColor": None, "useAutoIdentifier": False,
            "bgRelPath": None, "bgPos": None, "bgPivotX": 0.5, "bgPivotY": 0.5, "__smartColor": "#ADB0B6", "__bgPos": None,
            "externalRelPath": None, "fieldInstances": [], "layerInstances": layers, "__neighbours": []}


def with_wall_fields(source):
    """Çatlak duvarın tanımı: boyu değişir, domuzun kırıp kırmadığı alanla yazılır (ana dosyadaki tanıma dokunulmaz)"""
    entities = copy.deepcopy(source["defs"]["entities"])
    pattern = next(field for one in entities for field in one["fieldDefs"] if field["__type"] == "String")
    for one in entities:
        if one["identifier"] == "CrackedWall":
            one["resizableX"] = one["resizableY"] = True
            field = copy.deepcopy(pattern)
            field.update({"identifier": "BoarBreaks", "doc": "Domuz da kırar: barikat (CrackedWall.boar_breaks)", "__type": "Bool", "uid": BOAR_FIELD_UID,
                          "type": "F_Bool", "defaultOverride": {"id": "V_Bool", "params": [False]}})
            one["fieldDefs"].append(field)
        if one["identifier"] in ("CrackedWall", "LeapStone"):
            name = copy.deepcopy(pattern)
            name.update({"identifier": "Name", "doc": "Odadaki düğümün adı (P1, K1, T1...): başka kod onu bununla bulur", "__type": "String",
                         "uid": WALL_NAME_UID if one["identifier"] == "CrackedWall" else LEAP_NAME_UID, "type": "F_String", "defaultOverride": None})
            one["fieldDefs"].append(name)
    return entities


def with_road_things(entities):
    """Yol odalarına özgü varlık tanımları: demir yığını (IronCache) ve köz (Ember). with_wall_fields'ten ayrı durur:
    tools/write_chief_room.py o işlevi alıp bu iki tanımı kendi ekliyor, iki kez yazılmasın"""
    pattern = next(field for one in entities for field in one["fieldDefs"] if field["__type"] == "String")
    cache = copy.deepcopy(next(one for one in entities if one["identifier"] == "LeapStone"))
    amount = copy.deepcopy(pattern)
    amount.update({"identifier": "Amount", "doc": "Verdiği demir; boşsa FiresideRules.cache_iron (IronCache.amount)", "__type": "Int", "uid": CACHE_FIELD_UID,
                   "type": "F_Int", "defaultOverride": None})
    cache.update({"identifier": "IronCache", "uid": CACHE_UID, "width": 18, "height": 20, "color": "#A8ABB8", "fieldDefs": [amount],
                  "doc": "Demir yığını: kılıçla kırılır, demiri saçılır (scenes/iron_cache.tscn)"})
    entities.append(cache)
    ember = copy.deepcopy(next(one for one in entities if one["identifier"] == "LeapStone"))
    lit = copy.deepcopy(pattern)
    lit.update({"identifier": "AlwaysLit", "doc": "Koşu sayımına girmez, hep yanık gelir: mezar ve boss alanı (Ember.always_lit)", "__type": "Bool",
                "uid": EMBER_LIT_UID, "type": "F_Bool", "defaultOverride": {"id": "V_Bool", "params": [False]}})
    ember.update({"identifier": "Ember", "uid": EMBER_UID, "width": 16, "height": 16, "color": "#F2A23A", "fieldDefs": [lit],
                  "doc": "Köz: canı eksik oyuncuya can verir, söner (scenes/ember.tscn)"})
    entities.append(ember)
    return entities


def main():
    with open(SOURCE, encoding="utf-8") as file:
        source = json.load(file)
    project = {key: value for key, value in source.items() if key != "levels"}
    project["defs"] = dict(source["defs"], entities=with_road_things(with_wall_fields(source)))
    defs = {one["identifier"]: one for one in project["defs"]["entities"]}
    project["iid"] = iid("kul_bozkiri_yol")
    project["dummyWorldIid"] = iid("kul_bozkiri_yol", "world")
    levels, x = [], 0
    for order, room in enumerate(ROOMS):
        room["x"] = x
        levels.append(level(source, defs, room, FIRST_UID + order))
        x += levels[-1]["pxWid"] + GAP
    project["levels"] = levels
    project["nextUid"] = EMBER_LIT_UID + 1
    with open(TARGET, "w", encoding="utf-8", newline="\n") as file:
        json.dump(project, file, ensure_ascii=False, indent="\t")
        file.write("\n")
    print("%s: %d oda (%s)" % (os.path.relpath(TARGET, ROOT), len(levels), ", ".join(room["name"] for room in ROOMS)))


if __name__ == "__main__":
    main()
