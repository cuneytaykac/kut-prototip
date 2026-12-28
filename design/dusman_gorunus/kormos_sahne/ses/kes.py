# Videolardan çıkarılan sesleri keser. python -X utf8 -B ses/kes.py <pcm klasörü (videodan_al.py çıktısı)>
import sys,array,wave
def oku(f): return array.array("h",open(f"{sys.argv[1]}/kormos_{f}.mp4.pcm","rb").read())
def yaz(ad,a):
    w=wave.open(f"ses/{ad}.wav","wb"); w.setparams((1,2,48000,0,"NONE","")); w.writeframes(a.tobytes()); w.close()
K=[("balta_kaldir","vurus_v1",.90,1.60,.9),("balta_savur","vurus_v1",1.84,2.082,.8),("balta_yere","vurus_v1",2.080,2.80,.9),("balta_sok","vurus_v1",3.25,3.80,1.2),
("isabet_hafif","vurus_yeme_v1",1.180,1.56,.75),("isabet_agir","vurus_yeme_v1",3.628,4.38,1.0),("kirinti_1","vurus_yeme_v1",4.38,4.80,.8),("kirinti_2","vurus_yeme_v1",4.96,5.35,.8),
("parry","parry_yeme_v2",.262,.95,.95),("sendele_1","parry_yeme_v2",3.00,3.30,1.0),("sendele_2","parry_yeme_v2",3.98,4.30,1.0),("savunma_kur","savunma_v1",.40,.90,1.5),("sekme","savunma_v1",3.785,4.40,.9),("itme","savunma_v1",4.60,5.18,.9),
("olum_vurus","olum_v1",.288,.90,.95),("olum_kirilma","olum_v1",1.376,1.98,.95),("olum_dokulme_1","olum_v1",2.504,3.05,.9),("olum_dokulme_2","olum_v1",3.255,3.95,.9)]
K+=[(f"adim_yuru_{i+1}","yuruyus_v1",t,t+.42,1.0) for i,t in enumerate((.29,1.09,1.88,2.79,3.59,4.39))]+[(f"adim_kosu_{i+1}","kosu_v1",t,t+.36,1.0) for i,t in enumerate((.99,1.49,2.09,2.59,3.09,3.59))]
for ad,f,a,b,g in K:
    s=oku(f)[int(a*48000):int(b*48000)]; n=len(s); i0,o0=96,min(n//3,3600)
    for i in range(n): s[i]=max(-32767,min(32767,int(s[i]*g*min(1,i/i0,(n-1-i)/o0))))
    yaz(ad,s); print(ad,round(n/48000,2),max(map(abs,s)))
