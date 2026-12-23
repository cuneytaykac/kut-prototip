"""Domuz videosunda döngü arar: hangi iki kare birbirine en çok benziyor (gölge ve renk farkı), ve tanıtım şeridi.
Kullanım: python domuz_video_dongu.py serit | python domuz_video_dongu.py ilk son enaz encok"""
import glob
import sys
from PIL import Image, ImageChops, ImageDraw, ImageStat
import domuz_sayfa as D

K = f'{D.KB}/domuz/'
F = sorted(glob.glob(K + 'video_kare/*.png'))


def kucuk(f):
    b = Image.new('RGB', (560, 368), (255, 0, 255))
    m = Image.open(f)
    b.paste(m, (0, 0), m)
    return b.resize((140, 90), Image.BOX)


if __name__ == '__main__':
    if sys.argv[1] == 'serit':
        adim = int(sys.argv[2]) if len(sys.argv) > 2 else 4
        S = F[::adim]
        s = Image.new('RGB', (5 * 384, (len(S) + 4) // 5 * 250), D.ZEMIN)
        d = ImageDraw.Draw(s)
        for i, f in enumerate(S):
            m = Image.open(f).resize((373, 240), Image.BOX)
            s.paste(m, (i % 5 * 384, i // 5 * 250), m)
            D.yaz(d, (i % 5 * 384 + 6, i // 5 * 250 + 4), f[-7:-4], 22)
        s.save(K + 'domuz_hareket_v1_serit.png')
        print(len(F), s.size)
    else:
        a, b, enaz, encok = map(int, sys.argv[1:5])
        R = {i: kucuk(F[i]) for i in range(a, b + 1)}
        son = [(sum(ImageStat.Stat(ImageChops.difference(R[i], R[j])).mean), i, j, j - i) for i in R for j in R if enaz <= j - i <= encok]
        for r in sorted(son)[:14]:
            print('fark %.2f  kare %d-%d  boy %d' % r)
