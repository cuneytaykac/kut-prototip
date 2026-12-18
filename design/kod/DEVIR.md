# Devir notu: oynanış kodu (18 Aralık 2026)

Bu oturum Şef'in alt oturumudur: işi Şef verir, soru ve rapor Şef'e gider. Proje: Godot 4.8, dal `kut`.

## 1. Dosyalar
- **Isı denemesi (ana oyundan bağımsız):** `scenes/trial/heat_trial.tscn`, `scripts/trial/*`. Bütün sayılar `scenes/trial/heat_trial_config.tres` içinde. Geçici sesleri `tools/trial/make_trial_sounds.py` üretir.
- **Oyuncu efektleri:** `scenes/player_effects.tscn`; `scripts/player/player_effects.gd` doğru anda başlatır, çizen `sword_trail.gd`, `speed_lines.gd`, `pixel_dust.gd`, ortak ızgara `pixel_grid.gd`. Ayar türleri `scripts/data/sword_trail_arc.gd`, `dust_burst.gd`.
- **Havadaki vuruşlar:** havada vuruş (havada J / sol fare) ve aşağı vuruş (havada S ya da aşağı ok + vuruş; eylem `move_down`, `project.godot`). Vuruş ve çarpış `player_combat.gd` (`Move.AIR`, `Move.SLAM`), iniş `player_plunge.gd` (`State.PLUNGE`). Sayılar: `data/player_air_attack.tres`, `data/player_slam.tres`, `player.tscn` içinde `Plunge`, `DiveLines` ve `Fx` (boşa çarpış hissi). İzi `player_effects.tscn` içinde 4. yay.
- **Ağır vuruş:** vuruş tuşu (J, sol fare, kol X) yerde basılı tutulur. İlk vuruş beklemeden çıkar, 0,2 sn'de hazırlık görünür, 0,35 sn'de ağır vuruş başlar (denemedeki akış). `player_combat.gd`: `Move.HEAVY`, `hold_time`, `charge_show_time`; sayılar `data/player_heavy.tres` (60 / 100 / 300 ms, hasar 3, duraksama 0,12 sn, sarsıntı 3); izi `player_effects.tscn` içinde 5. yay (`Arc_heavy`).
  - Hazırlığı bozanlar: tuşu bırakmak, yeni bir yön basışı, dash, zıplama, darbe. ÖNCEDEN basılı yön bozmaz, oyuncu yürür. Kalkışı (60 ms) dash ve zıplama keser. Toparlanırken yürünür (`walk_out`), ama yeni vuruş 300 ms'in dolmasını bekler.
  - `AttackStep.hitstop` ve `shake`: 0 ise `PlayerFx`'in ortak değeri; yalnız ağır vuruşta dolu.
- **Tutunup çıkma:** `player_ledge_climb.gd` (`State.CLIMB`, `player.tscn` içinde `LedgeClimb`). KAPATMAK: `ledge_climb_enabled = false`; o zaman oynanış eski kodla bire bir aynı (15000 kare karşılaştırıldı).
  - Koşullar: havada, serbest harekette (dash, vuruş, iniş, darbe yok), köşe ayaktan 10–22 birim yukarıda, gövdeye en çok 3 birim, yukarı hız en çok 60; engele doğru yön tuşu ya da bakılan yöne en az 20 hız; aşağı tuşu basılı değil; üstte gövdeye yer ve düz zemin var.
  - Köşenin altında 24 birim dik yüz ister (`min_wall_height`): daha ince platformda sarkan bacağın düz kesiği görünür. Bu yüzden 12 ve 16 birimlik ince platformlara, 16 birimlik alçak basamağa ve tek yönlü platforma tutunulmaz. Oyundaki asılı platformlar da olsun istenirse 16 yapmak yeter, ama platformun altında kesik bacak ~0,1 sn görünür.
  - 300 ms; 255 ms'den sonra yön, zıplama ve dash çıkışı bitirir. Gövde 230 ms'de önce yukarı, sonra içeri taşınır, engele hiç girmez; görsel varış noktasında sabit. Darbe ve ışınlanma keser. Tozları `player_effects.tscn` içinde `Dust_grab`, `Dust_climb`.
- **Darbe görünüşü:** sersemlerken (`hurt_stun`) yanıp sönmez, dokunulmazlığın kalanında söner. Havada kalırsa `hurt`'ün son karesi savrulma bitene kadar durur (`player_animator.gd`, `HURT_FALL_SPEED`); daha uzun düşüşte düşme duruşuna geçer.
- **Dash rengi:** dash boyunca gövdeye açık kahverengi biner; bilerek, kutu döneminden kalma (`player.gd` `DASH_COLOR` ve `_start_dash`, güç `PlayerFx.overlay_strength` 0.55). Hayalet iz değil (`ghost_trail` kapalı). `overlay_strength = 0` darbe ve Ocak parlamasını da kapatır; yalnız dash için `_start_dash` içindeki `fx.set_color(DASH_COLOR)` satırı kalkar. Karar kullanıcının.
- **Darbe ve ölüm:** `hurt` ve `death` klipleri `player_animator.gd` içinde bağlı; klip yoksa eski duruş. Ölen havaya savrulmaz; havada ölen önce düşer, yere değince yığılır. Ölümden doğuşa süre `player.gd` içinde `respawn_delay = 1.3` (eskisi 0.6; KULLANICIYA SORULACAK, tek satırla geri alınır), yere değince başlar, oyun duraklatılınca durur.
- **Ana oyun bağlantısı:** `scenes/player.tscn` içinde `use_character_visual = true`. Oyuncuyu yalnız `scripts/world/game_world.gd` yaratır. Oda değişince efektler silinir (`Events.room_entered`).
- **Denetim:** `tools/check_main_game`, `tools/check_player_effects` (`.gd` + `.tscn`), `tools/trial/check_heat_trial.gd`; ortak çizim `tools/player_snapshot.gd`. `tools/trial/measure_heat_pace.gd` ısı hızını robotlarla kıyaslar.
- **Tanıtım videosu:** `tools/demo_moves` (31,1 sn, yalnız hareketler, test odası; ağır vuruş için tek kukla; sonunda darbe, iki tutunma ve ölüm, doğuştan önce biter), `tools/demo_gameplay` (31,9 sn, dövüşlü, ana oyun). Kısa olan uzun olanın girdi yardımcılarını kullanır.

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
Beklenen: hepsi çıkış 0; 56, 157 ve 57 geçti, 0 kaldı; demo 31,1 sn, darbe 2 (ikisi de bilerek). `check_main_game` klasörde kayıt bulursa, demolar yolda `kut_demo` yoksa çalışmayı reddeder.

## 4. Bugünkü durum ve bilinen kusurlar
- Karakter ana oyunda açık (`9ddaad7`), havadaki vuruşlar `7481bee`. Film kaydını ve pencereli görüntüyü bu oturum denemedi.
- 1. ve 3. vuruşta kılıç ucu vuruş alanını biraz aşıyor. 2. vuruş yeni kliple düzeldi: isabette kılıç ucu alanın içinde, izi de yeni yola göre.
- Ağır vuruşta isabetten önceki karede kılıç baş üstünde, isabette yerde: arası iz ile doldurulur. Hazırlık klibi (350 ms) 150 ms'ye sıkışır, çünkü önünde ilk vuruş oynar. İzin 37 birimden yüksek tepesi vurmaz.
- Kombo basışını 0,2 sn'den uzun tutan oyuncuda hazırlık görünür, bırakınca kesilir.
- Havada vuruş aynı zıplamada yinelenir (düz zıplamada 2 kez); inince toparlanması kesilir. Kurt alçak (14 birim): ayak yerden 7 birimden yüksekse havada vuruş ona değmez, bu eskiden de böyleydi; üstten vurmanın yolu aşağı vuruş.
- Havada vuruş yere değerken yapılırsa iniş duruşuna geçilir, ama vuruş kodda sürer: ~120 ms boyunca iz ve hasar çömelmiş karakterden çıkabilir. `plunge_land` son karesinden beklemeye doğrudan geçer.
- Aşağı tuşu ayarlarda atanabilir ("Aşağı"). Ayarlar aynı tuşun iki işe atanmasını engellemez (bütün tuşlarda böyle).
- Bazı platformların altı 32 birim, karakter yaklaşık 37: saçı platforma biniyor, geçiş engellenmiyor.
- Test odasında yalnız yüksek bloğa (iki yandan) ve alçak tavanın üstünden kuleye tutunulur; oyunda 32 birimlik bloklara (1., 2. ve 3. oda). Tam zıplama (48 birim) bunların üstüne zaten çıkar; tutunma kısa ya da geç zıplayışta devreye girer. Çıkış sırasında oyuncu hasar alabilir. Tutunma sesi yok.
- Yatıştırmanın klibi yok: beklemenin ilk karesi görünür.
- Sınanmadı: boss dövüşü, Sapma odası.
- Betik yazarken: zıplarken `move_down` basılıysa vuruş aşağı vuruş olur; aynı yöne iki kısa basış dash sayılır; kombo basışı önceki vuruşun toparlanmasında yutulabilir (`_strike` bunu bekler).

## 5. Kullanıcının kalıcı kararları
- Kalkan, blok, parry yok; savunma dash ve zıplama. Davul hiçbir biçimde yok. "Rün" sözcüğü kullanılmaz.
- Ölçüt akıcılık: hiçbir hareket oyuncuyu yerinde bekletmez. Dash ödülsüz. Silahı yalnız isabet ısıtır.
- Efektler karakterden ayrı ve ayarlanabilir; karelere gömülmez. Kararların aslı: `design/oynanis/kararlar.md`.

## 6. Sırada (Şef başlatır)
1. Isı sistemini oyuna taşımak: kaynak `trial_heat.gd`, `trial_dash_cut.gd`, `trial_sword_view.gd`. Önce kullanıcının kalkansız denemeyi oynayıp karar vermesi gerek; su verme de o karara bağlı.
