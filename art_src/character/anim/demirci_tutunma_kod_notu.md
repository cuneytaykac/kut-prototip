> ESKİ: klip yenilendi, güncel not `demirci_tutunma2_kod_notu.md`.

# Engele tutunup çıkma: kod oturumu için not (19 Aralık 2026)

Klip paketlendi: `ledge_climb` (tek klip, döngüsüz, 10 kare, 300 ms). Kaynak: `demirci_ledge_climb_katman/`. Animatöre ve oyuncu koduna bağlı DEĞİL; Godot'da içe aktarma ve oyunda sınama yapılmadı.
Ölçüler dünya birimi (8 kaynak pikseli = 1 birim), engelin üst ön köşesine göre, sağa bakarken; x içeri doğru artı, y yukarı doğru eksi. Sola çıkışta x ters çevrilir. Yeniden ölçmek için: `tools/demirci_tutunma_olc.py`.

## Kök ve taşıma
- **Klibin kökü bütün karelerde aynı noktadır: köşe + (9,9, 0)**, yani bitişte engelin üstünde durulan yer. Yolculuk karelerin içinde çizilidir.
- Öneri: çıkış başlayınca görseli `köşe + (9,9 × yön, 0)` noktasına sabitle, klibi oynat; bitince oyuncunun gövdesi de o noktada olsun. Çarpışma kutusu 14 birim geniş, bu noktada köşeden 2,9 birim içeride kalır, kenardan sarkmaz. Görsel ayrıca kare kare taşınmaz, taşınırsa hareket iki kez eklenir.
- Çıkış boyunca yerçekimi ve yürüme kapalı, gövde engele takılmamalı. Kamera sıçramasın diye gövde 300 ms içinde hedefe yumuşak taşınabilir; görsel bundan etkilenmemeli.
- Engel düz ve dik kenarlı olmalı: 22–51. karelerde bacağın engelin arkasında kalan kısmı düz kesiktir. Görsel 1 birim kayarsa kesik yer görünür.

## Tutunma ne zaman başlar
- İlk karede gövde kökü köşeye göre (−2,5, +15,7): köşe ayağın yaklaşık 16 birim üstündeyken başlarsa geçiş en temizdir. Duvara dayanan oyuncunun kökü x = −7'dedir; aradaki 4,5 birim ilk karede (40 ms) kapatılır, GIF'te böyle yapıldı.
- 10–22 birim aralığı denenebilir; daha uzak başlangıçta sıçrama büyür. Aralık önerim, oyunda denenmedi.
- Üstte ayakta duracak boşluk (30 birim) yoksa çıkış başlamamalı.

## Kareler
"Gövde kökü": başın yerinden hesaplanan, ayakta olsa ayağının geleceği nokta. Görseli taşımak için değil, gövdeyi (çarpışma kutusunu) çizime uydurmak istenirse kullanılır.

| Kare | Video | Süre ms | Ne oluyor | Gövde kökü x, y | Bir öncekine göre kayma | En alt ayak y |
|---|---|---|---|---|---|---|
| 0 | 16 | 40 | uzanış, boş el yukarıda (8,9, −27,9) | −2,5, 15,7 | – | 20,6 |
| 1 | 22 | 25 | kenara varış | 3,1, 17,5 | 5,6, 1,8 | 23,4 |
| 2 | 26 | 45 | **tutunma**: göğüs kenarda, kılıçlı el engelin üstünde (8,4..11,1, 0) | 9,6, 26,0 | 6,5, 8,5 | 23,6 |
| 3 | 34 | 30 | çekiş | 11,1, 20,5 | 1,5, −5,5 | 18,8 |
| 4 | 42 | 35 | kollar düz | 14,4, 18,4 | 3,3, −2,1 | 17,4 |
| 5 | 47 | 25 | diz atma | 17,0, 18,2 | 2,6, −0,2 | 9,4 |
| 6 | 51 | 30 | diz üstte | 16,9, 17,4 | −0,1, −0,8 | 4,0 |
| 7 | 63 | 25 | kılıcı kaldırır | 17,7, 11,2 | 0,8, −6,2 | 2,1 |
| 8 | 67 | 25 | doğrulma | 17,1, 3,3 | −0,6, −7,9 | 0 |
| 9 | 71 | 20 | ayakta | 14,8, −0,9 | −2,3, −4,2 | 0 |

## Çıkıştan sonra
- 8. kareden (255 ms) başlayarak hareket, zıplama ve dash girdisi kabul edilebilir: iki ayak da engelin üstünde.
- Koşuya geçiş daha iyi, çünkü son karede baş köke göre 4,9 birim önde. Beklemeye geçişte baş ekranda yaklaşık 20 px geri atlar ve kılıç elden kına geçer (çekme ve sokma hareketi yok, öteki vuruşlarda da böyle).
- Tutunma anında (65 ms) hafif toz ve kısa bir ses, varışta ayak tozu iyi gelir; çizimde yok.
