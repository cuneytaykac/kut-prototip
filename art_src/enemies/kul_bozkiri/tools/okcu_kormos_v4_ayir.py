"""Okçu Körmös v4 (Seedream, kaslı beden): yeşil zemini ayırır, 294 px ve 147 px boya indirir. Çizim yok, boyama yok. Yalnız Pillow."""
from PIL import Image
from kormos_parca import kes_yesil, indir, KL
O = KL + '../okcu_kormos/'
P = kes_yesil('../okcu_kormos/okcu_v4_ham.png', 400)           # kiriş ve oklar ayrı parça çıkabilir: hepsi alınır
print('parça:', [sum(1 for v in p.getchannel('A').tobytes() if v) for p in P])
o = P[0]
for p in P[1:]: o.alpha_composite(p)
b = o.getbbox(); o = o.crop(b); print('kutu', b, o.size)
o.save(O + 'okcu_v4_kesik.png')
k294 = indir(o, 294 / o.height); k294.save(O + 'okcu_v4_294.png'); print('294:', k294.size)
k147 = indir(o, 147 / o.height); k147.save(O + 'okcu_v4_147.png'); print('147:', k147.size)
