# Baltalı savunma ve geri çevirme v1 (28 Aralık 2026)
Kaynak: `kaynak/kormos_savunma_v1.mp4` (İndirilenler: `gemini_generated_video_c3012b8c.mp4`). Kareler `savunma_kare/`, gövde ve efekt `savunma_katman/` (`savunma_ayir.py`).
Seçenekler (`kormos_savunma_yanyana.gif`): 1 TEK EL `savunma_goster.py` (kuruluş 4-12, duruş 14-52, sekme 88, itme 107-114). 2 İKİ EL `savunma_iki_el_goster.py` (kuruluş 4,6,126,124,122; duruş 120,118; sekme 124,126; itme 108-116). İkisinde de sonra balta vuruşu 12-46; sekmeden karşılığın değmesine .58 sn (oyunda .5: kaldırma biraz hızlanır), parry yeme v2.
İyi: kişi aynı, ayaklar yerinde, geri itme çok güçlü, balta vuruşuna düzgün bağlanıyor.
Zayıf: videodaki duruşta ön el baltayı bırakıp havada açık duruyor ("dur" der gibi) ve boştaki duruşa yakın: oyuncu savunduğunu geç anlar. 2 bunu çözer ama duruşu yalnız 118-120'den: neredeyse kıpırtısız (en çok 1,2 sn sürer), balta oyuncuya doğru uzanır. 88-91'de ok gibi bir şey ve arkasındaki kıvılcımda gövdede turuncu ışık var: 89-106 gövdeleri kullanılmaz; kıvılcım 92-104'ten, .62 boy.
Şef'in önerisi: 2.
Durum: soruldu, cevap en altta.

## İki el, 2. tur (28 Aralık; kullanıcı: "iki elli tam olmamıs gibi tekrar düzeltirmnisn")
1. turun hataları (kare seçimi Şef'in): 122-126'da ön el açık, baltayı kuruluşta ve tam darbe anında bırakıyordu; savunma ile itme aynı duruştu, itme okunmuyordu; kıvılcımın ortasında baltanın koyu artığı vardı.
Yeni diziliş (`savunma_iki_el_2_goster.py`, `kormos_savunma_v2_iki_el.gif`), yalnız iki elin sapta olduğu kareler: kuruluş 4,5,6,7,109,121 (.12) -> duruş 121,120,119,118 gidip gelir -> darbe 121 donar (.04) -> geri esner 109,7,6 (.08) -> iter 7,109,110,111,112,114,116 (.15) -> 109,7 üzerinden balta vuruşu 14-32. Kıvılcım yalnız sıcak ve parlak noktalar.
Zayıf: duruş kısa bir itme anından alındığı için az kıpırdar; 7 ile 109 arasında gövde tek karede öne geçer (hızlı, itişe yakışıyor). Yine beğenilmezse çözüm yeni video: savunma duruşunda iki elin de sapta olması istenir.
Durum: soruldu, cevap en altta.

## SEÇİLDİ: 1, TEK EL (28 Aralık 2026)
Kullanıcı düzeltilmiş iki elliyi de gördükten sonra: "tek elli olan olsun". Diziliş `savunma_goster.py`: kuruluş 4-12, duruş 14-52 (video 14-88 arası döngüye uygun, nefes var), sekme 88, itme 107-114, sonra balta vuruşu. Oyuna koyarken: kıvılcımın koyu artığı `savunma_iki_el_2_goster.py`'deki `sicak` ile temizlenir; 107-108'de gövdede kalan köz lekesine bakılır. İki elli denemeler silinmez.
