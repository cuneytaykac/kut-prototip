# Devir notu: oynanış kodu (20 Aralık 2026, son commit a773518)

Bu oturum Şef'in alt oturumudur: işi Şef verir, soru ve rapor Şef'e gider. Proje: Godot 4.8, dal `kut`.

## 1. Dosyalar
- **Isı denemesi (ana oyundan bağımsız):** `scenes/trial/heat_trial.tscn`, `scripts/trial/*`. Bütün sayılar `scenes/trial/heat_trial_config.tres` içinde. Geçici sesleri `tools/trial/make_trial_sounds.py` üretir.
- **Oyuncu efektleri:** `scenes/player_effects.tscn`; `scripts/player/player_effects.gd` doğru anda başlatır, çizen `sword_trail.gd`, `speed_lines.gd`, `pixel_dust.gd`, ortak ızgara `pixel_grid.gd`. Ayar türleri `scripts/data/sword_trail_arc.gd`, `dust_burst.gd`.
- **Havadaki vuruşlar:** havada vuruş (havada J / sol fare) ve aşağı vuruş (havada S ya da aşağı ok + vuruş; eylem `move_down`, `project.godot`). Vuruş ve çarpış `player_combat.gd` (`Move.AIR`, `Move.SLAM`), iniş `player_plunge.gd` (`State.PLUNGE`). Sayılar: `data/player_air_attack.tres`, `data/player_slam.tres`, `player.tscn` içinde `Plunge`, `DiveLines` ve `Fx` (boşa çarpış hissi). İzi `player_effects.tscn` içinde 4. yay.
  - Duran oyuncuda çarpıştan sonra ayağa kalkış: `plunge_land` (490 ms) → `plunge_rec` (4 kare, 150 ms) → `idle`. Yalnız görsel (`player_animator.gd`, `_show_ground_move`); oyuncu çarpıştan 200 ms sonra serbesttir, her hareket kalkışı her karede keser. Klip yoksa doğrudan beklemeye geçer.
- **Ağır vuruş:** vuruş tuşu (J, sol fare, kol X) yerde basılı tutulur. İlk vuruş beklemeden çıkar, o bitince hazırlık başlar, 0,35 sn sonra ağır vuruş (basıştan ~0,62 sn; aşağıda "Ağır vuruşun yeni kuralı"). `player_combat.gd`: `Move.HEAVY`; basılı tutma `data/player_hold.tres` (`HoldRules`); vuruşun sayıları `data/player_heavy.tres` (60 / 100 / 300 ms, hasar 3, duraksama 0,12 sn, sarsıntı 3); izi `player_effects.tscn` içinde 5. yay (`Arc_heavy`).
  - Hazırlığı bozanlar: tuşu bırakmak, yeni bir yön basışı, dash, zıplama, darbe. ÖNCEDEN basılı yön bozmaz, oyuncu yürür. Kalkışı (60 ms) dash ve zıplama keser. Toparlanırken yürünür (`walk_out`), ama yeni vuruş 300 ms'in dolmasını bekler.
  - `AttackStep.hitstop` ve `shake`: 0 ise `PlayerFx`'in ortak değeri; yalnız ağır vuruşta dolu.
- **Elle asılıp çıkma:** tek bileşen `player_ledge_climb.gd` (`State.CLIMB`, `player.tscn` içinde `LedgeClimb`), 11 karelik `ledge_climb` klibiyle. Bütün sayılar `data/player_ledge.tres` (`LedgeClimbSettings`). Bütünüyle KAPATMAK: `ledge_climb_enabled = false`.
  - Elin yetiştiği her köşeye tutunur: duvar, blok, asılı ince platform, tek yönlü platform. Oda tasarlayan bir şey işaretlemez. **Yüzeyi kapatmak:** gövdesini `no_ledge` grubuna ekle (örnek: test odasında `NoLedgeBlock`). Grup gövdeye işler; LDtk odalarında işaret karşılığı henüz YOK (`ldtk_level_loader.gd` yalnız 1 = zemin okur).
  - Koşullar: havada, serbest harekette (dash, vuruş, iniş, darbe yok), köşe ayaktan 36–46 birim yukarıda, gövdeye en çok 3 birim; engele doğru yön tuşu ya da bakılan yöne en az 20 hız; aşağı tuşu basılı değil; yol ve üstü gövdeye açık, basacak yerde zemin var.
  - Zıplayarak çıkılana karışmaz, iki kural: (1) köşe, oyuncunun altındaki zeminden en az 50,7 yüksekte (`min_drop`; zıplamanın tepesi 50,3, zıplama değişirse bu da değişmeli); (2) yükselen oyuncu köşeyi zaten aşacaksa tutunmaz (`PlayerMovement.rise_left`).
  - Gövdenin ortası platformun altında ya da içindeyken tutunmaz (altından, içinden geçiş).
  - Ölçülen erişim: 50 birime kadar zıplanır, 50,25–96 arası asılarak çıkılır (koşarak 95,5), arada boşluk yok. Güvenli tasarım sınırı 90. Asılı platformun dibinden zıplayan altına girer: 12 kalın platforma koşarken kalkış mesafesi 64 birimde en az 22, 80'de 34, 88'de 42. Tek yönlü platform gövdeyi yanda tutmaz, kalkış aralığı dardır (64'te 16–26, 80'de 26–42).
  - Oyunda tutunulan yerler: 2. oda platformu (80 birim), 3. oda (64), 5. oda = boss arenası (64). Yerden yükselen bloklar en çok 32 birim, onlara zıplanır.
  - Hareketli platform yok; gerekirse köşe, varış ve başlangıç gövdeye göre tutulur (betiğin başındaki not).
  - 365 ms; 320 ms'den sonra yön, zıplama ve dash çıkışı bitirir (pratikte 1 kare kazandırır). Gövde 295 ms'de önce yukarı, sonra içeri taşınır, engele hiç girmez; görsel varış noktasında sabit. Darbe ve ışınlanma keser. Toz: tutunurken `Dust_grab` (20 ms), ayak basınca `Dust_climb` (295 ms).
  - Test odası: sol uçta `TallBlock` (x -144…-80, üstü y 148) ve kırmızımsı `NoLedgeBlock` (x -256…-208); ince platformlar `LedgeTooHigh` (74 birim), `StepHigh`, `Stair3`. Oda bunun için sola 256 birim uzadı, kamera sınırı da (`Player/Camera2D`, yalnız bu odada).
- **Darbe görünüşü:** sersemlerken (`hurt_stun`) yanıp sönmez, dokunulmazlığın kalanında söner. Havada kalırsa `hurt`'ün son karesi savrulma bitene kadar durur (`player_animator.gd`, `HURT_FALL_SPEED`); daha uzun düşüşte düşme duruşuna geçer.
- **Dash rengi:** KAPALI (kullanıcı kararı). Kutu döneminden kalan açık kahverengi boyama `PlayerFx.dash_tint = true` ile geri açılır (renk `player.gd` `DASH_COLOR`, güç `overlay_strength` 0.55). Darbe ve Ocak parlaması bundan etkilenmez; hız çizgileri, toz ve duruş aynı.
- **Darbe ve ölüm:** `hurt` ve `death` klipleri `player_animator.gd` içinde bağlı; klip yoksa eski duruş. Ölen havaya savrulmaz; havada ölen önce düşer, yere değince yığılır. Ölümden doğuşa süre `player.gd` içinde `respawn_delay = 1.3` (eskisi 0.6; KULLANICIYA SORULACAK, tek satırla geri alınır), yere değince başlar, oyun duraklatılınca durur.
- **Ana oyun bağlantısı:** `scenes/player.tscn` içinde `use_character_visual = true`. Oyuncuyu yalnız `scripts/world/game_world.gd` yaratır. Oda değişince efektler silinir (`Events.room_entered`).
- **Körmös ana oyunda (`0acff61`; kurtların yerine):** `levels/chapter1.ldtk` içinde `Kormos` varlığı, `game.tscn` `entity_scenes`. Kurdun sahnesi, kodu ve LDtk tanımı duruyor, hiçbir odada yok.
  - Yerler (x): 2. oda 392 (4 can), 3. oda 248 ve 885 (21 Aralık'ta 632'den: ikinci domuz karşılaşması), Sapma Odası (3b) 280 ve 508 (hepsi 6 can). 3b'de gölge 296'dan 376'ya alındı. Can: LDtk alanı `Hp`, boşsa `kormos.tres`; yükleyici `Enemy.max_hp`'ye yazar.
  - Altı 32 birim olan platformun altına Körmös (38) giremez: yeni yer seçerken bak. Duvara, basamağa ya da platforma dayanınca durur (`kormos.gd`, `_blocked`).
  - Oda değişince `player.on_room_entered` parry'yi (`PlayerParry.reset`: ceza, pencere, donma, kıvılcım, ses) ve `PlayerFx.reset`'i (duraksama, sarsıntı, `time_scale`) sıfırlar; yeni koşu da aynı yoldan geçer.
- **Kül Domuzu ana oyunda (21 Aralık, commit YOK):** LDtk varlığı `Boar` (uid 121, alanı `Hp` 122), `game.tscn` `entity_scenes`. İki karşılaşma da odanın son düzlüğünde, x 688–960 (272 birim, basamaksız). Zemin ve boss tarafı değişmedi; toplam düşman 8'den 10'a çıktı.
  - İlki 2. oda, x 884, tek başına. Oyuncu bloktan inince (x 697) fark eder. 884: daha sağda Küçük İye'nin karesi (888) başını örter, daha solda bloğun üstündekini görür.
  - İkincisi 3. oda, x 912, Körmös 885. Parry'de parçalar Körmös'e hep yetişir; koşarak girende iki vuruşun arası en az 0,55 sn. 870'te 0,2 sn'ye iniyor, 900'de üst üste duruyorlar. x 704–768 üstündeki platform alçak: Körmös altına giremez, 777'de durur.
  - Gölgeler yer açmak için taşındı: 2. oda 776 → 520, 3. oda 840 → 632. Atlanırsa 220 birimden görür: 3. odadaki, dövüşün sol yarısına (x 859'a dek) birikinti bırakır.
  - Kural Körmös'ünki: öldürülen o koşuda dirilmez, öldürülmeyen odaya dönünce demiri sağlam kurulur, yeni koşuda ikisi de gelir.
  - `target_detector.gd` (bütün düşmanlar): kurulduktan sonra 2 fizik karesi bakmaz. Motor oyuncuyu bir kare eski odadaki yerinde görüyordu; çıkışa yakın düşman boşuna fark ediyordu.
  - `boar.gd`, `_floor_ahead`: o karede gideceği yolu da sayar; kutusu oda ucunu 4 birim aşıyordu, artık 959'da durur. Burnu (8 birim) taşabilir.
  - Robot ve çekim `tools/demo_main_boar.tscn`: film 8,9 sn; başsız `-- olc` iki karşılaşmanın süresi ve darbesi, `-- bolum` ilk odadan boss odasına gerçek tuşlarla (35 sn, 0 darbe).
- **Çizim sırası (21 Aralık, commit YOK):** `z_index` ile, odadaki sıraya bağlı değil. Zemin, eşya ve Küçük İye -3 (`ldtk_level_loader.gd`, `SCENERY_Z`; test odasında 30 düğüm elle), domuz -2, Körmös -1, öteki düşmanlar, oyuncu ve efektler 0, çarpma kıvılcımı ve demir parçaları 1. Test odasına yeni zemin eklenirse `z_index = -3` yazılır, yoksa düşmanları örter.
- **Bölüm sonu ekranı oyunu durdurur (21 Aralık, commit YOK):** `chapter_end_screen.gd` durdurmayı karenin sonunda yineler; kapanan diyalog yoksa oyunu geri sürdürüyordu. Ekranda yalnız yeni koşu var (E, Enter, Space); ana menüye yeni koşuda Esc ile dönülür.
- **Körmös (test odasında iki tane: `Kormos`, `Kormos2`):** `scenes/kormos.tscn`, `scripts/enemies/kormos.gd` (hamle), `kormos_visual.gd` (görünüş), sayılar `data/enemies/kormos.tres`, resimler `assets/character/kormos/`. Zorluk, boşta durma, darbe ve ölüm kullanıcı onaylı. Denetim `tools/check_kormos.tscn`. Yer süpürme yok.
- **Kül Domuzu, RESİMLİ (20 Aralık, commit YOK, 21 Aralık'tan beri ana oyunda da):** `scenes/boar.tscn`, `scripts/enemies/boar.gd` (hamle), `boar_visual.gd` (görünüş), sayılar `data/enemies/boar.tres` (`BoarStats`). Yalnız koşu, diş yok.
  - Kareler: `python tools/pack_domuz_anim.py` → `assets/character/domuz/body.png` (67 kare, tek sayfa, hücre 504x352, kök 230, 343), `eye_glow.png`, `data/enemies/boar_clips.tres` (`SheetClips`: ilk kareler, süreler, yollar, göz yerleri; elle değiştirilmez). Betik her kareyi kaynakla piksel piksel karşılaştırır. Kare sayısı `klip.json`'dan.
  - Hâl → klip: IDLE boşta, BACK yürüme (tersten, yolla), PAW hazırlık (eşeleme payıyla), HOLD bekle, RUN fırlama 105 ms sonra koşu (yolla), SKID duruş, PANT soluk, STAGGER sersem. Parry: donma boyunca şahlanmanın (`sahlan`, oyunda `rear`) ilk karesi, donma bitince öteki ikisi (140 ms), sonra sersem. Hasarda darbe klibi yalnız IDLE ve PANT'te; ötekilerde parlama ve kül. Ölüm darbenin ilk karesinden dağılır.
  - Devrilme denendi, kullanıcı istemedi (20 Aralık).
  - Göz ayrı resim, göz çukuruna oturur; donarken, atılırken, koşarken yanar. Hazırlık tozu bir kez, arkası yere çökerken.
  - Davranış görünüşün yalnız açık işlevlerini çağırır (`show_state`, `travel`, `paw`, `skid_dust`, `crash`, `clash`, `flash`, `dissolve`, `restore`, `face`).
  - **Resim ile kutu:** koşuda burun 27–28 birim ileride, `hit_front` 24, gövde kutusunun yarısı 20: duvara çarparken burun 8 birim duvara girer. Yele 34 yüksek, vuran ve vurulan kutu 26: üstteki 7–8 birime değmek ne vurur ne vurulur. Koşuda kuyruk 29, hasar kutusu 22. Parry parıltısı (`parry_contact` 14, -33) kılıcın ucunda kalır (karar); domuz şahlanınca demir yüzü ona 4, burnu 2 birim.
  - Akış: eşeler 550 (oyuncuya döner) → donar 150 (göz turkuaz, yön kilitli) → koşar 380 birim/sn, en çok 0,8 sn → kayar 250 → soluklanır 1.100 → 300 bekler, geri yürür. Göz koşu bitene kadar yanar. Oyuncu önünde kaldıkça durma yeri onunla uzar.
  - Tasarımdan ayrılan sayılar (gerekçesi `boar_stats.gd` içinde): bekleme 700 → 300; 60 birimden yakındayken de koşar (tasarımda hiç koşmuyordu); en uzun koşu 600 → 800; oyuncunun 30 değil 20 ötesinde durmaya başlar; soluklanma 950 → 1.100; parry'de 1.100 değil ortak 1.900 sersemlik.
  - Koşarken yalnız ön yarısı çarpar. Alan burundan bir karelik yol ileride (motor teması bir kare geç bildirir); değdiği ilk kare yalnız karşılanabilir, hasar sonrakinde. Kenardan düşmez (önünü yoklar). Öteki düşmanların içinden geçer, onlara vurmaz.
  - `AttackStep.crushing` (yeni): ağır vuruş ve yere çakış. Domuzu yalnız bunlar sersemletir (400 ms), koşarken hiçbiri durdurmaz. `EnemyStats.parry_contact` (yeni): çarpma noktası düşmana göre; boşsa `ParrySettings.contact`.
  - Test odası domuzla açılır. F3: domuz → domuz + Körmös → odanın kendi düşmanları (kurt ve gölge de orada) (`scripts/trial/enemy_switch.gd`, düzenler `enemy_set.gd`); oyuncuyu da oraya taşır. Odanın düşmanlarından birini çıkaran betikte geçiş kendiliğinden kapanır, denetimler etkilenmez.
  - Denetim `tools/check_boar.tscn` (`-- robot`, `-- dovus`: ölçüm; `-- dovus pant_time=1.2` gibi sayı denenir; `-- hiz`: ilk Q'dan ölüme süre ve vuruş sayısı), çekim `tools/demo_boar.tscn` (sıradan dövüş), `tools/demo_boar_break.tscn` (demirin kırılması, üç sahne, 11,9 sn).
  - **DEMİR YÜZÜN KIRILMASI (21 Aralık kararı; F4 seçenekleri kalktı):** ilk Q demiri ANINDA kırar. Çarpma karesinde demir akkor, donma bugünkü parry'ninki (0,18 sn); bitince `Boar._break_iron` çalışır: demir parçalanır (14 parça, `iron_shards.gd`, yalnız görüntü), domuz çıplak yüzle yeniden şahlanır, toplam 1,9 sn açık. Ayrı vuruş, ikinci tuş, ek donma yok. Kırılma hasar vermez; `break_push` 12 birim iter; `shard_range` 70 içindeki öteki düşmanlara 1 hasar ve sersemlik.
    - Demiri kırık domuz her vuruştan `broken_bonus` (+1) fazla yer. Sonraki Q'lar bugünkü normal parry: kırılma ve parça yok, itilme 20. Yalnız Q kırar. Demir ancak yeniden doğunca gelir. Donma sırasında ölürse demir kırılmaz.
    - Resimleri: `boar_body.gdshader`, sayfanın üstüne yüzü `bare_face.png` (demiri kırık) ya da `iron_face.png` (kızaran pikseller ve ışık payı) ile koyar; ölüm karesi `bare_death.png`. Üçünü de `tools/pack_domuz_anim.py` yazar; karelerin yeri `boar_clips.tres`, `faces`.
    - Ses: kırılma, çarpmadan 0,18 sn sonra; `parry_2` (kalın) ve `hit_white` (ince). Çarpmanın kuyruğundan yüksek kalsın diye seçildi, kulakla dinlenmedi.
    - Oyuncu kodunda yalnız bunun için bir şey yok; Körmös'ün parry'si aynen.
    - YEDEK: ortak not klasöründe `uc_parry_yedek/` (kırmak'ın akkor + ayrı vuruş hâli, savurmak, sekmek, F4). Kırmak'ın o hâli ileride Baş Körmös için. Daha eskiler: `zincirli_yedek/`, `ucuslu_yedek/`, `ucus_yedek/`. Adımlar `OKU.md` dosyalarında.
- **Parry (`0acff61`, ANA OYUNDA AÇIK; kullanıcı: "serti beğendim, ana oyuna ekle"):** `scenes/player_parry.tscn` (`player.tscn` içinde `Parry`, `enabled = true`; kapatmak tek satır). F2 ve köşe yazısı yalnız test odasında. Bütün sayılar `data/player_parry_hard.tres` (`ParrySettings`), karşılanan düşmanınkiler de orada.
  - Tuş: Q (kullanıcı kararı), yedek L, sağ fare, kol LB (eylem `parry`, ayarlarda "Karşıla"). Pencere 200 → 100 → 60 ms; son basıştan 500 ms sonra ya da başarıda sıfırlanır. Iskadan sonra vuruş 100 ms bekler (basılan yutulmaz), parry art arda ıskada 100 → 300 → 450 ms (`parry_locks`); beklemede yutulan basış da sayılır, yani ezen cezadan çıkamaz. Darbe yemek cezayı silmez.
  - Yatıştır Q'dan R'ye taşındı (ana oyunda da). Eski kayıt Yatıştır'ı parry ile aynı tuşa koyarsa açılışta R'ye düşer (`game_settings.gd`, `_free_parry_key`); dosya ancak sonraki ayar değişikliğinde yazılır. Ocak ağacındaki "(R)" sabit yazıdır, tuş değişince değişmez.
  - `player_parry.gd` oyuncudan ve düşmanlardan önce işlenir (basılan karede açık). Görünüş `parry_sparks.gd` (duraksamada da akar: gerçek saat), ses `parry_audio.gd`; sesleri `tools/trial/make_parry_sounds.py` üretir.
  - Düşmanı karşılanabilir yapmak: vuruşunu `damage_overlapping(alan, hasar, 0, self)` ile gönder, `parried(by, rules)` yaz. Bugün Körmös ve Kül Domuzu; kurt, gölge, ruh ve Orman İyesi karşılanamaz (başarılı parry'den sonraki 150 ms koruma onların vuruşunu da tutar). Resmi hasardan bir kare önce inen düşman, o karede `parry_only` vuruş sunar.
  - Çarpma karesi: çırak `attack_2_rec` 2, Körmös vuruş karesi 1 (`clash_frame`). Silahlar değsin diye Körmös o karede 27–32 birime çekilir (`clash_gap`), sonra 12 birim teper. İlk karşılık vuruşu aradaki yolu kalkışında kapatır (`riposte_gap`, `riposte_max_speed`): yoksa itilen düşman kılıç erişiminden çıkar.
  - Sersemlik 1,9 sn: tam kombo + ağır vuruş hemen başlayana 1,48, 0,25 sn gecikene 1,73, 0,35 sn gecikene 1,83 sn gerekir. Sersemken yediği vuruş süreyi kısaltmaz, onu az iter (`hit_push_share`).
  - **His: bütün düşmanlarda SERT (kullanıcı, 20 Aralık 2026: "Hep sert olsun").** `player_parry_hard.tres`; normal (`player_parry.tres`) karşılaştırma için durur. Test odası sert açılır, F2 geçirir, sağ altta yazar (`parry_feel_switch.gd`). Pencere, ceza ve sersemlik ikisinde aynı olmalı (denetimde). Sertin farkı: duraksama 180 ms, yönlü sarsıntı 5 px/160 ms (`shake_push`, `PlayerFx.jolt`), düşman 22, çırak 6,5 birim kayar, ikisinde toz, düşman 2 kare beyaz (`enemy_flash`), parlama 8, kıvılcım 1,7 kat, `parry_hard_1..3.wav`. İlk karşılık vuruşu kayan düşmanın 50 ms sonraki yerine yetişir (`riposte_lead`).
  - Varsayılan `player_parry.tscn` içindeki `settings` (sert). Bir düşman başka his isterse verisindeki `EnemyStats.parry_feel` doldurulur; bugün hepsinde boş. F2 ikisini de ezer (`feel_override`). Pencere ve ceza her zaman `settings`'ten. Orman İyesi `Enemy` değil, karşılanamaz: boss'a parry gelince bu alan ona da gerekir.
  - Çarpmadan sonra balta doğrudan darbe karelerine, geriye ve aşağı iner; vuruş karesi 2–3 (baş üstü) yeni hamle sanıldığı için kaldırıldı.
  - Çıkış duruşu çırak geri kayarken sürer (`_sliding`), yoksa animatör geriye koşu oynatır; yön tuşu, vuruş ve dash keser.
  - Balta izi artık balta yere indiği karede, tam boy başlar (`trail_lead` 0, `kormos.tscn`): inişin ara karesi yok, erken başlayınca balta hâlâ arkadayken önde görünüyordu. Karşılanınca iz hiç çıkmaz.
  - Robot: 0, 50, 100 ms erken 30/30; 50 ms geç 0/30. Ezen (67–400 ms'de bir) tek hamlede %9–19, hiç bırakmadan %13–23. 500 ms'den seyrek basan ceza almaz: 533 ms'de %46.
  - Denetim `tools/check_parry.tscn` (`-- robot | ezen 1 | ezen 2`: ölçüm, birkaç dakika); ana oyunda çekim `tools/demo_main_parry.tscn`, test odasında `tools/demo_parry.tscn -- basari | iska | cift | yuru [normal]`.
- **Yürüyüş:** 24 kare; `tools/pack_kormos_anim.py` hepsini AYNI kaydırmayla paketler (kaynağın 383. satırı zemin). Kareleri tek tek ayağa hizalama: gövdenin iniş çıkışını kırar, robotik görünür. Ölçüler `data/enemies/kormos_walk.tres`. Kareyi süre değil gidilen yol ilerletir. Yarım adımda durunca kalan adım hızla biter (`finish_speed`).
- **Vuruş ve duruşa geçiş:** 14 + 8 kare; süreler `kormos_attack.tres`, `kormos_settle.tres` (üretilir, elle değiştirme: `vurus.json`). Resim davranışın saatinden yürür (`Kormos._swing_time`), isabet karesi hasarla aynı anda. Balta izi `AxeTrail` (`SwordTrail`). Geçiş hiçbir şeyi bekletmez, hamle onu keser. Balta alanı ilk 33 ms 45, sonra 15 birim (`axe_high_time`, `axe_low_height`); böyle kaldı. Dibindeyken geç zıplayana yararı yok, uzaktan atlayana az yarar.
- **Boşta durma ve darbe:** `idle.png` (12 kare, 1,8 sn; kaynak `bosta_v2`, baş ekranda 5 px iner çıkar), `hurt.png` (4 kare, 300 ms); süreler `kormos_idle.tres`, `kormos_hurt.tres`. Dönen klipte kareyi `TimedClip.looped_frame_at` verir; `frame_at` klip bitince kare sayısını döndürür, döngüde sayfanın dışına taşar. Sersemleme `visual.stagger(süre)`: klipten uzun süre en açık karede (`hold_frame` 1) geçer, parry için süre vermek yeter. Hafif irkilme (`flinch_time`) yalnız dururken; yürüyüşte, geçişte ve hamlede yalnız parlama ve kül var (bacaklar atlıyordu).
- **Ölüm:** en açık darbe karesi 0,15 sn (`death_hold`), ayaktan başa küle dönüş 0,6 sn, yerde kül 0,45 sn; toplam 1,2 sn. Ayrı parça: `scripts/components/ash_dissolve.gd` + `assets/effects/ash_dissolve.gdshader`; hiçbir düşmana bağlı değil: düğümü ekle, doğuşta `prepare(sprite, kare)`, ölünce `play(sprite, zemin_y, yön)`, dirilince `reset()`. Ayarlar betiğin `@export` değerlerinde (Körmös varsayılanları kullanır); parça 0,25 birim (1080p'de 1 px), `cell_size` 0.25'in katı olmalı. Silinme anı hem betikte (`_vanish_at`) hem gölgelendiricide (`vanish_at`) hesaplanır: biri değişirse öteki de değişmeli.
- **Zorluk:** `walk_speed` 60, `attack_cooldown` 0.2, `ally_spacing` 24 (0: kapalı; önündeki Körmös'e sokulmaz).
- **Denetim:** 3. bölümdeki dört betik; ortak çizim `tools/player_snapshot.gd`. `tools/trial/measure_heat_pace.gd` ısı hızını robotlarla kıyaslar.
- **ÇEKİM KURALI (kalıcı, 21 Aralık):** kullanıcının ekranında pencere açılmaz. Film yalnız `tools/film_gizli.ps1` ile çekilir (ayrı, görünmeyen masaüstü; süre dolunca kendi sürecini durdurur; kullanımı dosyanın başında). Doğrudan `--write-movie` yok. `-Veri` klasörünün adı `kut_demo_` ile başlar. `-Proje` içinde `project.godot` olan klasördür: yanlış verilirse film boş gri çıkar, çıkış 124 olur. Bir iş için bir film; denemeler başsız koşulur. Göndermeden kareleri gözle gör.
- **Çekimler** (`demo_gameplay`, `demo_main_parry` ve `demo_main_boar` dışında hepsi test odası; girdi yardımcıları `demo_gameplay.gd` içinde):
  - `tools/demo_short`: tam 10 sn, 600 kare. Koşu, asılıp çıkma, iki Körmös; darbe 0, canlar oyundaki gibi. `StepLow` yalnız bu sahnede çıkarılır: alçak, Körmös altından geçemez.
  - `tools/demo_moves`: 32,5 sn, yalnız çırağın hareketleri. `tools/demo_gameplay`: 33,9 sn, ana oyun.
  - Körmös: `demo_kormos` (dövüş), `demo_kormos_walk`, `demo_kormos_poses`, `demo_kormos_death` (`-- top`: baştan ayağa, `-- 0.5`: parça boyu).

### Damga (22 Aralık: ANA OYUNDA, dash ve kombo ateşi baştan takılı)
- **Ana oyun:** `game.tscn` içinde `Damga` düğümü (`scenes/damga/damga_slots.tscn`: yuvalar + kılıçtaki işaret); baştan takılı olanlar kökteki `start_damgas` listesinde, `GameWorld._ready` takar. Bulma, ocakta takma ve kayıt YOK; onlar gelince liste boşalır.
- **Test odası:** `scenes/damga/damga_trial.tscn` aynı yuvaların üstüne F4 (aç/kapa) ve F5'i (hepsi, yalnız dash, yalnız kombo, yalnız ağır vuruş) ekler; kapalı başlar, sol altta yazar.
- Ana oyunda düşmanlar oda düğümünde, iz oyuncunun yanındadır; yanık iz ve duman bu yüzden ilk düşmandan hemen önceki sıraya eklenir (`LivingTrail._place_behind_figures`), yoksa duman yelenin önüne geçer.
- **Yapı:** `DamgaSlots` (yuvalar: kombo, ağır, dash; oyuncuyu yalnız izler) → `Damga` (veri: yuva, boy, renk, etki sahnesi, sayılar) → `DamgaEffect` (`move_began`, `move_ran`, `move_ended`, `move_struck`: vuruş alanı açıldı, `move_hit`: isabet, hasar işlendi, `clear`, `removed`). Yeni Damga: `data/damga/` içine .tres + kökü `DamgaEffect` olan sahne; yuva ve oyuncu kodu değişmez.
- **Ateş** (`dash_fire.gd`, `fire_trail.gd`, `enemy_burn.gd`; sayılar `data/damga/fire_dash_settings.tres`, varsayılanları `fire_settings.gd`): iz 1,5 sn (son 0,25 sn yakmaz), en çok 9 birim yükseğe değer. Düşman 2,0 sn yanar (`body_burn_time`; kullanıcı 0,8 sn'yi az buldu), son 0,5 sn'de alçalır; değdiği an, 1. ve 2. saniyede 1'er hasar (`hit_count`, `hit_interval`). Bir iz aynı düşmanı bir kez tutuşturur, yanan düşman başka izden de tutuşmaz. Ölünce alev 0,5 sn'de külle söner.
- Hasar `Enemy.take_burn`: yalnız can eksilir; itme, kesme, parlama, kırık demir ve Totem ek hasarı yok. `take_hit` kullanma: hamleyi keser. Orman İyesi, Küçük İye ve kukla `Enemy` değil, tutuşmaz.
- **Görünüş:** alev `assets/effects/flame.gdshader` + `FlameRow` (0,25 birim); ince diller, gövdenin önündeki alevler ve ön sıra. Yüksek kütle aşağıda. Kıvılcım `EmberGrains`. Dash'te kılıç kında olduğu için ateş kının ucundan dökülür. İşaret `sword_mark.gdshader`: kılıç katmanının kendi piksellerini boyar; namluda güneş, kındayken kabzanın ağzında kor.
- **Ölçülen iki veri, elle değiştirme:** `tools/pack_sword_pose.py` (kılıcın her karedeki yeri), `tools/pack_burn_spots.py [denetim.png]` (alevin düşman gövdesindeki yeri). Çırağın katmanları ya da düşman sayfası değişince yeniden çalıştır; yeni resimli düşmanı ikincinin `ENEMIES` listesine ekle. Listede olmayan düşmanda alev hurtbox'a göre durur.
- Görünüş (kullanıcı iki kez "daha büyük" dedi; vuruş alanı değişmedi). En uzun dil parlamada ~55, oturunca ~33 birim (çırak 37): `flame_height`, `flare`, `flare_time`.
  - Yüksek alev `fire_wall.gd` + `fire_wall.gdshader`: tek çizimde üç sıra (arkada koyu kızıl ve en yüksek, ortada turuncu, önde sarı-akkor), dibi dolu, ucu yırtılır, parçalar kopar. Herkesin arkasındadır. Göz göz güç ve taban çizgisi alır; yerde, dash kuyruğunda ve düşmanın yelesinde aynı düğüm.
  - Ön sıra eski ince diller (`flame_row.gd`), en çok `touch_height` (9 birim). Figürlerin hemen arkasında alev kısalmaz, koyulur (`shades`; gövde kutusundan): gri domuz ve balta ateşin içinde okunur.
  - Işıma `fire_glow.gd`: iki yana 36, yukarı ~60 birim, taneli basamaklar.
  - Dash kuyruğu: `FireTrail.stream`, kının geçtiği yolda `tail_time` sn havada yanar.
- Tutuşan düşmanda sırt boyunca yele (`body_height`, gövdenin arkasında), bacak ve kalçada küçük alevler önde. Tutuşma anında `body_burst` kat parlar. Koşarken yele geride kalır. Taban noktaları `burn_spots.tres` içinde (`mane` 1: yele); `pack_burn_spots.py` yazar.
- Başarım (RX 9070 XT, üst üste üç iz, iki yanan düşman): ateşin ekran kartına bedeli bir önceki hâle göre ~0,020 → ~0,037 ms; betik süresi aynı.
- Ölçüm (duran Körmös, 6 can, robot): yalnız dash 4,27 sn, yalnız kombo 1,60. Yanarken yeniden tutuşmama kuralı bunun için: beklemesiz ilk hâlde 2,15 idi.
- Alev gövdeyi izler: kare değişince yumuşak kayar, gövde bir karede 3 birimden çok oynarsa (şahlanma) onunla atlar, düşman dönünce aynalanır. `pack_burn_spots.py` noktaları kareden kareye en az oynayacak biçimde seçer (`STEADY`).
- Denetim `tools/check_damga.tscn` (94; `-- olc`: öldürme süreleri; `-- iz`: ateşin kare kare özeti, 1064928250). Çekim `tools/demo_damga.tscn`, 6,8 sn (`-- parry`: yanan domuz karşılanır).
- **Yaşayan ateş (22 Aralık, kullanıcı "en yenisini ekle" dedi; artık tek ateş bu, F5 kalktı).** `living_*` sınıfları alttaki `dash_fire.gd`, `FireTrail` ve `FireSettings`'i genişletir: vuruş alanı, süre ve hasar altta, görüntü ve ses ekleri üstte. Etki sahnesi `scenes/damga/dash_fire.tscn`, sayılar `data/damga/fire_dash_settings.tres`, gölgelendiriciler `assets/effects/`.
  - Dalga (`living_trail.gd`): göz FireTrail'deki anda yakar, geciken yalnız arkadaki yüksek kütle (`wave_speed`); uçta patlar.
  - Işık: `figure_light.gd` gövde resmine `RimLight` takar, göz ışığının altında çizilir: ateşe bakan dış kenarda 3 kaynak piksellik kesintisiz şerit, içeriye tek ton ısınma; saç teli gibi ince uçlar ve göz almaz.
  - Korlar (`wind_embers.gd`) figürlerin ARKASINDA uçar (`BEHIND`), önde olunca gövdede benek gibi duruyordu.
  - Sıcak hava (`heat_haze.gd`) zeminle aynı sırada ve izlerden sonra: figür kırılmaz; dünyada TEK olmalı (ekran kopyası bir kez alınır, ikincisi öbür izin alevini silerdi).
  - Yanık iz ve duman `ground_mark.gd`: iz 2 sn'de soğur; duman geniş, koyu, ince taneli bulut (teller ve iri taneler denendi, yapay durdu). Yanarken ölenin külü `burning_body.gd` + `ember_ash.gdshader`.
  - Eklerin rastgeleliği `WindEmbers.dice` ile ayrı: `randf()` kullanma, yakan gözler değişir.
  - Başarım (üst üste üç iz, iki yanan düşman; ateşsiz sahnenin üstüne, önceki ateş → bu): ekran kartı ~0,04 → ~0,08 ms, betik ~1,9 → ~3,5 ms, fizik adımı ~1,1 → ~2,2 ms.
- **KILIÇTAKİ ATEŞ (22 Aralık).** Kombo ateşi ONAYLI, ana oyunda baştan takılı. Ağır vuruşun duvarı YALNIZ TEST ODASINDA: her harekete ayrı Damga araştırması bitmeden ana oyuna ekleme. `fire_combo.tres` ve `fire_heavy.tres`; sayılar `fire_combo_settings.tres`, `fire_heavy_settings.tres` (`SwordFireSettings`). Vuruşun yolu, zamanı ve hasarı aynı kalır (denetimde kare kare).
  - **Yanma gücü** (`hit_count`): kombo 1, ağır vuruş duvarı 1, dash 3. Toplanmaz: güçlüsü zayıfın yerine geçer, işlenmiş vuruşlar yeni toplamdan düşer (`EnemyBurn._strengthen`); aynı ya da zayıf ateş yanana dokunmaz.
  - Yanan namlu `blade_fire.gd`: kılıç çekiliyken (`sword_pose.tres`) namludan alev kopar, savuruşta yola serilir; namlunun kendi pikselleri `sword_mark.gdshader` içindeki `burn` ile akkor olur. Alev figürün arkasında, namlu ve kol önünde. Takılıyken kılıç izinin (`SwordTrail.color`) rengi sıcak, çıkınca eski rengi.
  - Kombo `combo_fire.gd`: `FlameCrescent` (izin yolunda alev hilali; uzun diller arkada, ince akkor şerit önde), 3. vuruşta `FlameFan` yelpaze ve isabette top. Yalnız 3. vuruşun isabeti tutuşturur.
  - Ağır `heavy_fire.gd`: `FlameSurge` (LivingTrail'den; `wave_speed` ile `surge_length` boyunca koşar, kenarda ve duvarda durur, ~1,2 sn yakar). Savuruşu da alev hilali çizer.
  - `fire_stage.gd`: kenar ışığı, sıcak hava, tutuşan gövdeler ve yanan namlu TEK yerde; bütün ateş Damgaları buna katılır (`join`, `leave`). Yeni ateş Damgası kendi ışığını ya da sıcak havasını kurmasın.
  - **Denge (karar, 22 Aralık):** duvarın yanması 2'den 1'e indi, çünkü basılı tutunca önden ilk vuruş da çıkıyor ve yakındaki 6 canlı Körmös tek basışta ölüyordu. Şimdi tek kombo (4 + 1) ve yakından tek basılı tutuş (1 + 3 + 1) 1 can bırakır; yalnız ağır vuruş (3 + 1) 2 can.
  - **Ana oyunda (kombo takılı, ağır yuvası boş):** ağır vuruşta namlu yanar, iz sıcak renkte ince bir yay olur; hilal ve duvar yok, kombonun yanında sönük durur. Boss tutuşmaz (`Enemy` değil); 3. vuruşta patlama yine çıkar, çoğu gövdesinin arkasında kalır. Boss, gölge ve sis kurdunun sahnesinde `z_index` -1: yoksa yanan namluyu (-1) örterlerdi.
  - **Ana oyunda denge:** 2. odadaki Körmös'ün canı 4 (LDtk), kombo onu ateşsiz de öldürür. Parry (1) + tam kombo (4 + 1) 6 canlı Körmös'ü öldürür. Demiri kırılmış domuz (5 can) bir komboyla ölür; eskiden bir vuruş daha isterdi.
  - Ana oyun çekimi `tools/demo_main_sword.tscn` (Körmös, gölge, boss; canlar çekim için ayarlı).
  - Başarım (üç dash izi, iki yanan düşman → üstüne kılıçtaki ateş ve duvar): ekran kartı 0,093 → 0,144 ms, betik 0,56 → 0,83 ms, fizik adımı 0,53 → 0,73 ms (ateşsiz 0,037 / 0,08 / 0,03).
  - Çekili kılıçla yürüyüş oyunda yok (yürürken kılıç kında); namlu vuruşta, hazırlıkta, parry duruşunda, darbede ve yere çakışta yanar. Çekim `tools/demo_damga_sword.tscn`, 11,8 sn.
- Sesler eldekilerden (`bellows`, `steam`, tizleştirilmiş), kulakla dinlenmedi. Zorluk canlı dövüşte ölçülmedi.

### Kombo zinciri (22 Aralık: ana oyunda AÇIK, kullanıcı onayladı)
- **Üç kural, tek anahtar:** A) dash ve parry kombonun sırasını silmez (bitince 0,25 sn). B) Dash sürerken basılan vuruş, dash'in bittiği karede çıkar ve 20 birim sokulur; hasar aynı. C) Dash basışı 0,20 sn hatırlanır. Sayılar `data/player_chain.tres` (`ChainRules`), işleyen `player_chain.gd` (`player.tscn` içinde `Chain`).
- **Eski hâle dönmek:** `data/player_chain.tres` içinde `enabled = false`; ana oyunda da test odasında da geçerli. Test odasında F6 karşılaştırma için açıp kapatır (oyundaki hâliyle başlar, veri dosyasını değiştirmez), F7 dövüşü kurar ve baştan kurar (üç Körmös, bir domuz; ölen geri gelmez).
- İki veri dosyası kapatılınca eskisiyle birebir aynı (anahtarlarla da): dört tohumla rastgele tuş, 36.000 kare, oyuncu ve düşman konumu, hız, can ve durum eş.
- Sırayı silenler: zıplayıp vurmak, havada vuruş, ağır vuruş, çakış, darbe, havada dash. Hiç inmemiş vuruşu parry keserse aynı vuruş yeniden çıkar. Parry, ondan önce basılmış dash'i siler.
- Atılma düşmanın kenarına 17 birim kala durur; düşmanın gövdesi içindeyken hiç atılmaz (yoksa domuzun içinden çıkıp ıskalıyordu); kenarda gövdenin ortası zeminde kalır.
- Denetim `tools/check_chain`, ölçüm `tools/measure_chain` (`-- zincir | basili | dovus`), çekim `tools/demo_chain` (`-- ates`). Kaç ve Bitir açık 13/13, kapalı 0/13; Birinden Ötekine 11/13 ve 0/13; öteki üç zincir iki hâlde aynı.
- **Geç basış:** dash bittikten sonraki 0,14 sn (`late_time`) içinde basılan vuruş da sokulur, ama yalnız önünde erişilecek düşman varsa. Zıplamak, düşmek, parry, darbe pencereyi kapatır. 16–20 birimden geçilen düşmana dönüş, dash'ten 2–10 kare sonraki basışların hepsinde değer (27/27).
- **Ayak kayması giderildi:** vuruş resimlerinde ayaklar yerinden oynamaz, bu yüzden yol ilk iki karede biter (`lunge_time`): ilk karede dash duruşu sürer (`player_animator.gd`, `_show_attack`: `chain.is_gliding()`), ikincide kılıç kalkar. Hazırlıkta kayma 9–11 birimden 0'a indi, isabet zamanı aynı. Boşa vuruşta kılıç inerken kalan 5,8 birim, üçüncü vuruşun kendi adımıdır (`player_combo.tres`, ana oyunda da var). Ölçüm: `measure_chain -- gec | kayma`.

### Ağır vuruşun yeni kuralı (22 Aralık: ana oyunda AÇIK, kullanıcı onayladı)
- **Kural:** 0,35 sn'lik basılı tutma, basışın çıkardığı vuruş bitince işler (`HoldRules.after_strike`). Bekleyen basış, süren vuruş ve ağır vuruşun toparlanması sürerken durur (`_hold_runs`); basış hiç vuruş çıkaramadıysa da işler, asılı kalmaz. **Eski hâle dönmek:** `data/player_hold.tres` içinde `after_strike = false`. Test odasında F9 karşılaştırır (`hold_switch.gd`); F8 kullanılmadı, editörden açılan oyunu durdurur.
- Hazırlık, vuruş bittiği karede başlar ve klibin kendi hızında 0,35 sn sürer (`charge_time()`).
- **Hasar hızı (art arda, saniyede):** kombo 3,72; basılı tutma bugün 4,62–5,03, yeni 3,48–3,56; 1-2-3-ağır bugün 4,46, yeni 3,68. Tek tur: kombo 0,73 sn, yeni basılı tutma 0,73 sn (bugün 0,45), ikisi de 4 hasar.
- **Açıklar:** Körmös'te ve domuzda parry sonrası 1,18 sn kala iner. Domuzdan dash'le kaçıp koşarak yetişen 0,05–0,13 sn geç kalır (kombo da öyle), yine değer ve darbe yemez. Parry + tam kombo + ağır vuruş: 3. vuruşun tuşu bırakılmazsa 0,35 sn'ye kadar tepkiyle sersemliğe sığar (7 hasar); bırakılıp yeniden basılırsa araya bir vuruş girer, yalnız 0,1 sn'ye kadar sığar (eski kuralda 0,35'e kadar).
- **Yürürken:** koşu sürer, hazırlık duruşu yalnız son 0,05 sn görünür (`PlayerAnimator.walk_windup_time`); kayma 6,5 birim, ağır vuruşun kalkışında 4,8 (bugün 2,7 ve 2,3: bugün çırak o an daha hızlanmamıştır). 0,15 olsa 19,5 kayardı. Hazırlık başlarken yalnız göğüsteki Kor kızışır, 0,3 sn'de söner (`charge_glow`, `PlayerVisual.heat_layer`); gövde boyanmaz. Yön bırakılınca hazırlık hemen başlar, kalan süreye sığar. Koşu klibinde kılıç kındadır: vuruştan sonra kaybolur, hazırlıkta yeniden belirir.
- Denetim `tools/check_hold`, ölçüm `measure_chain -- basili | aciklar | yuruyus`, çekim `tools/demo_hold`; ana oyundan `tools/demo_main_chain`.

### Totem (22 Aralık: YALNIZ TEST ODASI, kapalı başlar, kullanıcı denemedi)
- **F1** sırayla: yok → Yel Adımı → Örs → ikisi birden; adı sol altta yazar. Tarif: `design/oynanis/totem-fikirleri.md`. Eski altı Totem (`TotemDefinition`, `Loadout`) ve Rezonans ayrıdır, dokunulmadı.
- **Yeni Totem eklemek:** `data/totem/<ad>.tres` (`Totem`: kimlik, ad, etki sahnesi, sayılar) + kökü `TotemEffect` olan `scenes/totem/<ad>.tscn`; sonra `scenes/totem/totem_trial.tscn` içindeki `totems` listesine ekle. Takan `TotemSlots` (`equip`, `unequip`); etki sinyalleri kendisi dinler, çıkınca silinir. Ana oyuna geçirmek için oyuncunun yanına bir `TotemSlots` koymak yeter.
- **Yel Adımı** (`wind_step.gd`, `data/totem/wind_step_rules.tres`): `hits` isabette (1) dash dolar, havadaki dash hakkı da geri gelir. Bir savuruş kaç düşmana değerse değsin bir isabettir; dash doluyken de sayar. Yanık doldurmaz. Halka yalnız gerçekten dolunca çıkar; dolan dash'in çizgileri uzar, külü açılır (`wind_dust.gd`).
- **Örs** (`anvil.gd`, `data/totem/anvil_rules.tres`): açık düşmana inen kombo ve hava vuruşu en az kombonun son vuruşu kadar (2) vurur; itiş aynı, ağır vuruş 3 kalır, domuzun kırık yüz payı (+1) üstüne eklenir. Kombo ateşi takılıysa açıkta ilk vuruş tutuşturur (`HitData.finisher`); havadaki vuruş tutuşturmaz.
  - **Açık** = `Enemy.open_left()` (kalan saniye): Körmös baltası saplıyken ve çekerken (0,8 sn), sersemken; domuz soluklanırken, sersemken. Kısa sersemlik (3. ve ağır vuruştan sonra 0,3 sn) de sayılır. Kurtta, gölgede, boss'ta açık tanımlı DEĞİL: Örs onlarda işlemez, `open_left` yazılmalı.
  - Kızarma (`hot_body.gd`) düşmanın kendi karesinin üstüne iki kattır: `hot_iron.gdshader` rengi kora çevirir, `hot_iron_light.gdshader` ışıtır. Açıkla aynı karede başlar ve biter, son 0,3 sn'de söner. Hasarın beyaz parlaması boyanmaz.
- Totem kapalıyken eskisiyle birebir aynı: dört tohumla rastgele tuş, 36.000 kare.
- Denetim `tools/check_totem` (61), çekim `tools/demo_totem` (`-- yel | ors | ors ates | ors domuz`), ölçüm `tools/measure_totem` (`-- <yok|yel|ors|ikisi> <robot> <yok|dash|kombo|hepsi> [deneme] [dolum]`).

F7 dövüşü, robot, 120'şer deneme. Hücre: süre (sn) / darbe. Robotun biçemi yazılıdır (hamlelerin %15'ini görmez): dash, parry ve ağır vuruş sayıları oyuncunun ne seçeceğini göstermez.
| Robot | Yok | Yel Adımı | Örs | İkisi |
|---|---|---|---|---|
| Bugünkü gibi dash'le kaçan | 9,5 / 0,96 | 9,2 / 0,96 | 8,6 / 1,01 | 8,6 / 0,95 |
| Durmadan dash atan | 9,3 / 1,79 | 10,2 / 1,25 | 7,9 / 1,48 | 7,7 / 1,20 |
| Parry yapan | 4,4 / 0,37 | aynı | 4,2 / 0,42 | Örs'le aynı |
| Açık kollayıp vuran | 5,4 / 0,71 | aynı | 4,6 / 0,53 | Örs'le aynı |

- Dövüş başına dash: kaçan 4,5 → 4,4; durmadan atan 10,1 → 14,3. Dash'le dokunulmaz geçen pay: %7 → %7 ve %16 → %21. Darbeden sonraki dokunulmazlık ayrıca %7–13.
- Dash ateşiyle, durmadan atan: 4,1 / 0,87 → 4,6 / 0,57; pay %16 → %21. `hits = 3` ile 8,9 / 1,77 (ateşle 3,8 / 0,97): Totem'siz hâlden ayırt edilmez.
- Üst sınır (`sinir` robotu: kıpırdamayan tek düşman, hatasız tuş): pay %24 → %47, hasar hızı 3,2 → 4,1; dash ateşiyle 4,65 → 5,55. `hits = 3` ile pay %30.
- Örs'te kombo ateşiyle: parry yapan 4,2 / 0,40 → 3,7 / 0,35; açık kollayan 4,8 / 0,57 → 4,9 / 0,72. Robot Örs'te basılı tutmayı bırakır (0,6 → 0), çünkü öyle yazıldı: açıkta üç basış 6, ağır vuruş 3 hasar.

### Kılıç sesi denemesi (22 Aralık: YALNIZ TEST ODASI, sessiz başlar, sesler onaylı değil)
- **K** sırayla: sessiz → `art_src/audio/setler/` içindeki her `set_*` klasörü; adı sol altta yazar, eksik ses de orada söylenir. Dosyalar her basışta diskten okunur (`SoundSet`, `AudioStreamWAV.load_from_file`): yeni takım kod ya da içe aktarma istemez, oyun açıkken de gelir. Dışa aktarılan oyunda `art_src` yoktur, deneme düzeni orada çalışmaz.
- `scenes/trial/sword_sounds.tscn`: ne zaman çalacağını `sword_sounds.gd` bilir, oyuncuyu yalnız okur; çeşit, perde ve gürlük `varied_sound.gd` (kendi zarı var, oyunun rastgeleliğini kaydırmaz); sayılar `data/trial/sword_sounds.tres`. Oyuncu kodu değişmedi.
- Savurma kombonun sırasını izler: 1., 2., 3. vuruş `savurma_1`, `_2`, `_3`; dosyası yoksa o vuruş susar. 3. vuruşunki 33 ms geç başlar (`swing_delays`), kılıcın değdiği 90 ms'ye yaklaşsın; o arada vuruş kesilirse hiç çalmaz. Havadaki vuruş ve öteki sesler rastgele çeşit alır, aynısı art arda gelmez.
- İsabet, ağır vuruşun inişine ya da çakışa binince 6 dB kısılır (`hit_under_landing_db`): toplam ses tavanını aşmasın. İsabette perde ±%1,5 oynar (`hit_pitch_spread`), ötekilerde ±%5.
- Hazırlık ilk karede başlar ama 0,12 sn'de yükselir: kombo tuşunu 50 ms geç bırakanda tam gürlüğünden 10 dB alçak kalır. Bozulunca ve kılıç yere değince 0,06 sn'de susar (480 ms'lik dosya da).
- Ana oyuna geçirmek için seçilen dosyalar `assets/` altına alınıp `use()` ile verilir; `sword_sounds.gd` aynen kullanılabilir.
- Denetim `tools/check_sword_sounds` (121), sesli kayıt `tools/demo_sword_sounds` (`-- set_0`).
- F9 ve F10, Godot'nun gömülü oyun görünümünde duraklat ve kare ilerlet tuşlarıdır (`dev_shortcuts.gd` notu). F9'daki ağır vuruş anahtarı orada çalışmayabilir; bakılmadı.

### Ana oyunun zorluğu, iki kuraldan önce ve sonra (robot, 60'ar deneme)
Ölçen `tools/measure_rooms` (`-- yeni Room2 kacan 60`; oda `Room2`, `Room3_`, `Room3b`, `Room5` ya da `pencere`). Robot hamlelerin %15'ini görmez. Süre (sn) / darbe, eski → yeni; odalarda ölüm yok.
| Yer | Dash atan | Parry yapan |
|---|---|---|
| 2. oda | 11,6 / 0,32 → 11,3 / 0,35 | 10,6 / 0,32 → 10,5 / 0,35 |
| 3. oda | 14,0 / 1,45 → 13,1 / 1,05 | 11,9 / 0,47 → 11,4 / 0,30 |
| Sapma Odası | 8,3 / 0,67 → 7,8 / 0,55 | 8,7 / 0,68 → 8,4 / 0,53 |

| Boss (katman kırılana dek) | Eski | Yeni |
|---|---|---|
| Uzakta bekleyip açıkta vuran | 15,3 / 0,35 | 12,6 / 0,25 |
| Dibinde bekleyip açıkta vuran | 8,8 / 1,42 | 8,8 / 0,67 |
| Hiç çekilmeden vuran | 60/60 ölür | 60/60 ölür |

- Boss'un bir açığına sığan en çok hasar iki kuralda aynı: 1,3 sn'de 5, 1,5 sn'de 6 (kombo ve dash). Tek fark: dibinde basılı tutan 1,5 sn'de eskiden 8 vuruyordu, şimdi 5. Kapalıyken zaten hasar almaz.
- Domuzun karşılandığı açıkta alınan can iki kuralda ~7,5 (8 canın); soluklanırken 2. odada 3,1 → 2,8.

## 2. Çalışma kuralları
- GDScript 2.0, statik tipli; betik başına tek iş, bileşen + sinyal. Kod ve dosya adı İngilizce, yorum Türkçe.
- Oynanış sayılarına (hız, zıplama, vuruş süresi, hasar) dokunma.
- `player_animator.gd`, `player_visual.gd` ve klipler UI/UX oturumunun. Değişiklik şartsa en küçüğünü yap, satır satır bildir.
- Yalnız başsız sına, pencere açma. Kullanıcının açık Godot editörünü kapatma.
- Commit ve push yok; commit işleri "depo" alt sohbetinde, Şef verir. Kredi harcama, dışarı dosya yükleme.
- **Gerçek kayda yazma.** Kayıt `%APPDATA%/Godot/app_userdata/Kut Prototip` altındadır ve projenin kopyası da AYNI yere yazar (bir kez oldu). Bu yüzden `APPDATA` her koşuda ayrı klasöre gösterilir. Önce ve sonra gerçek `meta.json` ile `settings.cfg` md5'ini karşılaştır.

## 3. Denetim (Git Bash, aynen yapıştır; yaklaşık 10 sn)
```bash
P="C:/Users/User/Documents/GitHub/kut-prototip"; T="C:/Users/User/AppData/Local/Temp/kut_sinama"; G="C:/Godot/Godot_v4.8-stable_win64_console.exe"
rm -rf "$T"; mkdir -p "$T/proje" "$T"/kut_demo_{i,1,2,3,4,5,6,7,8,9,10,11}; cd "$P" && cp -r project.godot scenes scripts data assets levels tools "$T/proje/"
K=art_src/enemies/kul_bozkiri/kormos/anim; mkdir -p "$T/proje/$K"; cp $K/*.json "$T/proje/$K/"
k() { n=$1; shift; APPDATA="$T/kut_demo_$n" "$G" --headless --fixed-fps 60 --path "$T/proje" "$@" > "$T/$n.log" 2>&1; echo "$n çıkış $?"; }
k i --import
k 1 res://tools/check_main_game.tscn & k 2 res://tools/check_player_effects.tscn & k 3 --script res://tools/trial/check_heat_trial.gd & k 4 res://tools/check_kormos.tscn & k 5 res://tools/demo_short.tscn & k 6 res://tools/check_parry.tscn & k 7 res://tools/check_boar.tscn & k 8 res://tools/check_chain.tscn & k 9 res://tools/check_hold.tscn & k 10 res://tools/check_totem.tscn & k 11 res://tools/check_sword_sounds.tscn & wait
grep -hE "SONUC|KALDI|ERROR" "$T"/[1-9]*.log
```
Beklenen: hepsi çıkış 0; 153, 190, 57, 129, parry 162, domuz 95 ve zincir 126, ağır vuruşun yeni kuralı 102, Totem 61, kılıç sesi 121 geçti, 0 kaldı; demo 10,0 sn, darbe 0. Kayıtlarda `p_frame` ya da `SCRIPT ERROR` satırı çıkmamalı: sonuç temizken de hata olabilir. Çıkıştaki "resources still in use" sayılmaz: program kapanırken ses sunucusunun henüz bırakmadığı parry sesleri (`--verbose` ile görüldü), sayısı koşudan koşuya değişir. `check_main_game` klasörde kayıt bulursa, demolar yolda `kut_demo` yoksa çalışmayı reddeder.

## 4. Bugünkü durum ve bilinen kusurlar
- Karakter ana oyunda açık (`9ddaad7`), havadaki vuruşlar `7481bee`, Körmös `3e77963`.
- 1. ve 3. vuruşta kılıç ucu vuruş alanını biraz aşıyor. 2. vuruş yeni kliple düzeldi: isabette kılıç ucu alanın içinde, izi de yeni yola göre.
- Ağır vuruşta isabetten önceki karede kılıç baş üstünde, isabette yerde: arası iz ile doldurulur. İzin 37 birimden yüksek tepesi vurmaz.
- Kombo basışını vuruş bittikten sonra da (~0,27 sn) tutan oyuncuda hazırlık görünür (yürüyorsa Kor kızışır), bırakınca kesilir.
- Havada vuruş aynı zıplamada yinelenir (düz zıplamada 2 kez); inince toparlanması kesilir. Kurt alçak (14 birim): ayak yerden 7 birimden yüksekse havada vuruş ona değmez, bu eskiden de böyleydi; üstten vurmanın yolu aşağı vuruş.
- Havada vuruş yere değerken yapılırsa iniş duruşuna geçilir, ama vuruş kodda sürer: ~120 ms boyunca iz ve hasar çömelmiş karakterden çıkabilir.
- Aşağı tuşu ayarlarda atanabilir ("Aşağı"). Ayarlar aynı tuşun iki işe atanmasını engellemez (bütün tuşlarda böyle).
- Bazı platformların altı 32 birim, karakter yaklaşık 37: saçı platforma biniyor, geçiş engellenmiyor.
- Asılıp çıkma: 2. → 3. karede baş 14 birim öne atlar ve kılıç kından bir karede ele geçer; sonunda durulursa kılıç bir anda kına döner. 51–60 birimlik engelde yerden kalkar kalkmaz asılır. Çıkış sırasında hasar alınabilir. Tutunma sesi yok.
- `IronShards`, `BoarParrySwitch`, `SheetClips`, `BoarStats`, `Boar`, `BoarVisual`, `EnemySet`, `EnemySwitch` yeni sınıflar, `LedgeClimbSettings` gibi: proje bir kez içe aktarılmadan (`--import` ya da editör) oyun açılırsa oyuncu betiği yüklenmez.
- Körmös: arkadan ağır vuruşta vurana doğru yatar (darbede ve ölümde). Platform kenarında ölürse kül boşlukta durabilir: zemin, öldüğü yerin yüksekliği sayılır.
- Körmös'lerin soluması rastgele denk gelebilir: her biri ilk karede ayrı süre bekler (`idle_stagger`), ama aralık korunmaz.
- Vuruş külü (`PixelDust`) ve kıvılcımlar, küle dönüşün ince taneleri yanında iri duruyor.
- Körmös alçak basamağın (test odasında `StepLow`, altı 26 birim) altından geçemez, orada durur.
- Parry: yürürken basılınca duruş 200 ms (26 birim) ayak kıpırdamadan kayar. Beklemede kılıç kında olduğundan duruşa girip çıkarken kılıç bir karede belirir, kaybolur. Sesler kulakla dinlenmedi.
- Yatıştırmanın klibi yok: beklemenin ilk karesi görünür.
- Ana oyunda Körmös'ler dar alanda kalır: 2. odada 304–480, 3. odada 192–432 ve 512–656, 3b'de 240–304 ve 432–528. Üstlerinden platformla geçilebilir; kapı ve çıkış için öldürmek gerekmez.
- Zorluk ölçümü (80 ms erken basan, 60 ms sapmalı robot, oda başına 6 koşu): 2. oda ~12, 3. oda ~15, 3b ~11 sn; Körmös'ten 6'şar koşuda 1, 2 ve 2 darbe. 3b'de iki düşman 6 koşuda 2 kez yan yana geldi; asıl yük gölgenin Kara İz'i (85–100).
- Kül Domuzu robotla: parry 0–150 ms erken 30/30, 50 ms geç 0/30, insan gibi (80 ms erken) 30/30 ve 26/30; ezen %8–17, 533 ms'de bir basan %57. Zıplama temasa 133 ms kalaya kadar, dash 17–233 ms arası kurtarır; dash'ten sonra tam kombo sığar. Ölüm: zıplayan 4,9 sn / 2 koşu, dash atan 9,8 / 3,6, parry yapan 2,3 / 1.
- İlk Q'dan ölüme (robot, tam canlı domuz, boş alan): kombo + bir vuruş 1,53 sn (4 vuruş), önce ağır 1,28 (3 vuruş), önce dash 1,73 (4 vuruş). Çarpmadan sonra tuşlar 0,18 sn bekler (donma kadar, bugünkü parry gibi).
- Kırılmanın kusurları: donmada vuruşa basan, kırılmadan 2 kare sonra vurur; domuzun beyaz parlaması çıplak yüzü ~4 kare örter (parçalar ve kıvılcım görünür). Domuzla başka düşman üst üsteyken akkor yüz arkada kalabilir. Kırılma sesi eldeki seslerden, kulakla dinlenmedi.
- Kül Domuzu kusurları: ilk Q + kombo + bir vuruş 8 canı bitirir. Dibine yapışıp hiç kaçmayan ~3 sn'de öldürür, 1 darbe yer. 150 birimden uzakta eşelemeye başladıysa geri yürüyen kurtulur (darbeye uğrayan onu hep ekranda görür). Kendi sesi yok. Körmös'le birlikte dövüş yalnız "içinden geçer, birbirine vurmaz" diye sınandı, zorluğu ölçülmedi.
- Kül Domuzu ana oyunda, robot (20'şer dövüş, parantez darbe): 2. oda parry 3,0 sn (0), dash 5,5 (0), zıplama 5,3 (0), hiç savunmayan 4,0 (1). 3. oda domuz + Körmös: parry 4,0 (0; 70 ms sapmayla 4,4 ve 0,2), dash 8,9 (0), yalnız zıplayan 8,7 (3), hiç savunmayan 8,4 (3). Körmös domuzun önünde çizildiği için gözü bazen örtülür: hazırlığın %22'si, koşunun %27'si; koşudan hemen önceki parlamada hiç (0/1736 kare).
- Bilinen, dokunulmadı: çırak tam ölürken bölüm biterse `E`'den sonra koşu iki kez başlar (ilk koşuda ölüm tamamlanır). Oyun takılmaz.
- Sınanmadı: boss dövüşü baştan sona; LDtk programı bu bilgisayarda yok, dosya orada açılmadı (yapısı ve kimlikleri betikle denetlendi).
- Betik yazarken: zıplarken `move_down` basılıysa vuruş aşağı vuruş olur; aynı yöne iki kısa basış dash sayılır; kombo basışı önceki vuruşun toparlanmasında yutulabilir (`_strike` bunu bekler).

## 5. Kullanıcının kalıcı kararları
- Kalkan ve blok yok; PARRY OLACAK (kullanıcı 19 Aralık: "parry kalkmadı"; 20 Aralık: "ayrı bir tuş olsun, hissiyatı güzel olması lazım"); 20 Aralık: "serti beğendim, ana oyuna ekle". Savunma dash, zıplama ve parry. Davul hiçbir biçimde yok. "Rün" sözcüğü kullanılmaz.
- Ölçüt akıcılık: hiçbir hareket oyuncuyu yerinde bekletmez. Dash ödülsüz. Silahı yalnız isabet ısıtır.
- Efektler karakterden ayrı ve ayarlanabilir; karelere gömülmez. Kararların aslı: `design/oynanis/kararlar.md`.

## 6. Sırada (Şef başlatır)
1. Kül Domuzu ana oyunda onaylandı ("Böyle iyi"): yerler, sayılar ve zorluk değişmez.
2. Damga: dash ve kombo ateşi ana oyunda. Ağır vuruşun ateş duvarı test odasında (F4, F5); her harekete ayrı Damga araştırmasının sonucu bekleniyor (`design/oynanis/damga-hareket-arastirma.md`).
3. Kombo zinciri ve ağır vuruşun yeni kuralı ana oyunda; kullanıcının ana oyunda oynaması bekleniyor.
4. Totem: Yel Adımı ve Örs test odasında (F1), kullanıcının denemesi bekleniyor. Sırada Kül Sureti; aynı yolla eklenir.
5. Isı rafta. Dönülürse kaynak: `trial_heat.gd`, `trial_dash_cut.gd`, `trial_sword_view.gd`.
