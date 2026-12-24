# Bugünkü takımla yeni takım, aynı formülle (dE2000, resim ortalamaları): python karsilastir.py <1|3>
import os, sys
os.environ["KUT_NO"] = sys.argv[1]
from PIL import Image
import kur, sahne as sh, cirak as ck
from renk import lab, ort, de00, pikseller
E = sh.P + "assets/scenery/steppe/"
def o(yol, kes=None):
    i = Image.open(yol).convert("RGBA"); i = i.crop(kes) if kes else i; i = i.resize((max(1, i.width // 4), max(1, i.height // 4)), Image.BOX); return ort(pikseller(i))
def ova(k):
    i = Image.open(k + "plain_mid.png").convert("RGBA"); i.alpha_composite(Image.open(k + "plain_grass.png").convert("RGBA")); i = i.crop((0, 60, 3840, 340)).resize((480, 35), Image.BOX); return ort(pikseller(i))
F = lambda q: ort(pikseller(q))
eski = dict(K=F(sh.kormos("idle", 0)[0]), O=F(sh.kare("assets/character/kormos_archer/idle.png", 4, 2, 0, (-266, -344), False)[0]), D=F(sh.kare("assets/character/domuz/body.png", 8, 9, 36, (-230, -343), False)[0]), C=F(ck.cirak("attack_1", 3)[0]), ova=ova(E), duvar=o(E + "ground_body.png"), heykel=o(E + "balbal_1.png"), sicrama=o(E + "balbal_1.png"), sus=o(E + "balbal_2.png"), catlak=o(E + "catlak_tas_1.png"))
yeni = dict(K=F(kur.dusman("idle")[0]), O=F(kur.dusman("okcu")[0]), D=F(kur.domuz(36)[0]), C=F(ck.cirak("attack_1", 3, False, None, kur.cirak_kat)[0]), ova=ova(sh.S), duvar=o(sh.S + "ground_body.png"), heykel=o(sh.S + "balbal_1.png"), sicrama=o(sh.S + "sicrama_tasi.png", (35, 148, 125, 193)), sus=o(sh.S + "balbal_2.png"), catlak=o(sh.S + "catlak_tas_1.png"))
for ad, a, b in (("Körmös–süs heykel", "K", "heykel"), ("Körmös–duvar", "K", "duvar"), ("Körmös–ova", "K", "ova"), ("Okçu–duvar", "O", "duvar"), ("domuz–ova", "D", "ova"), ("çırak–Körmös", "C", "K"), ("çırak–ova", "C", "ova"), ("çırak–duvar", "C", "duvar"), ("sıçrama taşı–süs", "sicrama", "sus"), ("kırılan taş–süs", "catlak", "sus"), ("duvar–ova", "duvar", "ova")):
    print(f"{ad}: bugün {de00(eski[a], eski[b]):.0f} → yeni {de00(yeni[a], yeni[b]):.0f}")
print("L bugün", {k: round(v[0]) for k, v in eski.items()}); print("L yeni ", {k: round(v[0]) for k, v in yeni.items()})
import colorsys
for ad, k in (("bugün", E), ("yeni", sh.S)):
    i = Image.open(k + "plain_mid.png").convert("RGBA"); i.alpha_composite(Image.open(k + "plain_grass.png").convert("RGBA")); p = pikseller(i.crop((0, 60, 3840, 340)).resize((960, 70), Image.BOX)); print("ova doygunluğu", ad, round(100 * sum(colorsys.rgb_to_hsv(*(v / 255 for v in q))[1] for q in p) / len(p)))
