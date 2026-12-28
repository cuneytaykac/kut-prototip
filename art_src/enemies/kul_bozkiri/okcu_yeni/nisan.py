"""Yeni okçunun nişanı: atış karesinden 13 açı (−60 … +60, 10'ar; 0 ortada). Kare başına önceden çizilir, oyunda döndürme yok.

Katmanlar arkadan öne: uzak kol + yay (omuzdan tam açı), kiriş (iki yay ucundan ele ayrı çizgi), gövde (dönmez; kemerden
yukarısı satır satır kayarak eğilir, dikiş ve pelerin kesiği yok), baş (boyundan ~%60), ok, yakın kol (omuzdan tam açı).
Yakın kol negatif açıda %55'i kadar döner (arka dirsek yukarı çıkmasın).
Tuval: 640x460, ayak 300,430 (kare_otomatik ile aynı). Çalışan iç ölçek 320x230 (her piksel 2x2 büyütülür, kare_otomatik gibi).
Kullanım: python nisan.py <kare_otomatik/atis/NN_raw.png> <çıktı klasörü> [referans_kare_yolu]
"""
import math
import os
import sys

from PIL import Image, ImageDraw

ANGLES = list(range(-60, 61, 10))
SH = None  # omuz: aşağıda hesaplanır
NK = None
BEL = 30 + 760 / 8
STRING = (196, 190, 172, 255)
OMUZ_KARESI = "21_22.png"


def P(pts):
    return [(60 + x / 8, 30 + y / 8) for x, y in pts]


def mask(size, *polys):
    m = Image.new("L", size, 0)
    d = ImageDraw.Draw(m)
    for p in polys:
        d.polygon(P(p), fill=255)
    return m


def take(im, m):
    o = Image.new("RGBA", im.size)
    o.paste(im, (0, 0), m)
    return o


def clean_specks(layer, min_px=8, diagonal=False):
    """Bağlı parçası min_px'ten küçük olan tek tük pikselleri siler. diagonal: köşeden değen de bağlı sayılır (dönen 1 px'lik
    ok sapı silinmesin)"""
    near = [(1, 0), (-1, 0), (0, 1), (0, -1)] + ([(1, 1), (1, -1), (-1, 1), (-1, -1)] if diagonal else [])
    w, h = layer.size
    a = layer.getchannel("A").load()
    seen = set()
    px = layer.load()
    for y in range(h):
        for x in range(w):
            if a[x, y] == 0 or (x, y) in seen:
                continue
            comp = [(x, y)]
            seen.add((x, y))
            i = 0
            while i < len(comp):
                cx, cy = comp[i]
                i += 1
                for nx, ny in [(cx + i_, cy + j_) for i_, j_ in near]:
                    if 0 <= nx < w and 0 <= ny < h and a[nx, ny] and (nx, ny) not in seen:
                        seen.add((nx, ny))
                        comp.append((nx, ny))
            if len(comp) < min_px:
                for cx, cy in comp:
                    px[cx, cy] = (0, 0, 0, 0)
    return layer


def fill_pinholes(layer):
    """Dört komşusu da dolu olan tek saydam pikseli komşu rengiyle doldurur"""
    src = layer.copy().load()
    px = layer.load()
    for y in range(1, layer.height - 1):
        for x in range(1, layer.width - 1):
            if src[x, y][3] == 0 and all(src[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                px[x, y] = src[x - 1, y]
    return layer


def load(path):
    """Kareyi 320x230'a indirir, alfayı ikili yapar"""
    src = Image.open(path).convert("RGBA").crop((0, 0, 640, 460)).resize((320, 230), Image.BOX)
    px = src.load()
    for y in range(230):
        for x in range(320):
            r, g, b, a = px[x, y]
            px[x, y] = (r, g, b, 255) if a > 120 else (0, 0, 0, 0)
    return src


def arm_root(bow):
    """Uzak kolun kökü: maskede kol omzun 15 piksel dışında düz kesik biter, yukarı açıda kopuk görünür. Kolun kendi üst
    parçasının dokusu omza doğru kaydırılır, ucu yuvarlanır"""
    px = bow.load()
    x_cut = int(60 + 812 / 8) + 2
    runs, run = [], []
    for y in range(70, 125):
        if px[x_cut, y][3]:
            run.append(y)
        elif run:
            runs.append(run)
            run = []
    rows = max(runs, key=len)
    top, bottom = rows[0], rows[-1]
    r = (bottom - top) / 2
    x_end = 151                               # omuz ekseni 146: yuvarlak uç bunun çevresinde döner, gövdenin ardında kalır
    shift = x_cut - x_end
    strip = Image.new("RGBA", bow.size)
    strip.paste(bow.crop((x_cut, 0, x_cut + shift + 2, bow.height)), (x_end, 0))
    end = Image.new("RGBA", bow.size)         # yuvarlak ucun solundaki dilim de aynı dokudan
    end.paste(bow.crop((x_cut, 0, x_cut + int(r) + 1, bow.height)), (x_end - int(r), 0))
    m = Image.new("L", bow.size, 0)
    d = ImageDraw.Draw(m)
    d.ellipse([x_end - r, top, x_end + r, bottom], fill=255)
    d.rectangle([x_end, top, x_cut + 1, bottom], fill=255)
    end.alpha_composite(strip)
    return take(end, m)


def parts(path, kiris=None):
    """Katmanlar: bu kare için maskeler ve ayrıştırılmış gövde. kiris: karenin kiriş noktaları (tuval pikseli, klipler.json)"""
    im = load(path)
    px = im.load()
    size = im.size
    # kiriş temizliği: yay ucu arasındaki ince kiriş ve yay ucu kalıntısı
    for y in range(230):
        for x in range(320):
            X, Y = (x - 60) * 8, (y - 30) * 8
            r, g, b, a = px[x, y]
            if not a:
                continue
            if 830 <= X <= 985 and (Y < 440 or 610 < Y < 850):
                px[x, y] = (0, 0, 0, 0)
            elif 720 <= X <= 830 and (505 < Y < 625 or 370 < Y < 455) and min(r, g, b) > 105:
                px[x, y] = (34, 38, 50, 255)
    bow = mask(size, [(812, 495), (1160, 495), (1160, 440), (985, 200), (985, 100), (1240, 100), (1240, 930), (980, 930), (980, 840), (1180, 620), (812, 612)])
    arrow = mask(size, [(745, 455), (1180, 455), (1700, 430), (1700, 540), (1180, 498), (925, 498), (925, 530), (760, 520)])   # gerilme başında ok daha ileride
    arm = mask(size, [(370, 455), (445, 440), (660, 452), (748, 452), (752, 535), (700, 545), (640, 545), (540, 552), (470, 556), (395, 552)])
    head = mask(size, [(455, 100), (720, 100), (720, 205), (835, 280), (835, 462), (700, 452), (590, 436), (590, 330), (520, 370), (455, 370)])
    body = im.copy()
    for m in (bow, arrow, arm, head):
        body.paste((0, 0, 0, 0), (0, 0), m)
    under = Image.new("RGBA", size)
    under.alpha_composite(body)
    # omuz zırhı: yakın kolun açık olduğu kareden (21_22; gövdesi bu kareyle aynı yerde). Kolun altında kalan gölge
    # sırasını da örter; boyayla yama yok
    acik = load(os.path.join(os.path.dirname(path), OMUZ_KARESI))
    omuz = mask(size, [(380, 470), (470, 440), (540, 425), (700, 430), (770, 480), (770, 600), (640, 625), (450, 610), (380, 560)])
    under.alpha_composite(take(acik, omuz))
    body = under
    layers = {
        "bow": clean_specks(take(im, bow)),
        "arrow": clean_specks(take(im, arrow)),
        "arm": clean_specks(take(im, arm)),
        "head": clean_specks(take(im, head)),
        "body": body,
        "root": arm_root(clean_specks(take(im, bow))),
        "tips": [(x / 2, y / 2) for x, y in kiris] if kiris else [(60 + x / 8, 30 + y / 8) for x, y in ((1003, 175), (738, 490), (1000, 860))],
    }
    return layers


def rot(layer, deg, center):
    k = 4
    big = layer.resize((layer.width * k, layer.height * k), Image.NEAREST)
    turned = big.rotate(deg, Image.NEAREST, center=((center[0] + 0.5) * k, (center[1] + 0.5) * k))
    return turned.resize(layer.size, Image.NEAREST)


def pt(p, deg, c):
    a = math.radians(-deg)
    x, y = p[0] - c[0], p[1] - c[1]
    return (c[0] + x * math.cos(a) - y * math.sin(a), c[1] + x * math.sin(a) + y * math.cos(a))


def pose(layers, A):
    """Bir açı için birleşik 320x230 katman"""
    shoulder = (60 + 690 / 8, 30 + 510 / 8)
    neck = (60 + 690 / 8, 30 + 440 / 8)
    lean = A * 0.22
    o = Image.new("RGBA", (320, 230))
    f = lambda y: -math.tan(math.radians(lean)) * max(0, BEL - y) * min(1, max(0, BEL - y) / 20)
    sx = f(shoulder[1])
    mv = lambda l: l.transform(l.size, Image.AFFINE, (1, 0, -round(sx), 0, 1, 0), 0)
    arm_deg = A if A >= 0 else A * 0.55
    # yay ve ok tam açıyla; yakın kol, negatif açıda biraz az
    if A:                                    # 0°'de kaynak kare aynen
        o.alpha_composite(mv(rot(layers["root"], A, shoulder)))
    o.alpha_composite(mv(rot(layers["bow"], A, shoulder)))
    b = Image.new("RGBA", (320, 230))
    for y in range(230):
        b.paste(layers["body"].crop((0, y, 320, y + 1)), (round(f(y)), y))
    tips = [pt(q, A, shoulder) for q in layers["tips"]]
    o.alpha_composite(b)
    o.alpha_composite(mv(rot(layers["head"], A * 0.6, neck)))
    o.alpha_composite(mv(rot(layers["arrow"], A, shoulder)))
    o.alpha_composite(mv(rot(layers["arm"], arm_deg, shoulder)))
    o = fill_pinholes(clean_specks(o, 40, diagonal=bool(A)))  # 0° kaynak kare aynen  # havada kalan kopuk parçalar ve 1 px'lik delikler
    kirisli = Image.new("RGBA", (320, 230))  # kiriş temizlikten sonra ve figürün arkasında: 1 px'lik eğik çizgi "parça" sayılıp silinmesin
    ImageDraw.Draw(kirisli).line([(round(x + sx), round(y)) for x, y in tips], fill=STRING)
    kirisli.alpha_composite(o)
    return kirisli


def tuval(img):
    return img.resize((640, 460), Image.NEAREST)


def main() -> None:
    kare, cikti = sys.argv[1], sys.argv[2]
    os.makedirs(cikti, exist_ok=True)
    layers = parts(kare)
    for A in ANGLES:
        tuval(pose(layers, A)).save(os.path.join(cikti, f"nisan_{A:+03d}.png"))
    print("açılar:", ANGLES, "->", cikti)


if __name__ == "__main__":
    main()
