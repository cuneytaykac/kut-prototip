# Körmös balta vuruşu: plan

Durum (20 Aralık 2026): **video üretildi (kullanıcı onayı "Üret", Şef üzerinden).** Sonuç: `kormos_vurus_v1_notu.md`. Vuruş kabul edildi ve oyunda; aşağısı üretimden önceki plandır, kayıt.
Önizleme: `kormos_vurus_hazirlik.png`. Betikler: `tools/kormos_vurus.py`, `tools/kormos_vurus_sayfa.py`.

## 1. Başlangıç karesi

**Bulgu:** (a) ile (b) aynı duruş. Yürüyüş videosu v6 duruşunda başlayıp v6 duruşunda bitti; 2. ve 88. karelerde figürün sınırları v6 ile 1 piksel içinde aynı. Oyundaki atlama duruş farkından değil, **yürüyüş döngüsünden duruşa doğrudan geçilmesinden**. Aradaki kareler videoda var: 74–88.

| | Artı | Eksi |
|---|---|---|
| (a) v6 duruşu | Onaylı, en temiz çizim; model ayrıntıyı en iyi buradan okur | Oyunda yürüyüş karelerinden biraz keskin |
| (b) videonun 2. karesi, v6 başıyla | Çizimi yürüyüşle aynı | Videodan geçmiş bir çizim; yeniden videoya verilince ayrıntı bir kez daha yumuşar |

**Öneri:** Tek "oyun duruşu" v6 duruşudur; yürüyüş, vuruş ve boşta durma ondan başlar ve ona döner. Videoya **(a)** verilir, yüzü belirginleştirilmiş kopyası (2. bölüm). Oyunda ekranda duran resim istenirse `gecis_kare/002.png` olabilir: aynı duruş, yürüyüşle aynı çizim. Ama o tek parça; v6'nın altı katmanı onda yok. Bu ayrı karar, videoyu etkilemez.

**Atlamanın kredisiz çözümü:** `gecis_kare/` 74, 76 … 88: keskin, v6 başlı. Deneme: `kormos_gecis_deneme.gif`. Sınırı: 74. kare döngünün ilk karesinin (50) karşılığı; geçiş yalnız döngünün başından temiz başlar, yani durmak en çok bir tur (0,68 sn) bekler ya da başka adımdan girilirse bacaklar atlar. 82 ve 84'te sağ zincir yana uçuyor, temizlenmedi. Yürürken hamleye geçişte bu kareler gerekmez: balta zaten kalkıyor.

## 2. Yüzü korumak

Kurukafanın olası nedeni bizim istemimiz: "undead" ve "black empty eye sockets" yazıyordu. Çizimde de parlak göz halkası ve yanak oyuğu kafatasını andırıyor. Kanıtlı değil, en güçlü tahmin.

1. **İstem:** "undead", "dead", "skull", "socket" geçmez. Yüz olumlu anlatılır: etli, yaşlı, kalın sarkık siyah bıyıklı, kapalı ağızlı, gözleri siperin gölgesinde.
2. **Girdi karesi:** `kormos_vurus_bas.png` içinde göz halkası, yanak oyuğu ve ağız çizgisi ten tonuna çekildi; bıyık ve göz gölgesi duruyor. **Yalnız video girdisi;** onaylı v6 yüzü değişmedi, oyuna girmez.
3. **Baş hareketi az:** istem başı dik ister (en çok 15 derece eğim), kolların yüzün önünden geçmemesini ister. Amaç v6 başını sonradan oturtabilmek.
4. **Yine v6 başı oturtulur.** Yüz iyi gelse bile yürüyüş ve duruşla aynı olsun diye. Eğim ölçülür, baş döndürülür. 15 dereceyi aşan karede piksel baş bozulur; o kare yeniden değerlendirilir.

## 3. Hareket

1 birim = 8 kaynak pikseli. Süreler `tasarim.md`, 8. bölüm ve `kormos.tres`. Hasar vuruşun ilk karesinde işliyor; bu yüzden 6. karede balta **önde ve uzanmış** olmalı, yukarıda değil.

| Kare | Başlar (ms) | Süre | Duruş | Videodaki an (sn) |
|---|---|---|---|---|
| 0 | 0 | 90 | Oyun duruşu, ağırlık arkaya kayar | 0,4 |
| 1 | 90 | 90 | Balta göğüs önünden kalkar, üstteki el sapta aşağı kayar | 0,6 |
| 2 | 180 | 90 | Balta dik, miğferin üstünde | 0,8 |
| 3 | 270 | 90 | Baş arkasına devrilir, göğüs açılır | 1,0 |
| 4 | 360 | 90 | Neredeyse en geride | 1,2 |
| 5 | 450 | 150 | **En üst, donar.** Sırt gergin, balta başın arkasında | 1,4–1,8 |
| 6 | 600 | 50 | **İsabet.** Öndeki ayak basmış, kollar uzanmış, balta önde | 1,9 |
| 7 | 650 | 50 | Ağız yere değer | 2,0 |
| 8 | 700 | 100 | Saplı, dizler en kırık | 2,1 |
| 9 | 800 | 350 | Saplı, kıpırtısız | 2,3–2,8 |
| 10 | 1150 | 150 | Saplı, sapı kavrar | 2,9 |
| 11 | 1300 | 67 | Baltayı söker | 3,1 |
| 12 | 1367 | 67 | Doğrulur | 3,3 |
| 13 | 1433 | 66 | Duruşa varır | 3,5 |
| – | 1500 | | Oyun duruşu (v6) | 3,6–4,0 |

Toplam 600 + 100 + 800 = 1.500 ms, 14 kare. Video 4 saniye, yani hareket videoda yaklaşık iki kat yavaş (3,2 sn). İniş videoda 0,2 sn = 5 kare; oyunda 2'si kullanılır. Videonun hızı oyuna taşınmaz: kareler yukarıdaki sürelerle oynatılır. Videodaki anlar hedeftir; gerçek kareler gözle seçilir.

**Menzil.** 40 birim = gövde ortasından 320 px. Kaba çizimde isabet karesi 304 px (38 birim), saplı kare 279 px (35 birim) uzanıyor. Eksik 2 birim için gövde biraz daha öne gitmeli; istem uzun hamle istiyor. Kutu 45 birim yüksek, yani Körmös'ün boyundan da yüksek: balta yalnız bir bölümünden geçer, oyunda bakılmalı. Kod vuruşta resmi 7 birim öne itiyor (`strike_shift`); video menzile yetişirse bu ve eğme kaldırılmalı.

**Göz ışığı** 0–7. karelerde yanar (kodda isabet bitince söner). Videoda gözler karanlık; ışık ayrı katman, yeri her karede ölçülür.

## 4. Kareler ve kadraj

- `kormos_vurus_bas.png`: 1280×1280, yeşil #038435, v6 2 kat büyük. Figür yürüyüştekinden **küçük ve sağ altta**: balta tepede yaklaşık 590 px yukarı, isabette 320 px öne uzanıyor. Yürüyüşün kadrajına sığmazdı.
- 480p kare çıktı 640×640 gelirse 1 video pikseli = 1 kaynak pikseli (yürüyüşte 1,11 idi). Ayrıntı yürüyüştekinden yaklaşık %10 az, yine de gereken boy tam geliyor.
- Aynı resim **bitiş karesi** olur: toparlanma oyun duruşunda biter.
- Karşılaştırma için: `kormos_vurus_bas_a.png`, `kormos_vurus_bas_b.png`.

## 5. Üretim (yapıldı; yeni üretim için onay yok)

| | |
|---|---|
| Model | Seedance 2.0 Mini (`bytedance-seedance-v2-mini`) |
| Ayar | 480p, 1:1, 4 sn, sessiz, adet 1, başlangıç + bitiş karesi |
| Bedel | **1.629 kredi** (`estimate_only`, 20 Aralık; resimler bağlanmadan ölçüldü, yürüyüşte bağlanınca değişmedi) |
| Resmi yükleme | 2–4 kredi |
| Kalan | 3.505; sonrası yaklaşık 1.870. **Bundan sonra bir video daha ancak sığar** |

Önerilen üst sınır 1.700. Tek çağrı, yinelenmez. 4:3 aynı ayarda 1.697, 720p 3.684 kredi: gerek yok.

### İstem taslağı

> The pixel-art steppe warrior from the start frame, a huge, broad, heavy fighter with a long two-handed axe, makes ONE single, heavy, brutal overhead axe chop towards the LEFT and then returns to his stance. Every key pose is strong and instantly readable as a black silhouette.
> 0 to 0.4 seconds: he stands in the pose of the start frame and shifts his weight onto the back leg on the right.
> 0.4 to 1.4 seconds, THE RAISE: he lifts the axe with both hands in one slow, powerful arc up in front of him and over his helmet. The upper hand slides down the shaft until both hands are close together near the end of the shaft. The chest opens and the back arches slightly.
> 1.4 to 1.8 seconds, THE TOP: he holds completely still, both fists just above and behind the helmet, the axe head behind his head, high on the right side of the picture, the whole body tense like a drawn bow.
> 1.8 to 2.0 seconds, THE CHOP: explosively fast, the front foot on the left takes a long step forward, the body throws its weight forward and the axe swings over the helmet and down in front of him to the left, both arms stretched far out, the axe reaching as far left as possible. The half-moon edge leads the swing and bites into the ground far in front of his front foot.
> 2.0 to 2.9 seconds, STUCK: the axe stays stuck in the ground. He stays bent low over it with bent knees, almost motionless, open and off balance.
> 2.9 to 3.6 seconds, THE RECOVERY: he pulls the axe free with a short, hard tug, steps the front foot back, straightens up and the upper hand slides back up the shaft.
> 3.6 to 4 seconds: he stands still, exactly in the pose of the end frame.
> FACE AND HEAD: the same weathered, gaunt old man's face as in the start frame in every frame: full ash-grey skin over the cheeks, nose and chin, a thick black drooping moustache, a closed mouth, the eyes hidden in deep black shadow under the helmet rim. The face is always visible and turned to the left like in the start frame; arms and axe never pass in front of it. The head stays almost upright and tilts only slightly with the body.
> VIEW: the body keeps the same three-quarter turn towards the viewer as in the start frame: the chest stays visible, the spiked shoulder plate stays on the right side of the picture. He never turns into a full profile and never turns his back. The feet stay at the same place except for the one step of the front foot and back; he never jumps.
> THE AXE: exactly one axe, always held in both hands, rigid, with exactly the same length, shape and size in every frame: one half-moon blade with a short spike, a long dark shaft with a round iron knob at the end. The blade never flips to the other side of the shaft and never bends. No second blade, no smear, no white arc, no motion blur: every frame is crisp, also during the chop.
> LOOSE PARTS: the short chain loop under the left wrist cuff, the short piece of chain at the other cuff, the two ends of the blue sash and the torn dark loincloth swing a little later than the body and keep their length. Nothing falls off, nothing is added.
> CLOTHES AND BODY exactly those of the start frame and unchanged in every frame: a plain dark iron helmet with one single short spike on top; pale ash-grey skin; a dark fur collar and one spiked iron shoulder plate on one shoulder only; one dark leather strap across the bare chest; a dark navy-blue sash; a torn black loincloth hanging only in front; dark wrappings around the forearms and the shins; iron wrist cuffs; dark boots. No cape, no shield, no braids, no horns, no glow, no blood.
> Camera exactly static: no zoom, no rotation, no panning, no shake, no following. The character keeps the same scale the whole time and the ground height stays exactly where the boots stand in the start frame. The whole body and the complete axe stay inside the frame all the time, also at the highest point of the swing and at the farthest reach. The background is one flat, uniform, matte green, the same green as in the start frame, unchanged in every frame, like a studio key screen; no green light on the figure; no ground line, no cracks, no debris, no shadow, no dust, no sparks, no speed lines, no text. Keep the look of the start frame exactly: same cold grey colours, thin dark outline and crisp pixel-art style, no deformation or drift.

## 6. Riskler

| Risk | Olasılık | Ne yapacağız |
|---|---|---|
| **İniş kareleri bulanık ya da çift ağızlı** | Yüksek | 2 temiz kare yeter. İsabet karesi bozuksa saplı kareye geçilir; o da bozuksa ret |
| **Yüz yine bozulur** | Orta–yüksek | v6 başı oturtulur; şartı başın az eğilmesi |
| **Baş çok eğilir ya da kol yüzü örter** | Orta | 15 derece üstünde yerleştirme sırıtır; açıkça raporlanır |
| **Balta ters döner, boyu ya da ağzı değişir** | Yüksek | Sap boyu her karede ölçülür. Saplı karede uca bakılır |
| **Baltanın tepesi ya da ucu kadrajdan çıkar** | Orta | Kadraj kaba çizimle hesaplandı; yalnız dik geçtiği an pay az (yaklaşık 2 px). O an taşarsa o kare atılır |
| **Menzil kısa kalır** | Orta | 36 birimin altı oyunda "değmeden vurdu" görünür. Alanı küçültmek oynanış kararı, Şef'e yazılır |
| **El sapta kayarken bozulur:** el saptan kopar | Orta | O kareler elenir; kaldırışta 5 kare yeter |
| **Zincir, kürk, peştamal oynar** | Yüksek | Yürüyüşteki gibi: küçükse kalır, uçan uç silinir |

## 7. Kabul ve ret

**Kabul, hepsi gerekir:**
1. En üst kare, isabet karesi ve saplı kare temiz: tek ağız, iki el sapta, figür ve balta kadrajda.
2. Göğüs görünür, omuzluk sağda.
3. İsabet ya da saplı karede balta gövde ortasından en az 36 birim (288 px) öne uzanır.
4. Baş bu karelerde 15 dereceden az eğik ve yüz açık; v6 başı oturur.
5. Son kare oyun duruşuyla en çok 4 px farklı.
6. Oyundaki boyda düz siyah gölgeden "balta tepede" ve "balta indi" okunur.

**Kısmen:** 1 sağlanır, ötekilerden biri aksar. Olduğu gibi getirilir, karar Şef'in ve kullanıcının.
**Ret:** 1 sağlanmaz, ya da figür arkasını döner, ya da balta başka bir silaha dönüşür. Yeniden üretilmez; kareler yan yana gösterilir.

## 8. Onaydan sonra

Yükle → tek çağrı → kareleri tara → 14 kare seç → keskin hâlde piksele indir → v6 başı → göz yeri → önizleme ve oyun hızında GIF → Şef ve kullanıcı → paket.
