"""Eski ve yeni ova: aynı oda, aynı karakter. python ova_kiyas.py [gecici_klasor]
Ölçüm yöntemi art_src/bolumler/kul_bozkiri/araclar/kiyas.py'nin kendisidir (yalnız okunur, main() çalıştırılmaz)."""
import sys, os, json
from PIL import Image
B=os.path.dirname(os.path.abspath(__file__)); K=os.path.join(B,'..'); KY=os.path.abspath(os.path.join(B,'../../../../../../art_src/bolumler/kul_bozkiri/araclar/kiyas.py'))
_a=sys.argv; sys.argv=['x','y','z']; g={'__file__':KY,'__name__':'kiyas'}; s=open(KY,encoding='utf8').read(); s=s[:s.rindex('\nmain()')]; exec(compile(s,KY,'exec'),g); sys.argv=_a
def arka(v1):
    eski=dict(g['OL']); 
    if v1:
        for ad in ('uzak_ova','orta_ova'): g['OL'][ad]={k:(q.replace('.png','_v1.png') if isinstance(q,str) else q) for k,q in g['OL'][ad].items()}
    t=g['kod_arka'](); g['OL'].update(eski); return t
lab=g['lab']; ort=lambda L:sum(L)/len(L); yz=lambda L,q:sorted(L)[int(q*(len(L)-1))]
if __name__=='__main__':
    E,Y=arka(1),arka(0); S=['Açıklık 0-100. "en az": 12 yerin en kötüsü.']
    for zemin,yer in ((960,'alçak zemin (240 birim), arkası ova'),(868,'onaylı sahnenin zemini'),(704,'yüksek zemin (176 birim), arkası ufuk')):
        S.append(yer)
        for ad,a in (('eski',E),('yeni',Y)):
            for kim,(L,A,F,en,X,kn) in g['olc'](a,zemin,range(120,1900,154)).items(): S.append(f'  {ad} {kim:7} figür {L:3.0f}  arkası {A:4.1f}  fark {F:4.1f}  en az {en:4.1f}  kenar %{kn:.0f}')
    S.append('Efekt rengi, dövüş yüksekliğinde (ekranda 800-950) ovanın önünde: açıklık farkı / toplam renk farkı; en zor %10')
    P={ad:[lab(a.convert('RGB').getpixel((x,y))) for y in range(800,950,5) for x in range(0,1920,7)] for ad,a in (('eski',E),('yeni',Y))}
    for r,c in {'saldırı turkuazı':(38,190,196),'turkuaz parlak çekirdek':(214,255,250),'ateş turuncusu':(255,138,42),'ateş parlak çekirdek':(255,240,190),'ateş koyu kenar':(196,64,20),'önerilen koyu dış çizgi':(10,22,34)}.items():
        L=lab(c)
        for ad in P: d=[abs(p[0]-L[0]) for p in P[ad]]; e=[sum((p[i]-L[i])**2 for i in range(3))**.5 for p in P[ad]]; S.append(f'  {ad} {r:24} {ort(d):5.1f} / {ort(e):5.1f}   en zor {yz(d,.1):4.1f} / {yz(e,.1):5.1f}')
    for ad in P: m=[ort([p[i] for p in P[ad]]) for i in range(3)]; S.append(f'  {ad} ovanın ortalaması: açıklık {m[0]:.1f}, sarılık {m[2]:.1f}, dalgalanma {ort([(p[0]-m[0])**2 for p in P[ad]])**.5:.1f}')
    t='\n'.join(S); print(t); open(os.path.join(K,'denetim/ova_olcum.txt'),'w',encoding='utf8').write(t+'\n')
    if len(sys.argv)>1: E.convert('RGB').save(sys.argv[1]+'/eski.png'); Y.convert('RGB').save(sys.argv[1]+'/yeni.png')
