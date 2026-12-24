"""Duvara asılı duruş resmini oyun boyuna indirir, oyunun paletine oturtur ve bugünkü wall_hold ile yan yana koyar.

Figüre dokunulmaz; yalnız yeşil zemin ile mavi blok silinir. Kaya, oyunun kendi kayasıdır (demirci_wall_hold_onizleme.Sahne). Oyundan çekim DEĞİLDİR; katman ve paket yok.
Çalıştır (anim klasöründe):  python tools/demirci_tutunma3_resim.py v1 <çıktı.png>
"""
import sys
from PIL import Image, ImageDraw
from demirci_yesil_kare import A, parcalar, indir, paletler
import demirci_wall_hold_onizleme as O
# S: resimde bir oyun pikseli kaç piksel (baş boyu beklemeninkiyle eşitlenerek); yuz: duvarın x'i; el: tutunan elin ortasının y'si; kor: Kor'un yeri; el_birim: elin köke göre yüksekliği
RESIM = {"v1": dict(dosya="demirci_tutunma3_asili_v1.png", S=6.55, yuz=1110, el=300, kor=(610, 990), el_birim=44)}


def kare(ad):
    """Döner: oyun boyunda kare (8 px = 1 birim) ve kökün karedeki yeri."""
    r = RESIM[ad]; S = r["S"]; im = Image.open(f"{A}/{r['dosya']}").convert("RGB"); w, h = im.size; b = im.tobytes()
    m = Image.frombytes("L", (w, h), bytes(255 if max(b[i + 1], b[i + 2]) - b[i] > 35 else 0 for i in range(0, len(b), 3))); t = bytearray(b"\xff" * (w * h))
    for n in parcalar(m)[0]: t[n] = 0
    m = Image.frombytes("L", (w, h), bytes(t)); k = Image.eval(m, lambda v: 255 - v).getbbox(); x0, y0 = k[0] - 4 * S, k[1] - 4 * S; W, H = round((k[2] - k[0]) / S) + 8, round((k[3] - k[1]) / S) + 8; g, kr = paletler()
    return indir(im, m, S, x0, y0, W, H, ((r["kor"][0] - x0) / S, (r["kor"][1] - y0) / S), g, kr), ((r["yuz"] - x0) / S - 56, (r["el"] - y0) / S + r["el_birim"] * 8)


def zemin(s, buyuk, siyah):
    if not siyah: return s.zemin.resize((s.zemin.width * buyuk, s.zemin.height * buyuk), 0)
    z = Image.new("RGBA", (s.zemin.width * buyuk, s.zemin.height * buyuk), (226, 212, 170, 255)); d = ImageDraw.Draw(z); a = Image.open(f"{O.G}/ground_left.png").convert("RGBA").getchannel("A").load(); ken = [next(x for x in range(56) if a[x, y] > 127) - 12 for y in range(256)]; fx = s.yer(0, 0)[0]
    for y in range(z.height): d.line(((fx + ken[(y // buyuk + round(s.y0 * 4)) % 256]) * buyuk, y, z.width, y), fill=(140, 131, 110, 255))
    return z


def pano(s, f, buyuk=2, siyah=False):
    """f: kaynak boyunda figür ve kökü. buyuk 2 ise iki kat, 1 ise oyundaki boy."""
    z = zemin(s, buyuk, siyah); im, (kx, ky) = f; X, Y = [v * buyuk for v in s.yer(-7, 0)]
    if buyuk == 1: im = im.convert("RGBa").resize((round(im.width / 2), round(im.height / 2)), Image.BOX).convert("RGBA"); kx, ky = kx / 2, ky / 2
    s.koy(z, O.golge(im) if siyah else im, round(X - kx), round(Y - ky)); return z.convert("RGB")


def sayfa(sutun, cikti):
    """sutun: [(başlık, figür)]. Üstte iki kat büyük, ortada siyah gölge, altta oyundaki gerçek boy."""
    s = O.Sahne(lambda x, y: x >= 0, -40, -52, 60, 58, gunes=(120, 235)); a = 16; w, h = s.zemin.width * 2, s.zemin.height * 2; n = len(sutun); P = Image.new("RGB", (a + n * (w + a), 60 + 2 * (h + a + 30) + h // 2 + 44), O.KOYU); d = ImageDraw.Draw(P)
    for i, (ad, f) in enumerate(sutun):
        x = a + i * (w + a); y = 12; d.text((x, y), ad, font=O.yazi(26, True), fill=O.ACIK); y = 52
        for siyah in (False, True): P.paste(pano(s, f, 2, siyah), (x, y)); y += h + 8; d.text((x, y - 2), "siyah gölge" if siyah else "2 kat büyük", font=O.yazi(17), fill=O.SARI); y += 30
        P.paste(pano(s, f, 1), (x, y)); P.paste(pano(s, f, 1, True), (x + w // 2, y)); d.text((x, y + h // 2 + 4), "oyundaki gerçek boy", font=O.yazi(17), fill=O.SARI)
    P.save(cikti); print(cikti, P.size)


if __name__ == "__main__":
    ad = sys.argv[1]; f = kare(ad); f[0].save(f"{A}/demirci_tutunma3_asili_kare_{ad}.png"); print("kök", [round(v, 1) for v in f[1]], "kutu", f[0].getbbox())
    sayfa([("Bugünkü", O.figur(O.TEK, 0, buyuk=2)), ("Yeni resim", f)], sys.argv[2])
