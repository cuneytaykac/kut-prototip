# Ağaçtan ve yaydan sıçrayış: sonuç ve plan (24 Aralık 2026)

## Sonuç: ikisi de oyuna çevrildi, paket hazır, oyuna girmedi

**En zayıf yanı ağaçta uzanan el:** yumruk değil, tek parmağıyla ileriyi gösteriyor (0,24 sn, oyun uzaklığında görülüyor). Kare seçerek kurtulunmuyor.

- **Karar (24 Aralık):** kullanıcı "bi minisiyle de dene bunu" dedi; yayda toplanıp açılma. Tek çağrı, Seedance 2.0 **Mini**, 480p, 5 sn: 2.443 + hazırlık 22 = **2.465 kredi**. Yinelenmez.
- **Mini mankene uydu:** ağaçta kayma 0 kare, yayda video 1 kare önde (altı karede 2), 114. kareden sonra dondu. El ve ayağın farkı ortalama ağaçta 2,6, yayda 3,3 ekran pikseli (en çok 12 ve 14). Kopuş kareleri net.
- **Ders:** manken yöntemi Mini'de de tuttu, büyük modelin yarı bedeline. İsteme benzetme yazma: "like an arrow" boşlukta gerçek bir ok, "points the way" parmakla gösteren el çizdirdi.
- Oyuna alma ve zayıf kareler: `demirci_sicrayis_kod_notu.md`.

| 7. bölümdeki ölçüt | Sonuç |
|---|---|
| 1. Ayak ipte, en çok 1 birim | **Geçti:** ağaç 0,4, yay 0,1 birim |
| 2. Ağaçta el ilk 67 ms'de en az 120 piksel; duruş en az 80 ms | **Geçti:** 158 piksel; 102 ms |
| 3. Sondan düşüşe ve inişe en çok 40 piksel | **Geçti:** 31 ve 39 (yayın son 4 karesi ağacın inişinden) |
| 4. Baş en çok yüzde 3 farklı, bacaklar yer değiştirmez | **Baş geçmedi:** yüzde 3,5, ekranda yaklaşık 1 piksel. Bacaklar geçti |
| 5. Kopuşta bulanık el, çift uzuv, ikinci kabza yok | **Geçti;** parmak kusuru ayrı |
| 6. Gölgeden üç hareket ayrılır | **Geçti** |

Bundan sonrası üretimden önceki plandır; içindeki "önerim" ve bedeller o günkü hâlidir.

**Planın gördüğü en büyük risk:** hareketin asıl anı, ayağın nesneyi itmesi, oyunda yalnız 2 kare (33 ms) sürüyor. Video modeli bu en hızlı yeri bulandırırsa kopuş gücünü yitirir. Önlem 5. bölümde: videoda bu ana ağaçta 13, yayda 5 kare ayrılıyor. (Tuttu.)

## 1. İki hareket

Oyunda sıçrayış 0,56 sn, 176 birim, tepesi 50 birim (Kodlama'nın `measure_leap` ölçümü tuşsuz 170 birim, 0,55 sn). İki klip de 34 kare × 17 ms, döngüsüz; ekranın her karesine bir çizim düşer. Çırak ekranda 147 piksel.

| Aşama | Klip karesi | Süre | Ağaç (`leap_tree`) | Yay (`leap_bow`) |
|---|---|---|---|---|
| Yüklenme | 0 | 17 ms + oyunun 35 ms duraklaması = **52 ms** ekranda | Yakın ayak ipin üstünde, diz kırık, iki kol geride | İki ayak kirişte, dizler göğse yakın, kollar arkada |
| Kopuş | 1–2 | 33 ms | Bacak dümdüz iter, kol arkadan öne savrulur | İki bacak birden açılır |
| Fırlama | 3–9 | 117 ms | Kol uçuş yönünü gösterir, uzak diz yukarıda, itici bacak arkada | Gövde ok gibi tek çizgi, kollar yanda geride |
| Uçuş | 10–21 | 200 ms | Kol iner, bacaklar toplanır | Dizler göğse, eller önde; sonra açılır |
| İnişe açılma | 22–33 | 200 ms | Yakın kol geride, uzak kol önde, dizler yarı kırık | aynı |

- **Tuş gecikmez:** ilk karede yüklenmiş duruş görünür, gövde aynı karede yola çıkar. Hazırlık ayrı süre istemez, oyundaki 35 ms duraklamanın içinde görünür.
- **Aileden ama karışmaz:** tutunmanın `it` karelerinde el duvarda ve gövde yana açılır; burada el boşta, yön ileri. Ağaç uzun ve tek dizli, yay düz ok, bugünkü dash alçak adım: üç siluet ayrı.

## 2. Oyun hızında okunuyor mu?

Oyunun uzaklığında, ekran pikseliyle, gövdeye göre:

| Elin ya da ayağın yolu | Ağaç | Yay | Süre |
|---|---|---|---|
| Yüklenme ve kopuş (0–4) | yakın el **150**, ayak 69 | iki ayak **65**, el 21 | 67 ms |
| Fırlama (4–9) | el 22 | el 9 | 83 ms: duruş tutulur, göz burada okur |
| Uçuş (9–22) | iki el 119 | iki el 127 ve 114, ayaklar 85–94 | 217 ms |
| Açılma (22–33) | el 38 | el 92 | 183 ms |

- Dört iri duruş var, küçük ara salınım yok. Ağaçta kolun ilk savruluşu çırağın ekrandaki boyu kadar (150 piksel); en hızlı karesi 60 piksel.
- Yayda gücü kol değil bacak ve gövdenin çizgisi taşıyor; el az oynadığı için **yayın kopuşu ağaçtan daha sakin görünür**. Karşılığını kirişin tepmesi veriyor.

## 3. Nesneyle eşleşme

- **Yer:** gerilmiş resimlerde ip ağaçta (üç biçimde de) ortanın 6 birim sağında, 12 birim yukarıda; kiriş yayda (iki biçimde de) 2–3 birim sağda, 11 birim yukarıda bükülüyor. Ayak 0. ve 1. karede tam orada.
- **Zaman, yay:** kiriş en çok 35. ms'de geriliyor, ayak 17–33. ms'de ayrılıyor: 1 kare fark.
- **Zaman, ağaç:** ağaç en çok 50. ms'de bükülüyor ve 100. ms'ye dek öyle kalıyor; ayak 33. ms'de ayrılmış oluyor. Yani ağaç, çırak gittikten sonra 4 kare daha bükük bekliyor. Kodlama isterse bekleyişi (`hold_time` 0,05) kısaltıp ağacı ayakla aynı anda geri teptirebilir; hareket buna göre değişmez.
- **Zayıf yanı:** tuşa ortadan uzakta basılırsa (oyun 16 birime izin veriyor) ayak ipten o kadar kayar. Erken basınca gövdeye ya da yayın dalına denk gelir, doğal durur; nesneyi geçtikten sonra basınca 52 ms boşta kalır. Sola sıçrayışta nesne aynalanmadığı için ayak ipe değil gövdeye basar.
- **Çaresi, isterse Kodlama:** kopuş karesinde yalnız görüntüyü ipe çekip 0,1 sn'de bırakmak (`wall_hold` görüntüsündeki yöntem). Şart değil.

## 4. Bağlantılar (elin bir karede sıçraması, ekran pikseli)

| Geçiş | Yeni | Bugün |
|---|---|---|
| Koşudan kopuşa | ort. 77, en çok 94 | dash duruşuna ort. 71, en çok 86 |
| Klibin sonundan düşüşe (`jump_fall` 0) | **32** (4. kareden başlarsa 19) | dash'ten düşüşe 71 |
| Klibin sonundan inişe (`jump_land` 0) | 40 | 33 |
| 0,16. saniyede çakışa (`plunge` 3) | ağaç 98, yay 107 | 123 |

- Kopuşa giriş bilerek sert: 52 ms duran, okunan ilk duruş o. Gövde de o karede 9 birim öne atılır.
- Çakışa geçiş hâlâ büyük, çünkü kılıç bir karede kından başın üstüne geliyor. Bugünkünden iyi, dikişsiz değil.
- **Kod:** `LeapLook.clip` adları hazır, klip gelince kod değişmeden oynar. İsteğe bağlı tek satır: boş sıçrayışta klip bitince `jump_fall` 4. kareden başlasın.

## 5. Video: tek mi, iki mi?

**Önerim tek video.** Tutunmada üç klip tek videodan çıktı. İki hareket 5 saniyeye (120 kare), koşuda modelin birebir izlediği hızı geçmeden sığıyor; yalnız aradaki geçiş kıl payı üstünde, o bölüm oyunda kullanılmıyor. Zaman eşit değil, harekete göre dağıtıldı: hızlı yerde çok, durgun yerde az kare. Diziliş `demirci_sicrayis_manken_video.png`.

| Bölüm | Video karesi | El ya da ayak, kare başına en çok (boyun binde biri) |
|---|---|---|
| Koşu duruşundan ağacın yüklenmesine | 0–11 | 70 |
| Ağaç, 34 klip karesi | 12–59 | 63 |
| Ağacın sonundan yayın yüklenmesine | 60–73 | 72 |
| Yay, 34 klip karesi (son iki kare bekleyiş) | 74–119 | 58 |
| Karşılaştırma: tutmuş koşu mankeni | | 70 |

Figür bütün karelerde kadrajın içinde (en dar pay yüzde 8), boyu ve ilk duruşu koşu videosuyla aynı. Görünüş resmi de koşudaki, yalnız altındaki yer şeridi düz yeşile döndü (`demirci_sicrayis_gorunus.png`); çırağa dokunulmadı. Biri bozuk çıkarsa yalnız o hareket 4 saniyelik yeni videoyla, yeni onayla yapılır (3.909); yani en kötü durumda toplam 8.795.

### Bedeller

Var olan akışta, hiç çalışmamış bir taslak düğümde yalnız fiyat soruldu; düğüm eski ayarına döndü, kredi sayacı değişmedi (17.127). Bedel = (manken süresi + video süresi) × saniye fiyatı; büyük modelde 488,6, Mini'de 244,3. Aracın verdiği iki fiyat bu formüle uyuyor: 4,04 sn örnek + 4 sn = 3.929, + 5 sn = 4.418. **5 saniyelik mankenin fiyatı doğrudan sorulmadı, çünkü manken daha yüklenmedi;** aşağıdaki sayılar hesap. Videoda indirim hakkı kalmadı.

| Seçenek | Model | Kredi | Görüş |
|---|---|---|---|
| **Tek video, 5 sn** | Seedance 2.0, 480p | **4.886** | Önerim |
| Tek video, 4 sn | Seedance 2.0, 480p | 3.909 | Girişe ve geçişe pay kalmıyor |
| İki ayrı video, 4'er sn | Seedance 2.0, 480p | 7.818 | En güvenlisi, hareketler iki kat yavaş |
| Tek video, 5 sn | Seedance 2.0 Mini, 480p | 2.443 | Manken yöntemi bu modelde hiç denenmedi |

Uygun değil: yeni Seedance 2.6 (4 sn için 14.779) ve 2.6 Flash (5.938); en düşük çözünürlükleri 720p, bize gerekmiyor. Her manken videosu için ayrıca yaklaşık 18 kredi hazırlık. Yayda takla seçilirse bedel aynı, yalnız istemin ikinci sıçrayışı değişir. Üretimden hemen önce gerçek videoyla fiyat bir daha sorulur.

## 6. Katmanlar

13 katman öteki kliplerle aynı. Kılıç iki harekette de **kında**; kabza kuşağın önünde, kın arkada uçuşa göre sürüklenir ("kılıç geride" böyle karşılanıyor). Elde kılıç yok, namlu katmanı boş: koşu, dash ve düşme de kında, elde olsa iki uçta bir karede belirip kaybolurdu. Düşmana sıçrayışta kılıcı bugünkü `plunge` çıkarır. Kor kendi katmanında. Al boya sonradan, yeni boya aracıyla.

## 7. Kabul ölçütleri (oyun hızında, 147 piksel boyda)

1. 0. ve 1. karede ayak ipin büküldüğü yere en çok 1 birim uzakta.
2. Ağaçta el ilk 67 ms'de en az 120 piksel yol alır; fırlama duruşu iki harekette de en az 80 ms tutulur.
3. Klibin sonundan `jump_fall` ve `jump_land` 0. karesine el sıçraması en çok 40 piksel.
4. Baş boyu öteki kliplerden en çok yüzde 3 farklı; yakın ve uzak bacak hiçbir karede yer değiştirmez.
5. Kopuş karelerinde bulanık el, çift uzuv, ikinci kabza yok.
6. Düz siyah gölgesinden ağaç, yay ve dash birbirinden ayrılır.

Geçmezse oyuna girmez, bugünkü hâli kalır.

## 8. "Güzel his" (manken için)

| Madde | Durum |
|---|---|
| a. Siluet | karşılıyor: üç ayrı gölge. Kılıç kında olduğu için gövdenin dışına az taşar |
| b. Üç aşama | karşılıyor: yüklenme 52 ms, kopuş 33 ms, tutulan duruş 117 ms |
| c. Ağırlık | kısmen: gövde iter ve uzar; saç, önlük ve kuşağın gecikmesi mankende yok, videodan gelecek |
| d. Zamanlama | oyunda bakılmadı; hesapta tuşun basıldığı karede çıkıyor |
| e. Oyunun desteği | oyunda bakılmadı; duraklama, kül ve nesnenin sallanması hazır |
| f. Tutarlılık | videodan sonra ölçüldü: kısmen, baş yüzde 3,5 büyük |

## 9. Benzer oyunlar

| Oyun | Nasıl yapıyor | Bize ne diyor |
|---|---|---|
| [Sonic 2](https://s3unlocked.blogspot.com/2017/08/spring-theory.html) | Yaydan sekince kendi duruşu 49 kare görünür, yaklaşık yükseliş kadar; sonra yürüyüşe döner. Bazı yaylarda ayrı bir dönüş hareketi var | Kopuş duruşu tepeye dek kalsın; her nesnenin hareketi ayrı olabilir |
| [Rayman Legends](https://www.gamedeveloper.com/design/5-tips-to-make-your-game-animations-better) | Zıplamada hazırlık karesi yok, tuşa hemen karşılık verir | Yüklenmeyi tuşun önüne koymadık, duraklamanın içine sakladık |
| [Nine Sols](https://twinfinite.net/guides/how-to-use-green-orbs-in-nine-sols/) | Havada yeşil küreye tekme atınca gittiği yöne fırlar | Değen ayaktır, yönü oyuncu belirler; bizimkine en yakını |
| [Ninja Gaiden: Ragebound](https://games.gg/ninja-gaiden-ragebound/guides/ninja-gaiden-ragebound-combat-guide/) | Havada düşmandan ya da mermiden sekip vuruşa bağlar | Sıçrayış vuruşa bağlanmalı; bizde çakış |
| [Dead Cells](https://www.jikguard.com/news/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-dead-cells) | Önce en az kareyle ana duruşlar, sonra ara kareler | Dört iri duruş önce, geçişler sonra |

Oyunları oynayarak değil, yazılardan okudum; süreleri Sonic dışında yazılarda yok.

## 10. Onaydan sonra

Manken videosu yüklenir → gerçek fiyat sorulur → tek çağrı, yinelenmez → 7. bölümle kabul → katman, al boya, paket → Kodlama'ya kopya listesi. Harcama aynı gün `art_src/harcama.md`'ye.

**Dosyalar:** `tools/demirci_sicrayis_manken.py` (duruşlar, yol, video dizilişi; `--video <klasör>` 120 kareyi ve görünüş resmini çizer), `tools/demirci_sicrayis_hedef.py` (GIF'ler).

## Ek: istem taslağı

[V] manken videosu, [R] görünüş resmi (`demirci_sicrayis_gorunus.png`). Araya, tutmuş koşu isteminin LOOK bölümü aynen girer (`concepts/prompts.md`, `demirci_kosu4_v1` bölümü).

> Replace the plain white and grey mannequin in [V] with the blacksmith's apprentice from [R], with all original motions, timing and camera work of [V] preserved. [R] is the first frame of the video. One continuous shot, 2D pixel-art game animation, exact side view, he faces right throughout.
>
> MOTION, frame by frame as in [V]: the same pose at the same moment, the same speed. Two powerful leaps, one after the other, in smooth, sharp slow motion. He is in the air in the middle of an empty green picture; there is no ground, and his hips stay at the same spot. The mannequin's white arm and leg are his near arm and leg, its dark grey arm and leg are his far ones; they never swap sides.
>
> FIRST LEAP: he sinks into a deep push-off crouch, the near foot drawn up behind him, both arms pulled back. Then he bursts forward and up: the near leg kicks out straight behind him, the far knee drives up in front, the near arm sweeps from behind, down past the hip and forward, and points the way. He holds this long, stretched line. Then the near leg folds and swings forward, the near arm drops and swings back, the far arm comes forward for balance, both knees stay softly bent.
>
> SECOND LEAP: he crouches deeply with both feet side by side and both arms stretched back. Then his whole body snaps into one straight line like an arrow, head first, both legs together behind him, both arms back along his sides. He holds it. Then he tucks tightly, both knees up to the chest, both hands in front of the shins, and opens again: legs under him, near arm back, far arm forward.
>
> The head stays in strict profile and looks ahead in every pose. Hands, feet and forearms stay as sharp as the rest of the picture, also in the fastest moments.
>
> WAIST: the scabbard hangs loosely behind the hip. It trails behind him in both launches and follows every change of the body a beat later; the end of the sash follows another beat later. The hands never touch the hilt, the scabbard or the sash. In the tuck the apron stays between the chest and the thighs.
>
> PICTURE: the flat matte green background stays exactly as in [V], empty: no ground, no strip, no marks, no shadow. The same scale in every frame, the whole body always inside the frame; no zoom, no rotation, no shake. Nothing else: no mannequin parts, dust, sparks, speed lines, motion blur, afterimage, double limbs, second person or text. Crisp, detailed pixel art with thin dark outlines as in [R], every frame as sharp as a still picture, no deformation, no drift.
