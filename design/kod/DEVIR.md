# Devir notu: oynanış kodu (18 Aralık 2026)

Bu oturum Şef'in alt oturumudur: işi Şef verir, soru ve rapor Şef'e gider. Proje: Godot 4.8, dal `kut`.

## 1. Dosyalar
- **Isı denemesi (ana oyundan bağımsız):** `scenes/trial/heat_trial.tscn`, `scripts/trial/*`. Bütün sayılar `scenes/trial/heat_trial_config.tres` içinde. Geçici sesleri `tools/trial/make_trial_sounds.py` üretir.
- **Oyuncu efektleri:** `scenes/player_effects.tscn`; `scripts/player/player_effects.gd` doğru anda başlatır, çizen `sword_trail.gd`, `speed_lines.gd`, `pixel_dust.gd`, ortak ızgara `pixel_grid.gd`. Ayar türleri `scripts/data/sword_trail_arc.gd`, `dust_burst.gd`.
- **Havadaki vuruşlar:** havada vuruş (havada J / sol fare) ve aşağı vuruş (havada S ya da aşağı ok + vuruş; eylem `move_down`, `project.godot`). Vuruş ve çarpış `player_combat.gd` (`Move.AIR`, `Move.SLAM`), iniş `player_plunge.gd` (`State.PLUNGE`). Sayılar: `data/player_air_attack.tres`, `data/player_slam.tres`, `player.tscn` içinde `Plunge`, `DiveLines` ve `Fx` (boşa çarpış hissi). İzi `player_effects.tscn` içinde 4. yay.
- **Ana oyun bağlantısı:** `scenes/player.tscn` içinde `use_character_visual = true`. Oyuncuyu yalnız `scripts/world/game_world.gd` yaratır. Oda değişince efektler silinir (`Events.room_entered`).
- **Denetim:** `tools/check_main_game`, `tools/check_player_effects` (`.gd` + `.tscn`), `tools/trial/check_heat_trial.gd`; ortak çizim `tools/player_snapshot.gd`. `tools/trial/measure_heat_pace.gd` ısı hızını robotlarla kıyaslar.
- **Tanıtım videosu:** `tools/demo_moves` (17,4 sn, yalnız hareketler, test odası), `tools/demo_gameplay` (31,9 sn, dövüşlü, ana oyun). Kısa olan uzun olanın girdi yardımcılarını kullanır.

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
Beklenen: hepsi çıkış 0; 43, 75 ve 57 geçti, 0 kaldı; demo 17,4 sn, darbe 0. `check_main_game` klasörde kayıt bulursa, demolar yolda `kut_demo` yoksa çalışmayı reddeder.

## 4. Bugünkü durum ve bilinen kusurlar
- Karakter ana oyunda açık (`9ddaad7`). Demo dosyaları ve bu not commit edilmedi. Film kaydını ve pencereli görüntüyü bu oturum denemedi.
- 1. ve 3. vuruşta kılıç ucu vuruş alanını biraz aşıyor. 2. vuruş yeni kliple düzeldi: isabette kılıç ucu alanın içinde, izi de yeni yola göre.
- Havada vuruş aynı zıplamada yinelenir (düz zıplamada 2 kez); inince toparlanması kesilir. Kurt alçak (14 birim): ayak yerden 7 birimden yüksekse havada vuruş ona değmez, bu eskiden de böyleydi; üstten vurmanın yolu aşağı vuruş.
- Havada vuruş yere değerken yapılırsa hava duruşu yerde en çok ~120 ms görünür. `plunge_land` son karesinden beklemeye doğrudan geçer.
- Aşağı tuşu ayarlar ekranındaki tuş atama listesinde yok (`game_settings.gd`, `REBINDABLE`); S'ye başka iş atanırsa ikisi birden çalışır.
- Bazı platformların altı 32 birim, karakter yaklaşık 37: saçı platforma biniyor, geçiş engellenmiyor.
- Hasar, ölüm ve yatıştırmanın klibi yok: hasarda zıplama/düşme duruşu + kızarma, ölümde çömelme, yatıştırmada beklemenin ilk karesi.
- Sınanmadı: boss dövüşü, Sapma odası.
- Betik yazarken: zıplarken `move_down` basılıysa vuruş aşağı vuruş olur; aynı yöne iki kısa basış dash sayılır; kombo basışı önceki vuruşun toparlanmasında yutulabilir (`_strike` bunu bekler).

## 5. Kullanıcının kalıcı kararları
- Kalkan, blok, parry yok; savunma dash ve zıplama. Davul hiçbir biçimde yok. "Rün" sözcüğü kullanılmaz.
- Ölçüt akıcılık: hiçbir hareket oyuncuyu yerinde bekletmez. Dash ödülsüz. Silahı yalnız isabet ısıtır.
- Efektler karakterden ayrı ve ayarlanabilir; karelere gömülmez. Kararların aslı: `design/oynanis/kararlar.md`.

## 6. Sırada (Şef başlatır)
1. Ağır vuruşu ana oyuna bağlamak: klipler hazır (`heavy_windup`, `heavy`, `heavy_rec`), ana oyun kodunda karşılığı yok; örnek `scripts/trial/trial_combat.gd`.
2. Isı sistemini oyuna taşımak: kaynak `trial_heat.gd`, `trial_dash_cut.gd`, `trial_sword_view.gd`. Önce kullanıcının kalkansız denemeyi oynayıp karar vermesi gerek; su verme de o karara bağlı.
