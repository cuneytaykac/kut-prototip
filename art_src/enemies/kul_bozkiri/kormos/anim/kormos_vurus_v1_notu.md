# Körmös balta vuruşu v1: sonuç ve Kodlama notu

20 Aralık 2026. Video `kormos_vurus_v1.mp4` (tek çağrı). **Durum (20 Aralık 2026): kullanıcı kabul etti, oyunda (test odası).** Kabul sözü: "Oyuna al". Sonra üç küçük düzeltme yapıldı (aşağıda). Geçiş v2 de oyunda.
Bakılacaklar: `kormos_vurus_v1.gif` (oyun hızı ve yarı hız), `kormos_vurus_v1_serit.png` (üstte video, altta işlenmiş), `kormos_vurus_v1_bas.png`, `kormos_gecis_v2.gif`.

## Kabulden sonraki düzeltmeler (20 Aralık, kredisiz)

Önce/sonra: `kormos_vurus_v1_duzeltme.png`. Eski kareler: `yedek_duzeltme_oncesi/`. Dosya adları ve yerleri aynı.

- **Balta ağzı (6–11):** toprağın yediği alt kenar, aynı videonun 80. karesindeki temiz yarım ayla tamamlandı. Ağız artık zemin çizgisinin en çok 13 px (6 ekran pikseli) altına iniyor: yere saplanmış gibi.
- **Kuşak (üç set):** laciverdi palete indirme yutmuştu. Yeri ham videodaki maviden bulundu, rengi v6'nın tonlarına çekildi. Yürüyüş ve geçişte başka hiçbir piksel değişmedi, biçim aynı.
- **Boyun (6–11):** çene altı düz gölge tonu.
- **Kürk (6):** 7. karedeki gibi yatık.

## Kabul maddeleri

| | Madde | Sonuç |
|---|---|---|
| 1 | En üst, isabet ve saplı kare temiz | **Evet.** Tek ağız, iki el sapta, kadrajda |
| 2 | Göğüs görünür, omuzluk sağda | **Evet**, saplı karelerde göğüs öne eğik, az görünür |
| 3 | Balta en az 36 birim öne uzanır | **Evet:** isabet 38,1, saplı 38,1–38,4 (hedef 40, eksik yaklaşık 2) |
| 4 | Baş 15 dereceden az eğik, yüz açık | **Evet:** temiz ölçülen karelerde en çok 5 derece. 3–5. karelerde kol başın bir kenarını örter |
| 5 | Son kare duruşla en çok 4 px farklı | **Evet:** 2 px içinde |
| 6 | Siyah gölgeden okunur | **Evet:** "balta tepede" ve "balta indi" ayrı |

Balta boyu (topuzdan uca, gözle ölçüldü): duruşta 293 px, karelerde 253–314 (−%14 ile +%7); isabette yaklaşık 276 (−%6). En kısa hâli en üst karede, baltanın geriye yattığı anda.

## Kareler

`vurus_kare/00–13.png`, tuval 640×640. Hepsi aynı ölçekte ve tek sabit yerde; ayağa tek tek hizalama yok. Bilgi: `vurus.json`.

| Kare | Video | Süre (ms) | |
|---|---|---|---|
| 0–4 | 5, 8, 11, 12, 18 | 90'ar | kaldırış |
| 5 | 30 | 150 | en üst, donar |
| 6, 7 | 45, 46 | 50'şer | **6 = isabet (600. ms)** |
| 8, 9, 10 | 48, 56, 72 | 100, 350, 150 | saplı, açık |
| 11, 12, 13 | 76, 80, 86 | 67, 67, 66 | söker, duruşa döner |

Yapılanlar: yürüyüş v4 ile aynı keskinlik ve palet; videonun başı yerine v6 başı, her karede aynı resim, dönme yok, önünden geçen kol üstte kalır. Toprak parçaları silindi.

## Kusurlar

- **İnişin ara karesi yok.** Videoda balta tepeden yere iki karede iniyor: 43'te kol yüzü örtüyor ve bulanık, 44'te beyaz iz var. Oyunda 5'ten 6'ya doğrudan geçilir; aradaki yol, oyunun çizeceği balta iziyle okunur.
- İsabet karesinde balta zaten yerde, çırağın ayak hizasında. Plan "önde, uzanmış" istiyordu. Vuruş alanı 45 birim yüksek: zıplayan oyuncu baltayı görmeden vurulabilir. Oyunda bakılmalı.
- Videodaki yüz (gözü gölgeli, etli) v6'dan daha az kafatası gibi. Karar gereği v6 başı kondu.

## Kodlama'ya verilen not (uygulandı; güncel hâli `design/kod/DEVIR.md`)

1. `vurus.json`: `zemin_y` 617, `govde_orta_x` 346, `v6_kayma` (76, 246). v6 duruş resmi bu kaymayla aynı tuvale oturur.
2. Çizim 2 kat küçülürken hücre kenarı bütün karelerde aynı kalsın; kare başına kaydırma yok.
3. Kodda vuruşta resmi öne iten `strike_shift` (7 birim) ve eğme **kaldırılmalı**; hamle karelerde var.
4. Göz ışığı `vurus_goz_isik/00–13.png`, kolun örttüğü yer kesik. 0–7. karelerde yanar.
5. Balta izi, toz ve sarsıntı karelerde yok; oyunda çizilir. **İz için önerilen yay** (`vurus.json` içinde `balta_izi`, tuval koordinatı; videonun ara karelerinden gözle ölçüldü, ±5 px):
   - **Tepe (5. kare):** kesen kenar (555, 315), sapın bittiği yer (519, 346).
   - **Yer (6. kare):** kesen kenar (76, 628), sapın bittiği yer (76, 564).
   - **Kesen kenarın yolu:** (555, 315) → (458, 180) → (292, 150) → (200, 200) → (86, 310) → (40, 423) → (40, 572) → (76, 628). Noktalardan yumuşak eğri geçsin.
   - **Zaman:** iz 570. ms'de başlar, 600. ms'de (isabet) yere varır, sonra söner. Balta resmi 600'e kadar tepede durur; iz aradaki boşluğu kapatır.
6. Vuruş iki yöne de aynalanır; gövde ortası kökte kalmalı.

## Yürüyüşten duruşa geçiş

`gecis_kare_v2/` 74, 76 … 88 (8 kare, 56 ms), göz ışığı `gecis_goz_isik_v2/`, bilgi `gecis_v2.json`. Çizim ve baş yürüyüş v4 gibi. Sağ zincirin uçan ucu 76–84'te silindi; kısa bir parçası kelepçede kalır.

- Yalnız yürüyüşün başına (50. kare) gelince girilir: 73'ten sonra 74. Durma en çok bir tur, 0,68 sn bekler.
- `yol_px`: kareden sonrakine geçerken gövdenin ilerlemesi. Toplam 149 px = 18,6 birim, 448 ms. Uygulanmazsa basan ayak kayar.
- `zemin_y` 383'ten 371'e yumuşak iner (yürüyüşün ve duruşun zemin satırları).
- Yürürken vuruşa girişte bu kareler gerekmez.

Betikler: `tools/kormos_vurus_kare.py`, `kormos_vurus_bas.py`, `kormos_vurus_v1.py`, `kormos_vurus_sayfa_v1.py`, `kormos_gecis_v2.py`.
`tools/kormos_kusak.py` (kuşak rengi), `kormos_duzeltme_sayfa.py`. **Sıra önemli:** `kormos_vurus_v1.py` kareleri kuşaksız yazar; ardından her zaman `kormos_kusak.py yaz`. `kormos_yurume_v4.py kare` ya da `kormos_gecis_v2.py` yeniden koşarsa kuşak yine grileşir; ardından aynı komut gerekir.
