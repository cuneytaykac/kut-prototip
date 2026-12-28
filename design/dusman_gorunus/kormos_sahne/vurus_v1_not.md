# Baltalı vuruş v1 (28 Aralık 2026, gece yarısı)
Kaynak: `kaynak/kormos_vurus_v1.mp4` (240 kare). Kareler `vurus_kare/` (10-106), temizlenenler `vurus_temiz/` (`vurus_temizle.py`, `vurus_sil.txt`). Oyunda: `kormos_vurus_v1.gif` (`vurus_goster.py`).
Diziliş: kaldırma 10-32 (.45), donma 33-37 (.15), vuruş 41,44,46,47 (oyunda .10; GIF'te 30 ms adımla .12), takılı 48-72 (.60), sökme 74-90 (.20), duruşa dönüş 92-106 (~.27; oyundaki bekleme .20'ye sığdırılacak). Videoda ikinci bir vuruş var (183-230): baltayı arkaya götürmeden vuruyor, daha zayıf, kullanılmaz.
İyi: beden gerilir ve bütün gövdeyle iner; ayaklar yerinde; balta yere saplanır, eğik kalır; ilk ve son duruş aynı; kişi aynı.
Kusurlar ve çözüm: figür büyük gelmiş (500 px, yani küçük ek resim büyük olasılıkla kullanılmamış): 22-27 ve 42-43'te balta ucu kadrajdan taşıyor; 23 ve 25, 28. karedeki baltayla tamamlandı, 42-43 kullanılmıyor. Çizilmiş açık yeşil iz silindi. Bilekteki kopuk zincir 30-46'da havada uçuyor ve baltaya yapışıyor: silindi (o karelerde zincir yok; oyunda zincir ayrı parça olabilir ya da baştan sona çıkarılır).
Kalan: 40. karede sapta küçük kopukluk (kullanılmıyor); balta gövdeden ~38 birime uzanıyor, oyundaki menzil 40: koyarken eşitlenmeli.
Durum: iziyle birlikte seçilmiş sayıldı (28 Aralık; kullanıcı izli hâli gördükten sonra: "bak bu tarz şeyler oyunu zenginleştiren şeyler"). Açık "evet" yok, itiraz gelirse açılır.

## İz geri geldi (28 Aralık)
Kullanıcı: "ucundaki izi neden kaldıurdın ki", "baltayı indiriken kaldırma ben bunu görmek istiyorum oyunda". KARAR: videodaki vuruş izi oyunda olacak.
`vurus_izi/` (40-50): videodan çözülen AYRI katman, sıcak beyaz (`vurus_izi.py`); parlaklığı `vurus_goster.py` artırıyor. Dizi: vuruş 41,43,44,45,46,47; iz 48-49'da sönerek kalır. Gösterim `kormos_vurus_v1_izli.gif`. 42-43'ün balta ucu da tamamlandı.
