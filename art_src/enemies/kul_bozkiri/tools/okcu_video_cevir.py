"""Okçu'nun iki videosunu (yürüyüş v1, saldırı v1) aynı kurala göre 339 ölçeğe çevirir. Kredisiz, yerel.
okcu_kormos klasöründen: python ../tools/okcu_video_cevir.py

Kural (Şef, 23 Aralık):
- Boy: her klip TEK sabit oranla v12'nin boyuna getirilir (börk ucundan çizmeye 335 px); kareler tek tek ölçeklenmez.
  Yürüyüş: döngü karelerinin boy ortancası 335 olur. Saldırı: 0. kare (v12'nin kendisi) 335 olur.
- Renk: klip başına TEK bir parlaklık eğrisi; klibin parlaklık dağılımı v12'ninkine eşlenir (koyu yerler koyu, açıklar açık;
  ortalama değişmez, koyultma ya da doku yok). Sonra v12'nin 48 rengine eşlenir.
- Yerleştirme: yürüyüşte her kare kendi kalça ortasıyla köke (video yerinde yürümedi), saldırıda sabit yatay kayma
  (kamera sabit, ayaklar yerinde); ikisinde de en alt nokta zemine.
Çıktılar (anim/): yurume_v1b_339/, saldiri_v1_339/, okcu_yurume_v1b_aday(_yavas).gif, okcu_saldiri_v1_aday(_yavas).gif,
okcu_saldiri_v1_onizleme.png, okcu_yurume_saldiri_gecis.png, okcu_v12_yurume_saldiri_yan_yana.png, okcu_cevir_olcu.json."""
import glob, json, os, statistics as st
from PIL import Image, ImageDraw, ImageChops
import sys; sys.path.insert(0, '../tools')
from duzeltme import font
from okcu_yurume_video import anahtar, PAL, V12, TUVAL, ZEMIN, KOK

A = 'anim/'
BOY = 335                                     # v12, börk ucundan çizmeye
ALTIN = (200, 168, 92, 255)

YURUME = list(range(56, 84))                  # döngü (okcu_yurume_v1_olcu.json)
# saldırı: (video karesi, oyunda ms, aşama). Toplam 350 + 450 + 700 = 1.500 ms (plan, 1. bölüm)
SALDIRI = ([(i, 50, 'ok alma') for i in (3, 5, 7, 9, 11, 12, 14)] +
           [(i, 40, 'koyma, diz, germe') for i in (17, 20, 23, 26, 29, 32, 35)] + [(40, 170, 'gerili')] +
           [(66, 60, 'atış'), (68, 60, 'ceza'), (70, 60, 'ceza'), (72, 60, 'ceza'), (76, 110, 'ceza')] +
           [(i, 50, 'kalkış') for i in (79, 81, 83, 84, 87, 89, 91)])
KULLANILMAYAN = [(1, 'dik yaydan alçak yaya geçiş, bulanık'), (65, 'uçan ok karede (ok kodda uçar), el bulanık'), (85, 'kalkışta bulanık, yeşil saçaklı'), (86, 'kalkışta gövde bulanık, çift kenar'),
                 (96, 'son kare (yay aşağıda sarkık; ani dönüş yok)')]

def lum(p): return 0.299 * p[0] + 0.587 * p[1] + 0.114 * p[2]

def egri(kaynak, hedef):
    """kaynak parlaklık dağılımını hedefinkine eşleyen 256'lık tablo (sıra eşlemesi)."""
    a = sorted(kaynak); b = sorted(hedef); n, m = len(a), len(b); T = []
    for v in range(256):
        lo, hi = 0, n
        while lo < hi:
            md = (lo + hi) // 2
            if a[md] < v: lo = md + 1
            else: hi = md
        q = min(lo / n, 1 - 1e-9); T.append(b[int(q * m)])
    return T

def renk(o, T):
    """parlaklığı tabloyla kaydır (renk tonu korunur), sonra v12 paletine eşle."""
    px = o.load(); w, h = o.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if not a: continue
            d = T[min(255, int(lum((r, g, b))))] - lum((r, g, b))
            px[x, y] = (max(0, min(255, round(r + d))), max(0, min(255, round(g + d))), max(0, min(255, round(b + d))), a)
    al = o.getchannel('A'); q = o.convert('RGB').quantize(palette=PAL, dither=Image.Dither.NONE).convert('RGBA'); q.putalpha(al)
    return q

def kucult(o, k):
    w = round(o.width * k); r = o.resize((w, w), Image.BOX)
    r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return r

def kalca_x(o):
    bb = o.getbbox(); al = o.getchannel('A'); y = int(bb[1] + (bb[3] - bb[1]) * .58)
    s = [x for x in range(bb[0], bb[2]) if al.getpixel((x, y))]; return (min(s) + max(s)) / 2

def yerlestir(r, x_kok):
    t = Image.new('RGBA', TUVAL); t.alpha_composite(r, (round(KOK - x_kok), ZEMIN - r.getbbox()[3])); return t

def iou(a, b):
    x = a.getchannel('A').point(lambda v: 255 if v else 0); y = b.getchannel('A').point(lambda v: 255 if v else 0)
    i = sum(1 for v in ImageChops.multiply(x, y).get_flattened_data() if v)
    u = sum(1 for v in ImageChops.lighter(x, y).get_flattened_data() if v); return i / u

def gif(kareler, ad, carpan=1):
    G = []; D = []
    for t, ms in kareler:
        g = Image.new('RGBA', TUVAL, ALTIN); g.alpha_composite(t); ImageDraw.Draw(g).line((0, ZEMIN, TUVAL[0], ZEMIN), fill=(90, 70, 40))
        G.append(g.convert('RGB').quantize(128)); D.append(ms * carpan)
    G[0].save(A + ad, save_all=True, append_images=G[1:], duration=D, loop=0)

if __name__ == '__main__':
    os.makedirs(A + 'yurume_v1b_339', exist_ok=True); os.makedirs(A + 'saldiri_v1_339', exist_ok=True)
    v12L = [lum(p) for p in V12.get_flattened_data() if p[3]]
    # --- yürüyüş
    Yo = {i: anahtar(Image.open(A + f'yurume_v1_kare/{i:03d}.png')) for i in YURUME}
    h_y = st.median([o.getbbox()[3] - o.getbbox()[1] for o in Yo.values()]); k_y = BOY / h_y
    kY = {i: kucult(o, k_y) for i, o in Yo.items()}
    T_y = egri([lum(p) for r in kY.values() for p in r.get_flattened_data() if p[3]], v12L)
    Y = {}
    for i, r in kY.items():
        x = kalca_x(r); r = renk(r, T_y); Y[i] = yerlestir(r, x); Y[i].save(A + f'yurume_v1b_339/{i:03d}.png')
    gif([(Y[i], 42) for i in YURUME], 'okcu_yurume_v1b_aday.gif'); gif([(Y[i], 42) for i in YURUME], 'okcu_yurume_v1b_aday_yavas.gif', 4)
    # --- saldırı
    kul = sorted({i for i, _, _ in SALDIRI} | {i for i, _ in KULLANILMAYAN} | {0})
    So = {i: anahtar(Image.open(A + f'saldiri_v1_kare/{i:03d}.png')) for i in kul}
    k_s = V12.height / (So[0].getbbox()[3] - So[0].getbbox()[1])           # 0. kare = v12 (yay ucu dahil 347)
    kS = {i: kucult(o, k_s) for i, o in So.items()}
    x0 = kalca_x(kS[0])                                                    # sabit yatay kayma
    T_s = egri([lum(p) for i, _, _ in SALDIRI for p in kS[i].get_flattened_data() if p[3]], v12L)
    S = {}
    for i, r in kS.items():
        S[i] = yerlestir(renk(r, T_s), x0); S[i].save(A + f'saldiri_v1_339/{i:03d}.png')
    gif([(S[i], ms) for i, ms, _ in SALDIRI], 'okcu_saldiri_v1_aday.gif'); gif([(S[i], ms) for i, ms, _ in SALDIRI], 'okcu_saldiri_v1_aday_yavas.gif', 4)

    def boy(t):                                   # börk ucu: kök çevresinde ilk dolu satır
        al = t.getchannel('A')
        for y in range(ZEMIN):
            if any(al.getpixel((x, y)) for x in range(KOK - 70, KOK + 80)): return ZEMIN - y
    olcu = dict(k_yurume=k_y, h_yurume_video_ortanca=h_y, k_saldiri=k_s,
                boy_yurume=[boy(Y[i]) for i in YURUME], boy_saldiri={i: boy(S[i]) for i, _, _ in SALDIRI},
                gerili_ceza_ortusme=round(iou(S[40], S[76]), 3), gerili_ceza_ortusme_ust=None)
    ust = lambda t: t.crop((0, 0, TUVAL[0], 300))
    olcu['gerili_ceza_ortusme_ust'] = round(iou(ust(S[40]), ust(S[76])), 3)
    olcu['sure_ms'] = sum(ms for _, ms, _ in SALDIRI)
    json.dump(olcu, open(A + 'okcu_cevir_olcu.json', 'w'), indent=1)
    print({k: v for k, v in olcu.items() if not isinstance(v, (list, dict))}); print('yurume boy', min(olcu['boy_yurume']), max(olcu['boy_yurume']))
    print('saldiri boy', olcu['boy_saldiri'])

    # --- saldırı önizleme: 339 kareler, siyah gölge, oyun boyu (yarı), kullanılmayanlar
    n = len(SALDIRI); cw = 330; F = font(15, True); f2 = font(13); SOL, SAG = KOK - 210, KOK + 120
    sayfa = Image.new('RGB', (cw * 9 + 20, 3 * 660 + 380), (41, 46, 61)); d = ImageDraw.Draw(sayfa)
    d.text((10, 8), f'Okçu saldırı v1: {n} kare, oyunda {olcu["sure_ms"]} ms. Üstte 339 ölçek, altında siyah gölge ve oyun boyu (1080p, yarı).', font=font(20, True), fill=(235, 236, 238))
    y = 40; t_ms = 0
    for blok in (SALDIRI[:9], SALDIRI[9:18], SALDIRI[18:]):
        for j, (i, ms, ad) in enumerate(blok):
            x = 10 + j * cw; t = S[i].crop((SOL, 0, SAG, 411))
            g = Image.new('RGBA', t.size, ALTIN); g.alpha_composite(t); sayfa.paste(g.convert('RGB'), (x, y + 22))
            d.text((x, y), f'{i} · {ad} · {ms} ms', font=f2, fill=(235, 220, 160))
            s = Image.new('RGBA', t.size, (232, 226, 210, 255)); sh = Image.new('RGBA', t.size, (0, 0, 0, 255)); s.paste(sh, (0, 0), t.getchannel('A'))
            s2 = s.resize((165, 206), Image.BOX); sayfa.paste(s2.convert('RGB'), (x, y + 22 + 415))
            o = Image.new('RGBA', t.size, ALTIN); o.alpha_composite(t); o = o.resize((165, 206), Image.BOX)
            sayfa.paste(o.convert('RGB'), (x + 165, y + 22 + 415))
        y += 22 + 415 + 215 + 10
    d.text((10, y), 'Kullanılmayan kareler:', font=F, fill=(240, 150, 140)); y += 22
    for j, (i, neden) in enumerate(KULLANILMAYAN):
        t = S[i].crop((SOL, 0, SAG, 411)).resize((198, 247), Image.BOX); g = Image.new('RGBA', t.size, ALTIN); g.alpha_composite(t)
        sayfa.paste(g.convert('RGB'), (10 + j * 590, y)); d.text((215 + j * 590, y + 10), f'{i}: {neden}', font=f2, fill=(220, 220, 220))
    d.text((10, y + 260), f'Gerili (40) ile ceza (76) gölge örtüşmesi: %{olcu["gerili_ceza_ortusme"] * 100:.0f}; diz üstü (y < 300): %{olcu["gerili_ceza_ortusme_ust"] * 100:.0f}. Kaba pozda %54 / %45 hedeflenmişti.', font=F, fill=(235, 236, 238))
    sayfa.save(A + 'okcu_saldiri_v1_onizleme.png')

    # --- geçiş: yürüyüş döngüsünün son kareleri -> saldırının ilk kareleri
    G = [('yürüyüş', i, Y[i]) for i in (80, 81, 82, 83)] + [('saldırı', i, S[i]) for i in (3, 5, 7, 9)]
    s = Image.new('RGB', (len(G) * 260, 440), ALTIN[:3]); d = ImageDraw.Draw(s)
    for j, (ad, i, t) in enumerate(G):
        c = t.crop((KOK - 175, 0, KOK + 85, 411)); s.paste(c, (j * 260, 24), c); d.text((j * 260 + 4, 4), f'{ad} {i}', font=f2, fill=(0, 0, 0))
    d.line((0, 24 + ZEMIN, s.width, 24 + ZEMIN), fill=(90, 70, 40)); d.line((4 * 260, 0, 4 * 260, 440), fill=(120, 40, 40), width=2)
    s.save(A + 'okcu_yurume_saldiri_gecis.png')

    # --- v12 ile yan yana: v12, yürüyüş (eski v1 ve yeni v1b), saldırı ayakta, diz çökük
    vv = Image.new('RGBA', TUVAL); vv.alpha_composite(V12, (140, 24))
    eski = Image.open(A + 'yurume_v1_339/066.png')
    G = [('v12', vv), ('yürüyüş v1 (eski)', eski), ('yürüyüş v1b', Y[66]), ('saldırı 3', S[3]), ('saldırı 40', S[40]), ('saldırı 76', S[76]), ('saldırı 91', S[91])]
    s = Image.new('RGB', (len(G) * 270, 440), ALTIN[:3]); d = ImageDraw.Draw(s)
    for j, (ad, t) in enumerate(G):
        c = t.crop((KOK - 175, 0, KOK + 95, 411)); s.paste(c, (j * 270, 24), c); d.text((j * 270 + 4, 4), ad, font=f2, fill=(0, 0, 0))
    d.line((0, 24 + ZEMIN, s.width, 24 + ZEMIN), fill=(90, 70, 40)); d.line((0, 24 + ZEMIN - BOY, s.width, 24 + ZEMIN - BOY), fill=(150, 60, 60))
    s.save(A + 'okcu_v12_yurume_saldiri_yan_yana.png')
