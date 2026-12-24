# UI/UX'in dağını katmana alır: python dag_al.py <1|2|3>. Tuval 753x420, taban alt kenar, orta 376. Başka dağ seçilirse yalnız sayı değişir.
import json, os, sys
from PIL import Image
D = "C:/Users/User/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0/gorunus/dag/dag_%s_yirtik" % sys.argv[1]; K = "../katman/dag"; v = {}
for e in ("", "_isik", "_duman"):
    v[e] = os.path.exists(D + e + ".png")
    if v[e]: im = Image.open(D + e + ".png").convert("RGBA"); im.save(K + e + ".png"); b = im.size
json.dump({"no": sys.argv[1], "taban": [b[0] // 2, b[1]], "kay": -8, "isik": v["_isik"], "duman": v["_duman"]}, open(K + ".json", "w")); print(sys.argv[1], b, v)
