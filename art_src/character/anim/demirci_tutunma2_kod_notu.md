# Elle asılıp çıkma: kod oturumu için not (19 Aralık 2026)

`ledge_climb` YENİLENDİ ve pakete girdi: 11 kare, 365 ms, döngüsüz. Eski klip kaynakta `demirci_ledge_climb_katman_v1/` (10 kare, 300 ms); eski not `demirci_tutunma_kod_notu.md`. Godot'da içe aktarma ve oyunda sınama YAPILMADI.
**Kod eski sayılarla kaldığı sürece yeni klip yanlış yerden başlar; aşağıdaki değerler birlikte girmeli.** Birim: dünya (8 kaynak pikseli), köşeye göre, sağa bakarken; y aşağı artı.

## `player_ledge_climb.gd` için öneriler
| Ayar | Şimdi | Öneri | Neden |
|---|---|---|---|
| `min_height` | 10 | 36 | Düşerken köşeyi geçince tutunur |
| `max_height` | 22 | 46 | Asılı karede köşe ayağın 45,6 üstünde; tam burada tutunursa görsel kaymaz |
| `max_rise_speed` | 60 | 270 (fiilen kapalı) | Köşe 46'ya yükselirken gelir; 60 kalırsa 84'lük engelde ilk anda değil, tepeye yakın tutunur ve görsel zıplar |
| `first_pose` | (−2,5, 15,7) | (−3,4, 45,6) | Asılı karedeki gövde |
| `stand_inset` | 9,9 | 9,9 | Aynı: klibin kökü bütün karelerde köşe + (9,9, 0) |
| `climb_time` | 0,30 | 0,365 | Klibin süresi |
| `input_time` | 0,255 | 0,320 | 9. kare: iki ayak da üstte |
| `grab_time` | 0,065 | 0,02 | Eller daha ilk karede kenarda |
| `body_time` | 0,23 | 0,295 | 8. kare: ayak üste basar |
| `blend_time` | 0,04 | 0,06 | İlk karenin süresi |
| `min_wall_height` | 24 | 48 | Asılı karede alt çizme köşenin 47 birim altında; kısa duvarda çizme yere girer |

- Erişim: zıplama 48 birim, köşe en çok 46 üstte; kâğıt üstünde 94 birime kadar engele çıkılır (eskiden 70). Rahat üst sınır ~90.
- 48 birimden alçak duvarda tutunma hiç olmaz; 48 birimlik zıplama onları zaten aşar.
- `try_start` yalnız havadayken çağrılıyor (`player.gd:181`), yerde yürürken tutunma olmaz.
- Yakın kol ve diz köşeden 5,4 birim içeride, engelin ÖNÜNDE çizilir: 0–2. karelerde oyuncu karoların önünde görünmeli.
- 3–7. karelerde bacağın engel arkasında kalan yeri düz kesiktir (eski klipteki gibi); görsel kaymamalı.

## Kareler
"Gövde kökü": ayakta olsa ayağının geleceği nokta (asılıda kuşaktan, ötekilerde baştan ölçüldü).

| Kare | Kaynak | ms | Başlangıç | Ne oluyor | Gövde kökü x, y | Kayma x, y |
|---|---|---|---|---|---|---|
| 0 | resim | 60 | 0 | iki elle asılı | −3,4, 45,6 | – |
| 1 | zıplama 20 | 45 | 60 | çekiş, yumruklar alın hizasında | −4,9, 34,3 | −1,5, −11,3 |
| 2 | zıplama 22 | 35 | 105 | çene kenarın üstünde | −4,3, 30,0 | 0,6, −4,4 |
| 3 | tutunma 26 | 40 | 140 | göğüs kenarda | 9,6, 26,0 | **13,9**, −3,9 |
| 4 | 34 | 30 | 180 | itiş | 11,1, 20,5 | 1,5, −5,6 |
| 5 | 42 | 30 | 210 | kollar düz | 14,4, 18,4 | 3,3, −2,1 |
| 6 | 47 | 25 | 240 | diz atma | 17,0, 18,2 | 2,6, −0,2 |
| 7 | 51 | 30 | 265 | diz üstte | 16,9, 17,4 | −0,1, −0,8 |
| 8 | 63 | 25 | 295 | kılıcı kaldırır, ayak üstte | 17,7, 11,2 | 0,8, −6,2 |
| 9 | 67 | 25 | 320 | doğrulma | 17,1, 3,3 | −0,6, −7,9 |
| 10 | 71 | 20 | 345 | ayakta | 14,8, −0,9 | −2,3, −4,2 |

1 ve 2 zıplama videosunun gerçek kareleridir (`demirci_jump_v1.mp4`), bütün hâlinde köşeye oturtuldu. Olmasalardı 0 → 3 arasında gövde 20 birim (ekranda 78 px) yukarı, 13 birim öne atlardı.

## Dürüst değerlendirme: kopuk mu?
- **Asılıdan çekişe (0 → 1 → 2): kopuk değil.** Bel hizası tutuyor, gövde basamak basamak yükseliyor.
- **2 → 3: tek kopuk yer.** Baş öne 14 birim (56 px) atlar ve kılıç kından bir karede eline geçer. 40 ms içinde geçtiği için oyun hızında hızlı bir atılış gibi okunması beklenir; yavaş GIF'te açıkça görünür. Eldeki karelerle kapanmıyor, yeni video ister.
- Küçükler: asılı karede çizgi daha kalın ve siyah, doku az; baş beklemeden %15 büyük ölçülüyor (baş kalkık, ense dahil; öteki çıkış kareleri %13–18). Uzak ve yakın el 14 px farklı yükseklikte; 0 → 1'de yakın ve uzak elin yeri değişiyor. 1–3 ve 5'te Kor kolun arkasında.

## "Güzel his" listesi
| Madde | Sonuç |
|---|---|
| a. Siluet | Karşılıyor: asılı duruş ve göğüs kenarda gölgeden okunur. 1 ve 2 kısmen: kollar gövdeye yakın |
| b. Üç aşama | Kısmen: asılma (gerilme) ve çekiş var, vuruş olmadığı için isabet uygulanmaz; varışta tutulan duruş yok |
| c. Ağırlık | Kısmen: kollar gergin, bacak sarkık; kenara yakalanınca aşağı esneme yok |
| d. Zamanlama | Oyunda bakılmadı. 320 ms'den sonra girdi kabul edilebilir; eskisinden 65 ms uzun |
| e. Oyunun desteği | Oyunda bakılmadı. Tutunma anında ve varışta toz önerilir |
| f. Tutarlılık | Kısmen: renkler palete oturtuldu; kılıç 2 → 3'te birden ele geçer |

## Denetim
Her karenin 13 katmanı kareyle birebir aynı. Paketten geri kurulan 11 kare kaynakla aynı. Pakette yalnız `ledge_climb` görselleri, `clips/ledge_climb.tres` ve katman `.tres` dosyalarındaki `ledge_climb` satırları değişti. Silinenler: bloğun çizgisi ve zıplama 20'de iki bacak arası ile benzeri zemin artığı (41 piksel).
Betikler: `tools/demirci_tutunma2_katman.py`, `tools/demirci_tutunma2_onizleme.py`. GIF'te blok 84 birim, tutunma zıplamanın 200. ms'sinde.
