# Demirci çırağı animasyonları: devir notu (20 Aralık 2026)

Kullanıcı videoya sadık görünüşü beğendi; son isteği beklemenin sade olmasıydı. Sade bekleme (2,80 sn) kullanıcıya gösterildi ve ONAYLANDI: "Olmuş, devam".

## BURADAN BAŞLA (20 Aralık 2026)

Sohbetin geçmişi silindi. Bu not ve `kut-karakter-hareketi` skill'i yeter; ayrıntı için yazan dosyaya git. Aşağıdaki eski bölümlerle çelişirse bu bölüm geçerlidir.

**Durum:** Çırağın bütün hareketleri pakette, oyunda ve commit'li (çırağın son commit'i ea8ff94, yeni koşu). Körmös'ün planlanan bütün hareketleri de oyunda, test odasında, ve kullanıcı kabul etti (commit 5e9e812). **Bekleyen tek iş (24 Aralık akşamı): ağaç/yay sıçrayışı üretildi, paketi hazır; Şef bakacak, Kodlama oyuna alacak. Bende yarım iş yok.** 26 klibin yeni boyası 18:10'da oyun dosyalarına girdi (143 dosya paketle aynı); içe aktarma, sınama ve commit Kodlama ile Depo'da. Yapılmayan hareketler: kılıcı çekme ve sokma, eğilme, eğik yürüme, kayma, su verme. Hiçbiri istenmedi; Şef söylemeden başlama.

### Sırada ne var?
- **Oyundaki koşu `run_v3`** (24 Aralık; kullanıcı onayladı, Kodlama aldı, ana oyunda da): not `demirci_kosu4_kod_notu.md`, paket `demirci_kosu4_paket/`, boyalı kareler `demirci_kosu4_al2/`, kanıt `demirci_kosu4_oyunda.gif`. Video `demirci_kosu4_v1.mp4` (büyük model, tek çağrı, 3.723 kredi, yinelenmez). Baştan kurmak: `tools/demirci_kosu4_{kare,kilit,katman,boya2,paketle,kanit}.py`, bu sırayla. Öncekisi `run_v2`: `demirci_kosu3_*`, oyunda görünmez, silinmez.
- **Koşudan çıkışta el sıçraması:** karar verildi (24 Aralık), düşme ve ağır vuruşta yapılıyor, iş Kodlama'da; dash kaldı. Çare: araya koşunun kolu kapalı tek karesi girer (17 ms). Düşme 78 → 43 piksel (6. ya da 24. kare), ağır vuruş 83 → 54 (30. ya da 26. kare), dash 86 → 56 (7. ya da 27. kare).
- **Yöntem: hareketi sözle değil, kendi çizdiğimiz manken videosuyla ver.** Üç kez tuttu: iki koşu büyük modelle, sıçrayış **yarı bedelli Mini ile** (`tools/demirci_{kosu3,kosu4,sicrayis}_manken.py`). Sonraki harekette önce Mini'yi öner. İsteme benzetme yazma: "like an arrow" boşlukta gerçek bir ok, "points the way" parmakla gösteren el çizdirdi. Elin biçimini de söyle ("closed fist"); sıçrayışın isteminde yoktu.
- **Ölçüt (kullanıcı, 24 Aralık): hareket OYUN HIZINDA değerlendirilir ve gösterilir.** Az sayıda iri duruş, büyük kol yayı; kabul ve kanıt GIF'i oyun hızında (koşu turu 633 ms), yavaşı yalnız yanına.
- **Öteki 26 klibin yeni boyası: OYUN DOSYALARINA GİRDİ (24 Aralık 18:10).** Eski boyada kolda, boyunda ve askıda leke vardı. Küçük bölge sayfaları `demirci_boya2/kucuk_bolgeler_{1,2,3}.png`, bütün kareler `demirci_boya2/sayfa_<klip>.png` (üst bugün, alt yeni). Paket `demirci_boya2_paket/oyun/`, kopya listesi `demirci_boya2_paket/kopyalanacaklar.txt` (136 resim + 7 `.tres`); kopyadan sonra yalnız `--import`. Baştan kurmak: `tools/demirci_boya_klip.py hepsi`, `demirci_boya_bolge.py`, `demirci_boya_paketle.py <geçici klasör>`. Paket oyunun 24 Aralık 16.07 hâline göre: `base/*.tres` sonradan değişirse yeniden paketle. Kalan küçük izler: death:7'de önlükle kuşak arasında ince kahverengi şerit, plunge_rec:3'te iki piksellik nokta.
- **Ağaçtan ve yaydan sıçrayış (`leap_tree`, `leap_bow`): ÜRETİLDİ, PAKET HAZIR, OYUNA GİRMEDİ.** Seedance 2.0 Mini, tek çağrı, 2.465 kredi, yinelenmez. Hüküm: ikisi de çevrilir. En zayıf yanı: ağaçta uzanan el tek parmağıyla gösteriyor (0,24 sn). Godot'da açılmadı.
  - Kodlama için `demirci_sicrayis_kod_notu.md`: `ekle` komutu, düşecek denetim, zayıf kareler. `ekle`yi oyunda ben çalıştırmam.
  - Gösterilecek: `demirci_sicrayis_agac_oyun.gif`, `demirci_sicrayis_yay_oyun.gif` (oyun hızı, üstte bugün, altta yeni). Ölçüler `demirci_sicrayis_plani.md`'nin başında. Kopyaları ortak not klasöründe, `sicrayis/`.
  - Baştan kurmak: `tools/demirci_sicrayis_kare.py`, `_katman.py` (ikisi de `agac` ve `yay` ile), `_boya.py <not>`, `_gif.py <not>`, `_paketle.py paketle <geçici klasör>`, bu sırayla; `<not>` = Şef'in ortak not klasörü (içindeki `geri_bildirim/` araçlarını okurlar). `_kanit.py` bir de manken karelerini ister: `_manken.py --video <klasör>`.
- **ElevenLabs:** yeni akış açma, fiyatı var olan akışta `estimate_only` ile sor. Karakter hareketleri `ZwoizbQzxbh4fjS8MdzR`, düşman videoları `0MRFaLUSrlHWqOUxC0G5`. Etiketler ve dizilim 24 Aralık'ta düzenlendi; etikette proje adı yazılmaz.
- **Kül Domuzu: kullanıcı "Şimdi değil" dedi. Şef söylemeden başlama.** Taslak `art_src/enemies/kul_bozkiri/kul_domuzu_tasarim.md`; resmi üretilmedi, istemi yeniden yazılacak (kafa D1).
- Körmös'e yeni hamle yok; tek vuruşla kalıyor.

### Körmös: bitti, oyunda
Kaynaklar `art_src/enemies/kul_bozkiri/kormos/`, kareler ve notlar onun `anim/` klasöründe, betikler `art_src/enemies/kul_bozkiri/tools/` (o klasörün bir üstünden çalışır). Kod tarafı: `design/kod/DEVIR.md`.
- **Görünüş (onaylı v6):** Erlik'in ölü bozkır savaşçısı. Katmanlar `kormos_v6_{beden,giyim,bas,silah,eller,goz_isik}.png`, birleşik `kormos_v6_birlesik.png`; betik `kormos_v6_katman.py`. Uçla 328 px, uçsuz 312 px.
- **Kalıcı kararlar:** sakal ve saç örgüsü yok; bilekte ilmek zincir; kuşak lacivert; baş her karede aynı resim, dönmez; göz yalnız saldırı hazırlığında turkuaz yanar (ayrı katman).
- **Yürüyüş v4:** `yurume_kare_v4/`, `yurume_v4.json`; betik `kormos_yurume_v4.py`; not `kormos_yurume_v3_notu.md`. **Duruşa geçiş v2:** `gecis_kare_v2/`, `gecis_v2.json`; betik `kormos_gecis_v2.py`.
- **Balta vuruşu v1:** `vurus_kare/`, `vurus.json` (balta izinin yolu da içinde); betik `kormos_vurus_v1.py`; not `kormos_vurus_v1_notu.md`.
- **Boşta ve darbe v1 (kredisiz):** `bosta_kare_v1/`, `darbe_kare_v1/`, `bosta_v1.json`, `darbe_v1.json`; betik `kormos_bosta_darbe.py`; not `kormos_bosta_darbe_v1_notu.md`. Darbe "geriye itilme" olarak kabul edildi: "bence de bu yakışıyor".
- **Ölüm:** çizim yok; en açık darbe karesi kodla küle döner (`AshDissolve`).
- **Paket:** proje kökünde `tools/pack_kormos_anim.py` → `assets/character/kormos/`, `data/enemies/kormos_*.tres` (üretilir, elle değiştirme).
- **Dikkat:** yürüyüş, geçiş ya da vuruş kareleri yeniden üretilirse ardından `kormos_kusak.py yaz` koşmalı, yoksa kuşak grileşir. `vurus_kare/` yeniden yazılınca doğrudan koşar; yürüyüş ve geçişte betik girdiyi `yedek_duzeltme_oncesi/`den okur, yeni kareler önce oraya kopyalanmalı.
- **Bilinen kusurlar:** balta inişinin ara karesi yok, boşluğu iz kapatır; saplı balta zemin çizgisinin 13 px altına iner; darbenin 1. ve 2. karesi v6'dan biraz yumuşak, zinciri ince; yürüyüşün 58 ve 69. karelerinde çizme bulanık; omuz ve balta az sallanır. v6'da giysi altındaki ten kaba: giysi çıkarılacaksa önce elden geçmeli.
- **Bırakıldı, dosyalar duruyor:** sahne denemeleri v1 ve v2, taş dev (C yolu), `mit_yonu`, `olu_savasci`, Gemini duruşları, `el_govde` v1–v5, yerel taslak v1–v3, yürüyüş v1–v3. `yerel_ornek_v4` ve `kormos_v5` v6'nın öncülü. `referans/` kullanılmaz.

### Düşmanlara taşınacak dersler
Ayrıntısı skill'in "Düşman hareketi" bölümünde; her yeni düşmanın şablonu `art_src/enemies/SABLON_dusman_tasarim.md`.
- Tasarım onaylanmadan üretime geçilmez. Önce kredisiz yerel taslak; kredi yalnız yürüyüş ve saldırı videosuna.
- Model referansı kopyalar, duruşu ve açıyı da. İstenmeyen parça önce yerelde silinir, sonra çıkan resim referans verilip yalnız kusuru düzelttirilir. Figürler ayrı üretilir; renk ve ışık yerelde düzeltilir, onlar için üretilmez.
- Video yüzü bozar: onaylı baş her kareye aynı resim olarak oturtulur ve düzgün yol izler. Kareler tek tek ayağa hizalanmaz.
- Palete indirme zayıf renkleri yutar (kuşak griye döndü): her set onaylı görünüşle yan yana denetlenir.
- Toprağa giren silahın ağzı bozuk çıkar; aynı videonun temiz karesinden tamamlanır.
- Düşman soğuk renktedir (kül grisi, kemik beyazı, kara demir); sıcak renk yalnız çırağın ve Töz'ün. Katı beden: ruh, duman, saydamlık yok. Heybetli, acınası değil.
- Çırakla aynı ince koyu çizgi (#120E0D), yumuşak gölge, ışık yönü ve benzer renk sayısı (çırakta 57).
- Domuz için ölçü: sırtta 224 px, uzunluk 384 px (çizim). Riskleri: gerçekçi kıl ve et; gri zeminde kaybolma (sırtta kemik beyazı çizgi şart); abartılı diş (en çok kafa boyunun yarısı); gergedana benzeme.
- **Kurt artık düşman DEĞİL.** `art_src/enemies/mist_wolf/` kullanılmayacak, ama silme. Dersleri: insan referansı yalnız üslup için verilip "Do NOT draw the boy" yazılınca resme insan karışmadı; duman yeşil zeminle karıştı, düşmanın rengine en uzak düz zemini seç; küçük siluet ayrıntısı tam tutmadı. İstemler orada, `concepts/prompts.md`.

### Kredi ve üretim kuralları
- Son bilinen kalan: **101.542** (24 Aralık akşamı, sayaç 19.592). Araçtan yeniden oku, buna güvenme.
- Ödenen: Seedream 5 Lite, 1 görsel 106 (indirimli hak 19 Aralık'ta 17; `estimate_only` yine liste fiyatını, 212, gösterir; bitince liste 212). Seedance 2.0 Mini, 480p, sessiz: 1:1 4 sn 1.629; 9:16 4 sn 1.706; 1:1 5 sn 2.036. 720p 4 sn 3.665, gereksiz. Sandbox'ta kare hazırlama çalıştırma başına yaklaşık 2–4.
- Manken videosu verilince (480p, sessiz): Mini 5 sn 2.443; büyük model 4 sn 3.705. Hazırlık 18–22. Önce eldeki videolara ve kredisiz yola bak.
- Onaysız üretim YOK. Soruda modelin ADI ve BEDELİ açık yazılır; önce `estimate_only`. Onay yalnız söylenen üretim içindir (asılı duruş resmine onay, videosuna onay değildi).
- Çağrı ASLA yinelenmez; sonuç gelmezse durumuna bakılır. Adet 1, `model_id` her çağrıda yazılır, model habersiz değişmez.
- Üretimden önce ve sonra sayaç okunur; aynı gün `art_src/harcama.md`'ye (bedel, düğüm ve üretim kimliği) ve `art_src/character/concepts/prompts.md`'ye (istem, sonuç) yazılır.
- Kişisel bilgi ve başkasının görseli dış servise gitmez.

### Eldeki videolar ve kullanılan kareler
Yeni üretim istemeden önce bunlara bak. Dosyalar `demirci_<ad>.mp4`, kareleri `demirci_<ad>_frames/`.

| Video | Kare | Kullanılan |
|---|---|---|
| `idle_v1` | 97 | bekleme 37–54 |
| `run_v2` | 97 | koşu 42–93; geçiş 5, 6 (`run_v1` eski, kullanılmıyor) |
| `jump_v1` | 97 | yükselme 22, 23, 24, 26, 28, 31; düşme 42, 43, 44, 46, 47, 48; iniş 62, 66, 70, 76, 81; `ledge_climb` 20, 22 |
| `kombo_v1` | 121 | 1., 2., 3. ve ağır vuruş (numaralar "Bugünkü durum"da); `plunge_rec` 48, 54, 56 |
| `hava_v1` | 97 | havada vuruş 10, 13, 20, 21, 22, 24; aşağı vuruş 38, 45, 57, 58; çakış 67, 70, 75, 80, 86, 96 |
| `darbe_olum_v1` | 97 | darbe 6, 7, 9, 10, 12; ölüm 43, 46, 48, 50, 51, 56, 64, 66, 68, 70, 96; `plunge_rec` 28 |
| `tutunma_v1` | 97 | `ledge_climb` 26, 34, 42, 47, 51, 63, 67, 71 |
| `sicrayis_v1` | 121 | ağaç 12–59; yay 75–115, son dört karesi ağacın inişinden (55, 56, 58, 59). 60–73 kullanılmaz: boşlukta ok var |

Resimden gelenler: dash (`demirci_dash_v1.png`) ve asılı duruş (`demirci_tutunma2_asili_v1.png`). Önekleri `demirci_` olmayan `.mp4` dosyaları eski karakterindir. Körmös'ün iki videosu kendi `anim/` klasöründe: `kormos_yurume_v1.mp4` (yürüyüş 50–73, geçiş 74–88), `kormos_vurus_v1.mp4` (vuruş kareleri `vurus.json` içinde).

### 19 Aralık'ta yapılanlar ve dersleri
1. **Tutunma, ilk hâl** (video, 1.706): el kenarı kavramadı, çünkü istemde "hiç asılı kalmasın" yazıyordu ve blok alçaktı. Ders: istenen anahtar duruşu açıkça tarif et, mümkünse başlangıç karesi yap. Düz mavi blok ve yeşil zemin, engeli figürden ayırmaya yaradı.
2. **Asılı duruş resmi** (106): duruş tuttu, ama blok üç boyutlu, renkler canlı ve çizgi kalın çıktı. Renkler palete oturtuldu. Ham hâliyle videoya başlangıç karesi olmaz.
3. **Elle asılma, ikinci hâl** (0): resim + zıplama + tutunma videosu kareleri, 11 kare, 365 ms. Ders: ayrı videoların kareleri, kare BÜTÜN hâlinde köke oturtulursa tek klipte birleşir. Önce "videoda yok" denmişti; başka videolara da bakınca çıktı. Video önerisi ve istemi yalnız yedek: `demirci_tutunma2_plan.md`.
4. **Yere çakıştan kalkış** (0): `plunge_rec`. Ders: aday kareyi ayağın yerine ve başın adım adım yükselmesine göre seç; ayakları bir karede toplayan hava 32 bu yüzden elendi.
5. **Kurt kavramları** (318): yukarıda, kullanılmıyor.
- Etiketleme dersi: önlüğün göğsü gömleğe, koyu deri pantolona karışabilir; betikte elle çokgen gerekir (örnek: `demirci_cakis_kalkis_katman.py`, `GOGUS`). Etiket resmine gözle bakmadan paketleme.

### 19 Aralık kliplerinin kusurları
- `ledge_climb`: 2. → 3. karede baş 14 birim (ekranda 56 px) öne atlar, kılıç kından ele bir karede geçer; kapatmak yeni video ister. Asılı karede çizgi kalın, doku az. Kenara yakalanınca aşağı esneme yok. Sonunda durulursa kılıç bir anda kına döner.
- `plunge_rec`: ilk adımda baş ekranda 33 px yükselir ve iki elden tek ele geçilir; kılıç beklemeye geçerken bir karede kına girer; ilk üç kare 3. vuruşun toparlanmasıyla aynı; 28'de yüz biraz bulanık, ön ayak kalkık.
- Öteki kliplerin kusurları aşağıda, "Bilinen kusurlar"da.

### Skill
Biriken ekler 20 Aralık'ta işlendi. Skill'i Şef günceller; yeni dersi ona bildir.

## Geçerli dosyalar (bu klasörde)
- Kaynak: `demirci_idle_v1.mp4`, `demirci_run_v2.mp4`; kareleri `demirci_idle_v1_frames/`, `demirci_run_v2_frames/` (silme, değiştirme).
- Ara kare: `demirci_{idle,run,gecis}_video_kare/`. Katman: `demirci_{idle,run,gecis}_katman/` (12 katman, `birlikte/`, `klip.json`).
- Kanıt (solda video, sağda oyun): `demirci_{idle,run}_video_oyun.gif` ve `.png`.
- Oyundaki paket: `assets/character/player_demirci/`. Kod: `scripts/data/character_clip.gd`, `scripts/player/player_visual.gd`, `player_animator.gd`.
- Eskiler `_v1`…`_v5` ekli. Bekleme `_v3`: kısa hâl, `_v4`: karışık bulunan uzun hâl. Koşu `_v5`: tek turlu hâl.

## Betikler (sırayla)
Bu klasörde: `python tools/demirci_video_kare.py` → `python tools/demirci_video_katman.py [idle] [run] [gecis]`
Proje kökünde: `python tools/pack_player_demirci.py`, sonra bu klasörde `python tools/demirci_video_oyun.py`
- `demirci_video_katman.py`, `demirci_run_katman_v4.py` (kol sınırları) ve `demirci_ortak.py` dosyalarını kullanır; `demirci_idle_v1_iz.json` da gerekli. Silme.
- Sınama, proje kökünde: `Godot_v4.8-stable_win64_console.exe --headless --path . --import`, sonra
  `… --headless --fixed-fps 60 --path . --script art_src/character/anim/tools/demirci_sinama_hareket.gd` (ve `demirci_sinama_gecis.gd`, `demirci_sinama_ziplama.gd`, `demirci_sinama_vurus.gd`, `demirci_sinama_dash.gd`).

## Yöntem ve yasaklar
- Video karesi → gri zemin ve Kor parıltısı silinir → 2,4 kat küçültülür → 96 renklik ortak palet, Kor'a ayrı 12 ton → 12 katman.
- Ölçüt: oyundaki hâl, videonun piksele inmiş hâli gibi görünmeli. Katmanlar birleşince kareyle birebir aynı olmalı (betik denetler).
- Yasak: eski duruştan parça yapıştırma, elle kol kurma, ölçüp kaydırma, koyultma, doku ekleme. Kılıç hep ayrı katman.
- Üretim (kullanıcı 18 Aralık akşamı güncelledi): bekleme ve koşuda kullanılan yol sürer, yani hareket için video üretilebilir; ama kredi çok dikkatli harcanır. Her üretimden önce modelin adı ve bedeli Şef üzerinden kullanıcıya söylenir, onay alınır; çağrı asla yinelenmez; generations_count 1. Durağan görseller Seedream. Pencere açma, commit yok. Çekiç ve kalkan yok.

## Bugünkü durum
- Bekleme: video 37–54, tek ileri geri; 34 kare, 72 ms, iki uçta 250 ms, toplam 2,80 sn. Göz kırpma yok (videoda 58. karede).
- Koşu: video 42–93, üç tam tur; 52 kare, 48 ms. `reference_speed` 68; 130 hızda yaklaşık 1,9 kat oynar.
- Geçiş: koşu videosu 5 ve 6; `run_start`, ters sırayla `run_stop`; 84 ms, girdiyi bekletmez.
- Zıplama, düşme, iniş: VİDEODAN (`demirci_jump_v1.mp4`, 18 Aralık). Betikler: `demirci_jump_video_kare.py` → `demirci_jump_video_katman.py` (sınırlar elle, 12 katman, kare ile birebir denetim; bacak arasında kalan zemin artığı silinir) → paket → `demirci_jump_video_oyun.py` (kanıt ve ölçü). Kareler: yükselme 22, 23, 24, 26, 28, 31; düşme 42, 43, 44, 46, 47, 48 (ikisi de son karede durur; 48'den sonrası bacak uzadığı için alınmadı); iniş 62, 66, 70, 76, 81 (oyunda 150 ms). Havada baş, beklemedeki yükseklikte durur; figür uzayınca taban yere göre sabit kalır, baş yükselir.
- Eski (`_v3_resim`, oyunda değil): Zıplama, düşme, iniş: görselden (Seedream; yükselme ve iniş `demirci_jump_resim_v2.png`, düşme `demirci_jump_resim_v3.png`; eski düşme `_v1`, kullanıcının reddettiği yükselme (eller havada, oturur gibi) `_v2_red` ekiyle duruyor), her biri tek duruş. Betikler: `demirci_resim_kare.py` → `demirci_resim_katman.py` → paket → `demirci_resim_oyun.py` (kanıt ve ölçü). Yer ve ölçek: `demirci_jump_resim.json`. Yerini videodan gelen hâl aldı.
- Görünüşü tutan referans: oyundaki bekleme ve koşu kareleri yan yana (akışta sandbox düğümü AVcDRqHf4trrXFqzpkwT, yeniden kullanılabilir). Eski duruş (hedef_294) referans olunca yüz ve renk tutmadı (`_v1`).
- Yeni görseller Godot'da bir kez içe aktarılmalı; sınama projenin ayrı kopyasında yapıldı.
- Vuruşlar: VİDEODAN (`demirci_kombo_v1.mp4`, 18 Aralık). Betikler: `demirci_kombo_video_kare.py` → `demirci_kombo_video_katman.py` (sınırlar `demirci_kombo_video_sinir.py` içinde, elle) → paket → `demirci_kombo_video_oyun.py` (kanıt: `demirci_kombo_video_oyun.gif`). Sınama: `demirci_sinama_vurus.gd`. Etiket denetimi: `demirci_kombo_video_etiket_{0,1,2}.png`.
  - Kılıç videonun kendi pikseli: `sword` = kabza, `blade` = yalnız namlu (13. katman; ısı rengi yalnız buna uygulanır). Kılıç boyu kareden kareye oynar, kabul edildi.
  - Süreler `data/player_combo.tres` ile aynı; hazırlık + isabet bir klip, toparlanma (`_rec`) ayrı klip. Kare numaraları video, isabet karesi klibin sıfırdan sayılan karesi:
    `attack_1` 16, 17, 22, 24 (130 ms, isabet 2 = video 22), `_rec` 26, 28 (140 ms); `attack_2` 57, 112, 109, 110, 111 (10, 16, 24, 40, 40 ms; isabet 3 = video 110), `_rec` 113, 115, 33 (50, 50, 40 ms); `attack_3` 37, 40, 45, 46 (190 ms, isabet 2 = video 45), `_rec` 48, 54, 56, 58 (260 ms).
    Ağır (ana oyunda; süreler deneme sahnesinin ayarından): `heavy_windup` 68, 70, 72, 78 (350 ms), `heavy` 90, 92, 95, 97 (160 ms, isabet 2 = video 95), `heavy_rec` 100, 108, 110, 113 (300 ms).
  - Beyaz izli 18, 19, 41–43, 93, 94 kullanılmadı; iz artığı olan 20 ve 44 de alınmadı. Beldeki ikinci kabza silindi; başka piksel değişmedi.
  - Animatör aşamayı `PlayerCombat`'tan okur; isabet anında klip geride kalmışsa isabet karesine atlar. Kaçıncı vuruş olduğu için dışa açık alan yok, `combat._index` okunuyor.
- Hasar ve ölüm: kendi klipleri var ve oyunda (`hurt`, `death`; aşağıda).
- Havadaki vuruşlar: VİDEODAN (18 Aralık, `demirci_hava_v1.mp4`, 97 kare): Şef üç hareketi seçti, 13 katmana ayrıldı, kullanıcı onayladı, OYUNA PAKETLENDİ: `air_attack` (isabet 3. kare), `plunge` (kaynağı `down_attack`; son kare tutulur), `plunge_land` (kaynağı `down_land`; isabet 1. kare). Oyunda ve commit'li. `demirci_hava_video_kare.py` → `demirci_hava_video_katman.py` (sınırlar `demirci_hava_video_sinir.py`) → `demirci_air_attack_katman/` (10, 13, 20, 21, 22, 24), `demirci_down_attack_katman/` (38, 45, 57, 58; 58 düşüş boyunca tutulur; 59, 60 kullanılmaz), `demirci_down_land_katman/` (67, 70, 75, 80, 86, 96). Alın bağından çıkan kurdele silindi (saydam), gerisi videonun pikseli. Havadaki karelerin bütünü köke hizalandı (`klip.json`, `kayma`). GIF'ler: `demirci_hava_video_gif.py` → `demirci_hava_video_aday.gif`, `_aday_yavas.gif`. Kod notu: `demirci_hava_video_kod_notu.md`. `demirci_hava_video_onizleme.py` yalnız ham önizleme PNG'si içindir (eski GIF işlevi yeni GIF'in üstüne yazmasın diye kaldırıldı). Baş ölçüsü (saç ve yüzün piksel alanından): havada vuruş 1. vuruştan yaklaşık %5-7, zıplamadan yaklaşık %3-5 büyük; çarpış 1. vuruştan yaklaşık %3-6 büyük; küçültülmedi, karar Şef'te. `plunge`'da baş eğik, ölçülemedi.
- Yere çakıştan kalkış (19 Aralık, kredisiz): `plunge_rec` 4 kare, 150 ms, oyunda ve commit'li. Kombo videosu 48, 54, 56 (`attack_3_rec` ile aynı) + darbe videosu 28 (bütünü köke göre 45 px öne). `demirci_cakis_kalkis_katman.py` → `demirci_plunge_rec_katman/` → paket. Ayrıntı ve kusurlar: `demirci_cakis_kalkis_kod_notu.md`.
- Darbe ve ölüm: VİDEODAN (18 Aralık, `demirci_darbe_olum_v1.mp4`, 97 kare), OYUNA PAKETLENDİ: `hurt` (6, 7, 9, 10, 12; 250 ms) ve `death` (43, 46, 48, 50, 51, 56, 64, 66, 68, 70, 96; 1,3 sn, yere varış 660 ms, son kare tutulur). `demirci_darbe_video_kare.py` (tuval 680x600, kök (312, 542)) → `demirci_darbe_video_katman.py` (sınırlar `demirci_darbe_video_sinir.py`, denetim `demirci_darbe_video_etiket.png`) → paket. Korun kahverengi halesi ve 6'daki namlu lekeleri silindi, gerisi videonun pikseli. Yere düşen kılıç `sword` ve `blade` katmanlarında. Kusurlar: hale silinen omuz ve göğüs üstünde koyu çizgi yok, 66'da göz silik, 66-68'de saç düz, darbede namlu 119-124 px. Duruşa dönüş (24, 28, 30, 32) kullanılmıyor, kareleri `demirci_darbe_video_kare/` içinde. Önizleme ve GIF (`demirci_darbe_olum_*`) temizlikten önceki hâldir. Oyunda çalışıyor: ölümde savrulma yok, doğuş 1,3 sn.
- Elle asılıp çıkma (19 Aralık, 2. hâl, kredisiz): `ledge_climb` 11 kare, 365 ms, oyunda ve commit'li; güncel sayılar `data/player_ledge.tres`, anlatımı `design/kod/DEVIR.md`. Kareler: asılı duruş resmi (`demirci_tutunma2_asili_v1.png`), zıplama videosunun 20 ve 22. kareleri, tutunma videosunun 26, 34, 42, 47, 51, 63, 67, 71. kareleri. `demirci_tutunma2_katman.py` → `demirci_ledge_climb_katman/` (denetim `demirci_tutunma2_etiket.png`) → paket. Kök aynı: köşe + (9,9, 0). Kusur: 22 → 26 arasında baş 14 birim öne atlar, kılıç kından ele geçer. Kare ölçüleri ve ilk öneriler: `demirci_tutunma2_kod_notu.md`. Önizleme `demirci_tutunma2_onizleme.png`, GIF `demirci_tutunma2_aday.gif`, `_aday_yavas.gif`.
- ESKİ hâl (artık `demirci_ledge_climb_katman_v1/`, pakette değil), engele tutunup çıkma: VİDEODAN (19 Aralık, `demirci_tutunma_v1.mp4`, 97 kare), PAKETLENDİ, KODA BAĞLI DEĞİL: `ledge_climb` (16, 22, 26, 34, 42, 47, 51, 63, 67, 71; 300 ms, döngüsüz). `demirci_tutunma_video_kare.py` (tuval 440x770, bloğun köşesi (217, 503)) → `demirci_tutunma_video_katman.py` (sınırlar `demirci_tutunma_video_sinir.py`, denetim `demirci_tutunma_video_etiket.png`) → paket. Kök sabit: köşe + (9,9, 0) birim. Silinen ya da boyanan piksel yok, yalnız zemin ve blok çıkarıldı. Önizleme `demirci_tutunma_onizleme.png`, GIF `demirci_tutunma_aday.gif`, `_aday_yavas.gif`. Kod notu `demirci_tutunma_kod_notu.md`. Kusurlar: el kenarı kavramaz, üste dayanır; 1 → 2'de kılıç arkadan öne atlar; namlu ilk karede 129 px, sonra 107–121; `scabbard` katmanında kın yok, beldeki çanta var; önlük arkada pelerin gibi; 2 ve 4'te Kor örtülü; bitişten beklemeye geçişte baş 20 px geri atlar.
- Atılma (`dash`): GÖRSELDEN (`demirci_dash_v1.png`, Seedream, 18 Aralık), tek kare, yerde ve havada dash boyunca durur. `demirci_dash_katman.py` (sınırlar elle, 12 katman, birebir denetim) → paket. Renkler: her katman yalnız kendi parçasının bekleme ve koşudaki renklerine eşlenir. Denetim: `demirci_dash_katman_onizleme.png`; ölçü: `demirci_dash_olc.py`; sınama: `demirci_sinama_dash.gd`. Eski hâl (koşunun 1. karesi): `demirci_dash_katman_v1_kosu/`, oyunda değil.

## Oyuna alınmamış ve eski kayıtlar (bekleyen karar yok)
- ESKİ (18 Aralık, darbe ve ölüm bağlanmadan önceki kod; artık geçerli değil): `hurt_stun` 0,25 sn, `hurt_iframes` 0,8 sn (yanıp söner), savrulma (150, -150): oyuncu havaya kalkar, 0,4 sn'de iner; 0,25 sn'den sonra düşme karesi görünür. Ölüm `respawn_delay` 0,6 sn ve aynı savrulma. Animatörde HURT: yerde beklemenin ilk karesi, havada zıplama/düşme; DEAD: `jump_land`'in tek karesi.
- Kılıcı çekmenin yalnız ikinci yarısı için aday: aynı videoda 24 (kılıç belde, alçak), 28, 30, 32 (duruş). Kından çıkış yok.
- Reddedilen iki resim (Seedream) ve katmanları `_red` adıyla duruyor: `demirci_hava_vurus_v1_red.png`, `demirci_asagi_vurus_v1_red.png`, `demirci_{air,down}_attack_katman_v1_red/`, betik `demirci_hava_vurus_v1_red.py`.
- ESKİ (18 Aralık; havada ve aşağı vuruş artık oyunda): havada vuruş yerdeki kombonun aynısı, ayrı durum ya da alan yok; aşağı vuruş için tuş, durum ve alan yok; kılıç kında/elde bilgisi yok. Kod işi olmadan aşağı vuruş bağlanamaz.
- Kılıcı çekme ve kınına sokma: `demirci_kombo_v1.mp4`'te YOK (kılıç 0–120 arası her karede elde); katman yapılmadı. `demirci_kilic_cek_sok.py` → `demirci_kilic_cek_sok.gif` iki kesmeyi ve kombodan sonra kılıç elde bekleyişi (113, 115, 118) gösterir. 1. vuruşun hazırlığı 50 ms; 100 ms'lik çekiş vuruşu geciktirmeden sığmaz.

## Bilinen kusurlar
- Dash: baş koşuya göre ekranda 4–6 px önde, 20–23 px aşağıda (bekleme → dash 20/28); ara kare yok. Gövde yaklaşık 25° yatık (istenen 45°); kararı kullanıcı test odasında verir.
- Vuruş: 1. (17 → 22), 3. (40 → 45) ve ağır (92 → 95) vuruşta kılıç bir karede büyük açı atlar; savurma efekti gelene kadar boşluk görünür. 2. vuruş 18 Aralık'ta alçaktan öne savuruşla değişti (vuruş alanı açıkken kılıcın tamamı alanın içinde; eski hâli `demirci_attack_2{,_rec}_katman_v1/`, kareler 29, 30, 31 / 33, 37, oyunda değil). 57 ve 33 yumuşatma karesi, ikisi de biraz bulanık. 1 → 2'de kılıç ekranda 42 px, 2 → 3'te 45 px atlar; daha yakın temiz kare videoda yok. Kombo 2. vuruşta kesilirse kılıç 40 ms yukarıda görünüp beklemeye atlar. Kılıç izinin 2. yolu eski harekete göre, düzeltilecek (ölçü: `demirci_vurus2_olc.py`; seçim: `demirci_vurus2_aday.py`). 1. ve 2. vuruştan sonra durulursa hareket doğrudan beklemeye atlar (videoda dönüş karesi yok). Göğüs parıltısı 56, 58, 90, 92, 110, 113'te gövdeden biraz taşar. 33'te kol ve kılıç bulanık. 72'de yüz kolun arkasında.
- Zıplama geçişlerinde baş (ekran pikseli, yatay/dikey): bekleme → yükselme 1/4; koşu → yükselme 15/10; yükselme → düşme 2/4 (kısa zıplamada 3/4); düşme → iniş çömelmesi 12/45 (aşağı); iniş → bekleme 8/3; düşme → koşu 10/25. Kalan kusurlar: yüz videoda izleyiciye biraz daha dönük; düşmenin sonunda bacak yaklaşık %15 uzun; kuşak ucu uzun, kın gri ve namluya benziyor; 70. karede (inişte 34 ms) kın görünmüyor; yükselmenin ilk üç karesinde kol Kor'u örtüyor.
- Koşu beklemeden biraz koyu (ten %8, kuşak %20) ve öne eğik olduğu için 10 px kadar kısa. Videolardan geliyor.
- Koşuda video 49 ve 57 hafif hayaletli. Beklemede kının ucu kırmızı kurdele gibi.
- Koşunun 59–93 karelerinde kol sınırı otomatik eşlendi; kıyafet değişince el, paça ve önlük askısı düzeltme ister.
- Ayak kayması 52 karelik koşuda ölçülmedi (eski 13 karede ortalama %6). Oyun penceresinde gözle bakılmadı.

## Sırada (Şef'in onayıyla)
- En üstteki "BURADAN BAŞLA" bölümü geçerli. Su verme hareketi ısı kararına bağlı. Hangisi ve hangi bedelle, Şef söyler.

## Şef'in eki (sohbet temizlendikten sonra okunacak)
- Bu sohbetin geçmişi kullanım süresini korumak için temizlendi; bu not ve aşağıdaki dosyalar yeterlidir, eski konuşmayı arama.
- Onaylı duruş ve katmanlar: `art_src/character/player_demirci/hedef_294.png`, `katman/`. İstemler: `art_src/character/concepts/prompts.md`. Harcama: `art_src/harcama.md` (her üretim aynı gün yazılır).
- Kalıcı kurallar proje hafızasında: modüler katman, 294 px çizim → ekranda 147 px, 2D pixel art, sade bekleme, kaynağa sadık çevirme, davul ve kalkan yok.
- Raporlar Şef'e, en çok 5 satır. Yalnız başsız sınama. Resimleri yalnız doğrulama gerekince aç.

## Savunan Körmös pozu (24 Aralık, kredisiz)
Tek poz katman katman hazır: `art_src/enemies/kul_bozkiri/kormos/anim/savunma/` (`kod_notu.md` içinde). Oyunda denenmedi; Şef yolu Kodlama'ya iletecek. Sıçrayış paketi Kodlama'nın sırasında (İş 4); parmak kusuruna oyunda bakılacak.
- 24 Aralık akşam: kuşağın üstündeki sap artığı, ön dizdeki ve balta kenarındaki kıymıklar silindi. Yakın dirsek kuşağa hâlâ yakın duruyor.

## Baltalı Körmös: boyundaki beyaz kayma düzeltildi (24 Aralık, kredisiz)
Kusur boyadandı: yüzün kemik rengi elipsle sürülüp boyna ve omza taşmış. Altı resim değişti: `assets/character/kormos/{idle,walk,settle,attack,hurt,parry_reel}.png`. Yalnız renk; saydamlık, ölçü ve kare sayısı aynı. Commit yok, Godot'da bakılmadı.
- Betik: `art_src/enemies/kul_bozkiri/tools/kormos_boyun.py` (kanıt: `kormos_boyun_kanit.py`). Eski resimler, not ve kanıt: `art_src/enemies/kul_bozkiri/kormos/anim/boyun_duzeltme/`.
- `karakter_al.py` ya da `pack_kormos_anim.py` yeniden çalıştırılırsa kusur geri gelir.
- Bekleyen: kullanıcı oyunda baksın. Şef bu işten sonra yeni iş vermeyecek; sohbet temizlenebilir.

## Savunan Körmös'ün omuzluğu: dağ parçası SEÇİLDİ, resimleri hazır (24 Aralık gece, kredisiz)
Kullanıcı 1. seçeneği seçti (iri ham demir, kor yarığı, zincir). 88 kare ve savunma pozu için taş ve kor iki ayrı katman `assets/character/kormos/guard/iron*.png`; eski demir `iron_eski.png`. Gövde resimleri değişmedi. Commit yok, Godot'da bakılmadı.
- Not, kanıt, kaynak: `art_src/enemies/kul_bozkiri/kormos/anim/savunma/omuz_demiri_secenek/` (`kod_notu.md`). Betikler: `art_src/enemies/kul_bozkiri/tools/kormos_dag.py`, `kormos_dag_kanit.py`.
- Sıradaki adım: Kodlama bağlar. Bağlanana kadar duruşta parça düz turuncu görünür. Seçilmeyen teke başı ve pul omuzluk yerinde durur, silinmez.
