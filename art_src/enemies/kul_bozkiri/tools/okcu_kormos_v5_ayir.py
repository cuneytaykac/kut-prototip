"""Okçu Körmös v5 (Seedream, yalnız baş referansı): yeşil zemini ayırır, 339 px ve 170 px (börk ucundan ayağa) boya indirir. Çizim yok, boyama yok. Yalnız Pillow."""
from PIL import Image
from kormos_parca import kes_yesil, indir, KL
O = KL + '../okcu_kormos/'
P = kes_yesil('../okcu_kormos/okcu_v5_ham.png', 400)           # kiriş ve oklar ayrı parça çıkabilir: hepsi alınır
print('parça:', [sum(1 for v in p.getchannel('A').tobytes() if v) for p in P])
o = P[0]
for p in P[1:]: o.alpha_composite(p)
b = o.getbbox(); o = o.crop(b); print('kutu', b, o.size)
o.save(O + 'okcu_v5_kesik.png')
k339 = indir(o, 339 / o.height); k339.save(O + 'okcu_v5_339.png'); print('339:', k339.size)
k170 = indir(o, 170 / o.height); k170.save(O + 'okcu_v5_170.png'); print('170:', k170.size)
