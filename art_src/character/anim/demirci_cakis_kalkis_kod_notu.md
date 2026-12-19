# Yere çakıştan ayağa kalkış: kod oturumu için not (19 Aralık 2026)

Yeni klip `plunge_rec` pakette: 4 kare, 150 ms, döngüsüz. Öteki kliplerin görselleri ve süreleri değişmedi. Kod bağlanmadı; Godot'da içe aktarma ve sınama YAPILMADI. Üretim yok, 0 kredi.

| Kare | Kaynak | ms | Baş köke göre (px) | Başın adımı (ekran px) |
|---|---|---|---|---|
| – | `plunge_land` son karesi | 120 | 78, −136 | – |
| 0 | kombo videosu 48 | 35 | 68, −203 | −5, −33 |
| 1 | kombo 54 | 35 | 54, −220 | −7, −9 |
| 2 | kombo 56 | 35 | 35, −236 | −9, −8 |
| 3 | darbe videosu 28 | 45 | 21, −249 | −7, −6 |
| – | `idle` ilk karesi | – | −6, −269 | −13, −10 |

## Bağlama
- `plunge_land` bitince, oyuncu hâlâ duruyorsa `plunge_rec`, o da bitince `idle`. Yeri: `player_animator.gd`, `_show_ground_move` içindeki `plunge_land` dalı.
- Yürüme, zıplama, dash ve vuruş `plunge_rec`'i her karede kesebilir; çarpışın kilidi (`player_slam.tres`, 80 + 120 ms) değişmez. Klip oyuncuyu bekletmez, yalnız duran oyuncuda görünür.
- Çakış 490 ms, kalkışla 640 ms sürer. Uzun gelirse `plunge_land`'in 120 ms'lik son karesi kısaltılabilir; karar Şef'in.
- `plunge_land`'e eklenmedi: ayrı klip olunca çakışın süreleri, isabet karesi ve sınamaları aynı kalıyor.
- Paketi denetleyen `tools/check_player_effects.gd` (1167. satır) klip adlarını sayıyor; `plunge_rec`'in oraya eklenmesi gerekip gerekmediğine kod oturumu bakmalı.

## Kare seçimi
- Önceki aday hava 32 + darbe 28'di. Hava 32 kullanılmadı: ayaklar bir karede toplanıyor, baş yalnız 20 px kalkıp sonra 60 px sıçrıyor, alnında silinecek kurdele var.
- 48, 54, 56 daha iyi: iki ayak çakıştaki yerinde, gövde yerden kılıcı çekip doğruluyor. Bunlar 3. vuruşun toparlanmasının (`attack_3_rec`) ilk üç karesidir, aynen alındı.
- 28 yeni katmanlandı; kare BÜTÜN hâlinde köke göre 45 px öne alındı (basan ayak beklemedeki yakın ayağın yerine gelsin diye). Parça oynatılmadı, hiçbir piksel silinmedi.

## Kılıç
Çakışta ve dört karede elde. `idle`'a geçerken bir karede kına girer; arada sokma karesi yok. Öteki vuruşların beklemeye dönüşündeki atlamanın aynısı.

## "Güzel his" listesi
| Madde | Sonuç |
|---|---|
| a. Siluet | Kısmen: kılıç hep gövdenin dışında ve duruş okunuyor, ama ilk üç kare 3. vuruşun toparlanmasıyla aynı |
| b. Üç aşama | Uygulanmaz: geçiş hareketi |
| c. Ağırlık | Karşılıyor: önce gövde kalkar, sonra ayak toplanır |
| d. Zamanlama | Oyunda bakılmadı; 150 ms, kesilebilir olması koda bağlı |
| e. Oyunun desteği | Oyunda bakılmadı; kalkışta efekt gerekmez |
| f. Tutarlılık | Kısmen: namlu 102–108 px (çakışta 106); baş çakışa göre ilk üç karede %1–3 küçük, 28'de %2 büyük (boyca); 28'de yüz biraz bulanık |

Kalan kusurlar: ilk adım en büyüğü (baş ekranda 33 px yükselir, iki elden tek ele geçilir); 28'de öndeki ayak kalkık ve basan ayak 35 ms içinde öne gelir; kuşak 28'de geriye savrulur, beklemede düz iner.

## Denetim
Her karenin 13 katmanı videonun inmiş karesiyle birebir aynı (0 farklı piksel). Paketten geri kurulan 4 kare kaynakla aynı. Betikler: `tools/demirci_cakis_kalkis_katman.py`, `tools/demirci_cakis_kalkis_onizleme.py`. Etiket denetimi: `demirci_cakis_kalkis_etiket.png`. GIF'te solda şimdiki hâl, sağda kalkışlı; oyundan çekim değil.
