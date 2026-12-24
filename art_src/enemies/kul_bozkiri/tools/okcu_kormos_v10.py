"""Okçu Körmös v10: baş geriye, ön omuz görünür (kredisiz, yerel).
- Baş, boyun ve başlık birlikte DX kadar geriye kayar; baş ortası omuz eninin %36-40'ına, yüzün önü göğsün önünden 12-15 px (339) geriye.
- Ön omuz: arka omzun kendi pikselleri (deltoid + pazı) küçültülüp göğsün ARKASINA konur; göğsün önünden yuvarlak taşar, yay kolu ondan çıkar.
  Yay, yumruk ve önkol yerinde (en üstte çizilir).
- Baş: göz, kaş, elmacık v4/v7'nin kendi pikselleri; burun, ağız, çene, boyun bezle sarılı (v9 bezi). Börk: v7'nin keçesi ve kalın kenarı,
  kıvrık uç satır satır dik ve dar bir koniye açılır. Kulaklık v7'nin kendisi, arkadan daraltılmış.
- a: kemik rengi bez, b: koyu bez. Gövdenin kalanı, omuz genişliği, bacaklar v7-1'den aynen."""
import math
from PIL import Image, ImageDraw, ImageChops
import okcu_kormos_v7_taslak as T
import okcu_kormos_v8_baslar as V
import okcu_kormos_v9_baslar as B9
from okcu_kormos_v8_baslar import Q, boya, cizgi, kontur, doku, katman, sil, kirp, t, CIZ, TEN, OX, OY, TW, TH, ISIK
O = V.O; K = V.K339
DX = 40                                   # başın geriye kayışı (v4 pikseli; 339'da ~11 px)
SADAK_KAY = 0                             # gerekirse sadak geriye (v4 pikseli)
def govde_ust():
    f = T.KALINLIK[1]; return T.tuval(T.sik_bel(T.sik(T.UST4, f['sag'], f['on']), f['bel']))
DONOR = govde_ust()                       # silinmemiş v7-1 üst gövdesi: bütün aktarılan pikseller buradan
def parca(poly, src=DONOR):
    k = katman(); k.alpha_composite(src); return kirp(k, poly)
def tasi(k, dx, dy=0):
    o = katman(); o.alpha_composite(k.crop((max(0, -dx), max(0, -dy), TW - max(0, dx), TH - max(0, dy))), (max(0, dx), max(0, dy))); return o
# ---------------- ön omuz ----------------
ARKA_KOL = [(598,304),(622,292),(664,298),(694,328),(704,380),(698,440),(692,480),(706,522),(714,570),(700,600),(652,606),(616,582),(602,522),(592,470),(580,420),(576,352)]
D_MERKEZ, OMUZ_MERKEZ, OMUZ_OLCEK = (640, 385), (298, 416), 0.8
def on_omuz():
    """Arka deltoid ve pazı, 0.8 küçültülüp ön omuza; göğsün arkasında kalır, yalnız önden taşan yuvarlağı görünür."""
    p = parca(ARKA_KOL); p.putalpha(p.getchannel('A').point(lambda v: 255 if v > 160 else 0)); b = p.getbbox(); c = p.crop(b)
    s = OMUZ_OLCEK; c = c.resize((round(c.width * s), round(c.height * s)), Image.NEAREST)
    x0 = OMUZ_MERKEZ[0] + OX + round((b[0] - OX - D_MERKEZ[0]) * s); y0 = OMUZ_MERKEZ[1] + OY + round((b[1] - OY - D_MERKEZ[1]) * s)
    k = katman(); k.alpha_composite(c, (x0, y0)); return kontur(k, 3)
# ---------------- boyun, ense, göğüs üstü ----------------
BAS_SIL = [(240,-20),(620,-20),(620,206),(580,300),(560,330),(548,366),(470,366),(432,352),(400,344),(352,350),(320,362),(296,374),(262,380),(240,380)]
def boyun():
    """Boyun ve ense kası: başın yeni yerinin altından arka omza; v7 göğsünün altında kalan (gövdenin örtmediği) yer doldurulur."""
    k = katman(); P = [(380,300),(470,260),(560,286),(604,314),(624,372),(380,372)]
    boya(k, P, t(7)); doku(k, P, TEN, adim=9, tohum=61, taban=lambda x, y: 7 + (y < 320) * 2 - (x > 560) * 2)
    cizgi(k, [(548,300),(578,306),(604,318)], t(11), 4)                      # ense kasının üst ışığı
    return kontur(kirp(k, P), 3)
def gogus_ustu(k):
    """Köprücük: ön omuzdan boyna; başın eski yerinde kalan göğüs üstü."""
    cizgi(k, [(300,372),(330,360),(366,352),(400,348)], CIZ, 4)
    cizgi(k, [(304,378),(332,366),(368,358),(398,354)], t(12), 3)
    return k
# ---------------- baş (kaymadan önceki v4 koordinatı) ----------------
KAFA10 = [(296,186),(300,168),(330,150),(380,140),(440,144),(480,160),(500,206),(504,250),(498,300),(476,330),(420,346),(330,346),(304,330),(288,318),(286,290),(274,268),(272,262),(284,244),(292,214)]
YUZ = [(286,198),(442,198),(448,270),(296,270),(284,240)]
KULAK = [(428,196),(548,196),(550,300),(520,336),(480,346),(444,326),(426,240)]
KENAR = (278, 156, 508, 208)              # v7'nin kalın keçe kenarı (satır aralığı)
def kulaklik():
    p = parca(KULAK); b = p.getbbox(); c = p.crop(b); c = c.resize((round(c.width * 0.62), c.height), Image.NEAREST)
    k = katman(); k.alpha_composite(c, (b[0], b[1])); return k
def kenar():
    x0, y0, x1, y1 = KENAR; k = katman(); k.alpha_composite(DONOR.crop((x0 + OX, y0 + OY, x1 + OX, y1 + OY)), (x0 + OX, y0 + OY)); return k
def bork_koni(ust=22, alt=164, cx=392, hw_alt=76, hw_ust=13, us=0.85):
    """v7 börkü satır satır: her satırın keçe pikselleri sırayla alınır, dik ve dar koninin o satırına yayılır. Kıvrık uç açılır, doku kalır."""
    a = DONOR.load(); k = katman(); kp = k.load(); src_ust, src_alt = 4, 162
    for yt in range(ust, alt + 1):
        u = (alt - yt) / (alt - ust); ys = round(src_alt - u * (src_alt - src_ust))
        sira = [a[x + OX, ys + OY] for x in range(262, 560) if a[x + OX, ys + OY][3] > 60]
        if not sira: continue
        hw = hw_ust + (hw_alt - hw_ust) * (1 - u) ** us
        if yt - ust < 6: hw *= 0.55 + 0.45 * math.sqrt((yt - ust) / 6)          # küt tepe
        x0, x1 = round(cx - hw), round(cx + hw); n = x1 - x0 + 1
        for i in range(n): kp[x0 + i + OX, yt + OY] = sira[min(len(sira) - 1, int(i * len(sira) / n))]
    return kontur(k, 3)
def kuyruk(ramp):
    """Enseden sarkan bez ucu: dik iner, omuz eklemine (598,372) binmez."""
    k = katman(); P = [(474,300),(500,302),(508,340),(508,374),(500,388),(490,384),(484,352)]
    boya(k, P, ramp[2] + (255,)); boya(k, [(494,312),(504,342),(504,372),(498,384)], ramp[1] + (255,))
    cizgi(k, [(480,306),(490,350),(492,382)], ramp[4] + (255,), 3)
    for x0 in (492, 500): cizgi(k, [(x0, 386), (x0 + 1, 396)], ramp[2] + (255,), 4)
    return kontur(k, 3)
def bas(ramp, tohum):
    h = katman(); boya(h, KAFA10, t(7))
    h.alpha_composite(parca(YUZ))                                             # göz, kaş, elmacık: v7'nin kendi çizimi
    kb = katman(); B9.bez(kb, ramp, tohum); sil(kb, [(506,100),(720,100),(720,460),(506,460)]); h.alpha_composite(kontur(kb, 3))
    h.alpha_composite(kuyruk(ramp))
    h.alpha_composite(kulaklik())
    h.alpha_composite(bork_koni())
    h.alpha_composite(kenar())
    return tasi(h, DX)
# ---------------- kurulum ----------------
BEZ = {'a': B9.BEZ_KEMIK, 'b': B9.BEZ_KOYU}
def kur10(tur):
    ust = govde_ust(); sil(ust, BAS_SIL); gogus_ustu(ust)
    h = bas(BEZ[tur], 15)
    s = T.SADAK_B; o = katman(); kay = lambda x, y: T.P(x + SADAK_KAY, y, 1)
    o.alpha_composite(T.sadak(kay(*s['m']), kay(*s['b']), s['oklar']))
    govde = katman(); govde.alpha_composite(T.ALT); govde.alpha_composite(on_omuz()); govde.alpha_composite(boyun()); govde.alpha_composite(ust)
    o.alpha_composite(govde); o.alpha_composite(T.kayis([kay(x, y) for x, y in s['kayis']])); o.alpha_composite(h)
    o.alpha_composite(T.YAY); o.alpha_composite(T.tuval(T.YUMRUK4))
    return o, govde, h
def isik(r339, dx=DX):
    """Göz çukurunun koyu pikselleri turkuaz yanar. Kutudaki koyu pikseller bitişik öbeklere ayrılır; çizgi ve bez kenarı yanmasın diye
    yalnız en büyük öbek (yakın göz) ve 3 pikselden büyük, kutunun kenarına değmeyen ikinci öbek (uzak göz) yanar."""
    o = r339.copy(); p = o.load(); f = lambda v, d: round((v + d) * K)
    x0, y0, x1, y1 = f(296 + dx, OX), f(210, OY), f(372 + dx, OX), f(246, OY)
    koyu = {(x, y) for y in range(y0, y1) for x in range(x0, x1) if p[x, y][3] and sum(p[x, y][:3]) < 60}
    obek = []
    while koyu:
        yig = [koyu.pop()]; g = []
        while yig:
            q = yig.pop(); g.append(q)
            for n in ((q[0] + 1, q[1]), (q[0] - 1, q[1]), (q[0], q[1] + 1), (q[0], q[1] - 1)):
                if n in koyu: koyu.remove(n); yig.append(n)
        obek.append(g)
    obek.sort(key=len, reverse=True)
    sec = obek[:1] + [g for g in obek[1:2] if len(g) > 3 and all(x0 < x < x1 - 1 and y0 < y < y1 - 1 for x, y in g)]
    for grup in sec:
        cx = sum(x for x, _ in grup) / len(grup); cy = sum(y for _, y in grup) / len(grup); rr = 2.3 if len(grup) > 20 else 1.2
        for x, y in grup: p[x, y] = (ISIK[1] if math.dist((x, y), (cx, cy)) < rr else ISIK[0]) + (255,)
    return o
# ---------------- ölçü (339 ölçeği, figür kutusunun solundan) ----------------
def olc(r339, bas339):
    """Göğsün önü ve arka omuz: v4 y 379-447 satırlarında (börk ucu-ayak boyunun %28-33'ü) gövde merkezinden kesintisiz dolu aralığın iki ucu (ortanca).
    Yüzün önü ve baş ortası: baş katmanının v4 y 200-295 satırlarında (kenarın altı - çene; sarkan bez ucu hariç) en sol ve en sağ pikseli."""
    L = r339.getbbox()[0]; a = r339.getchannel('A').load(); sol, sag = [], []
    for y in range(round((379 + OY) * K), round((447 + OY) * K)):
        l = r = round((450 + OX) * K)
        while a[l - 1, y] > 0: l -= 1
        while a[r + 1, y] > 0: r += 1
        sol.append(l); sag.append(r)
    sol.sort(); sag.sort(); on, arka = sol[len(sol) // 2] - L, sag[len(sag) // 2] + 1 - L
    hb = bas339.getchannel('A'); y0, y1 = round((200 + OY) * K), round((295 + OY) * K)
    bb = hb.crop((0, y0, hb.width, y1)).getbbox(); yuz, geri = bb[0] - L, bb[2] - L
    orta = (yuz + geri) / 2
    return dict(gogus=on, yuz=yuz, arka=arka, orta=orta, yuzde=100 * (orta - on) / (arka - on), pay=yuz - on)
def delik(r339, bas339):
    """Başın ve boynun içindeki saydam piksel (dıştan taşkınla bulunan dolu gölgenin içinde)."""
    return B9.delik(r339, bas339)
if __name__ == '__main__':
    o9, g9 = V.kur8(B9.TURLER[2]); r9 = V.indir(o9); b9 = V.indir(B9.bas_katmani(2))
    print('v9-2', {k: round(v, 1) for k, v in olc(r9, b9).items()})
    for tur in 'ab':
        o, g, h = kur10(tur); r = V.indir(o); hb = V.indir(h)
        r.save(O + f'okcu_v10{tur}_339tuval.png'); isik(r).save(O + f'okcu_v10{tur}_339tuval_isik.png'); hb.save(O + f'okcu_v10{tur}_bas339.png')
        gb = r.getbbox()
        print('v10' + tur, {k: round(v, 1) for k, v in olc(r, hb).items()}, 'boy:', V.indir(g).getbbox()[3] - r.getbbox()[1], 'delik:', delik(r, hb))
