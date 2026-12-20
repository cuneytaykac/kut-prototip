# Devir notu: oynanış kodu (20 Aralık 2026, son commit 5e9e812)

Bu oturum Şef'in alt oturumudur: işi Şef verir, soru ve rapor Şef'e gider. Proje: Godot 4.8, dal `kut`.

## 1. Dosyalar
- **Isı denemesi (ana oyundan bağımsız):** `scenes/trial/heat_trial.tscn`, `scripts/trial/*`. Bütün sayılar `scenes/trial/heat_trial_config.tres` içinde. Geçici sesleri `tools/trial/make_trial_sounds.py` üretir.
- **Oyuncu efektleri:** `scenes/player_effects.tscn`; `scripts/player/player_effects.gd` doğru anda başlatır, çizen `sword_trail.gd`, `speed_lines.gd`, `pixel_dust.gd`, ortak ızgara `pixel_grid.gd`. Ayar türleri `scripts/data/sword_trail_arc.gd`, `dust_burst.gd`.
- **Havadaki vuruşlar:** havada vuruş (havada J / sol fare) ve aşağı vuruş (havada S ya da aşağı ok + vuruş; eylem `move_down`, `project.godot`). Vuruş ve çarpış `player_combat.gd` (`Move.AIR`, `Move.SLAM`), iniş `player_plunge.gd` (`State.PLUNGE`). Sayılar: `data/player_air_attack.tres`, `data/player_slam.tres`, `player.tscn` içinde `Plunge`, `DiveLines` ve `Fx` (boşa çarpış hissi). İzi `player_effects.tscn` içinde 4. yay.
  - Duran oyuncuda çarpıştan sonra ayağa kalkış: `plunge_land` (490 ms) → `plunge_rec` (4 kare, 150 ms) → `idle`. Yalnız görsel (`player_animator.gd`, `_show_ground_move`); oyuncu çarpıştan 200 ms sonra serbesttir, her hareket kalkışı her karede keser. Klip yoksa doğrudan beklemeye geçer.
- **Ağır vuruş:** vuruş tuşu (J, sol fare, kol X) yerde basılı tutulur. İlk vuruş beklemeden çıkar, 0,2 sn'de hazırlık görünür, 0,35 sn'de ağır vuruş başlar (denemedeki akış). `player_combat.gd`: `Move.HEAVY`, `hold_time`, `charge_show_time`; sayılar `data/player_heavy.tres` (60 / 100 / 300 ms, hasar 3, duraksama 0,12 sn, sarsıntı 3); izi `player_effects.tscn` içinde 5. yay (`Arc_heavy`).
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
- **Körmös ana oyunda (20 Aralık, commit YOK; kurtların yerine):** `levels/chapter1.ldtk` içinde `Kormos` varlığı, `game.tscn` `entity_scenes`. Kurdun sahnesi, kodu ve LDtk tanımı duruyor, hiçbir odada yok.
  - Yerler (x): 2. oda 392 (4 can), 3. oda 248 ve 632, Sapma Odası (3b) 280 ve 508 (hepsi 6 can). 3b'de gölge 296'dan 376'ya alındı. Can: LDtk alanı `Hp`, boşsa `kormos.tres`; yükleyici `Enemy.max_hp`'ye yazar.
  - Altı 32 birim olan platformun altına Körmös (38) giremez: yeni yer seçerken bak. Duvara, basamağa ya da platforma dayanınca durur (`kormos.gd`, `_blocked`).
  - Oda değişince `player.on_room_entered` parry'yi (`PlayerParry.reset`: ceza, pencere, donma, kıvılcım, ses) ve `PlayerFx.reset`'i (duraksama, sarsıntı, `time_scale`) sıfırlar; yeni koşu da aynı yoldan geçer.
- **Körmös (test odasında iki tane: `Kormos`, `Kormos2`):** `scenes/kormos.tscn`, `scripts/enemies/kormos.gd` (hamle), `kormos_visual.gd` (görünüş), sayılar `data/enemies/kormos.tres`, resimler `assets/character/kormos/`. Zorluk, boşta durma, darbe ve ölüm kullanıcı onaylı. Denetim `tools/check_kormos.tscn`. Yer süpürme yok.
- **Parry (20 Aralık, commit YOK, ANA OYUNDA AÇIK; kullanıcı: "serti beğendim, ana oyuna ekle"):** `scenes/player_parry.tscn` (`player.tscn` içinde `Parry`, `enabled = true`; kapatmak tek satır). F2 ve köşe yazısı yalnız test odasında. Bütün sayılar `data/player_parry_hard.tres` (`ParrySettings`), karşılanan düşmanınkiler de orada.
  - Tuş: Q (kullanıcı kararı), yedek L, sağ fare, kol LB (eylem `parry`, ayarlarda "Karşıla"). Pencere 200 → 100 → 60 ms; son basıştan 500 ms sonra ya da başarıda sıfırlanır. Iskadan sonra vuruş 100 ms bekler (basılan yutulmaz), parry art arda ıskada 100 → 300 → 450 ms (`parry_locks`); beklemede yutulan basış da sayılır, yani ezen cezadan çıkamaz. Darbe yemek cezayı silmez.
  - Yatıştır Q'dan R'ye taşındı (ana oyunda da). Eski kayıt Yatıştır'ı parry ile aynı tuşa koyarsa açılışta R'ye düşer (`game_settings.gd`, `_free_parry_key`); dosya ancak sonraki ayar değişikliğinde yazılır. Ocak ağacındaki "(R)" sabit yazıdır, tuş değişince değişmez.
  - `player_parry.gd` oyuncudan ve düşmanlardan önce işlenir (basılan karede açık). Görünüş `parry_sparks.gd` (duraksamada da akar: gerçek saat), ses `parry_audio.gd`; sesleri `tools/trial/make_parry_sounds.py` üretir.
  - Düşmanı karşılanabilir yapmak: vuruşunu `damage_overlapping(alan, hasar, 0, self)` ile gönder, `parried(by, rules)` yaz. Bugün yalnız Körmös; kurt, gölge, ruh ve Orman İyesi karşılanamaz (başarılı parry'den sonraki 150 ms koruma onların vuruşunu da tutar). Resmi hasardan bir kare önce inen düşman, o karede `parry_only` vuruş sunar.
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
- **Boşta durma ve darbe:** `idle.png` (8 kare, 1,8 sn), `hurt.png` (4 kare, 300 ms); süreler `kormos_idle.tres`, `kormos_hurt.tres`. Sersemleme `visual.stagger(süre)`: klipten uzun süre en açık karede (`hold_frame` 1) geçer, parry için süre vermek yeter. Hafif irkilme (`flinch_time`) yalnız dururken; yürüyüşte, geçişte ve hamlede yalnız parlama ve kül var (bacaklar atlıyordu).
- **Ölüm:** en açık darbe karesi 0,15 sn (`death_hold`), ayaktan başa küle dönüş 0,6 sn, yerde kül 0,45 sn; toplam 1,2 sn. Ayrı parça: `scripts/components/ash_dissolve.gd` + `assets/effects/ash_dissolve.gdshader`; hiçbir düşmana bağlı değil: düğümü ekle, doğuşta `prepare(sprite, kare)`, ölünce `play(sprite, zemin_y, yön)`, dirilince `reset()`. Ayarlar betiğin `@export` değerlerinde (Körmös varsayılanları kullanır); parça 0,25 birim (1080p'de 1 px), `cell_size` 0.25'in katı olmalı. Silinme anı hem betikte (`_vanish_at`) hem gölgelendiricide (`vanish_at`) hesaplanır: biri değişirse öteki de değişmeli.
- **Zorluk:** `walk_speed` 60, `attack_cooldown` 0.2, `ally_spacing` 24 (0: kapalı; önündeki Körmös'e sokulmaz).
- **Denetim:** 3. bölümdeki dört betik; ortak çizim `tools/player_snapshot.gd`. `tools/trial/measure_heat_pace.gd` ısı hızını robotlarla kıyaslar.
- **Çekimler** (`demo_gameplay` dışında hepsi test odası; girdi yardımcıları `demo_gameplay.gd` içinde):
  - `tools/demo_short`: tam 10 sn, 600 kare. Koşu, asılıp çıkma, iki Körmös; darbe 0, canlar oyundaki gibi. `StepLow` yalnız bu sahnede çıkarılır: alçak, Körmös altından geçemez.
  - `tools/demo_moves`: 32,5 sn, yalnız çırağın hareketleri. `tools/demo_gameplay`: 33,9 sn, ana oyun.
  - Körmös: `demo_kormos` (dövüş), `demo_kormos_walk`, `demo_kormos_poses`, `demo_kormos_death` (`-- top`: baştan ayağa, `-- 0.5`: parça boyu).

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
rm -rf "$T"; mkdir -p "$T/proje" "$T"/kut_demo_{i,1,2,3,4,5,6}; cd "$P" && cp -r project.godot scenes scripts data assets levels tools "$T/proje/"
K=art_src/enemies/kul_bozkiri/kormos/anim; mkdir -p "$T/proje/$K"; cp $K/*.json "$T/proje/$K/"
k() { n=$1; shift; APPDATA="$T/kut_demo_$n" "$G" --headless --fixed-fps 60 --path "$T/proje" "$@" > "$T/$n.log" 2>&1; echo "$n çıkış $?"; }
k i --import
k 1 res://tools/check_main_game.tscn & k 2 res://tools/check_player_effects.tscn & k 3 --script res://tools/trial/check_heat_trial.gd & k 4 res://tools/check_kormos.tscn & k 5 res://tools/demo_short.tscn & k 6 res://tools/check_parry.tscn & wait
grep -hE "SONUC|KALDI|ERROR" "$T"/[1-6].log
```
Beklenen: hepsi çıkış 0; 93, 190, 57, 128 ve parry 150 geçti, 0 kaldı; demo 10,0 sn, darbe 0. `check_main_game` klasörde kayıt bulursa, demolar yolda `kut_demo` yoksa çalışmayı reddeder.

## 4. Bugünkü durum ve bilinen kusurlar
- Karakter ana oyunda açık (`9ddaad7`), havadaki vuruşlar `7481bee`, Körmös `3e77963`.
- 1. ve 3. vuruşta kılıç ucu vuruş alanını biraz aşıyor. 2. vuruş yeni kliple düzeldi: isabette kılıç ucu alanın içinde, izi de yeni yola göre.
- Ağır vuruşta isabetten önceki karede kılıç baş üstünde, isabette yerde: arası iz ile doldurulur. Hazırlık klibi (350 ms) 150 ms'ye sıkışır, çünkü önünde ilk vuruş oynar. İzin 37 birimden yüksek tepesi vurmaz.
- Kombo basışını 0,2 sn'den uzun tutan oyuncuda hazırlık görünür, bırakınca kesilir.
- Havada vuruş aynı zıplamada yinelenir (düz zıplamada 2 kez); inince toparlanması kesilir. Kurt alçak (14 birim): ayak yerden 7 birimden yüksekse havada vuruş ona değmez, bu eskiden de böyleydi; üstten vurmanın yolu aşağı vuruş.
- Havada vuruş yere değerken yapılırsa iniş duruşuna geçilir, ama vuruş kodda sürer: ~120 ms boyunca iz ve hasar çömelmiş karakterden çıkabilir.
- Aşağı tuşu ayarlarda atanabilir ("Aşağı"). Ayarlar aynı tuşun iki işe atanmasını engellemez (bütün tuşlarda böyle).
- Bazı platformların altı 32 birim, karakter yaklaşık 37: saçı platforma biniyor, geçiş engellenmiyor.
- Asılıp çıkma: 2. → 3. karede baş 14 birim öne atlar ve kılıç kından bir karede ele geçer; sonunda durulursa kılıç bir anda kına döner. 51–60 birimlik engelde yerden kalkar kalkmaz asılır. Çıkış sırasında hasar alınabilir. Tutunma sesi yok.
- `LedgeClimbSettings` yeni sınıf: proje bir kez içe aktarılmadan (`--import` ya da editör) oyun açılırsa oyuncu betiği yüklenmez.
- Körmös: arkadan ağır vuruşta vurana doğru yatar (darbede ve ölümde). Platform kenarında ölürse kül boşlukta durabilir: zemin, öldüğü yerin yüksekliği sayılır.
- Körmös'lerin soluması rastgele denk gelebilir: her biri ilk karede ayrı süre bekler (`idle_stagger`), ama aralık korunmaz.
- Vuruş külü (`PixelDust`) ve kıvılcımlar, küle dönüşün ince taneleri yanında iri duruyor.
- Körmös alçak basamağın (test odasında `StepLow`, altı 26 birim) altından geçemez, orada durur.
- Parry: yürürken basılınca duruş 200 ms (26 birim) ayak kıpırdamadan kayar. Beklemede kılıç kında olduğundan duruşa girip çıkarken kılıç bir karede belirir, kaybolur. Sesler kulakla dinlenmedi.
- Yatıştırmanın klibi yok: beklemenin ilk karesi görünür.
- Ana oyunda Körmös'ler dar alanda kalır: 2. odada 304–480, 3. odada 192–432 ve 512–656, 3b'de 240–304 ve 432–528. Üstlerinden platformla geçilebilir; kapı ve çıkış için öldürmek gerekmez.
- Zorluk ölçümü (80 ms erken basan, 60 ms sapmalı robot, oda başına 6 koşu): 2. oda ~12, 3. oda ~15, 3b ~11 sn; Körmös'ten 6'şar koşuda 1, 2 ve 2 darbe. 3b'de iki düşman 6 koşuda 2 kez yan yana geldi; asıl yük gölgenin Kara İz'i (85–100).
- Sınanmadı: boss dövüşü baştan sona; LDtk programı bu bilgisayarda yok, dosya orada açılmadı (yapısı ve kimlikleri betikle denetlendi).
- Betik yazarken: zıplarken `move_down` basılıysa vuruş aşağı vuruş olur; aynı yöne iki kısa basış dash sayılır; kombo basışı önceki vuruşun toparlanmasında yutulabilir (`_strike` bunu bekler).

## 5. Kullanıcının kalıcı kararları
- Kalkan ve blok yok; PARRY OLACAK (kullanıcı 19 Aralık: "parry kalkmadı"; 20 Aralık: "ayrı bir tuş olsun, hissiyatı güzel olması lazım"); 20 Aralık: "serti beğendim, ana oyuna ekle". Savunma dash, zıplama ve parry. Davul hiçbir biçimde yok. "Rün" sözcüğü kullanılmaz.
- Ölçüt akıcılık: hiçbir hareket oyuncuyu yerinde bekletmez. Dash ödülsüz. Silahı yalnız isabet ısıtır.
- Efektler karakterden ayrı ve ayarlanabilir; karelere gömülmez. Kararların aslı: `design/oynanis/kararlar.md`.

## 6. Sırada (Şef başlatır)
1. Ana oyundaki yerleşimi ve zorluğu kullanıcı elde deneyecek.
2. Kül Domuzu bekliyor: kullanıcı "Şimdi değil" dedi.
3. Damga konuşulacak, kodda yok.
4. Isı rafta. Dönülürse kaynak: `trial_heat.gd`, `trial_dash_cut.gd`, `trial_sword_view.gd`.
