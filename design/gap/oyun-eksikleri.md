# Kut: oyunda eksik olanlar

17 Aralık 2026 · `kut` dalı, son commit `8f02340` · Oyun çalıştırılmadı; bulgular kod, sahne, seviye verisi ve Notion okunarak çıkarıldı.

## Özet

1. Koda göre oyun baştan sona oynanabiliyor: ana menü → 5 oda → Orman İyesi'ni arındırma → bölüm sonu → yeni koşu. Zincirde kopuk bir bağlantı bulmadım.
2. En büyük eksik koşuların tekrar değeri: odalar ve düşmanlar her koşuda aynı, kalıcı ağacın tamamı 3 başarılı koşunun getirisiyle açılıyor, boss arındırıldıktan sonra hiçbir şey değişmiyor.
3. İkinci eksik: oyun dışarıdan birine verilemez. Zıplama, dash, vuruş ve yatıştırma oyun içinde hiç anlatılmıyor; Windows paketi ve oyun kolu yok.
4. Üçüncü eksik: hiç ses yok, görüntünün tamamı renkli kutu. Görsel iş başka oturumda sürüyor; sese başlanmamış.
5. Bir de düzeltilmesi gereken hata var: Ocak ağacındaki 3. ve 4. Totem yuvası 6 Kut Özü'ne satılıyor ama normal oyunda hiç dolmuyor (A1).

**Kaynak sütunu:** Notion sayfa adı yazıyorsa iş planlanmış demektir. "Öneri" yazıyorsa planda yok, benim önerim. "Hata" yazıyorsa var olan özellik beklendiği gibi çalışmıyor.
**Büyüklük:** küçük = birkaç dosyada sınırlı değişiklik; orta = yeni küçük bir sistem ya da birden çok sahne; büyük = birçok sistemi ya da içeriğin tamamını etkiler.

## Bugün çalışan (eksik sayılmadı)

| Sistem | Kanıt |
|---|---|
| Yürüme, zıplama, dash, 3 vuruşluk kombo | `scripts/player/player.gd:72-136`, `data/player_combo.tres:44` |
| Sis Kurdu, Kara İz Gölgesi, Orman İyesi (2 saldırı, katman, arındırma) | `scenes/game.tscn:36-45`, `scripts/enemies/forest_spirit.gd:70-154` |
| Kıvılcım, Ocak, Kara İz'in 3 düzeyi, yatıştırma | `scripts/objects/hearth.gd:60-78`, `scripts/components/corruption_meter.gd:24-29` |
| Ocak ağacındaki 9 düğüm ve 6 Totem'in etkileri | `scripts/world/game_world.gd:224-238`, `scripts/autoload/totem_loadout.gd:25-41` (3. ve 4. yuva için A1'e bak) |
| Sapma Odası, ölümde taşıma, kalıcı kayıt | `scripts/world/detour_controller.gd:55-98`, `scripts/autoload/meta_save.gd:46-57` |
| Ana menü, duraklatma, ayarlar, tuş atama | `scripts/ui/pause_menu.gd:90-115`, `scripts/ui/settings_panel.gd:31-48` |

## A. Oyunu oynanır kılan

| No | Eksik | Neden önemli | Bugünkü durum ve kanıt | Kaynak | Büyüklük | Dokunacağı dosyalar | Neye bağlı |
|---|---|---|---|---|---|---|---|
| A1 | 3. ve 4. Totem yuvası dolmuyor | Oyuncu 2 + 4 = 6 Kut Özü harcıyor, karşılığını göremiyor | Koşuda yalnız iki Totem kaynağı var: ilk Ocak (`game_world.gd:219-221`) ve Sapma Sunağı (`detour_controller.gd:84`). Sahip olunanlar her koşuda siliniyor (`totem_loadout.gd:13-16`). Sapma Odası atlanırsa 1 Totem kalıyor, rezonans hiç oluşmuyor | Hata; yuvalar: Mekanikler ve Totemler | Küçük | `game_world.gd`, gerekirse `forest_spirit.gd` ya da `hearth.gd` | Yeni Totem'in nereden geleceği kararı (Soru 2) |
| A2 | Kontroller öğretilmiyor | İlk kez oynayan dash'i, yatıştırmayı, Kara İz'in ne yaptığını bilemez | Oyun içi yazılar yalnız `[E]` istemleri (`hearth.gd:43-47`). Yatıştırma tuşu sadece Ocak ağacının bir açıklamasında geçiyor (`data/hearth_tree.tres:40`). Kıvılcım yetmeyince yatıştırma sessizce olmuyor (`player.gd:324-326`) | Evren ve Hikâye: Oda 1 "temel hareket/kaçınma alanı"; ipucu yazısı öneri | Orta | yeni öğretici nesnesi, `levels/chapter1.ldtk`, `scenes/game.tscn`, `player.gd` | A3; görünüşü arayüz oturumlarına bağlı |
| A3 | Yazılardaki tuşlar sabit, çakışma denetlenmiyor | Etkileşimi F'ye atayan oyuncu ekranda hâlâ `[E]` görür; aynı tuş iki eyleme verilebilir | Sabit yazılar: `forest_spirit.gd:321`, `detour_altar.gd:43,48`, `detour_door.gd:50`, `lesser_spirit.gd:26`, `chapter_end_screen.gd:52`. `rebind` başka eylemlere bakmıyor (`game_settings.gd:120-123`) | Hata | Küçük | sayılan dosyalar, `hearth.gd`, `hearth_tree.gd`, `totem_choice.gd`, `dialog_box.gd`, `settings_panel.gd`, `game_settings.gd` | Yok. A2 ve A5'ten önce yapılmalı |
| A4 | Windows paketi | Dış test ve Steam için şart | `export_presets.cfg` yok. Odalar düz JSON olarak okunuyor (`ldtk_level_loader.gd:23`); `.ldtk` dosyası dışa aktarma süzgecine eklenmezse oda yüklenmez. Geliştirme tuşları (6-9) debug paketinde de açık (`dev_shortcuts.gd:12`) | Yol Haritası (paralel kod işi) | Küçük | `export_presets.cfg` (yeni), `dev_shortcuts.gd` | Godot dışa aktarma şablonları |
| A5 | Oyun kolu | Bu türde çok oyuncu kolla oynar | `project.godot:35-250` içinde kol girdisi yok. Tuş atama yalnız klavyeyi tanıyor (`settings_panel.gd:93-101`). Sekmeler Tab/Q'ya bağlı (`hearth_tree.gd:60`, `settings_panel.gd:69`) | Yol Haritası (paralel kod işi) | Orta | `project.godot`, `game_settings.gd`, `settings_panel.gd`, `menu_style.gd`, `hearth_tree.gd`, `totem_choice.gd` | A3; arayüz oturumlarıyla aynı dosyalar |
| A6 | Ekran ölçeği (bilinen iş) | Yeni karakter 147 px; bugünkü oyuncu 32 px, görseller oyuna giremez | 480×270 (`project.godot:26-27`), 16 px kare (`ldtk_level_loader.gd:13`). 16 → 72 px ×4,5 demek, ekran ise ×4 büyüyor: görünen alan yaklaşık 30×17 kareden 26,7×15 kareye iniyor | Yeni karar; Notion eski ölçüyü yazıyor (Soru 5) | Büyük | `project.godot`, tüm `scenes/`, `player_*.gd`, `data/`, `forest_spirit.gd`, `shock_wave.gd`, `chapter1.ldtk`, `game_settings.gd`, 11 arayüz dosyası | Karakter ölçüsünün kesinleşmesi; arayüz oturumları |
| A7 | Bölüm sonu ekranında oyun duraklamıyor | Ekranın arkasında oyun sürer; Esc görünmeyen duraklatma menüsünü açar | Diyalog kapanırken duraklatma ertelenmiş çağrıyla kaldırılıyor (`dialog_controller.gd:39`), bölüm sonu ekranı aynı karede durduruyor (`chapter_end_screen.gd:32`), ertelenen çağrı sonradan çalışıp geri açıyor | Hata (koddan çıkarım, çalıştırılarak doğrulanmadı) | Küçük | `dialog_controller.gd` ya da `chapter_end_screen.gd` | Yok |

## B. Türün vazgeçilmezi

| No | Eksik | Neden önemli | Bugünkü durum ve kanıt | Kaynak | Büyüklük | Dokunacağı dosyalar | Neye bağlı |
|---|---|---|---|---|---|---|---|
| B1 | Koşular arası çeşitlilik | İkinci koşu birincinin aynısı; roguelite'ın "bir daha" isteği doğmuyor | Oda sırası LDtk sırası (`detour_controller.gd:29-36`, `game_world.gd:153-156`), düşman yerleri sabit (`chapter1.ldtk`). Koşuda rastgele olan tek oynanış öğesi sunulan 3 Totem (`menu_controller.gd:29-32`) | Öneri; Notion'da rastgele oda kararı yok (Soru 1) | Büyük | `game_world.gd`, `detour_controller.gd`, `ldtk_level_loader.gd`, `chapter1.ldtk` | Soru 1; yeni odalar A6'dan sonra çizilmeli |
| B2 | Kalıcı ilerleme çok çabuk bitiyor | Her şey açılınca Kut Özü toplamanın anlamı kalmıyor | Ağacın toplamı 20 Öz (`data/hearth_tree.tres:11-67`). Başarılı koşu 7 Öz veriyor: Sapma 2 (`detour_controller.gd:11`) + boss 5 (`boss_stats.gd:43`). 3 koşu = 21 | Öneri; "tam ağaç" Stil, Motor ve MVP'de sonraya bırakılmış | Orta | `data/hearth_tree.tres`, `hearth_tree.gd` (satır sayısı 3'e sabit: `:53,91,155`), `game_world.gd` | B1 ve B9 ile birlikte dengelenmeli |
| B3 | Arındırma oyunu değiştirmiyor | Oyuncu bölümü bitirdikten sonra aynı boss'a aynı biçimde dönüyor | `forest_spirit_purified` kaydediliyor (`forest_spirit.gd:282`) ama hiçbir yerde okunmuyor; zorluk artışı yok | Stil, Motor ve MVP: "üst zorluk" (sonraya) | Orta | `game_world.gd`, `forest_spirit.gd`, `data/enemies/`, `data/bosses/` | B2; "üst zorluk"u öne alma kararı |
| B4 | Koşu kısa, savaşmak zorunlu değil | Oyuncu düşmanların yanından geçip boss'a varabilir | Ana yolda 5 düşman, Sapma Odası'nda 3 (`chapter1.ldtk:1215-1240, 2436-2486, 5149-5199`). Çıkış, düşman kalsa da çalışıyor (`room_exit.gd:45-48`). Yol 3520 px, 130 px/sn ile yaklaşık 27 sn yürüyüş. Uçurum, tuzak, tek yönlü platform yok (`ldtk_level_loader.gd:89`) | Öneri | Orta | `chapter1.ldtk`, `room_exit.gd`, `game_world.gd`, `ldtk_level_loader.gd` | A6, B1 |
| B5 | Ses ve müzik | Vuruş, uyarı ve katman kırılması sessiz; his yarım kalıyor | Ses kanalları ve ayar çubukları hazır (`game_settings.gd:43-64`), çalan ses yok: projede ses dosyası ve `AudioStreamPlayer` bulunmuyor | Yol Haritası Adım 5; Evren ve Hikâye (boğuk uğultu, kırılma sesi) | Büyük | yeni ses yöneticisi, `assets/`; çoğu olay `events.gd`'de hazır, dash ve vuruş sinyalleri oyuncuda | Ses yönü kararı. Sistem kısmı şimdi yapılabilir |
| B6 | Vuruş hissinin eksik yarısı | Kapalı katmana vurmakla işleyen vuruş aynı hissettiriyor, oyuncu pencereyi öğrenemiyor | Var: donma, bitirici sarsıntısı, beyaz parlama, savrulma (`player_fx.gd:32-46`, `enemy.gd:57-61`). Yok: isabet parçacığı, hasar sayısı. Kapalı katmanda da normal isabet donması çalışıyor (`player_combat.gd:121-122`, `forest_spirit.gd:228-231`) | Seken vuruşta kıvılcım: Orman İyesi tasarım tuvali; gerisi öneri | Küçük | `player_combat.gd`, `player_fx.gd`, `hurtbox.gd`, `enemy.gd`, `forest_spirit.gd` | Yok; son görünüş sanata bağlı |
| B7 | Boss uyarıları eksik | İki saldırının uyarısı birbirine çok benziyor, kaçış tahmine kalıyor | İkisinde de katman aynı biçimde yanıp sönüyor (`forest_spirit.gd:303-306`); tek fark gövdenin 8 px yükselmesi (`:103`). Tasarlanan zemindeki kök çizgisi ve ayak dibindeki sis yok | Orman İyesi tasarım tuvali ("Saldırılar" panosu) | Küçük | `forest_spirit.gd`, `forest_spirit.tscn` | Yok |
| B8 | Savaşta seçenek | Her koşu aynı 3 vuruşla geçiyor | Tek kombo (`player_combo.tres:44`); yukarı, aşağı ya da havaya özel vuruş ve Kut harcayan saldırı yok. Totemler vuruş biçimini değil sayıları değiştiriyor (`totem_catalog.tres:28-68`) | Öneri | Orta | `player_combat.gd`, `player.gd`, `data/`, `project.godot`, `totem_catalog.tres` | A5 (yeni tuş), A6, karakter animasyonları |
| B9 | Totem havuzu dar, bazı seçimler boş | Oyuncu etkisiz bir Totem seçebiliyor | 6 Totem var. Küçük İye yalnız Oda 2'de (`chapter1.ldtk:1290`), geri dönüş yok; bu yüzden Sapma'dan alınan Ruh Fısıltısı hiç işe yaramıyor, Hareket/İye rezonansının "+1 can" kısmı hiç çalışmıyor (`lesser_spirit.gd:48`) | "Geniş Totem havuzu": Stil, Motor ve MVP (sonraya); boş seçim: hata | Orta | `totem_catalog.tres`, `lesser_spirit.gd`, etkiyi uygulayan betikler, `chapter1.ldtk` | A1, B1 |
| B10 | Rün, mühür ve Usta izleri | Hikâye yalnız diyaloglarda; "Mühür Kayası" odasında kaya yok | LDtk varlık listesinde rün ya da mühür yok (`chapter1.ldtk:196-441`), yalnız oda adı var (`data/room_titles.tres:7`) | Evren ve Hikâye: 5 oda için tanımlı; Mekanikler ve Totemler | Orta | `chapter1.ldtk`, `scenes/game.tscn`, yeni nesne sahnesi, `data/dialogs/` | Görsel: çevre panosu (G7); A2 ile aynı nesne kullanılabilir |
| B11 | Koşu sonu özeti | Oyuncu öldüğünde ne kazandığını, ne taşıdığını görmüyor | Ölünce 0,25 sn karartma ve Oda 1 (`screen_fade.gd:20-24`, `game_world.gd:83-86`); taşınan miktar yalnız geliştirici çıktısında (`game_world.gd:92`) | Öneri | Küçük | `game_world.gd`, `events.gd`, yeni ekran | Arayüz oturumları |
| B12 | Kıvılcım harcama yeri az | Kıvılcım birikiyor, karar doğurmuyor | Düşmanlardan 19, Sapma ile 30 kıvılcım (`data/enemies/*.tres:8`). Harcama: Ocak 5, yatıştırma 2, arındırma 3; boss ayrıca işleyen her vuruşta 1 veriyor (`forest_spirit.gd:235`) | Öneri | Orta | `game_world.gd`, `hearth.gd`, `data/` | B1, B2 ile birlikte dengelenmeli |
| B13 | Görsel varlıklar | Her şey kutu; siluet, yön ve uyarı okunmuyor | Sprite, animasyon, karo, ışık ve parçacık düğümü yok. Kod kutu tipine bağlı: `player.gd:47`, `player_fx.gd:8`, `enemy.gd:21`. Plan 43 klip, yaklaşık 195 kare | Yol Haritası G2-G8, Ü1-Ü7 | Büyük | tüm sahneler, sayılan betikler | A6; üretim `art_src/` oturumunda |

## C. Cila

| No | Eksik | Neden önemli | Bugünkü durum ve kanıt | Kaynak | Büyüklük | Dokunacağı dosyalar | Neye bağlı |
|---|---|---|---|---|---|---|---|
| C1 | Türkçe/İngilizce metin tablosu | Steam'de erişim; metin çoğaldıkça taşımak zorlaşır | Metinler betik ve verilere gömülü, çeviri çağrısı yok | Yol Haritası (paralel kod işi) | Orta | `scripts/ui/*`, `scripts/objects/*`, `data/*`, `project.godot` | Arayüz oturumlarıyla aynı dosyalar |
| C2 | Küçük İye kutsamasının süreli kısmı | Notion'daki "toparlanma desteği" oyunda yok | Yalnız anında can veriyor (`lesser_spirit.gd:50-54`) | Evren ve Hikâye | Küçük | `lesser_spirit.gd`, `player.gd`, `hud.gd` | Soru 4 |
| C3 | Kapanış diyaloğunun kısa hâli, ana menüye dönüş | Her zaferde aynı 4 satır; bölüm sonunda tek seçenek yeni koşu | Uyanışın kısa hâli var (`forest_spirit.gd:177`), kapanışın yok (`:287`). `chapter_end_screen.gd:38-42` | Öneri | Küçük | `forest_spirit.gd`, `chapter_end_screen.gd`, `data/dialogs/` | A7 ile aynı dosya |
| C4 | Sapma Odası'nda çıkış uyarısı | İçeri giren, düşmanları yenmeden dönemez; kapı bunu söylemiyor | Kapı yazısı yalnız "yüksek Kara İz" (`detour_door.gd:50`); sunak kilitliyken dönüş yok (`detour_altar.gd:52-58`) | Öneri | Küçük | `detour_door.gd` | Yok |
| C5 | Kayıt güvenliği | Yazma sırasında kapanan oyun ilerlemeyi bozabilir | Kayıt doğrudan üstüne yazılıyor, yedek ve sürüm numarası yok (`meta_save.gd:46-57`); okunamazsa sıfırdan başlıyor (`:33-35`) | Öneri | Küçük | `meta_save.gd` | Yok |
| C6 | Pencere arkaya geçince durma | Oyuncu başka pencereye geçince hasar almaya devam eder | Odak olayı dinlenmiyor | Öneri | Küçük | `pause_menu.gd` | Yok |
| C7 | Etkisiz boss ayarı | Değeri değiştiren bir şey olmadığını sanır | `slam_impact_half` hiç okunmuyor (`boss_stats.gd:31`); alan sahnede sabit (`forest_spirit.tscn:21-22`) | Hata | Küçük | `forest_spirit.gd` | B7 ile aynı dosya |
| C8 | Otomatik denetim | Ölçek geçişi gibi büyük işlerde bozulan şey geç fark edilir | Test paketi yok | Öneri | Orta | yeni `tests/` | Şef kararı |

## D. Sonra

| No | Eksik | Neden önemli | Bugünkü durum ve kanıt | Kaynak | Büyüklük | Dokunacağı dosyalar | Neye bağlı |
|---|---|---|---|---|---|---|---|
| D1 | 2. Bölüm: Kızıl Bozkır | Oyunun devamı | Yalnız "yakında" yazısı (`chapter_end_screen.gd:51`). Oda, düşman ve boss yok | Evren ve Hikâye; Adım 5 | Büyük | yeni seviye, sahne ve veri; `game_world.gd` tek bölüme göre yazılmış | A ve B grubu |
| D2 | 3. Bölüm ve final ikilemi | Hikâyenin sonu | Yok | Evren ve Hikâye | Büyük | D1 ile aynı | D1 |
| D3 | Dallanan diyalog (Ink) | Final seçimi için gerekli | Diyaloglar tek çizgi (`dialog_box.gd:54-59`) | Mekanikler ve Totemler (sonraya) | Orta | `dialog_*.gd`, `data/dialogs/` | D2 |
| D4 | Steam mağazası ve entegrasyonu | Yayın | Yok. Yapay zekâ üretimi görseller için beyan gerektiği Notion'da yazılı | Yol Haritası Adım 5 | Büyük | yeni | A4, B5, B13 |
| D5 | Bölüm kısayolu düğümü | 3 bölüm uzun gelirse | Yok | Mekanikler ve Totemler (koşullu fikir) | Küçük | `hearth_tree.tres`, `game_world.gd` | D1 |

**Ertelenen, eksik sayılmadı:** eğilme. Kullanıcı özellikle erteledi.

## İlk yapılacak işler için önerim

1. **Küçük düzeltme paketi: A1, A3, A7, B6, B7, C7.** Para verilen yuva boş kalmasın, tuş yazıları doğru olsun, boss okunur olsun. Ölçekten ve sanattan bağımsız, küçük ve hemen hissedilir. `forest_spirit.gd` A3, B6, B7 ve C7'de ortak: tek elden yapılmalı. A1 için Soru 2'nin cevabı gerekiyor.
2. **Ekran ölçeği: A6.** Yeni oda, karakter ve arayüz işlerinin hepsi buna dayanıyor; sonraya kaldıkça iki kez yapılan iş artar. Neredeyse her sahneye dokunduğu için bu sırada başka kod işi yürümemeli. Arayüz oturumları bundan sonra başlamalı.
3. **Dış teste hazır sürüm: A2 ve A4, ardından A5.** Notion'daki sırada da "oynanabilir sürüm + dış test" var. A3'ten sonra gelmeli. A5, arayüz oturumlarıyla aynı dosyalara dokunuyor.
4. **Koşu çeşitliliği: B1 ile B4, ardından B2, B9, B12.** Türün asıl vaadi bu. `game_world.gd` ve `chapter1.ldtk` ortak olduğu için sırayla yürümeli. A6'dan önce yeni oda çizilmemeli.
5. **Ses sistemi: B5'in kod kısmı.** Olay sinyalleri hazır olduğu için büyük ölçüde ayrı dosyalarda, 4. işle birlikte yürüyebilir. Seslerin üretimi ayrı karar.

## Notion ile kodun çeliştiği yerler (sorular)

1. **Koşular değişsin mi?** Notion 5 sabit oda anlatıyor, tür "roguelite" diyor; rastgelelik hakkında karar yok. Odalar hep aynı mı kalsın, düşmanlar mı değişsin, yoksa oda havuzundan mı seçilsin?
2. **3. ve 4. yuvayı ne doldursun?** Notion "en fazla 4 yuva" diyor ama koşuda en çok 2 Totem veren akışı da aynı sayfa tanımlıyor. Yeni bir Totem kaynağı mı eklensin, bu iki düğüm başka bir güçle mi değişsin?
3. **İlk Totem nereden gelsin?** "Evren ve Hikâye" Sapma Odası diyor; "Mekanikler ve Totemler" ile kod ilk Ocak'ta veriyor.
4. **Küçük İye ve Kut Yankısı ne vermeli?** "Evren ve Hikâye" süreli bir kutsama anlatıyor, kod anında can veriyor. Kut Yankısı bugün yalnız +5 Kut Özü ve bir satır yazı; ayrı bir güç olarak mı düşünülmüştü?
5. **Ölçek ve görünen alan:** Notion'da iki eski ölçü var (480×270 / 16 px ve 640×360 / 24 px), yeni karar 1920×1080 / 72 px. Ekrana enine 30 yerine 26,7 kare sığması kabul mü? Notion güncellensin mi?
6. **Totemlerin ilk taslaktaki ek etkileri gerekli mi?** Aynı sayfanın ilk listesinde olup sonraki "MVP etkileri" satırında ve kodda bulunmayanlar: Ocak Nefesi'nde direnç, Sis Kancası'nda arındırma maliyeti, Kıvılcım Çırağı'nda kırılmada ek kıvılcım.

Çelişki değil ama eskimiş bilgi: animasyon listesindeki kare hücreleri (oyuncu 64×48) 147 px'lik yeni karaktere uymuyor; "Üretim" notları da hâlâ 3B model ve rig'e göre yazılı.

## Okunamayan ve doğrulanamayanlar

- **Çalıştırılmadı.** Baştan sona oynanabilirlik, A7, kapanış akışı ve tüm davranış iddiaları kod okumasıdır.
- **His ve denge ölçülmedi.** Kontrollerin hissi, gerçek koşu süresi, ölüm oranı, Kara İz'in ana yolda 40'ı ne sıklıkla geçtiği bilinmiyor. 27 sn yürüyüş, 19/30 kıvılcım ve 3 koşuda ağaç hesaptır. Boss'un kusursuz oyunda katman kırılmasına kadar yaklaşık 9 sn sürmesi de hesaptır; gerçek oyuncuda uzar.
- **A4'teki `.ldtk` süzgeci** Godot'nun bilinen davranışına dayanıyor, paket alınarak denenmedi.
- **A5:** Menülerin kolla kısmen gezilebilmesi olası (Godot'nun varsayılan `ui_*` eylemleri), denenmedi.
- **Notion:** Oyun Merkezi'nin dört alt sayfası da okundu; açık yorum yok. Önerilen düzenlemeler (suggested edits) Notion planı izin vermediği için görülemedi.
- **Tasarım tuvalleri:** Orman İyesi tuvalinin üç panosu ve animasyon listesi okundu. Diyalog, menü, palet, ölçek ve kalite panoları okunmadı.
- `art_src/` içeriği ve arayüz oturumlarının planı incelenmedi; yalnız dosya adlarına bakıldı.
