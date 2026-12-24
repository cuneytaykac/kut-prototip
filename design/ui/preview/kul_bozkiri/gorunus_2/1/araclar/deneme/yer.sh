# ortak yollar; öteki betikler bunu okur. S: geçici çıktı, G: oyunun kopyası (asıl proje DEĞİL)
P=C:/Users/User/Documents/GitHub/kut-prototip
S=${KUT_DENEME:-C:/Users/User/AppData/Local/Temp/kut_gorunus}; G=${KUT_OYUN:-C:/Users/User/AppData/Local/Temp/kut_ses/gorunus_1}
D=$P/design/ui/preview/kul_bozkiri/gorunus_2/1/araclar/deneme; V=$S/kut_demo_g1; mkdir -p $S/bak $S/film $V
cek() { nice -n 10 powershell -NoProfile -ExecutionPolicy Bypass -File $G/tools/film_gizli.ps1 -Proje $G -Sahne res://tools/$1.tscn -Film $2 -Veri $V -Ek "$3" -Sure ${4:-110}; }
