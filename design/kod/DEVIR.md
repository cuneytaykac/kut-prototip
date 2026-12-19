# Devir notu: oynanış kodu (18 Aralık 2026)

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
- **Körmös (19 Aralık, durağan, yalnız test odasında x -10):** `scenes/kormos.tscn`, `scripts/enemies/kormos.gd` (hamle), `kormos_visual.gd` (görünüş), sayılar `data/enemies/kormos.tres`; altı katman `assets/character/kormos/` (sahne artık kullanmıyor, duruş `idle.png`). Denetim `tools/check_kormos.tscn` (128 geçti; `art_src/.../kormos/anim/*.json` de kopyalanmalı), çekim `tools/demo_kormos.tscn`. Parry ve yer süpürme yok.
- **Körmös yürüyüşü (v4, 20 Aralık):** 24 tek parça kare, eşit paylı; `tools/pack_kormos_anim.py` hepsini AYNI kaydırmayla paketler (kaynağın 383. satırı zemin). Kareleri tek tek ayağa hizalama: gövdenin iniş çıkışını kırar, robotik görünür. → `assets/character/kormos/walk.png`, `walk_eye_glow.png` (hazır, kullanılmıyor), ölçüler `data/enemies/kormos_walk.tres`. Kareyi süre değil gidilen yol ilerletir; hız `kormos.tres` içinde `walk_speed`. Çekim `tools/demo_kormos_walk.tscn`.
- **Körmös vuruşu ve duruşa geçiş (20 Aralık):** 14 kare + 8 kare, aynı paketleyici; süreler `data/enemies/kormos_attack.tres`, `kormos_settle.tres` (üretilir, elle değiştirme: `vurus.json`). Vuruş resmi davranışın saatinden yürür (`Kormos._swing_time`), isabet karesi hasarla aynı anda. Balta izi `SwordTrail` (`scenes/kormos.tscn`, `AxeTrail`). Geçiş hiçbir şeyi bekletmez, hamle onu keser. Zıplama ölçümü: ayak ~44 birimin altındaysa balta değer; DENEME: alan ilk 33 ms 45, sonra 15 birim (`kormos.tres`: `axe_high_time`, `axe_low_height`; 45 eski hâl). Gerçek zıplamayla ölçüldü: dibindeyken zıplayana yararı yok (isabet ilk karede), yalnız uzaktan atlayarak gelene az yarar; karar bekliyor. Yarım adımda durunca kalan adım hızla biter (`finish_speed`), filmde bakıldı.
- **Körmös boşta durma ve darbe (20 Aralık):** `idle.png` (8 kare, 1,8 sn), `hurt.png` (4 kare, 300 ms), aynı paketleyici; süreler `kormos_idle.tres`, `kormos_hurt.tres`. Boşta durma hep 0. kareden başlar (duruşun aynısı); her Körmös o karede ayrı süre bekler (`idle_stagger`), birlikte solumazlar. Sersemleme: `visual.stagger(süre)`; klipten uzun süre en açık karede (`hold_frame` 1) geçer, parry için `stagger_time` benzeri bir süre vermek yeter. Hafif irkilme (0. kare, `flinch_time`) yalnız dururken: yürüyüş ve geçiş karelerinde bacaklar atlıyordu, hamle de bölünmez; oralarda parlama ve kül. Çekim `tools/demo_kormos_poses.tscn`.
- **Körmös ölümü (20 Aralık):** en açık darbe karesi 0,15 sn (`death_hold`, parlama `death_flash_time` 0,05), sonra ayaktan başa küle dönüş 0,6 sn, yerde kül 0,45 sn; toplam 1,2 sn. Ayrı parça: `scripts/components/ash_dissolve.gd` + `assets/effects/ash_dissolve.gdshader` (oyuncununkinden ayrı). Öteki düşmanlarda da kullanılır, hiçbirine bağlı değil: düğümü ekle, `play(sprite, zemin_y, yön)`, dirilince `reset()`, ilk ölümde takılmasın diye doğuşta `prepare(sprite, kare)`. Bütün ayarlar `scenes/kormos.tscn` içinde `Visual/AshDissolve` düğümünde. Çözülürken figür `sink` oranında çöker ve zemine değen parça kül olur: havada asılı kalmaz, gömülmez. **Doku (20 Aralık, kullanıcı isteği):** parça `cell_size` 0,25 birim (1080p'de 1 px; 0.25'in katı olmalı), öbek `clump_size` 4 birim ve parça boyundan bağımsız, tanecik figürün kendi renginden küle `grain_fade` kadar solar, sayısı `max_grains` 1400 ile sınırlı, yığın ortada `pile_height` 2 birim, kenarlara incelir. Silinme anı hem betikte (`_vanish_at`) hem gölgelendiricide (`vanish_at`) hesaplanır: biri değişirse öteki de değişmeli. `from_top` baştan ayağa deneme. Çekim `tools/demo_kormos_death.tscn` (`-- top` ile ters yön, `-- 0.5` ile parça boyu).
- **Körmös zorluğu (20 Aralık, kullanıcı oynadı: "Böyle iyi"):** `kormos.tres` içinde `walk_speed` 60 (eski 45), `attack_cooldown` 0.2 (eski 0.5), `ally_spacing` 24 (0: kapalı; önündeki Körmös'e sokulmaz); test odasında ikinci Körmös `Kormos2` (x -58). Geri almak: bu üç değer ve düğüm. Robotla ölçüldü: durmadan vuran oyuncuda hız ve bekleme sonucu değiştirmiyor (tek Körmös ~3 sn, 1 darbe); dash ile kaçıp vuran hiç darbe almıyor; ikisi birden hiç vurmadı.
- **Denetim:** `tools/check_main_game`, `tools/check_player_effects` (`.gd` + `.tscn`), `tools/trial/check_heat_trial.gd`; ortak çizim `tools/player_snapshot.gd`. `tools/trial/measure_heat_pace.gd` ısı hızını robotlarla kıyaslar.
- **Tanıtım videosu:** `tools/demo_moves` (32,5 sn, yalnız hareketler, test odası; ağır vuruş için tek kukla; sonunda darbe, yüksek bloğa iki yandan ve ince platforma tutunma, işaretli bloğa tutunamama ve ölüm, doğuştan önce biter), `tools/demo_gameplay` (33,9 sn, dövüşlü, ana oyun). Kısa olan uzun olanın girdi yardımcılarını kullanır.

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
rm -rf "$T"; mkdir -p "$T/proje" "$T"/kut_demo_{i,1,2,3,4}; cd "$P" && cp -r project.godot scenes scripts data assets levels tools "$T/proje/"
k() { n=$1; shift; APPDATA="$T/kut_demo_$n" "$G" --headless --fixed-fps 60 --path "$T/proje" "$@" > "$T/$n.log" 2>&1; echo "$n çıkış $?"; }
k i --import
k 1 res://tools/check_main_game.tscn & k 2 res://tools/check_player_effects.tscn & k 3 --script res://tools/trial/check_heat_trial.gd & k 4 res://tools/demo_moves.tscn & wait
grep -hE "SONUC|KALDI|ERROR" "$T"/[1-4].log
```
Beklenen: hepsi çıkış 0; 56, 190 ve 57 geçti, 0 kaldı; demo 32,5 sn, darbe 2 (ikisi de bilerek). `check_main_game` klasörde kayıt bulursa, demolar yolda `kut_demo` yoksa çalışmayı reddeder.

## 4. Bugünkü durum ve bilinen kusurlar
- Karakter ana oyunda açık (`9ddaad7`), havadaki vuruşlar `7481bee`. Film kaydını ve pencereli görüntüyü bu oturum denemedi.
- 1. ve 3. vuruşta kılıç ucu vuruş alanını biraz aşıyor. 2. vuruş yeni kliple düzeldi: isabette kılıç ucu alanın içinde, izi de yeni yola göre.
- Ağır vuruşta isabetten önceki karede kılıç baş üstünde, isabette yerde: arası iz ile doldurulur. Hazırlık klibi (350 ms) 150 ms'ye sıkışır, çünkü önünde ilk vuruş oynar. İzin 37 birimden yüksek tepesi vurmaz.
- Kombo basışını 0,2 sn'den uzun tutan oyuncuda hazırlık görünür, bırakınca kesilir.
- Havada vuruş aynı zıplamada yinelenir (düz zıplamada 2 kez); inince toparlanması kesilir. Kurt alçak (14 birim): ayak yerden 7 birimden yüksekse havada vuruş ona değmez, bu eskiden de böyleydi; üstten vurmanın yolu aşağı vuruş.
- Havada vuruş yere değerken yapılırsa iniş duruşuna geçilir, ama vuruş kodda sürer: ~120 ms boyunca iz ve hasar çömelmiş karakterden çıkabilir.
- Aşağı tuşu ayarlarda atanabilir ("Aşağı"). Ayarlar aynı tuşun iki işe atanmasını engellemez (bütün tuşlarda böyle).
- Bazı platformların altı 32 birim, karakter yaklaşık 37: saçı platforma biniyor, geçiş engellenmiyor.
- Asılıp çıkma: 2. → 3. karede baş 14 birim öne atlar ve kılıç kından bir karede ele geçer; sonunda durulursa kılıç bir anda kına döner. 51–60 birimlik engelde yerden kalkar kalkmaz asılır. Çıkış sırasında hasar alınabilir. Tutunma sesi yok.
- `LedgeClimbSettings` yeni sınıf: proje bir kez içe aktarılmadan (`--import` ya da editör) oyun açılırsa oyuncu betiği yüklenmez.
- Yatıştırmanın klibi yok: beklemenin ilk karesi görünür.
- Sınanmadı: boss dövüşü, Sapma odası.
- Betik yazarken: zıplarken `move_down` basılıysa vuruş aşağı vuruş olur; aynı yöne iki kısa basış dash sayılır; kombo basışı önceki vuruşun toparlanmasında yutulabilir (`_strike` bunu bekler).

## 5. Kullanıcının kalıcı kararları
- Kalkan ve blok yok; PARRY OLACAK (kullanıcı 19 Aralık: "parry kalkmadı"; henüz tasarlanmadı ve kodda yok); savunma bugün dash ve zıplama. Davul hiçbir biçimde yok. "Rün" sözcüğü kullanılmaz.
- Ölçüt akıcılık: hiçbir hareket oyuncuyu yerinde bekletmez. Dash ödülsüz. Silahı yalnız isabet ısıtır.
- Efektler karakterden ayrı ve ayarlanabilir; karelere gömülmez. Kararların aslı: `design/oynanis/kararlar.md`.

## 6. Sırada (Şef başlatır)
1. Isı sistemini oyuna taşımak: kaynak `trial_heat.gd`, `trial_dash_cut.gd`, `trial_sword_view.gd`. Önce kullanıcının kalkansız denemeyi oynayıp karar vermesi gerek; su verme de o karara bağlı.
