"""Okçu ok çekme videosunu (okcu_oksokme_v1.mp4, 97 kare) 339 ölçeğe çevirir. Kredisiz, yerel.
okcu_kormos klasöründen: python ../tools/okcu_oksokme_cevir.py

Kural (saldırı v1/v3 ile aynı yol):
- Ölçek: başlangıç karesi saldırı v3 91'in iki katı, 1152 kareye (272, 260) kaydırılarak kondu; video 640 px.
  Yani 339 = video × 0,9 − (136, 130). Tek oran 0,9; kareler tek tek ölçeklenmez. 0. kare v3 91 ile birebir örtüşür.
  (Saldırı v3'ün 0,906'sı eski videonun 0. karesinden ölçülmüştü; bu videoda kesin eşleme 0,9.)
- Yatay kayma sabit (kamera sabit), her karenin en alt noktası zemine.
- Renk: klip başına TEK parlaklık eğrisi (klibin dağılımı v12'ninkine), sonra v12'nin 48 rengi.
- Okun gövdesi videoda kahverengi; v12'de sıcak renk yok. Sıcak pikseller (r − b > 14) parlaklığı korunarak soğuk griye
  çevrilir, sonra aynı eğri ve palet: v3'teki koyu gri ok gibi olur. Başka temizlik yok.
- Tuval: kol ve ok başın üstüne (en çok 129 px) ve sola (en çok 53 px) taşıyor. Kareler büyük tuvalde: 339 tuvali sola 56,
  yukarı 136 px büyütüldü (595 × 547; kök x 322, zemin 507), saldırı v4 tuvaliyle aynı. Hiçbir kare kesilmez.
Çıktı: anim/oksokme_v1_339/NNN.png (97 kare) ve anim/oksokme_v1_339/olcu.json."""
import json, os
from PIL import Image
import sys; sys.path.insert(0, '../tools')
from okcu_yurume_video import anahtar, PAL, V12, TUVAL, ZEMIN
from okcu_video_cevir import egri, lum

A = 'anim/'; K = A + 'oksokme_v1_kare/'; O = A + 'oksokme_v1_339/'
OLCEK = 0.9; KAY = (-136, -130)
PAD = (56, 136); TUVAL_B = (TUVAL[0] + PAD[0], TUVAL[1] + PAD[1])
SICAK = 14

def soguk(o):
    """kahverengi ok ve kiriş: parlaklığı koruyarak v12'nin soğuk grisine yakın tona"""
    o = o.copy(); p = o.load(); w, h = o.size; n = 0
    for y in range(h):
        for x in range(w):
            r, g, b, a = p[x, y]
            if a and r - b > SICAK:
                L = lum((r, g, b)); p[x, y] = (max(0, round(L - 4)), round(L), min(255, round(L + 6)), a); n += 1
    return o, n

def kucult(o):
    w = round(o.width * OLCEK); r = o.resize((w, w), Image.BOX)
    r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return r

def renk(o, T):
    px = o.load(); w, h = o.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if not a: continue
            d = T[min(255, int(lum((r, g, b))))] - lum((r, g, b))
            px[x, y] = (max(0, min(255, round(r + d))), max(0, min(255, round(g + d))), max(0, min(255, round(b + d))), a)
    al = o.getchannel('A'); q = o.convert('RGB').quantize(palette=PAL, dither=Image.Dither.NONE).convert('RGBA'); q.putalpha(al)
    return q

def yerlestir(r):
    t = Image.new('RGBA', TUVAL_B); t.alpha_composite(r, (KAY[0] + PAD[0], ZEMIN + PAD[1] - r.getbbox()[3])); return t

if __name__ == '__main__':
    os.makedirs(O, exist_ok=True)
    R = {}; sicak = {}
    for i in range(97):
        o, sicak[i] = soguk(anahtar(Image.open(K + f'{i:03d}.png'))); R[i] = kucult(o)
    v12L = [lum(p) for p in V12.get_flattened_data() if p[3]]
    T = egri([lum(p) for i in range(0, 97, 2) for p in R[i].get_flattened_data() if p[3]], v12L)
    olcu = dict(olcek=OLCEK, kayma=KAY, tuval=TUVAL_B, buyutme=PAD, sicak_piksel=sicak, kutu={})
    for i, r in R.items():
        t = yerlestir(renk(r, T)); t.save(O + f'{i:03d}.png'); olcu['kutu'][i] = t.getbbox()
    json.dump(olcu, open(O + 'olcu.json', 'w'), indent=1)
    print('0. kare kutusu', olcu['kutu'][0], 'sıcak piksel toplamı', sum(sicak.values()))
