# Körmös: tasarım (19 Aralık 2026 gecesi, yeni yön)

> **Durum (20 Aralık 2026): bitti, oyunda (test odası), kullanıcı kabul etti.** Onaylı görünüş `kormos/kormos_v6_birlesik.png`; bu belgedeki tarif ondan önce yazıldı, çelişirse v6 geçerli (sakal ve saç örgüsü yok, çıplak gövde, kaftan yok). Özet: `art_src/character/anim/DEVIR.md`.

**Körmös, Erlik'in yeraltında savaşan ÖLÜ bozkır savaşçısıdır.** Taş dev bırakıldı; o sürüm bu belgenin sonunda, kayıt olarak duruyor.
Önizleme: `kormos/olu_savasci_onizleme.png`. Kullanıcının örneği: `kormos/ornek/`. Şablon: `../SABLON_dusman_tasarim.md`.

**[K]** kullanıcının sözü · **[Ş]** Şef kararı (kullanıcı ayrıntıyı bıraktı) · **[Ö]** benim önerim. Üretim bitti; aşağıdaki plan kayıttır.

**Kullanıcı:** "pixel olacak"; "fazla insansı olmadan; elindeki orak mıydı neydi, o olsun; detaylarımız iyiydi, sadece taştan olması hoşuma gitmemişti"; "Ölü savaşçı olmalı sanki".

## 1. Kimlik ve his
Kül Bozkırı, yürüyen dövüşçü, en sık düşman. **Tek cümle:** çoktan ölmüş, ama zırhı ve öfkesi yerinde duran iri bir bozkır eri; baltası elinde, yolunu kesiyor.
- Körmös'ün ölülerin huzursuz ruhu oluşu ve kötülerinin Erlik'e bağlılığı **kaynaklı** (`design/story/dusman-kaynak-kormos-cesitleri.md`). Yeni yön eskisinden daha sağlam dayanır.
- Yarım ay balta Erlik'in elinde anlatılır: **kaynaklı**; askerine verilmesi uyarlama.
- Zırhlı savaşçı bedeni uyarlama. Miğfer, örgü, kuşak, kaftan bozkır giyimi: genel bilgi, kaynak açılmadı.

## 2. Siluet
| | Çizim px | Ekran px |
|---|---|---|
| Boy, kubbeye kadar (sivri uç hariç) | 312 | 156 (çırak 147) |
| Balta | ~250 | ~125 |

- Ayırt eden üç biçim: **sivri miğfer**, **tek omuzluk**, **büyük yarım ay balta**.
- Duruş K1 **[Ş: savaş duruşu]**: tam yandan, sola dönük; balta iki elde, çapraz önde; ayaklar açık.

## 3. Beden, giysi, renk
- **[Ş]** Ten kül grisi, kurumuş, çökük; göz sönük; sakal ve örgü kalabilir. Çıplak kas, taş kabuk, göğüs ışığı yok.
- **"Fazla insansı olmadan" [K]:** çökük yanak, derin göz çukuru, kemiğe yapışmış el. Canlı bir adamın boyanmışı gibi durursa tutmadı.
- **[Ş]** Boynuzsuz miğfer (ensede zincir örgü), tek omuzluk, koyu kaftan, geniş kuşak, yırtık etek, demir baldırlık, bileklerde kopuk zincir.
- **Renk [Ş]:** kül grisi, kemik beyazı, mavimsi kara demir, soğuk koyu gri kumaş. Kahve ve pas yok; sıcak renk yalnız çırakta.
- Ekran boyunda yüz, balta ağzı ve omuzluk en açık tonlar olmalı. Yerel denemede gövde koyu zeminde biraz sönük kaldı; kumaş zeminden ayrılmalı.

## 4. Silah [Ş]
Uzun saplı, **tek** balta: orak gibi, büyük yarım ay ağız. Kullanıcının örneğindeki ağız aynen istenen biçim. **[Ö]** Arkada kısa bir sivri uç kalsın: toprağa saplanıp ceza anını açıklar. Tepedeki mızrak ucu kalkar; siluet sadeleşir.

## 5. Işık ve okunurluk
Yalnız göz: durağanda sönük gri, saldırıda turkuaz (oyunda ayrı katman). Miğfer gölgesi göz ışığını belirginleştirir. Süreler ve savunmalar değişmedi (aşağıdaki eski 7. bölüm). Ölünce zırh ve beden küle dağılır, ışık çıkmaz.

## 6. Sıradan Körmös ve Baş Körmös [Ş]
| | Körmös | Baş Körmös (sonra) |
|---|---|---|
| Boy | 156 px | yaklaşık 200 px, daha geniş |
| Miğfer | sade, sivri | boynuzlu ya da tuğlu |
| Omuz | tek omuzluk | iki omuzluk, kürk yaka |
| Gövde | koyu kaftan | pul zırh |
| Balta | yarım ay | aynısının irisi |

**Dikkat:** kullanıcının beğendiği örnek aslında Baş Körmös'e daha yakın. Sıradan Körmös kürk ve pul zırh olmadan daha sade çıkacak; bunu önceden bilmeli.

## 7. C yolu: parçalar
| Resim | İçinde | Neden ayrı |
|---|---|---|
| **1. Gövde ve giysi** | miğfersiz baş, örgü, kaftan, kuşak, etek, baldırlık, zincir, boş yumruklar | Her şeyin ölçüsü buna göre |
| **2. Balta** | yalnız balta | Baş Körmös ve başka silahlar için değişir |
| **3. Zırh** | miğfer ve tek omuzluk, aynı resimde | Baş Körmös'te ikisi değişir |

Baldırlık, kuşak ve zincir ayrı üretilmez: v1'de ayrı çizmeler tutmadı, bedeni sardıkları için oturtmak zor. Yerelde katmana ayrılır. Eski sürümün parçalarından hiçbiri kullanılmaz.

**Bedel** (Seedream 5 Lite, 2K, resim başı 106; indirim sürdükçe, üretimden önce `estimate_only` ile bakılır; kalan kredi 5.892):
- **En az 106:** gövde tutmazsa orada durulur. Tek başına kullanılacak bir düşman vermez.
- **En çok 318:** üç resim, tam Körmös. Yinelenen çağrı yok.
- Kapsam dışı: hareket videoları (kaba hesap eski bölümde), Baş Körmös.

## 8. Referans önerisi
| | Lehimize | Riski |
|---|---|---|
| **Kullanıcının örneği** | Beğenilen havayı, baltayı ve miğferi en iyi o taşır | Model kopyalar: önden duruş, boynuz, kürk, pul zırh geri gelir; tam da değişecek şeyler. Resmin kimin olduğu bilinmiyor; kopyası oyuna girerse hak sorunu doğabilir |
| **Yerel düzenlenmiş hâli** | Renk ve ten doğru, boynuz yok | Aynı önden duruş, kürk ve pul zırh; aynı hak sorusu |
| **Onaylı çırak (önerilen, tek referans)** | Piksel inceliği ve çizgi oyunla tutar, yandan duruşu gösterir, yükleme bedeli yok | Çizmesi ve giysisi sızabilir (v1'de oldu); istem giysiyi ayrıntılı anlatır |

**Önerim:** gövdede yalnız çırak; balta ve zırhta yeni üretilen gövde. Örnekteki beğenilenler sözle anlatıldı. Sonuç örneğin aynısı değil, aynı havada yeni bir savaşçı olur. Gövde örnekten çok uzak çıkarsa ve resmin kaynağı belliyse, örneği referans vermek ayrıca konuşulur.

## 9. Kesin tarif

**1. Gövde ve giysi** · 1:1 · referans: onaylı çırak (düğüm vv68b5pCfEo6L1MIcDyi)

> One single full figure on one flat, uniform, matte medium green background (#3FA35B): a dead steppe warrior who still fights in the underworld, an enemy sprite for a 2D side-scrolling pixel-art game. The whole figure fills three quarters of the picture height, with empty green on every side and between the arms and legs.
>
> VIEW: a strict side profile, facing left, like the figure in the reference image but turned the other way. His nose, chest and toes point to the left edge of the picture. We see one eye, the near shoulder in front of the body, and the back as the right outline.
>
> STYLE: the reference image is a sample of drawing style only: copy its very fine, small pixels, so that the figure is about 300 pixels tall, its thin near-black outline, soft 3 to 4 tone shading and light direction. The figure in this picture is a new character with his own body, face, clothes and colours.
>
> POSE: he stands upright and menacing, chest out, head high, ready for a duel. His feet are wide apart and his weight is low in the legs. Both arms reach forward, to the left, and both fists are closed in front of his body, as if around a diagonal pole: the near fist in front of the hip, the far fist higher and further left at chest height. Both fists are empty.
>
> BODY: a tall, imposing, broad-shouldered, heavily built man, long dead. His head is small for his body, one seventh of his height. His skin is dry, matt ash grey, stretched tight over the bones of his face and hands.
>
> HEAD: a withered, hollow face: sunken cheeks, sharp cheekbones, a heavy brow, a deep dark eye socket with one small dull grey eye, thin dry lips drawn back from clenched teeth. A long dark grey drooping moustache. Smooth, flat, dark grey hair lies close to the skull and ends in one long thin braid that hangs in front of the near shoulder.
>
> CLOTHES: a heavy, plain, dark slate grey felt kaftan, crossed over the chest, with long sleeves, and both shoulders are plain cloth. A wide charcoal leather belt with one big iron buckle plate. The skirt of the kaftan ends at the knees in torn, ragged strips. Loose dark trousers, plain hammered iron shin guards and simple charcoal leather boots. A riveted iron bracer on each forearm. A short broken chain hangs from each bracer.
>
> COLOURS: ash grey skin, bone white teeth, blue-black iron with dull grey edges, cold slate grey and charcoal cloth and leather. The kaftan is clearly lighter than the outline. Everything is matt, solid and opaque.

**2. Balta** · 1:1 · referans: yeni gövde

> One single object alone on one flat, uniform, matte medium green background (#3FA35B): the war axe of the warrior in the reference image, a separate item sprite for a 2D side-scrolling pixel-art game. The picture contains only this axe and empty green.
>
> AXE: a long-shafted two-handed battle axe. On the front side of the head is one very large, thin crescent blade, curved like a sickle moon, as tall as the warrior's torso, with two long pointed tips and a few old notches in its edge. On the back side of the head is one short, thick, straight spike. The top of the shaft ends in a flat iron cap. The shaft is long, perfectly straight and charcoal grey, with a dark cord wrapping in the middle, as thick as fits into the warrior's fists.
>
> PLACEMENT: strict side view, the flat side of the blade faces the viewer. The axe lies diagonally: the head at the upper left, the end of the shaft at the lower right. The crescent blade points to the lower left, the spike points to the upper right. The axe is four fifths as long as the warrior is tall, at the same scale.
>
> STYLE: the same artist as the reference image: the same pixel size, the same thin near-black outline, the same soft 3 to 4 tone shading, the same light direction.
>
> COLOURS: dull steel grey blade with a pale worn edge, blue-black iron fittings, charcoal shaft. Everything is matt and opaque.

**3. Zırh** · 1:1 · referans: yeni gövde

> Exactly two separate, empty pieces of armour on one flat, uniform, matte medium green background (#3FA35B), with wide empty green between them: one helmet and one shoulder guard, made for the warrior in the reference image, separate item sprites for a 2D side-scrolling pixel-art game. The picture contains only these two pieces and empty green.
>
> HELMET: in the upper half of the picture, strict side view, facing left. A smooth, rounded iron steppe helmet made of riveted segments, with a plain iron brow band, a short nose guard at the front, and one short, plain spike on top. A curtain of chain mail hangs from the band over the ear and the back of the neck; the face side is open. It is slightly larger than the warrior's head.
>
> SHOULDER GUARD: in the lower half of the picture, strict side view. Three broad, plain, curved iron plates overlap from top to bottom like roof tiles and are riveted together into one piece, slightly larger than the warrior's near shoulder.
>
> STYLE: the same scale and the same artist as the reference image: the same pixel size, the same thin near-black outline, the same soft 3 to 4 tone shading, the same light direction.
>
> COLOURS: blue-black iron with dull grey edges and a few pale worn scratches. Everything is matt and opaque.

## 10. Kabul ölçütleri
1–6'dan biri tutmazsa **tutmadı**: yeniden üretilmez, Şef'e yazılır.
1. Tam yan görünüş, sola dönük; dik, ayaklar açık; yumruklar sapın çapraz çizgisinde.
2. Baş boyun 1/6,5 ile 1/7,5'i arasında; iri, geniş omuzlu.
3. Ölü okunuyor: kül ten, çökük yüz, sönük göz. Taş kabuk ve çıplak gövde yok; canlı bir adam gibi de durmuyor.
4. Boynuz, kürk, pul zırh yok; tek omuzluk; zincir bileklerde.
5. Balta tek, yarım ay ağzı 156 px'lik figürde tek bakışta okunuyor.
6. Piksel iriliği çırağınkine eşit; açık ve koyu zeminde okunuyor.
7. Renk saparsa (kahve, pas, parlak göz) yerelde düzeltilir; "tutmadı" sayılmaz.

## 11. Yerel deneme neyi gösterdi?
`tools/olu_savasci.py`, `tools/olu_savasci_sayfa.py`; çıktı `kormos/olu_savasci_yerel.png`. Zemin kaldırma, soğuk renk, kül ten, sönük göz ve boynuz silme temiz oldu. Duruş, yüzün çökmesi, kürk, pul zırh ve ikinci omuzluk yerelde temiz değişmez; zorlanmadı. Bu resim yalnız önizlemedir; oyuna girmez.

---

# BIRAKILDI: taş dev Körmös (19 Aralık 2026, kayıt)

> Kullanıcı: "sadece taştan olması hoşuma gitmemişti". Aşağıdaki bölümler geçerli değil. İstisna: 7. bölümün süreleri ve savunmaları, sondaki hareket bedeli tablosu.

## Eski: Körmös kesin tasarım (19 Aralık 2026)

Şablon: `../SABLON_dusman_tasarim.md`. Duruş karalaması: `taslak_v1.png` (K1). **[K]** kullanıcının onayı ("Önerilerin olsun, domuzu körmösten sonra yapacağız"), **[Ö]** öneri. **C yoluyla üretildi (3 resim, 318 kredi): sonuç `kormos/kormos_uretim_v1.md`. Kullanıcının görmesi bekleniyor.**

**Onaylı seçimler [K]:** gri A · göğüs ışığı YOK · kazma-balta · duruş K1 · iri önkol · demir çizme · sıkılı diş · ölünce yukarı kaçan ışık YOK · katı beden, heybetli savaşçı.

## 1. Kimlik
Körmös · Kül Bozkırı · yürüyen dövüşçü, en sık düşman. Dayanak kaynaklı: kara körmös, Altay inancında kötü ruh. Uydurma: kül kabuk, omuz demiri, silah. İri önkol ve demir çizme Yakut abaasısından, diş üör'den uyarlama (senaryo oturumunun araştırması).

## 2. Tek cümle his
Geniş omuzlu, dik bir kül savaşçısı; silahını kaldırmış, senin gelmeni bekliyor.
**[K]** "ezik olmasın, heybetli olsun, savaşçı ruhları olsun". **[K]** "ruh olmasın o zaman": beden katı, vuruş tok.

## 3. Siluet
| | Birim | Ekran px | Çizim px | Çırağa oran |
|---|---|---|---|---|
| Boy (baş) | 39 | 156 | 312 | 1,06 |
| Duruş eni, silahla | ~28 | ~110 | ~220 | – |

- Ayırt eden iki biçim: **geniş omuz + ince belden oluşan üçgen** ve **başın önünde yükselen iki ağızlı silah**.
- Domuzdan farkı: dik ve ince; domuz yatay ve alçak.
- Duruş **K1 [K]**: silah iki elde, çapraz önde; ayaklar açık, ağırlık bacaklarda. Silah gövdenin dışında okunur ve tepeden indirmeye en yakın başlangıçtır.
- `design/story/dusman-gorunus-kul-bozkiri.md` 168 px öneriyor. Burada beğenilen v2'nin ölçülen boyu duruyor; istenirse yerelde, kredisiz büyütülür.

## 4. Beden ve malzeme
- **[K]** v2'den kalanlar: dolgun, çatlak kül kabuğu; **tek** omuz demiri; kopuk zincir; bel kabuğunun kırığından görünen kemik; yırtık keçe; yakın önkolda sargı.
- **[K]** Yeni: bedene göre iri önkol ve yumruk; dize yakın, kalın, çekiç izli demir çizme; yüzde tek, dar, sıkılı diş sırası.
- **[K]** Gri A, soğuk kül grisi; mavi yok. Göğüs kapalı kabuk: oyuk, ışık, taş yok.
- Yüz: sert kabuk, karanlık göz çukurunda sönük gri nokta; saç yok. Çıplak kafatası değil, kabuklu yüz.
- En çok üç dört büyük çatlak; ince çatlak ekranda gürültü olur.

## 5. Silah [K]
**Kazma-balta:** önde geniş balta ağzı, arkada tek kalın, kıvrık sivri kazma; kara demir baş, düz koyu sap. İki elle tutulur, omza yaslanmaz. Boyu yaklaşık 210 px (çizim). Sivri ucun toprağa saplanması toparlanmayı açıklar. Menzil (40 birim) isabet karesinde ölçülecek.

## 6. Işık ve işaret [K]
Yalnız **gözler**. Durağan resimde sönük gri nokta; saldırı işaretinde turkuaz parlar (oyunda ayrı katman). Göz ekranda 3–4 px kaldığı için parlama göz çukurunu doldurmalı; yetip yetmediğine oyunda bakılacak. Göğüste hiçbir zaman ışık yok.

## 7. Okunurluk
Süreler `tasarim.md` 8. bölümden. İlk sürümde tek hamle: silahı indirme. 6 can, açılışta 4.

| Aşama | ms | Duruş |
|---|---|---|
| Hazırlık | 450 | Ön ayağı geri çeker, göğsü açılır, silahı iki elle başının arkasına kaldırır |
| Donma + turkuaz | 150 | Tam gerili, en uzun siluet; gözler parlar |
| İsabet | 100 | Öne adım, gövdeyle birlikte tepeden indirir |
| Toparlanma | 600 + 200 | Sivri uç toprağa saplı, gövde öne eğik; sonra söker ve doğrulur |

- **Dash:** içinden geçilir, arkasında tam kombo. **Parry:** çelik silaha çarpar, silah geri teper, gövde arkaya açılır, 1.100 ms sersemler. **Zıplama** geçmez.
- Tarifte değişmesi gereken iki söz: "ayak sürüyerek gelir" → ağır, emin adımlarla; "doğrulup" → geri gerilip. Süreler aynı kalabilir.
- Toparlanmadaki eğilme ezik değil ağır okunmalı: baş düşmana bakar.

## 8. Katmanlar
Uzak kol · arka bacak · gövde (kabuk) · kemik (bel) · ön bacak · keçe · baş · omuz demiri · sap · silah başı · yakın kol ve sargı · zincir · göz ışığı · kül efekti. Çizmeler bacaklardan ayrı demir katmanı.
Elitte değişen: baş, omuz demiri, göğüs, silah. Yalnız oyunda çizilen: göz ışığı, kül. Ölünce beden küle dağılır, ışık izi çıkmaz.

## 9. Aynı gövdeden türeyenler [Ö]
| | Körmös | Baş Körmös |
|---|---|---|
| Boy (baş) | 156 px | yaklaşık 200 px, gövde daha geniş |
| Baş | açık | boynuzlu demir miğfer |
| Zırh | tek omuz | iki omuz + göğüs |
| Silah | kazma-balta | aynı silahın 1,7 kat irisi |

Okçu Körmös: aynı gövde, silah yerine yay, omuz demiri yok. Boynuzlu miğfer Viking çağrıştırabilir; istenmezse sivri tolga da aynı ayrımı verir.

## 10. Yapılmayacaklar
Şablondaki ortak liste. Ayrıca: zincir yeni bir bağ gibi iki ele bağlanmaz; gövde aşırı kaslı dev olmaz (o Baş Körmös'ün yeri); kahve ya da kızıl sap yok; göğüste oyuk, taş ya da ışık yok; çıplak kafatası yok; çıplak ayak yok.

## 11. Modüler üretim planı (kullanıcı C'yi seçti, üretildi)

**[K] Yöntem:** "Hayır resmi biz oluşturmayalım, ElevenLabs oluştursun, modüler şekilde; biz sadece isteğimizin nasıl bir şey olduğunu belirtelim". Elle düzenlenmiş figür ve karalama referans verilmez. `referans/` klasöründekiler **kullanılmıyor**.

**Model:** Seedream 5 Lite (`bytedance-seedream-5-lite`), 2K, adet 1, resim başı **106** (liste 212,1; 27 indirimli hak; kalan kredi 6.210). Bir çağrı bitip bakılmadan ikincisi yapılmaz.

### Referans: ne verilir?
| | Öneri | Neden |
|---|---|---|
| Çırak, onaylı `hedef_294.png` | **Verilir, tek referans**, yalnız çizim tarzı için | Piksel iriliği ve çizgi tutsun. Akışta hazır (düğüm vv68b5pCfEo6L1MIcDyi), yükleme bedeli yok. Risk: model çırağın bedenini, yüzünü ya da sıcak renklerini taşıyabilir; istem bunu ayrı cümleyle önler |
| v2 sahne resmi | **Verilmez** | Onu da ElevenLabs çizdi, yani yöntem kuralına uyar ve beğenilen kabuğu en iyi o gösterir. Ama mavi renk, parlak göğüs küresi ve omuzdaki kazma da içinde; model referansı kopyaladığı için üçü de geri gelebilir. Beğenilen ayrıntılar istemde sözle anlatıldı |

### Çırakta ne işe yaradı?
- **Bugünkü çırak (a) yoluyla yapıldı:** Seedream tek, tam figürü çizdi (`player_demirci_yan_v1.png`), yerelde 294 px'e indirildi ve 11 katmana ayrıldı. Videolardan gelen kareler de aynı yolla 12–13 katmana ayrılıyor.
- **(b) bir kez denendi:** eski kam çırağının 12 parçalık kâğıdı (106). Parçalardan kurulan sürümler bırakıldı; kâğıt sonra yalnız görünmeyen yerleri tamamlamaya yaradı.
- **(c) hiç denenmedi.**

### Üç yol
| | (a) Tam figür, sonra ayır | (b) Parça sayfası | (c) Her parça ayrı |
|---|---|---|---|
| Resim | 1 | 1 (silahsız gövde, silah, omuz demiri) | 3 (gövde · silah · omuz demiri ve çizmeler) |
| Bedel | **106** | **106** | **318** |
| Hareket için ek | yok; resim videonun başlangıç karesi olur | +106: silahı elinde tutan birleşik resim gerekir → **212** | +106: aynı neden → **424** |
| Yanlış çıkma riski | **Orta.** Duruş ya da silah biçimi şaşabilir; referans verilmediği için v2'nin aynısı çıkmaz, akrabası çıkar | **Yüksek.** Üç şey aynı anda tutmalı; boş yumruk ve parça ölçüsü şaşabilir, parçalar figüre yapışabilir | **Resim başına düşük, toplamda yüksek.** Üç resmin ölçüsü, ışığı ve çizgisi birbirini tutmayabilir |
| Ayırma işi | En çok: katman sınırları elle çizilir (çırakta bilinen iş) | Orta: parçalar hazır; zincir, keçe, çizme yine elle ayrılır | Az; ama ölçü eşitleme ve birleştirme en çok burada |
| Katmanların altı | **Örtülü yer çizilmemiş olur:** omuz demirinin, çizmenin ve elin altı. Aynı rengiyle doldurulur; bu parçalar üstteyken görünmez | Omuz açık ve tam çizili; çizme altı yine yok | Hepsi tam çizili |
| Ne zaman doğru | Hareketi videodan alınan düşman | Yalnız omuz demiri ve silah değişecekse | Zırhı oyunda sökülüp takılacaksa |

**Önerim: (a), 106 kredi.** Çırakta işe yarayan tek yol bu ve sonuç doğrudan videoya girer. (b) ve (c)'de parçaları birleştirmek ya elle yapıştırma olur (yasak, kullanıcının sözüne de ters) ya bir resim daha ister. Modülerlik kaybolmaz: katmanlar durağan resimde ve her hareket karesinde ayrılır. Sınırı şu: zırhsız Körmös istenirse omuz ve ayak için ayrıca resim gerekir. Baş Körmös zaten ayrı tasarım.

**(a)'da ayrılacak katmanlar:** uzak kol · uzak bacak · uzak çizme · gövde · bel kemiği · yakın bacak · yakın çizme · keçe · baş · omuz demiri · sap · silah başı · yakın kol · sargı · zincir. Göz ışığı ve kül oyunda çizilir.

### Kesin istemler
Hepsinde istenen şey olumlu tarif edilir; "yok, olmasın" cümlesi bilerek konmadı. Referans: çırak, tek resim.

**(a) Tam figür** · 1:1

> One single full figure on one flat, uniform, matte medium green background (#3FA35B): an ancient ash warrior, an enemy sprite for a 2D side-scrolling pixel-art game, in strict side view, facing left. The whole figure and the whole weapon fill three quarters of the picture height, with empty green on every side and between the arms and legs.
>
> STYLE: the reference image is a sample of drawing style only: copy its fine pixel size, thin near-black outline, soft 3 to 4 tone shading and light direction. The figure in this picture is a new character with his own body, face, clothes and colours.
>
> POSE: he stands upright and proud, chest out, head high, looking to the left, ready for a duel. His feet are wide apart and his weight is low in the legs. Both hands grip the weapon in front of his body: the lower hand at the hip, the upper hand at chest height. The shaft runs diagonally up to the left, and the weapon head stands in the open space in front of his face.
>
> BODY: a tall, imposing, broad-shouldered champion, seven heads tall, with a strong neck, a narrow waist and very big, heavy forearms and fists. His whole body is solid, hardened ash: a thick grey crust in large plates with three or four wide cracks. Solid, closed plates cover the whole chest. At the waist the crust is broken and a little pale bone shows.
>
> HEAD: bald, covered by the same ash crust, with a heavy brow, a nose and broad cheeks. Small matt grey eyes lie deep in dark hollows. The lips are parted over one narrow row of clenched teeth.
>
> EQUIPMENT: one rounded black iron plate with hammer marks on the near shoulder, the far shoulder is bare ash crust; heavy, plain black iron boots reaching almost to the knees; a dark grey cloth strip wrapped around the near forearm, a short broken chain hanging from the near wrist, a ragged dark grey felt cloth around the hips. Each piece is clearly separated from the body by its own dark outline.
>
> WEAPON: one heavy two-handed war pick-axe, two thirds as long as the man is tall: a broad axe blade on the front side, one thick curved spike on the back side, both of hammered black iron, on a long, straight, dark grey shaft.
>
> COLOURS: neutral cement grey for the ash, pale greyish white for the bone and teeth, near-black for the iron. Everything is matt and opaque.

**(b) Parça sayfası** · 16:9

> A parts sheet on one flat, uniform, matte medium green background (#3FA35B) for a 2D side-scrolling pixel-art game. Exactly three separate items stand side by side with wide empty green between them, all at the same scale, all in strict side view, facing left.
>
> STYLE: the reference image is a sample of drawing style only: copy its fine pixel size, thin near-black outline, soft 3 to 4 tone shading and light direction. All three items are new and belong to one new character.
>
> ITEM 1, left, the largest: an ancient ash warrior, full figure.
> POSE: he stands upright and proud, chest out, head high, looking to the left, ready for a duel. His feet are wide apart and his weight is low in the legs. Both fists are closed in front of his body, as if around a diagonal pole: the near fist at the hip, the far fist higher and further left at chest height. Both fists are empty and both shoulders are bare ash crust.
> BODY: a tall, imposing, broad-shouldered champion, seven heads tall, with a strong neck, a narrow waist and very big, heavy forearms and fists. His whole body is solid, hardened ash: a thick grey crust in large plates with three or four wide cracks. Solid, closed plates cover the whole chest. At the waist the crust is broken and a little pale bone shows.
>
> HEAD: bald, covered by the same ash crust, with a heavy brow, a nose and broad cheeks. Small matt grey eyes lie deep in dark hollows. The lips are parted over one narrow row of clenched teeth.
> He wears heavy, plain black iron boots reaching almost to the knees; a dark grey cloth strip wrapped around the near forearm, a short broken chain hanging from the near wrist, a ragged dark grey felt cloth around the hips.
>
> ITEM 2, middle: his weapon, standing upright by itself: one heavy two-handed war pick-axe, two thirds as long as the man is tall: a broad axe blade on the front side, one thick curved spike on the back side, both of hammered black iron, on a long, straight, dark grey shaft.
>
> ITEM 3, right: his shoulder armour by itself: one rounded black iron plate with hammer marks, sized to cover his shoulder.
>
> COLOURS: neutral cement grey for the ash, pale greyish white for the bone and teeth, near-black for the iron. Everything is matt and opaque.

**(c1) Gövde** · 1:1

> One single full figure on one flat, uniform, matte medium green background (#3FA35B): an ancient ash warrior, an enemy sprite for a 2D side-scrolling pixel-art game, in strict side view, facing left. He fills three quarters of the picture height, with empty green on every side and between the arms and legs.
>
> STYLE: the reference image is a sample of drawing style only: copy its fine pixel size, thin near-black outline, soft 3 to 4 tone shading and light direction. The figure in this picture is a new character with his own body, face, clothes and colours.
>
> POSE: he stands upright and proud, chest out, head high, looking to the left, ready for a duel. His feet are wide apart and his weight is low in the legs. Both fists are closed in front of his body, as if around a diagonal pole: the near fist at the hip, the far fist higher and further left at chest height. Both fists are empty.
>
> BODY: a tall, imposing, broad-shouldered champion, seven heads tall, with a strong neck, a narrow waist and very big, heavy forearms and fists. His whole body is solid, hardened ash: a thick grey crust in large plates with three or four wide cracks. Solid, closed plates cover the whole chest. At the waist the crust is broken and a little pale bone shows.
>
> HEAD: bald, covered by the same ash crust, with a heavy brow, a nose and broad cheeks. Small matt grey eyes lie deep in dark hollows. The lips are parted over one narrow row of clenched teeth.
>
> Shoulders, shins and feet are bare ash crust. He wears a dark grey cloth strip wrapped around the near forearm, a short broken chain hanging from the near wrist, a ragged dark grey felt cloth around the hips.
>
> COLOURS: neutral cement grey for the ash, pale greyish white for the bone and teeth, near-black for the iron. Everything is matt and opaque.

**(c2) Silah** · 1:1

> One single object on one flat, uniform, matte medium green background (#3FA35B): one long, heavy two-handed war pick-axe: a broad axe blade on the front side, one thick curved spike on the back side, both of hammered black iron, on a long, straight, dark grey shaft. It stands upright in strict side view with the axe blade to the left, fills four fifths of the picture height, and has empty green on every side. It is a weapon sprite for a 2D side-scrolling pixel-art game.
>
> STYLE: the reference image is a sample of drawing style only: copy its fine pixel size, thin near-black outline, soft 3 to 4 tone shading and light direction. The object in this picture is new, with its own shape and colours.
>
> COLOURS: near-black hammered iron with a dull grey edge, dark grey shaft. Everything is matt and opaque.

**(c3) Zırh** · 16:9

> Exactly three separate pieces of armour stand side by side on one flat, uniform, matte medium green background (#3FA35B), with wide empty green between them, all at the same scale, in strict side view, facing left: one rounded shoulder plate, and two identical heavy, plain boots that reach almost to the knee. They are sprites for a 2D side-scrolling pixel-art game.
>
> STYLE: the reference image is a sample of drawing style only: copy its fine pixel size, thin near-black outline, soft 3 to 4 tone shading and light direction. The pieces in this picture are new, with their own shapes and colours.
>
> COLOURS: hammered near-black iron with a dull grey edge. Everything is matt and opaque.

### Kabul ölçütleri
Aynı ölçütler; yalnız 2. ve 3. madde, elle hazırlanmış referans kalktığı için ona göre yazıldı. 1–7 biçimdir, biri bile tutmazsa **tutmadı**: yeniden üretilmez, Şef'e yazılır.
1. Gölgesi K1 gibi: dik, göğüs dışarıda, ayaklar açık; silah iki elde, çapraz önde, omza değmiyor.
2. Oran: baş boyun yaklaşık yedide biri; silah boyun yaklaşık üçte ikisi; ikisinde de sapma en çok %10. (Toplam boy yerelde ölçeklenir.)
3. Her yer aynı ayrıntıda çizili; iki kol, iki bacak, düzgün eller; figür ve silah kadraj içinde.
4. Silah kazma-balta: önde tek balta ağzı, arkada tek sivri uç.
5. Göğüs kapalı; hiçbir yerde ışık, oyuk, taş yok. Beden katı.
6. Yüz kabuklu, sıkılı diş tek sıra; kafatası değil, çırağın yüzü değil. İri önkol, demir çizme, **tek** omuz demiri, zincir, bel kemiği, keçe yerinde.
7. Çizgi ve piksel iriliği çırağınkiyle aynı; 156 px'e inince açık ve koyu zeminde tanınıyor, çırağın yanında sırıtmıyor.
8. Renk gri A'dan saparsa ya da gözde parlama varsa yerelde düzeltilir; "tutmadı" sayılmaz.

(b) ve (c)'de ek ölçüt: parçalar birbirine değmiyor, aynı ölçekte ve aynı yöne bakıyor.

**Hareketler (kaba; onaydan sonra ayrıca konuşulur):**

| Hareket | Zorunlu mu | Kaynak | Kredi |
|---|---|---|---|
| Yürüyüş | evet | video 1 | 1.629 |
| Silah indirme: hazırlık, isabet, toparlanma | evet | video 2 (5 sn) | 2.036 |
| İrkilme, sersemleme | evet | video 2'ye sığmazsa video 3 | 0–1.629 |
| Dağılma, göz ışığı | evet | oyunda efekt | 0 |

Toplam yaklaşık 3.665–5.294. Yer süpürme sonra.

**Baş Körmös'e saklanan fikir (21 Aralık, kullanıcı: "evet sakla"):** parry zırhını kızdırır, akkorken gelen vuruş o parçayı kırar; zırh parça parça sökülür. Deneme kodu `uc_parry_yedek/` içinde (Kodlama'nın ortak not klasörü), canlandırma `domuz/domuz_tav.gif`.
