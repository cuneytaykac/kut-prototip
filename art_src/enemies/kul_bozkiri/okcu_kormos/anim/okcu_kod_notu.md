**Oyuna alınacak dört klasör (Şef onayı, 23 Aralık; `art_src/enemies/kul_bozkiri/okcu_kormos/` altında):** `anim/saldiri_v3_339/`, `anim/bekleme_v2_339/`, `anim/darbe_v2_339/`, `anim/yurume_v1b_339/`. Eski sürümler (`saldiri_v1/v2`, `bekleme_v1`, `darbe_v1`, `yurume_v1`) kullanılmaz.

# Okçu Körmös: kod notu (23 Aralık, kredisiz; Şef uygun buldu, oyuna bağlama Kodlama'nın)

Sayılar `okcu_kod_notu.json`'da. Betikler: `tools/okcu_video_cevir.py` (çeviri) ve `tools/okcu_saldiri_v3.py` (saldırı v3: yay temizliği; bekleme v2, darbe v2). Eski `okcu_saldiri_v2.py` ve çıktıları duruyor.

**Ortak:**
- Tuval 539 × 411, zemin satırı 371, kök x 266. Kaynak 339 ölçeğinde; oyunda yarısı (1080p). 1 birim = 8 kaynak px.
- Bütün kliplerde yay aşağıda. v12'nin dik yayı yalnız tasarım resminde kalıyor.

**Gövde ölçüsü:**
- Ayakta (saldırı 91, bekleme): börk ucundan zemine 340 px (42,5 birim); kutu x 127–354.
- Diz çökük (saldırı 40, gerili): 264 px (33 birim); kutu x 18–382, yay ve ok dahil.

**Okun çıktığı nokta:** gerili karede (40) okun ucu, köke göre x −248, zeminden 220 px yukarıda.
- Birimle: 31 önde, 27,5 yukarıda.
- Plan 19,5 birimi (bel hizası) istemişti. Video oku omuz hizasında tutuyor: resimdeki ok 8 birim yukarıda.
- KARAR (Şef, 23 Aralık): ok resimde çıktığı yerden uçar, zeminden 27,5 birim. Çırağın vurulabilir yeri 1–29 birim, zıplaması 48: üstünden atlanır, göğse gelir. Vuruş kutusunu Kodlama aşağı doğru payla kurar.
- `tasarim.md` "bel hizası" diyor; o satırı Şef kullanıcıya soracak, belge değişmedi.

**Klipler:**

| Klip | Kareler | Süre | Döngü | Not |
|---|---|---|---|---|
| bekleme | `bekleme_v2_339/00–07` | 200, 220, 220, 240, 240, 240, 240, 200 = 1.800 ms | evet | 0 ve 7 saldırının 91. karesiyle aynı; börk 2 px, omuz 3 px iner |
| yürüyüş | `yurume_v1b_339/056–083` | 28 × 42 = 1.176 ms | evet | Bir döngü iki adım. Kök her karede kalça ortası, zemin en alt çizme. **Beklemeden sonra 58. kareden başlar** (yay ucu farkı 11 px; 56'dan 18 px), sonra 83'ten 56'ya döner |
| saldırı | `saldiri_v3_339/` 20, 23, 26, 29, 32, 35 (6 × 70); 40 (380) | hazırlık 800 ms | hayır | Göz ışığı 350. ms'de yanar (atıştan 450 ms önce) |
| | 66 (60) | atış | | Ok bu karede kodda çıkar; göz söner |
| | 68, 70, 72 (3 × 60), 76 (110) | ceza 290 ms | | |
| | 79, 81, 87, 89, 91 (5 × 70) | kalkış 350 ms | | 91 = bekleme 0. 89 bu hâliyle kalır (Şef) |
| darbe | `darbe_v2_339/00–03` | 60, 120, 60, 60 = 300 ms | hayır | 0 irkilme; 1 en açık kare, bekletme ve ölüm (`AshDissolve`) buna |

Toplam saldırı 1.500 ms.

**Göz ışığı:** resimde yok; ayrı katman. Saldırıda 350. ms'de (35. kare) yanar, atışta (66) söner. Yandığı kareler 35 ve 40. Yerler gözle ölçüldü, köke göre:

| Kare | Kaynak px | Köke göre px | Birim (önde, yukarı) | Not |
|---|---|---|---|---|
| 35 | 241, 159 | −25, −212 | 3,1, 26,5 | göz çukuru açıkta |
| 40 (gerili) | 249, 158 | −17, −213 | 2,1, 26,6 | gözün önünü germe kolu örtüyor; ışık börk altındaki yarığın ön ucunda |

**Ok efekti (karar: kullanıcı "Bizimki olsun"; ElevenLabs'te ok üretilmez):**
- Yerel piksel çizim, klasör `art_src/enemies/kul_bozkiri/okcu_kormos/ok_efekt/`. Betik `tools/okcu_ok_efekt.py`.
- `ok_ince_*`, `ok_referans_2048.png` ve `ok_efekt_sayfa.png` yalnız deneme ve karşılaştırma; oyuna girmez.
- Boy: ok 80 kaynak px = 10 birim. Okçuyla aynı ölçek, oyunda yarısı: 1080p'de 40 px.
- Hepsi ucu SOLA bakar (okçunun yüzü sola). Sağa atışta yatay çevrilir.

| Dosya | Boyut (px) | Uç | Dip / öbür uç | Not |
|---|---|---|---|---|
| `ok_ucan.png` | 81 × 9 | 0, 4 | 80, 4 (tüyün sonu) | Uçan ok. Kök uç: ok çıkış noktasından (kod notu yukarıda) bu nokta çıkar |
| `ok_kirik_on.png` | 34 × 17 | 0, 14 | 33, 0 (kırık ucu) | Parry'de kırılan okun ön parçası, eğik |
| `ok_kirik_arka.png` | 41 × 28 | 0, 0 (kırık ucu) | 40, 20 (tüyün sonu) | Arka parça, eğik |
| `ok_sapli.png` | 49 × 40 | 1, 39 (yere girdiği yer; uç gömülü) | 43, 0 (tüyün sonu) | Yere saplı ok. Kökü zemin satırına oturur |

Noktalar resmin sol üstüne göre (x, y). Kırık parçaların kökü kırık ucudur; ikisi parry noktasında aynı yerden ayrılır.

**Okunurluk önerisi (Kodlama için; altın ovada ok zor seçiliyor):**
- Arkasında parlak ve kısa iz: okun dip ucundan geriye 1–1,5 ok boyu (40–60 px, 1080p). Önde parlak, sona doğru saydamlaşır; 2–3 px kalınlık.
- İz rengi düşmanın turkuazı: Körmös göz ışığı katmanındaki ton, çekirdek `#26BEC4` (38, 190, 196), parlak `#BEFFFA` (190, 255, 250). Çırağın ateşi turuncu-sarı; turkuaz onunla karışmaz. Turkuaz zaten "içinden dash, parry karşılar" işareti.
- 1 px koyu dış çizgi: okun çevresine `#0E1214` (14, 18, 20), v12'nin dış çizgisi. Altın zemin üstünde gövdeyi ayırır. Resme gömmeden kodla ya da ayrı katmanla.
- Atıştan önce ıslık: tasarımdaki kısa, pes ıslık. Gerili bekleyişte (40. kare, 420–800 ms) başlar; okçu ekran dışındayken de duyulur.
- Parry'de kıvılcım: ok kırıldığı noktada kısa çelik kıvılcımı. Çırağın ateşi değil, soğuk beyaz-turkuaz; kırık iki parça oradan düşer.
