"""Üç odanın görünüş eşyasını (LDtk "Scenery") yazar. Çarpışma, düşman, kırılan ve sıçrama yerleri değişmez.
Her çalıştırmada asıl projedeki haritadan başlar: python -B oda_esya.py"""
import copy, json, os, uuid
A = os.path.dirname(os.path.abspath(__file__)) + "/"; OYUN = os.environ.get("KUT_OYUN", "C:/Users/User/AppData/Local/Temp/kut_ses/gorunus_1") + "/"
ASIL = A + "../../../../../../../levels/kul_bozkiri.ldtk"
KALKAN = {"Steppe1_Fight": [("balbal", 376, 208)], "Steppe2_TwoPaths": [], "Steppe3_Climb": [("balbal", 344, 384), ("balbal", 728, 320)]}
# (tür, x, y): y zeminin üstü; +1 olanlar bir birim gömülü durur. Sıra, arkadan öne
EKLE = {
    "Steppe1_Fight": [("agil", 22, 209), ("yikik_cadir", 500, 241), ("kasa", 350, 209), ("kazan", 392, 241), ("koz", 414, 240), ("iz_b1", 373, 242), ("iz_b2", 528, 250)],
    "Steppe2_TwoPaths": [("ayak_sehpa_1", 320, 184), ("ayak_sehpa_2", 480, 168), ("agil", 40, 177), ("kasa", 262, 241), ("cadir_iskelet", 690, 177), ("koz", 744, 176)],
    "Steppe3_Climb": [("yikik_cadir", 486, 385), ("ayak_payanda", 384, 207), ("ayak_kaya", 464, 259), ("ayak_kule", 624, 272), ("kutuk_ayak", 768, 334), ("kutuk_duvar", 768, 153), ("kule_ayak", 392, 204), ("kule_duvar", 392, 47), ("ayak_kol", 424, 167), ("ayak_kiris", 578, 158), ("ayak_sehpa_3", 544, 279), ("agil", 312, 385), ("kasa", 664, 385), ("kazan", 535, 385),
                      ("odun", 724, 321), ("koz", 556, 384), ("iz_a1", 475, 402), ("iz_a2", 333, 394), ("iz_a3", 595, 394)]}
# bayrak, kırık duvarın arkasında kalıyordu: direk duvarın öte yanına
KIR = {"Steppe1_Fight": [("bayrak_direk", (647, 208), "bayrak_direk", 680, 208)], "Steppe2_TwoPaths": [("bayrak_direk", (592, 176), "bayrak_direk", 642, 176)],
       "Steppe3_Climb": [("bayrak_direk", (592, 144), "bayrak_direk", 642, 144), ("kagni_tekeri", (532, 384), "kagni_tekeri", 580, 384), ("catlak_tas_3", (484, 256), "siper", 484, 256)]}   # teker kasanın yanına; Okçu'nun yanındaki taş yerine siper
d = json.load(open(ASIL, encoding="utf-8"))
for l in d["levels"]:
    e = next(x for x in l["layerInstances"] if x["__identifier"] == "Entities")["entityInstances"]; ad = l["identifier"]
    for k, eski, ad_, x, y in KIR.get(ad, []):       # kırılan eşyanın yeri: onaylı kareye göre
        q = next((q for q in e if q["__identifier"] == "Breakable" and tuple(q["px"]) in (eski, (x, y))), None) or next(q for q in e if q["__identifier"] == "Breakable" and q["px"][1] == y and q["fieldInstances"][0]["__value"] == k); q.update(px=[x, y], __grid=[x // 16, y // 16], __worldX=l["worldX"] + x, __worldY=l["worldY"] + y); f = next(f for f in q["fieldInstances"] if f["__identifier"] == "Picture"); assert f["__value"] in (k, ad_); f["__value"] = ad_; f["realEditorValues"] = [{"id": "V_String", "params": [ad_]}]
    ornek = next(x for x in e if x["__identifier"] == "Scenery"); tur = lambda q: q["fieldInstances"][0]["__value"]
    # süsler asıl haritaya daha önce işlenmişse önce onlar kalkar; ayak_ ve kule_ türlerinin hepsi bu betiğindir
    bizim = {k for t in EKLE.values() for k, _, _ in t}
    e[:] = [q for q in e if not (q["__identifier"] == "Scenery" and (tur(q) in bizim or tur(q).startswith(("ayak_", "kule_", "kutuk_")) or tur(q) == "tug" or (tur(q), *q["px"]) in KALKAN[ad]))]
    yeni = []
    for k, x, y in EKLE[ad]:
        q = copy.deepcopy(ornek); q.update(px=[x, y], __grid=[x // 16, y // 16], __worldX=l["worldX"] + x, __worldY=l["worldY"] + y, iid=str(uuid.uuid5(uuid.NAMESPACE_URL, f"kut/{ad}/{k}/{x}/{y}")))
        q["fieldInstances"][0]["__value"] = k; q["fieldInstances"][0]["realEditorValues"] = [{"id": "V_String", "params": [k]}]; yeni.append(q)
    i = next(n for n, q in enumerate(e) if q["__identifier"] == "Scenery"); e[i:i] = yeni; print(ad, "+", len(yeni), "-", len(KALKAN[ad]))
open(OYUN + "levels/kul_bozkiri.ldtk", "w", encoding="utf-8", newline="").write(json.dumps(d, ensure_ascii=False, indent="\t", separators=(",", ": ")))
