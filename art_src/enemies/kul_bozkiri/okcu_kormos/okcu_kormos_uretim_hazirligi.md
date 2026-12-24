# Okçu Körmös: üretim hazırlığı (22 Aralık 2026, v3 referansıyla güncel)

> **Durum:** hazırlık. Hiçbir şey üretilmedi, tahmin aracı da çağrılmadı. **Her çağrı için kullanıcı onayı gerekir.**

Ortak ayar: Seedream 5 Lite (`bytedance-seedream-5-lite`), 1:1, 2K, adet 1. Resim başı 106 kredi (bilinen fiyat; indirim biterse 212). Önce `estimate_only`, onaydan sonra. Çağrı yinelenmez. Her adımdan sonra durulur, sonuç gösterilir.

## Kaç resim, neden

| # | Duruş | Referans | Gerekli mi | Kredi |
|---|---|---|---|---|
| 1 | Ayakta hazır | `uretim_ref_v3_hazir.png` | **Evet.** Bütün kredisiz hareketlerin kaynağı; ince beden, dokulu börk ve saplı oklar burada temizlenir | 106 |
| 2 | Diz çökmüş, yay gerili | Resim 1'in beğenilen hâli | **Evet.** Saldırı duruşu. Yerelde inandırıcı çıkmadı (kollar ve bacaklar çizme) | 106 |
| 3 | Omzundan ok çekiyor | Resim 1'in beğenilen hâli | Önerilir. "Okunu sırtından çeker" fikrini gösteren tek kare | 106 |

- **Önerim 3 resim: 318 kredi.** Hesapta 121.134 kredi var, bu dönem hiç harcanmadı (22 Aralık, Şef baktı); indirimli görsel hakkı 16.
- **En az 2 resim: 212 kredi** (1 ve 2). Bu durumda ok çekme görünmez. Yalnız diz çöktüğünde omuzdaki ok eksiktir; fikir yarım okunur.
- Bir resim tutmazsa yenisi ayrıca 106. Sıra 1 → 2 → 3 olmalı, çünkü 2 ve 3'ün referansı 1'in sonucu.
- Yedek: resim 2 duruştan kayarsa ikinci denemede `uretim_ref_3_siluet_yedek.png` (düz siyah gölge) eklenir. Gölge yalnız duruşu verir. Kaba taslağın renkli hâli referans verilmez, çünkü model çizilmiş sosis kolları kopyalar.

## Referans: ne verilir, ne verilmez

- **Verilir:** `uretim_ref_v3_hazir.png` (1432 kare, düz yeşil #28BE50, figür 4 kat). Kaynağı `okcu_v3_hazir.png`. İçinde yalnız istenen parçalar var:
  - elle kurulmuş ince beden: omuz eni baltalının %71'i; kaburga ve köprücük kemiği görünür;
  - ayaklar yakın, bacaklar düz; yay eli önde aşağıda, boştaki el açık;
  - dokulu sivri keçe börk: kenar alnın üstünde, iki göz çukuru açık, ucu hafif arkaya kıvrık, kulaklık enseye iner;
  - aynı yüz ve sarkık bıyık;
  - kesintisiz çapraz kayış;
  - mavi kuşak, peştamal, sargılı bacaklar, kelepçeler ve kopuk zincir;
  - yay ve üç saplı ok.
- **Verilmez:**
  - `uretim_ref_1_hazir.png` (v2; eski, saklı): baltalının daraltılmış bedeni;
  - Körmös v6: miğfer, omuzluk, kürk yaka ve balta, onları kopyalar;
  - v1 taslakları: kaftan, sadak;
  - domuz ve çırak.
- **Referansta kalan eğreti yerler.** Oran ve gölge doğru, ayrıntı sade. Bunları istem düzeltir; oran kopyalanmalı, yüzey kopyalanmamalı:
  - kollar ve bacaklar düz boru gibi, kas hacmi yok;
  - gövde dört düz tonla gölgeli;
  - eller ve çizmeler kaba;
  - şalvar ve sargı basit;
  - beden tahta kukla gibi sert duruyor.

## İstem 1: ayakta hazır

> Redraw this character as clean, finished pixel art for a 2D side-view action game. The reference is a rough draft: its pose, proportions, body width, camera angle and silhouette are correct and must stay the same; only its surface is simplified, so redraw the anatomy, shading and details properly.
> Pose: standing upright and straight, head turned to the left, feet close together, legs almost straight, chest up. The near arm hangs relaxed slightly forward, its fist holding a short recurve bow low by the grip. The far arm hangs relaxed, the hand open with loose fingers.
> Body: a long-dead steppe archer, tall and lean: narrow shoulders, small flat chest muscles, visible ribs and collarbones, thin hard arms and legs with wiry tendons, dry ash-grey skin as one continuous surface. He looks hard, dry and proud, a seasoned fighter: not sick, not starved, not pitiful, and not a heavy muscled brute.
> Head: gaunt face, two empty dark eye sockets, a drooping moustache, a bare clean-shaven grey chin, a bare neck. A pointed cap of thick, matted, dark-grey felt with a rough fibrous texture and one seam; a soft, rounded, rolled felt brim that sits on the forehead above the brows, so both eye sockets are fully visible; the tip bends slightly backwards; a felt flap hangs from the cap behind the ear down to the nape. No metal and no fur on the head. Not a wizard hat and not a cowboy hat: no wide brim, no tall drooping cone.
> Bow: short, strongly recurved steppe composite bow, dark horn, pale bone tips curling forward, a thin pale string.
> Three arrows are stuck in his body from old wounds, far apart and each pointing a different way: one in the top of the shoulder on the right pointing up and back, one in the upper back pointing straight back, one in the lower back pointing back and slightly down. Thin straight pale shafts, pale grey fletching, the heads buried inside, a small dry crack around each. No blood.
> Clothing: one continuous, unbroken leather strap crossing the chest from the hip on the left over the shoulder on the right; a wide slate-grey cloth sash knotted at the hip on the left; a torn black loincloth; light baggy trousers tucked into cloth wraps from knee to ankle; plain dark boots. Bare chest and bare shoulders: no shoulder guard, no fur collar, no coat, no quiver, no axe.
> Each wrist wears a round iron shackle. A loop of broken chain hangs from the shackle on the left, two short links from the shackle on the right.
> Colours: cold only. Ash-grey skin, charcoal felt and leather, slate-grey cloth, blue-black iron, pale bone. Soft light from the upper left.
> Pixel art: large, even, square pixels of one size over the whole figure, the same size as in the reference; a dark one-pixel outline; few flat tones per material.
> Full figure, centred, feet visible, flat uniform bright green background (#28BE50).

**Kabul:**
- Duruş, boy ve beden eni referansla aynı. Omuz eni, yerden börk kenarına boyun en çok 0,29'u. v3'te 0,27; baltalıda miğfer alnına göre 0,38.
- Ayaklar yakın, bacaklar düz.
- Yüz ve bıyık aynı. İki göz çukuru tam görünüyor.
- Börk keçe gibi pütürlü; kenarı yumuşak, alnın üstünde; metal ve kürk yok.
- Kayış kesintisiz.
- Tam üç ok, ayrı yönlere bakıyor, domuzun dikenleri gibi yelpaze değil.
- Kaftan, sadak, omuzluk yok; renkler soğuk; zemin düz yeşil.

**Ret:**
- Kas yığını iri beden, baltalının kopyası.
- Hastalıklı, acınası, iskelet gibi beden.
- Kenar gözleri örtüyor.
- Börk büyücü ya da kovboy şapkası gibi.
- Sırtta sadak.
- Oklar demet hâlinde ya da kanlı.
- Yay düz ya da uzun.

## İstem 2: diz çökmüş, yay gerili (referans: resim 1'in sonucu)

> Redraw this exact character (same face, cap, skin, lean body, strap, sash, loincloth, leg wraps, boots and shackles) in a new pose, as clean finished pixel art, side view facing left, camera at the same height and distance, same pixel size.
> Pose: a kneeling archer at full draw. The far leg kneels with its knee on the ground and the shin flat on the ground behind, toes down; the near leg is bent with the foot planted forward and the knee up. Torso upright. The near arm is straight and level at shoulder height, its fist gripping the bow at the centre; the bow stands upright, fully bent. The string is pulled back to the chin by the other hand, that elbow raised behind at shoulder height. One arrow lies on the string, level, pointing left, its head past the bow.
> Only two arrows are still stuck in his back (upper back and lower back), the same as in the reference; the one that was in the top of the shoulder is gone.
> The eye sockets stay dark and empty. No glow, no motion lines, no dust.
> Same cold colours, same light from the upper left, a dark one-pixel outline, flat uniform bright green background (#28BE50).

**Kabul:**
- Okun yerden yüksekliği, ayakta boyun (börk hariç) yaklaşık yarısı: 0,44–0,52. Oyunda yerden 18–20 birim çıkar, çırağın beli.
- Tutan el kabzada, çeken el çenede, dirsek arkada.
- Arkadaki diz yerde.
- Baş, resim 1'in başıyla aynı.

**Ret:**
- Ayakta gerilmiş yay.
- Ok çaprazlama.
- Yay göğsün önünde, yatay.

## İstem 3: omzundan ok çekiyor (referans: resim 1'in sonucu)

> Redraw this exact character standing exactly as in the reference: same legs, same stance, the bow held in the near fist the same way. Only the far arm moves: it reaches up over the far shoulder and grips the arrow stuck in the top of that shoulder just below its fletching, pulling it out; the arrow is half drawn out, its dark iron head just leaving the skin.
> No blood, no ash, no particles, no motion lines. Same face, cap, body, clothing, shackles and the two other arrows in the back.
> Same pixel size, same cold colours, same light, a dark one-pixel outline, flat uniform bright green background (#28BE50).

**Kabul:**
- Bacaklar ve yay eli resim 1 ile üst üste çakışıyor.
- Uzak kol omuzdan doğal kalkıyor.
- El okun gövdesinde.

**Ret:**
- Kolun eklenmiş gibi durması.
- Sırtta sadak belirmesi.

Kül dökülmesi oyunda ayrı efekttir, resme konmaz.

## Üretimden sonra

- `kes_yesil` ile ayır, ayakta boy 294 px olacak ölçüde indir (oyunda 147).
- Katmanlar: saplı oklar (her biri ayrı, çekilen ok ayrı), beden, giyim, baş, yay, eller, göz ışığı. Göz ışığı üretilmez; v6'nın ayrı katmanı başla birlikte taşınır.
- Kirişin bırakılmış hâli için resim 2'nin yay katmanında yalnız kiriş düz çizilir. Tek elle değişiklik budur; raporda yazılır.

## Hangi hareket hangi resimden kredisiz çıkar

| Hareket | Kaynak resim | Kredisiz yol | Not |
|---|---|---|---|
| Boşta durma | 1 | Körmös boşta v2 gibi yumuşak nefes eğmesi; baş aynı resim | |
| Darbe | 1 | Körmös darbe v1 gibi geriye eğme, 4 kare | Diz çökmüşken vurulursa 2'den aynı yolla |
| Ölüm | 1 (ya da 2) | Darbe karesi + kodla küle dönüş (`AshDissolve`) | |
| Ok çekme | 3 | 1 → 3 arası 2 kare geçiş, çekilen ok ayrı katman; kül efekti ayrı | 3 yoksa bu hareket yok |
| Diz çökme | 1 → 2 | Kesme geçiş: 1 kare toz efektiyle (oyunda) | Ara kare yok. Yumuşak inişi 4. resim ya da video verir |
| Gerili bekleme (hazırlık) | 2 | Duruş tutulur, göz turkuaz yanar; hafif titreme kodla | Okunurluğun ana anı |
| Atış (bırakış) | 2 | Kiriş düz (tek elle değişiklik), ok ayrı parça çıkar; 2 kare | |
| Kalkış (diz → ayakta) | 2 → 1 | Kesme geçiş | Diz çökmeyle aynı sınır |
| Yürüme | yok | **Önerim: okçu yürümez** (yerinde durur, uzaktan atar) | Yürürse video ister, yaklaşık 1.631 kredi |

## 22 Aralık: kaslı beden, ilk çağrı başlamadı

- Beden kararı değişti: v3'ün sıska bedeni reddedildi ("sıska ne"). Yeni yön: pars gibi; geniş omuz, ince bel, belirgin kas, yağsız. Yukarıdaki İstem 1'in "narrow shoulders… not a heavy muscled brute" cümlesi ve omuz eni kabulü (en çok 0,29) artık geçersiz.
- Referans: `uretim_ref_v4_birlesik.png` (v2 gövde, v3 baş, kesintisiz kayış; kaynağı `uretim_ref_v4_birlesik_kaynak.png`). Akışta düğüm `dfWu7MiOS3Az8t0olCh7`, 2 kredi.
- Yeni İstem 1'in tam metni akışta, düğüm `m02IExudYAE9svyFLMqR`. Referanstan yalnız yüz, bıyık, yuvarlak kenarlı börk, açık göz çukurları, malzemeler, duruş yönü ve önde yay alınır. Oranlar metinden gelir. Yeni parçalar: dirseğe kadar kalın deri kolluk, kalın ve büyük boynuz yay.
- Tahmin 212,1 (liste), indirimli 106. Üretim çağrısı sunucu hatasıyla döndü ("Query rejected by admin query settings"). Üretim başlamadı, kredi düşmedi (sayaç 2). Çağrı yinelenmedi.
- Şef'in sözüyle aynı düğüm bir kez daha çalıştırıldı (`creative_run_flow_nodes`). Aynı hata geldi; üretim başlamadı, kredi düşmedi (sayaç 2, hak 16). Durduruldu: başka model, ayar ya da yol denenmedi.

## 22 Aralık akşam: v4 üretildi

- ElevenLabs düzelince aynı düğüm bir kez çalıştırıldı (istem ve ayar değişmedi). Üretim `3IzeMWmMLV8ZyvI5Qt9Y`, 2560×2560. Bedel 106; sayaç 2.372 → 2.479 (fark 107, 1'i açıklanamadı). İndirimli hak 15.
- Dosyalar: `okcu_v4_ham.png` (ham), `okcu_v4_kesik.png` (yeşilden ayrılmış, tam boy), `okcu_v4_294.png`, `okcu_v4_147.png`, `okcu_kormos_v4_onizleme.png`. Betikler: `tools/okcu_kormos_v4_ayir.py`, `tools/okcu_kormos_sayfa_v4.py`.
- Sonuç: model referansı çok yakından kopyaladı. Beden v2'nin bedeni; "oranları kopyalama" sözü tutmadı.
- Denetim:
  - Beden ince ama kaslı: karşılamıyor. Kaslı ve omuzlu, ama bel ve kollar v2 kadar kalın; ağır, iri yarı bir beden.
  - Göz çukuru açık: karşılıyor. Yandan tek göz görünüyor, börk kenarı kaşın üstünde.
  - Üç ok, ayrı yönler: kısmen. Üç ok sırtta ve ayrı açılarda, ama ince; ikisi neredeyse yatay.
  - Kayış tek parça: karşılıyor. Omuzdan kalçaya kopmadan iniyor.
  - Sadak, miğfer, omuzluk, kan: karşılıyor, hiçbiri yok.
  - Yay: karşılamıyor. İnce, köşeli bir çubuk; kalın ve büyük boynuz yay değil. Kiriş ince ama düzgün.
  - Eller: kısmen. Yay eli yayı tutuyor, bozuk değil. Boş el açık değil, yumruk.
  - Kolluk: kısmen. Bilekten kolun ortasına bir sargı var, dirseğe ulaşmıyor.
  - Duruş: bacaklar geniş açık (v2 duruşu); ayaklar sağlam.

## 23 Aralık: v5, yalnız baş referansı

- Kullanıcı v4'ün oklarını ve zincirini beğenmedi. Referansta gövde yok: v4 ham resminden yalnız baş kesildi (`tools/okcu_kormos_v5_ref.py`, `uretim_ref_v5_bas.png`; akışta `mbYfMAEXMKiqTIKygc2E`, sandbox'ta aynı kodla kuruldu). İstem Şef'in metni, aynen; tam metni düğüm `gjfPZ9vjeluP92qD3aiJ` içinde.
- Üretim `IgT8z34y26Rbbl8aVcdq`, 106 kredi (sayaç 2.505 → 2.611), indirimli hak 14.
- Ölçü: börk ucundan ayağa çizimde 339 px, oyunda 170 (Şef'in düzeltmesi; v4'teki 294 yanlıştı).
- Dosyalar: `okcu_v5_ham.png`, `okcu_v5_kesik.png`, `okcu_v5_339.png`, `okcu_v5_170.png`, `okcu_kormos_v5_onizleme.png`. Betikler: `tools/okcu_kormos_v5_ayir.py`, `tools/okcu_kormos_sayfa_v5.py`.
- Denetim:
  - İnce ama kaslı beden: kısmen. Belirgin biçimde ince, uzun ve hafif; v4'ün iri bedeni gitti. Ama kas zayıf okunuyor: deri kuru çatlak çizgileriyle kaplı, omuz geniş değil. Sıskaya yakın duruyor.
  - Yay: karşılıyor. Büyük, kalın, koyu boynuz, kavrama yeri sarılı, kiriş tek ve düz. Uçlar kemik rengi değil, koyu. Kavramadan aşağı ince bir sargı ucu sarkıyor.
  - Üç ok: kısmen. Kalın gövdeli, tüylü ve arka omza saplı; çevresinde yara izi var, yatay ok yok. Ama üçü aynı açıda, düzenli, paralel bir demet; kırık ok yok, boyları aynı. İstemin "düzenli yelpaze olmasın" sözü tutmadı.
  - Zincir: karşılıyor. Yalnız arka elde tek kelepçe, dört iri ve ayrı halka, dümdüz sarkıyor; oyun boyunda (170) okunuyor. Son halka kırık değil, kapalı.
  - Baş aynı mı: karşılıyor. Börk, yuvarlak kenar, göz çukuru, bıyık ve ense keçesi v4'tekiyle aynı.
  - Kolluk: karşılamıyor. Kalın deri kolluk yay kolunda değil, arka kolda (kelepçenin üstünde). Yay kolunda yalnız bilekte ince sargı var.
  - Eller: karşılıyor. Yay eli kavramayı tutuyor, arka el açık ve gevşek.
  - Yasaklar: karşılıyor. Kan, sadak, kürk, omuzluk, miğfer, boynuz, sakal yok.
  - Öteki: kuşak istenen arduvaz maviden daha parlak ve doygun mavi; peştamal mavi ağırlıklı. Çizim v4'ten daha sade ve düz; gövdedeki çatlak çizgileri kas yerine kuru toprak gibi okunuyor. Oklar oyun boyunda okunuyor, ama tek bir çubuk demeti gibi.

## 23 Aralık: v11, temizlenmiş v10b'den temiz resim

- Onay: kullanıcı v10'da "Koyu" dedi, sonra "Okçuyu ürettir" (Şef üzerinden). Sınır toplam 115 kredi.
- Taslak temizliği (`tools/okcu_kormos_v11_temiz.py`): sargı ile kulaklık arasındaki açık şerit koyulaştırıldı; ön omzun sol üst çizgisi elipsle düzeltildi; börk iki yönlü eşlemeyle yeniden kuruldu (yatay izler gitti); alın şeridindeki dikey çizgiler satır ortalamasıyla düzlendi; kelepçenin ucu yuvarlatıldı; okların eski yerlerindeki çentikler kenar düzeltmesiyle kapandı. Gözler sönük. Ense kapağının sağında ince açık bir şerit kaldı (çizimde 5 px).
- Referans: 339 ölçeğindeki temiz figür, 2 px pay, yeşil (40,190,80) zemin, 64 renk; kayıpsız WebP olarak sandbox'a gömüldü, md5 denetlendi, 4 kat yakın komşu büyütüldü, 1536 kareye ortalandı (`uretim_ref_v11.png`, `uretim_ref_v11_kucuk.png`/`.webp`). Yazı ya da kişisel bilgi yok.
- İstem (aynen):

  > Clean pixel art game sprite redraw of the reference image. Full body, strict side view, facing left. Keep the reference body, proportions, pose, silhouette and the position of the head exactly the same. A gaunt undead steppe archer foot soldier: broad shoulders and a full, deep chest, the front shoulder muscle clearly visible, the face set back behind the front edge of the chest, the head not small. Tall upright pointed felt cap with a slightly blunt tip and a thick rolled brim. Old dark cloth wrapped around the nose, mouth, chin and neck. Empty dark eye sockets, no glow. A quiver worn diagonally across the back holding three arrows. A plain iron cuff on the rear wrist. Ash-grey skin, dark outlines, flat limited colours, crisp hard-edged pixels, no anti-aliasing, no blur. Plain flat green background. No chains, no fur, no metal helmet, no arrows stuck in the body, no text, no letters, no shadow, no ground, no extra objects.

- Üretim `j5pjjqLNwaMbzCcB8lBh`: 2560 × 2560, 106 kredi. İşin toplamı 108 (sayaç 2.611 → 2.719).
- Ölçek: yeşil ayrıldı, börk ucu ile ayak altı arası v10b'deki gibi 335 px olacak biçimde indirildi (oran 0,14725). Oyun boyu bunun yarısı. Yüz, baş satırlarında gölgeden ölçüldü; bu yol v10b'de baş ortasını baş katmanıyla ölçülenden 3,5 px geride buluyor (%43,1'e karşı %40,1). Karşılaştırma iki resimde aynı yolla yapıldı.

  | | v10b temiz | v11 üretim |
  |---|---|---|
  | omuz eni (göğsün önü - arka omuz) | 116 | 104 |
  | baş ortası | %43,1 | %42,8 |
  | yüzün göğse uzaklığı | 16 px geride | 11 px geride |
  | börk ucu - ayak / kutu boyu | 335 / 346 | 335 / 347 |

- Denetim:
  - Beden, duruş, bacaklar, peştamal, börk, koyu sargı, ense kapağı, sadak ve üç ok, kelepçe: referanstakiyle aynı. Zincir, kürk, miğfer, saplı ok, yazı, zemin yok.
  - Ön omuz kası: kısmen. v10'da eklenen ön omuz yumrusu düzleşti; omuz eni %10 daraldı.
  - Yüz göğsün gerisinde: karşılıyor, ama 5 px yaklaştı.
  - Yay kolu kısaldı: yay gövdeye 22 px yakın.
  - Gözler: karşılamıyor. Göz çukuru boş ve koyu değil; açık renk, ortası koyu. Referanstaki göz de böyleydi, model onu kopyaladı.
  - Deri dokusu biraz daha gürültülü; renkler ve çizgi aynı.
- Dosyalar: `okcu_v11_ham.png`, `okcu_v11_uretim_tam.png`, `okcu_v11_uretim_339.png`, `okcu_v11_uretim_170.png`, `okcu_kormos_v11.png`. Betikler: `tools/okcu_kormos_v11_olc.py`, `tools/okcu_kormos_sayfa_v11.py`.

## 23 Aralık: yürüyüş videosu (okcu_yurume_v1)

- Onay: "Evet, üretilsin" (Şef üzerinden), toplam sınır 3.400. Tahmin 1.628,77 (sınır 1.640), tek çağrı. Sayaç 2.719 → 4.350: video 1.629, yükleme 2. İndirim yok.
- Başlangıç ve bitiş karesi `video_bas_yurume.png`. Sandbox'ta kayıpsız WebP'den kuruldu, iki md5 tuttu. Düğüm `OsJaQOjzt3Pz56i1U7N1`, video düğümü `OSoBe971HnH9AqH8qBN2`, üretim `y5cZI5uY1LKvvnxeDNgL`.
- İstem: `okcu_hareket_plani.md` 3. bölüm, aynen.
- Video: `anim/okcu_yurume_v1.mp4`, 640 × 640, 97 kare, 24 kare/sn. Kareler `anim/yurume_v1_kare/`.
- Çeviri (`tools/okcu_yurume_video.py`):
  - yeşil silindi;
  - 0. kare v12 boyuna göre ölçeklendi (0,906);
  - her kare kendi kalça ortasıyla köke, en alt çizmesiyle zemine oturtuldu;
  - kareler v12'nin 48 rengine eşlendi; videonun koyu kenarlarındaki yeşil saçak böyle gitti.
  - Ekleme, kaydırma, elle çizim yok.
  - Çıktılar: `anim/yurume_v1_339/`, `anim/okcu_yurume_v1_temas.png`, `anim/okcu_yurume_v1_yan_yana.png`, `anim/okcu_yurume_v1_aday.gif` (video hızı), `anim/okcu_yurume_v1_aday_yavas.gif` (4 kat yavaş), `anim/okcu_yurume_v1_olcu.json`.
- Döngü: kareler 56–83, 28 kare = 1,17 sn. Bir adım 0,58 sn, istenen 0,6 sn. Son kareden ilk kareye gölge farkı 1.882 px; en yakın öteki aday 54–81.
- Görülenler:
  - Yürüyüş yerinde değil: kalça 4 saniyede 122 px (339 ölçek) sola kaydı. Kök düzeltmesiyle giderildi.
  - Zemin kaydı: video ortasında figür 9–14 px aşağı indi. Ayak tabanıyla düzeltildi.
  - Yay DİK DEĞİL: istemin tersine yürüyüş boyunca öne-aşağı, neredeyse yatay tutuluyor; ok yok, kiriş tek. Yalnız ilk 8 ve son 8 karede dik (başlangıç ve bitiş karesinin zorlaması).
  - 88. kareden 89. kareye sıçrama: model bitiş karesine birden döndü. Döngü bu bölgeye girmiyor.
  - Boy: döngüde börk ucundan çizmeye 348–359 px, v12'de 335 (%4–7 uzun). Baş eni aynı (84–92, v12'de 86); fark bacaklarda ve gövdede.
  - Görünüş: gövde v12'den daha açık gri, kaslar daha düzgün ve parlak; börk, sargı, sadak, üç ok, kayış, kelepçe ve sargılar duruyor. Dönüş (dörtte üç) korunmuş.
  - Arka kol yumruk hâlinde sallanıyor, istendiği gibi. Duruş dik, kambur yok.
- "Güzel his" listesi:
  - a. Siluet: karşılıyor. Adımlar düz gölgeden okunuyor, yay gövdenin önüne taşıyor.
  - b. Üç aşama: uygulanmaz (yürüyüş).
  - c. Ağırlık: kısmen. Temasta gövde iniyor, ama adımlar hafif; "ağır adım" az.
  - d. Zamanlama ve e. Oyunun desteği: oyunda bakılmadı.
  - f. Tutarlılık: kısmen. Baş boyu aynı; gövde %4–7 uzun, renk daha açık, yay tutuşu v12'den farklı.

## 23 Aralık: saldırı videosu (okcu_saldiri_v1) ve iki klibin ortak çevirisi

- Onay: "Evet, üretilsin" (toplam en çok 3.400), Şef'in "saldırıya geç" sözüyle. Tahmin 1.628,77, tek çağrı. Sayaç 4.460 → 6.091: video 1.629, yükleme 2. Okçu toplamı 3.262; sınırdan 138 kaldı.
- Başlangıç ve bitiş karesi: sandbox'ta yürüyüşün başlangıç karesinden figür kesilip sağ alta taşındı; tuval md5 `5b1b3e55…`, `video_bas_saldiri.png` ile birebir. Düğüm `OuNfBvuJ6D42tGLrFK7c`, video düğümü `cAGyvwoLg2nGw65z4gF6`, üretim `LZwNosDx7bJ53G2vzNpX`.
- İstem: `okcu_hareket_plani.md` 4. bölüm, aynen.
- Video: `anim/okcu_saldiri_v1.mp4`, 640 × 640, 97 kare. Kareler `anim/saldiri_v1_kare/`.
- Videodaki akış:
  - 0–1: dik yay, sonra alçak yaya geçiş;
  - 2–13: el başın üstünden sadağa uzanır, ok çekilir (12'de ok dik yukarıda);
  - 14–24: ok öne getirilir, alçak yaya konur;
  - 25–33: diz çökme;
  - 34–37: yay kalkar, kiriş gerilir;
  - 38–64: gerili bekleyiş;
  - 65: bırakma, ok kadrajdan çıkar;
  - 66–77: ceza;
  - 78–84: yay iner;
  - 85–89: kalkış;
  - 89–96: ayakta, yay aşağıda sarkık.
  - Sonda ani dönüş YOK: model bitiş karesine dönmedi.
- Ortak çeviri (`tools/okcu_video_cevir.py`, Şef'in kuralları):
  - Boy, klip başına tek oran: yürüyüş 0,8645 (döngünün boy ortancası 335), saldırı 0,906 (0. kare v12). Ölçülen boy: yürüyüş 331–342; saldırıda ayakta 338–340, diz çökük 253–264 (kaba pozda 250).
  - Renk, klip başına tek parlaklık eğrisi: klibin parlaklık dağılımı v12'ninkine eşlendi, sonra v12'nin 48 rengine. Ortalama parlaklık zaten aynıydı (68–72'ye 68,6); fark kontrasttaydı: videonun koyuları açık, açıkları koyu. Doku eklenmedi.
  - Yürüyüş yeniden çevrildi: `anim/yurume_v1b_339/` ve `okcu_yurume_v1b_aday(_yavas).gif`. Eski v1 dosyaları duruyor.
  - Saldırı 27 kare, oyunda 1.500 ms:
    - ok alma 3–14 (7 × 50);
    - koyma, diz, germe 17–35 (7 × 40);
    - gerili 40 (170);
    - atış 66 (60);
    - ceza 68, 70, 72 (3 × 60) ve 76 (110);
    - kalkış 79, 81, 83, 84, 87, 89, 91 (7 × 50).
    Çıktılar: `anim/saldiri_v1_339/`, `okcu_saldiri_v1_aday(_yavas).gif`, `okcu_saldiri_v1_onizleme.png`.
  - Kullanılmayanlar: 1 (bulanık geçiş), 65 (uçan ok karede; ok kodda uçar), 85 ve 86 (kalkışta bulanık, çift kenar), 96.
- Görülenler:
  - Yay ok almada alçakta yatay: yürüyüşteki alçak tutuşa bağlanıyor (`okcu_yurume_saldiri_gecis.png`). Ama kol yürüyüşün son karesinden saldırının ilk karesine bir anda başın arkasına çıkıyor; arada kare yok (video 2. karede kolu zaten kaldırmış).
  - Ceza: açık el geride ve yukarıda, gövde biraz geri; istendiği gibi. Yay İNMEDİ: kol önde uzanık, yay dik kalıyor. Gerili (40) ile ceza (76) gölge örtüşmesi %62, diz üstü %52; kaba pozda %54 / %45 hedeflenmişti. Gölgede ayıran şey yalnız kiriş, ok ve kalkık açık el.
  - Fazladan ok: 82'den sonuna dek, elde yayın yanında ucu yere bakan dik bir ok var. Tasarımda yok.
  - Sadaktaki ok sayısı 2 ile 3 arasında oynuyor; sonda 3.
  - Kiriş tek; gerilide V net. Atış karesinde (66) çeken el hafif bulanık.
  - Kalkış sonu (91) v12 değil: yay aşağıda sarkık, kol yanda.
  - Göz ışığı videoda yok (istenmedi); ayrı katman.
- "Güzel his" listesi:
  - a. Siluet: karşılıyor; ok alma, diz çökme ve gerili duruş gölgeden okunuyor.
  - b. Üç aşama: kısmen. Gerilme ve gerili bekleyiş güçlü; atıştan sonraki kalış yayın inmemesi yüzünden zayıf.
  - c. Ağırlık: karşılıyor. Diz çökme ve kalkış ağır.
  - d. Zamanlama ve e. Oyunun desteği: oyunda bakılmadı.
  - f. Tutarlılık: kısmen. Boy ve renk v12'ye çekildi; fazladan ok ve sadak sayısı tutarsız.

## 23 Aralık: saldırı v2, bekleme, darbe (kredisiz düzeltme turu)

- Şef'in sözüyle. Yürüyüş kullanıcıca onaylı ("okçu güzel olmuş").
- Saldırı v2 (`tools/okcu_saldiri_v2.py`, `anim/saldiri_v2_339/`):
  - 3–17 atıldı: yay orada öbür eldeydi. Bu kusuru ilk raporda kaçırmıştım; Şef buldu.
  - 83–84 atıldı.
  - Kareler ve süreler: 20, 23, 26, 29, 32, 35 (6 × 70); 40 (380); 66 (60); 68, 70, 72 (3 × 60), 76 (110); 79, 81, 87, 89, 91 (5 × 70). Toplam 1.500 ms.
- Fazladan ok temizliği (`anim/okcu_ok_temizlik.png`, önce ve sonra):
  - 87: okun elden aşağısı silindi (659 px). Üstü yayın kenarından ele iniyor, kiriş gibi okunuyor; ona dokunulmadı.
  - 89 ve 91: ok silindi (1.335 ve 1.118 px). Yayın üst ucundan ele tek ince kiriş çizildi: 1 px açık (89, 97, 106) ve yanında 1 px koyu (14, 18, 20), v12'nin kiriş renkleri. Kiriş, sarkık yay kolunun altında görünüyor.
  - Başka çizim yok. Silinen yerin altına çizgi uydurulmadı; altta zemin vardı.
- Bekleme (`anim/bekleme_v1_339/`): temizlenmiş 91'den, tek parça yumuşak eğilme. 8 kare, 1.800 ms. Börk 2 px, omuz 3 px iner; dizden aşağısı sabit. 0 ve 7, 91'in aynısı.
- Darbe (`anim/darbe_v1_339/`): Körmös yöntemi ve sayıları (omuz geriye 16, 42, 20, 4 px; çöküş 2, 8, 4, 2). 4 kare, 300 ms. 1 en açık kare; ölüm buna (`AshDissolve`).
- Gösterim:
  - `anim/okcu_birlesik_v1.gif` (oyun hızı) ve `_yavas.gif` (4 kat yavaş): bekleme → 2 adım yürüyüş → saldırı → bekleme, yanında siyah gölge.
  - `anim/okcu_gecisler_v2.png`: geçiş kareleri yan yana.
- Kod notu: `anim/okcu_kod_notu.md` ve `.json`.
- Ok yüksekliği: resimdeki ok, planın 19,5 biriminden 8 birim yukarıda (27,5).

## 23 Aralık: yay temizliği yeniden (saldırı v3, bekleme v2, darbe v2; kredisiz)

- Şef'in sözüyle. Akış, bekleme ve darbe uygun bulundu; yalnız yay temizliği olmamıştı.
- Betik `tools/okcu_saldiri_v3.py`, kareler `anim/saldiri_v3_339/`. Eski v2 çıktıları duruyor.
- 91 ve 89 (kol çentiği ve kiriş):
  - Okun yayın üstünden geçtiği satırlarda (91: 188–197, 89: 186–196) kolun dış kenarı gözle eğri olarak çıkarıldı.
  - Okun örttüğü yer aynı satırda hemen sağdaki kendi kol dokusuyla dolduruldu (91: 10 px, 89: 22 px). Çentik kapandı.
  - Kiriş yayın iki ucu arasında tek düz çizgi: sol üst uçtan başlar, yayın üstünden gövdeye gider.
  - Renk ve kalınlık yürüyüş 56'dan: 2 açık + 1 koyu.
  - Yalnız boş piksele çizildi; kol, el ve gövde arkasında kalan yer görünmez. Gövdeye girince durur, öbür yanda yeniden çıkmaz.
- 87:
  - Okun küt üst parçası silindi; kol aynı yöntemle kapatıldı (93 px).
  - 225–262 satırlarında ok düz çubuk olarak silindi; yanında kalan kırıntı da gitti.
  - Elin ve kolun açık kalan sol kenarına v12'nin koyu dış çizgisi kondu (yalnız o piksel).
  - Kiriş üst uçtan alt kolun bacak arkasına girdiği yere.
- 89'u atma denemesi: 87→91 siluet örtüşmesi 0,36 (87→89 0,50, 89→91 0,57). Sıçrama büyüyor; 89 kaldı.
- Bekleme v2 ve darbe v2 yeni 91'den türetildi; sayılar aynı.
- Yay ucu, köke göre:
  - bekleme (−139, −193), yürüyüş 56 (−121, −198);
  - uca en yakın yürüyüş karesi 58 (−128, −198), fark 11 px.
- Göz ışığı yerleri ve okun yükseklik kararı kod notunda (`anim/okcu_kod_notu.md`).
- Gösterim:
  - `anim/okcu_yay_temizlik_v2.png` (3 kat, önce/sonra, yanında yürüyüş 56);
  - `anim/okcu_birlesik_v2(_yavas).gif`;
  - `anim/okcu_gecisler_v3.png`.

## 23 Aralık: sırtından ok çekme videosu (okcu_oksokme_v1), KÖTÜ

- Onay: kullanıcı "Evet, üretilsin", Şef üzerinden; tek video, en çok 1.640 kredi.
- Üretim: bytedance-seedance-v2-mini, 480p, 1:1, 4 sn, sessiz, tek çağrı.
  - Akış `s3nn4AlIcJsnasWQIyDu`, düğüm `Jbo1NMrekwpqcZhxr6OI`, üretim `xHuOCYKmwi4vIr3MJzFd`.
  - Başlangıç ve bitiş kareleri sandbox'ta kayıpsız WebP'den kuruldu; ikisinin RGB md5'i yereldekiyle aynı çıktı (d82de37e…, f4fefa28…).
- Harcama: 1.633 kredi (video 1.629, yükleme 4); sayaç 6091 → 7724.
- İstem: `v4_hazirlik/oksokme_hazirlik.md`, Şef'in düzeltmeleriyle:
  - sadakta sayı yok, yalnız "exactly one arrow in his hand";
  - ön ayak tek küçük adım atar.
- Video ve kareler: `anim/okcu_oksokme_v1.mp4`, 97 kare, 24 kare/sn; kareler `anim/oksokme_v1_kare/`, `extract_frames.py` ile çıkarıldı.
- Ham GIF: `anim/okcu_oksokme_v1_ham(_yavas).gif`.
- İnceleme: `anim/okcu_oksokme_v1_inceleme.png`.

**Başlangıç tuttu:** ilk kare v3 91 ile %97 örtüşüyor. Eşleme 0,9 ölçek ve (−136, −130) kayma; ayrıca ayar gerekmedi.

**Yay iki kez el değiştirdi:**
- 7. karede koyu sargılı el, yani yay eli, yayı bırakıp sadağa uzanıyor.
- 8–56 arası yay kelepçeli elde ve ucundan tutuluyor.
- 58–62 arası yay yeniden soldaki ele geçiyor.

**Bitiş karesine uyulmadı:**
- Son 30 karede gövde yana dönük, yay dik, tam germe.
- Son kare v3 23 ile %54 örtüşüyor. Bütün kareler içinde en yakını 68 (%59).

**İyi olan:**
- Dirseğin yukarıda, elin sadakta olduğu an (12–40) siyah gölgede net.
- Tek ok çekiliyor, sadak bozulmadı, kadraj ve ölçek sabit kaldı.

**Kararlar:**
- Saldırı v4 kurulmadı: ok çekme kısmının tamamı ters elle yapılıyor, video 23'e bağlanmıyor.
- Oyunda saldırı v3 kalıyor; `anim/saldiri_v3_339/` ve kod notu değişmedi.
- İkinci üretim yok (Şef'in kuralı).

## 23 Aralık: ok çekme videosu KULLANILABİLİR (Şef), saldırı v4 kuruldu (kredisiz, onay bekliyor)

Şef 97 kareyi inceledi ve kullanıcıya gönderdi. Videonun el değişimi (7–10) gerçek bir okçu hareketi sayıldı. İkinci üretim yok.

**Çeviri** (`tools/okcu_oksokme_cevir.py` → `anim/oksokme_v1_339/`, 97 kare):
- Ölçek 0,9, kayma (−136, −130). Başlangıç karesi v3 91'in iki katıyla kurulmuştu; 0. kare v3 91'le örtüşüyor (siluet 0,94).
- Tek parlaklık eğrisi, v12'nin 48 rengi.
- Okun kahverengi gövdesi parlaklığı korunarak soğuk griye çevrildi.
- Kol ve ok tuvale sığmadığı için kareler büyük tuvalde: 595 × 547, kök 322, zemin 507.

**Klip** (`tools/okcu_saldiri_v4.py` → `anim/saldiri_v4_339/00–21`):
- Hazırlık 800 ms:
  - video 10 (40), 16 (40), 24 (90), 46 (60), 52 (60), 58 (60), 64 (50);
  - v3 26 (50), 29 (50), 32 (50), 35 (50), 40 (200).
- Sonrası v3 66–91. v3 20 ve 23 düştü.
- Şef'in önerisinden sapmalar ve nedenleri:
  - 26 araya girdi: 64 → 29'da börk ucu tek karede 78 px iniyor; v3'te en çok 46 px inmişti. 26 ile 52 + 26 px.
  - 46, 52 ve 58 60'ar ms: göz ışığı 350. ms'de bir kare sınırına (64'ün başı) denk gelsin.
  - 29–35 50'şer ms, gerili 40 200 ms: 26'nın 50 ms'ine yer açmak için.
- Göz ışığı 64'ten 40'a yanık; yerler kod notunda.
- v3 26'nın uyluk lekesi açıldı: 278 piksel, × 1,39, dokusu korundu.
- `saldiri_v3_339/` değişmedi; sağlama toplamı önce ve sonra aynı.

**Gösterilenler** (`anim/`):
- `okcu_saldiri_v3_v4.gif` ve `okcu_saldiri_v3_v4_yavas.gif`: v3 | v4, altta siyah gölge, göz ışığı işaretli.
- `okcu_saldiri_v4_gecisler.png`: 91'den 40'a bütün kareler.
- `okcu_saldiri_v4_ayrinti.png`: el değiştirme, diz çökme, leke, 32 → 35 elleri.
- Kod notu: `okcu_kod_notu_v4.md` ve `.json`. v3 notu değişmedi.

**Raporlananlar (düzeltilmedi):**
- Ok sadaktan ucu yukarıda çıkıyor.
- Diz çökerken yay 100 ms yatıyor (64'te dik, 26–29'da yatık).
- 32 → 35'te eller yer değiştiriyor; yalnız büyütmede seçiliyor.

**Plan B** (ayakta atış, video 68–80) kurulmadı.
