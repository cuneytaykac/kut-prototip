# Yeni koşu videosu: plan ve sonuç (24 Aralık 2026)

**Sonuç: tuttu.** Kabul ölçütlerinin hepsi geçti. Bir koşulu var: oyunda kare **yola** bağlanmalı, yoksa kullanıcının 180 Hz ekranında ayak yine 10 piksele kadar titrer. Oyuna alınmadı, Godot'ta bakılmadı, commit yok.

Üretim: `bytedance-seedance-v2` (büyük model), tek çağrı, 3.705 kredi. Hazırlık 28 kredi (söylediğim 10–20'yi aştı: mankenin renk etiketi yanlış çıktı, ikinci kez yüklendi). Toplam 3.733.

## 1. Sayılar

Oyunda, 130 birim/sn, 1080p. Hepsi oyun boyuna çevrilmiş ve boyanmış karelerden ölçüldü.

| | Bugün | Kabul | Yeni koşu | |
|---|---|---|---|---|
| Dakikada adım | 276 | 175–205 | 189 | geçti |
| Adım boyu | 0,77 boy, 113 piksel | en az 1,03 boy | 1,12 boy, 165 piksel | geçti |
| İki ayak birden havada | 75 ms | en az 130 ms | 167 ms | geçti |
| Gövdenin inip kalkması (çeneden) | 3,5 piksel | en az 6 | 8,5 piksel | geçti |
| Basan ayağın yerde oynaması, 60 Hz | ort. 15, en çok 20 piksel | en çok 2 | ort. 0,9, en çok 1,3 | geçti |
| Aynısı, 180 Hz, kare süreyle | ort. 21, en çok 28 | en çok 2 | ort. 6,6, en çok 10 | **kalır; kare yola bağlanınca en çok 1,3** |
| Ham videoda ayağın düz doğrudan sapması | | en çok 4 piksel, hız ±%6 | en çok 1,4 piksel, hız +%3 ile +%5 | geçti |
| Baş boyu, eski koşuya göre | | ±%3 | en −%1,7; boy +%2,9 (sınıra yakın, saç uçları dahil); alan −%1 | geçti |
| Kare, tur | 52 kare, 1.306 ms (3 tur) | | 38 kare, 633 ms (1 tur) | |

**Gözle:** yüz 38 karede de aynı ve eski koşudaki yüz; tek kabza; bacaklar yer değiştirmiyor (yakın kol geride, yakın bacak önde); uzak kol gövdenin arkasında; tur dikişi komşu iki karenin farkından küçük (9,6'ya karşı 10,3).

**"Güzel his":** a Siluet: karşılıyor. b Üç aşama: uygulanmaz (döngü). c Ağırlık: karşılıyor (inişte diz kırılıyor, gövde çöküyor). d Zamanlama: oyunda bakılmadı. e Oyunun desteği: oyunda bakılmadı. f Tutarlılık: karşılıyor; saç eski koşudan az uçuşuyor.

**Filmler:** `demirci_kosu3_kabul_1_video_manken.gif`, `_2_video_oyun.gif`, `_3_eski_yeni.gif` (oyunun hızı, aynı tuşlar), `_4_ayak.gif` (7 kat yavaş). 3 ve 4 oyunun kendi kareleri, hızı ve kurallarıyla Godot dışında kuruldu.

## 2. Zayıf yanları

- 8. karede (17 ms) uzak el kabzanın arkasında bulanık. Yerine koyacak temiz eş kare yok.
- Videoda 42 ile 43 arasında bir kare atlamış. O yüzden ilk tur değil, kesintisiz 54–91 kullanıldı.
- 85 ve 86. karelerde uzak el yarı saydam çıkmıştı; yerlerine önceki turun aynı andaki **bütün** karesi kondu (47, 48).
- Ayak yerde dursun diye kareler bütün hâlinde en çok 2 ekran pikseli, komşu kareye göre en çok 1 piksel kaydırıldı. Parça oynatılmadı.
- Bugünkü al boyanın lekeleri yeni koşuya da geçti. Koşarken uzak bilekteki kırmızı leke yanıp sönüyor (5. bölüm).

## 3. Sorulanlar

- **Hareket referansı:** şemada iki modelde de aynı kapı var, `reference_videos`, yani genel referans. Ayrı bir "hareket" girişi yok; videonun hareketi vereceğini istem söylüyor. Büyük modelle Mini arasında bu konuda şekil farkı yok, fark kalite ve bedel.
- **Kamera:** yazıdaki deneme 15 derece yukarıdandı, bizimki tam yandan. Riski: bacaklar aynı çizgide üst üste gelir, model yakın ve uzak bacağı karıştırabilir. Mankenin yakın kolu ve bacağı beyaz, uzaktakiler koyu gri çizildi. Karışma olmadı.
- **Çevirme neyi kurtarır:** ayağın kare kare küçük düzensizliği (en çok 4 piksel; bedeli gövdenin o kadar kayması), tek bozuk kare (öteki turun aynı andaki bütün karesi), biraz farklı tempo, yavaş sapma (en temiz tur), dikiş.
- **Neyi kurtarmaz:** kısalan adım, az inip kalkan gövde, bütün turlarda yanlış kol, değişen yüz, yer değiştiren bacak, değişen giysi ya da baş boyu, 4 pikselden çok kayan ayak. Bunların hiçbiri çıkmadı.

## 4. Kodlama'ya

- **Kare yola bağlanmalı:** gövde her 2,1667 birim gidince bir sonraki kare (`kare = giriş + yol / 2,1667`). Bugün `player_visual.gd` kareyi `_process` içinde süreyle ilerletiyor. Süreyle kalacaksa klipte `frame_ms` 17, `reference_speed` 127,5.
- Basışlar: 6–14 (uzak ayak) ve 25–33 (yakın ayak). Ayak tozu ve adım sesi 6 ve 25. karede. Öteki kareler havada.
- Bugünkü `run_start`tan sonra en az sıçrayan giriş karesi: 11.
- Ayak tablosu: ortak not klasöründe `kosu3/ayak_tablosu_yeni.json`. Ayrıca ayak kilidine gerek yok.
- Katmanlar `demirci_kosu3_katman/` (13 katman, boyasız) ve `demirci_kosu3_al/` (bugünkü boyayla). Üst üste gelince kareyle birebir aynı; denetlendi. Kök (158, 320). Paketlenmedi.

## 5. Al boyanın kusuru: neden ve öneri (uygulanmadı)

**Neden:** `boya.py`, `cirak_kat` kolu piksel piksel ayırıyor. Gömleğin açık kıvrımını ten sanıp boyamıyor (kolda bej leke). Kumaş mı deri mi kararını 7 piksellik bulanık çoğunlukla veriyor; sınırda ve gölgede şaşıyor (uzak kolda haki, bilekte ve eldivende kırmızı). Baş kuralı boynun ve kulağın gölgesini alın bağı sanıyor, bağın açık önünü de atlıyor.

**Öneri:** karar bölge bölge verilsin. Koyu çizgilerin ayırdığı her bölge tek malzemedir; malzemeyi koldaki yeri söyler: omuzdan dirseğe kumaş, dirsekten ele deri, dirsek ve parmaklar ten. Başta al yalnız alın bağının şeridinde, ama şeridin tamamında. Altı karede denedim, koldaki ve boyundaki lekeler gitti: `demirci_kosu3_boya_onerisi.png`, betik `tools/demirci_kosu3_boya_onerisi.py`. `boya.py`'ye dokunmadım. Yeni koşuda eklemler belli; öteki kliplerde sınır olarak dirsekteki çıplak ten kullanılabilir, bunu denemedim.

## 6. Yöntem, yeniden gerekirse

1. **Manken:** `tools/demirci_kosu3_manken.py`. Çırakla aynı boyda ve yerde, 2,5 kat ağır çekim, saniyede 24 kare; oyunda saniyede 60 ile gerçek hızına döner. Basan ayağı her karede tam 2,167 birim geri gider.
2. **Resim:** `demirci_kosu3_ilk_kare.png`. Eski koşu videosunun 61. karesi, düz yeşilde.
3. **İstem:** `art_src/character/concepts/prompts.md`, sondaki bölüm. Başlangıç karesi verilmedi; ikisi de referans. Fren çıkarıldı: kılavuz tek videoda tek hareket diyor.
4. **Çevirme (`tools/`):** `demirci_kosu3_kare.py ham` → `_kilit.py` → `_kare.py` → `_katman.py` → `_boya.py` → `_kabul.py` (filmler), `_kayma.py` (ayak ölçümü).

**Bedeller** (saniyesi, 480p; referans + çıktı süresi): Mini 244,3; fast 392,6; büyük model ve v2.5-flash 488,6. Kaynağın saniyesiyle: `happy-wan-edit-video` 605,9; `kling-2.6-pro-motion-control` 678,7; `kling-o3-edit-video` 1.018; `bytedance-seedance-v2.5-edit` 1.562,6; `runway-aleph2` 1.696,6.

**ElevenLabs'te kalan boş düğümler:** ZwoizbQzxbh4fjS8MdzR akışında beş taslak ve dört boş akış duruyor; hiçbiri çalıştırılmadı, bedeli yok. Üretim düğümü `lme6frTCvI3k53g5l76v` bir daha çalıştırılmaz.

## Kaynaklar

- [Sprited: beyaz mankenle piksel karaktere koşu, Seedance 2.0](https://blog.sprited.ai/seedance-2-0-8-directional-run)
- [Seedance 2.0 istem kılavuzu](https://docs.byteplus.com/docs/en/modelark/seedance-2-0-prompt-guide.md)
- [Seedance 2.0 modelleri, yetenek tablosu](https://docs.byteplus.com/en/docs/ModelArk/2291680)
- [Kling hareket kontrolü](https://kling.ai/quickstart/motion-control-user-guide)
- [HappyWan video düzenleme](https://runware.ai/docs/models/alibaba-happywan/guides/editing-video)
