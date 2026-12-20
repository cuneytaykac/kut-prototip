# Körmös yürüyüşü: neden robotik, ne değişti

**Geçerli kareler: `yurume_kare_v4/`** (v3 = deneme E, eski hâl). 20 Aralık 2026, kredisiz. Kullanıcı: "yürüyüş sanki biraz robotik, ana karakter öyle değil". E'yi gördü: "az titreme iyi, ama kafa çok titriyor". v4 bunun düzeltmesi. **Durum (20 Aralık 2026): kullanıcı kabul etti, oyunda (test odası).**
Karşılaştırma: `kormos_robot_karsilastirma.gif` (A–E ve çırak), `kormos_robot_once_sonra.gif`, eğri `kormos_robot_bob.png`. Betikler `tools/kormos_robot.py` (ölçüm), `tools/kormos_yurume_v3.py` (denemeler), `tools/kormos_yurume_v4.py` (geçerli kareler). Önce/sonra: `kormos_yurume_v4.gif`.

## Teşhis

| Şüpheli | Ölçüm | Etki |
|---|---|---|
| Zemin hizası | Videoda baş bir turda iki eşit dalgayla 10 px inip çıkar. Her kare basan ayağa hizalanınca tek, kırık bir dalga kalıyor: baş bir süre düz duruyor, sonra bir karede 9 px (4,5 ekran px) düşüyor; toplam 15 px | **En büyük** |
| Zamanlama | 24 kareden 8'i atıldı; kalanlar 45 birim/sn'de sırayla 31/62 ms, ikinci adımda 26/51 ms duruyor. Çırak ortalama 25 ms, hepsi eşit | **Büyük** |
| Videonun kendisi | Baş göğse kilitli: ayrışma yatayda en çok 3, dikeyde 1 px; baş eğimi 1 derecenin altında. Arka el 37 px, balta göğse göre birkaç px oynuyor. Üst gövde kare ortalamasından 15,3 sapıyor, çırakta 19,0 | Orta; yerelde tam düzelmez |
| v6 başının sabit oturması | Videodaki baş da dönmüyor, konumu izleniyordu; kaybolan bir eğim yok | Küçük |
| Titreme | Göğüste komşu karelerden fark: ham video 7,2 · yumuşak 6,6 · keskin 10,8 | Küçük–orta; keskinleştirme %50 artırmış |
| Tempo | Video turu 1,0 sn; 45 birim/sn'de 0,68 sn'ye sıkışıyor, yani 1,5 kat hızlı | Orta; hız kararı oynanışın |

Çırak: koşu 52 kare, üç ayrı tur, 48 ms taban süre, 130 hızda yaklaşık 25 ms; baş 7 px inip çıkar, 3 dereceye kadar eğilir, kollar sallanır. Çırağın yürüyüşü yok, koşusuyla karşılaştırıldı. Etki sütunu ölçüme dayalı yargıdır; son söz göz.

## `yurume_kare_v4/`

- 24 kare (50–73), tuval 539×411, hepsi eşit aralıklı. Gövde E ile piksel piksel aynı (titreme 8,6; yalnız keskin hâlde 10,8); fark baş ve boyunda.
- **Baş:** v6 başı her karede birebir aynı resim. Dönme ve gecikme kalktı. Videodan ölçülen yol düzgün eğriye çevrildi; baş gövdenin inip çıkmasını izler, hep ikişer kaynak pikseli (1 ekran pikseli) adımla, ki küçültülünce de aynı görünsün.

| Baş, kareden kareye | E | v4 |
|---|---|---|
| Ortalama yer değişimi | 1,84 px | 1,52 px |
| En çok | 4,1 px | 2,8 px |
| Adımın ani değişmesi (ortalama) | 1,45 px | 1,14 px |
| Dönme | −1,5° ile +2,0° arası | yok |
| Baş resminin kendi içindeki farkı (0–255) | 6,56 | 0 |

- Kuşak v6 lacivertine getirildi (20 Aralık, `tools/kormos_kusak.py`); başka piksel değişmedi. Öncesi `yedek_duzeltme_oncesi/yurume_kare_v4/`.
- Başın yeri gövdedeki asıl yerinden en çok 2 px ayrılır; boyun kapalı.
- Kuşak, peştamal ve sol zincir videodaki gibi sallanıyor. Sağ zincirin uçan ucu silindi. 58 ve 69'un çizmesi videodan bulanık; her biri 28 ms göründüğü için bırakıldı.

## Kodlama'ya verilen not (uygulandı; güncel hâli `design/kod/DEVIR.md`)

1. Kare sayısı 16 yerine **24**; `travel` hepsinde eşit: 30,5 / 24 = **1,271 birim**.
2. **Kareler tek tek ayağa hizalanmasın.** Hepsi aynı kaymayla konsun: tuvalin **383. satırı** zemin çizgisi. Yatay da eskisi gibi sabit.
3. Bunun bedeli: yakın ayak çizginin en çok 14 px (7 ekran px) altına basar, uzak ayak en çok 6 px (3 ekran px) üstünde kalır. Yarı dönük durduğu için bu derinlik gibi okunur; düz zeminde göze batarsa yazın. Ayak düzeltmesini denedim: yavaş bir kaydırma bile iki dalgayı bozuyor.
4. `heights` yeniden ölçülür. Duruşa en benzeyen kare eskisiyle aynı: video 60, yeni sırada **10**.
5. Göz ışığı `yurume_goz_isik_v4/`, göz ve baş yerleri `yurume_v4.json`. Eski `yurume_goz_yeri.json` oyundan çıkan 16 karelik ilk hâlindir.
   Çizim 2 kat küçülürken hücre kenarı bütün karelerde aynı kalmalı; kare başına kaydırma başı yeniden titretir.
6. Ayrı deneme: `walk_speed` 36. Tur 0,85 sn olur, ağırlık artar.

## Sınır

Yerel düzeltme zamanlamayı ve inip çıkmayı çözer. Omuzların dönmesi, baltanın ağırlıkla sallanması ve gövdenin yana yüklenmesi videoda az; kareden uydurulamaz. Bu hâl de robotik gelirse yeni video gerekir.
