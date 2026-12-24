# Devir notu: oynanış kodu, ikinci sohbet (Kodlama 2) · 24 Aralık 2026, 21:30

Bu oturum Şef'in alt oturumudur: işi Şef verir, soru ve rapor Şef'e gider, kullanıcıya soru sorulmaz. Birinci Kodlama sohbetiyle AYNI klasörde, aynı anda çalışır (worktree yok). Ortak kurallar, denetim komutları ve oyunun bütün ayrıntısı `design/kod/DEVIR.md`'dedir; önce o okunur, ama o not birinci Kodlama'nındır, DEĞİŞTİRİLMEZ.

## 1. Görev
Birinci Kodlama başka işteyken Şef'in verdiği kısa, ayrı kod işleri. Biten işler: adım sesine D takımı (kabul edildi), karardan sonra tuşun kaldırılması (aşağıda).

## 2. Dosya alanı
- Yalnız verilen işin dosyaları. Adım sesi işinde: `data/player_steps.tres`, `data/steps/`, `assets/audio/steps/`, `tools/check_feel.gd` ve `tools/check_sword_sounds.gd`'nin adım sesi maddeleri, `tools/measure_step_overlap.*`, `tools/demo_step_d.*`, bu not.
- **Birinci Kodlama'nın alanı, dokunulmaz:** `scripts/enemies/`, `scenes/kormos.tscn`, `data/enemies/`, `data/trial/` oda dosyaları, `tools/check_kormos*`, `tools/measure_steppe*`, `tools/check_tough*`.
- `scripts/trial/trial_switch.gd` ortak dosya (birinci Kodlama 0 tuşunu ekleyecek): yalnız verilen işin satırları, projedeki güncel hâlin üstünde tek tek değişir, toptan kopyalanmaz; değişen satır raporda yazılır.
- `scenes/kul_bozkiri.tscn`, `scenes/trial/steppe.tscn`, `scenes/main_menu.tscn`, `scenes/game.tscn`, `scripts/world/game_world.gd` "Ana oyuna alma" sohbetinin; gerekirse önce Şef'e yazılır.
- `design/oynanis`, `design/story`, `art_src/` yazılmaz.

## 3. Kurallar
- Türkçe; raporda önce sonuç, en zayıf yan ilk cümlede; doğrulanmayan ayrı yazılır.
- Commit, push, dal değiştirme yok. Hiçbir dosya silinmez (eski hâller video serisine malzeme). Kredi harcayan üretim yok.
- Kullanıcının ekranında pencere açılmaz: denetim başsız, film yalnız `tools/film_gizli.ps1` ile.
- Gerçek kayda yazılmaz: Godot her koşuda `APPDATA` ayrı klasöre gösterilerek çalışır; önce ve sonra gerçek `meta.json` ile `settings.cfg` md5'i karşılaştırılır.
- Disk dar: deneme kopyası tek (`%TEMP%\kut_kod2`; `project.godot scenes scripts data assets levels tools` + Körmös `*.json` + `set_6`, `tools/tmp` hariç, 46 MB). Ham `.avi` biriktirilmez; mp4'e çevrilir (Şef'in not klasöründe `avi2mp4.ps1`; 16 sn'lik film 16 Mbit'te 30 MB'ı aşar, 9 Mbit'e indir).
- Ses dosyaları yeniden işlenmez (tiz, uzunluk, düzey Sesler sohbetinin işi).

## 4. Biten: adım sesi, KARAR D (24 Aralık; kullanıcı: "D olsun")
- **Durum:** oyunda her yerde yalnız D çalar (bozkır denemesi, test odası, menüden açılan oyun, eski bölüm). U tuşu ve "Adım sesi: … [U]" yazısı yok. Karar bekleyen adım sesi denemesi kalmadı.
- **Nasıl:** `data/player_steps.tres` listesi `[D]`, `choice = 0`. `trial_switch.gd`'den U'nun beş yeri çıktı (yorum, `chosen` bağlantısı, yazının sonundaki ek, `match` dalı, `_steps()`); `test_room.tscn`'den `StepSwitch` düğümü ve betik bağı çıktı.
- **Diskte duran, oyunda kullanılmayan (SİLİNMEZ):** `data/steps/step_today|a|b|c.tres`, `assets/audio/steps/adim_a|b|c`, `assets/audio/fight/adim_1..4`; `scripts/trial/step_switch.gd` (hiçbir sahnede yok; `check_feel` sınıf adına "bu türden düğüm yok" demek için bakıyor); eski ayak kuralı `StepSet.by_foot` ve `StepSounds._tread`'deki dalı (yalnız `step_today.tres` taşıyor; Şef: dokunma); `StepSounds.next()` ve `chosen`.
- D'nin sesleri `assets/audio/steps/adim_d/` (kaynak `art_src/audio/setler/adim_d/`, bayt bayt aynı), `data/steps/step_d.tres`. Tahta dört ses C'ninkiyle aynı içerik.
- **Yeni wav içe aktarma:** `.import` dosyasını `compress/mode=0` ile elle yaz, kopyada `--import` çalıştır, oluşan `.import`'u ve `.godot/imported/<ad>.sample` + `.md5`'i gerçek projeye taşı. Gerçek projede `--import` çalıştırmadım (başka sohbetlerin yarım dosyalarını da içe aktarırdı).
- **Üst üste binme yok** (`tools/measure_step_overlap.tscn`, başsız): en kısa ara 250 ms (dönüş, dur-kalk, 1,25 kat hız), en uzun D sesi 230 ms. Pay 20 ms: D uzatılırsa ya da perde oynaması büyürse bu ölçüm yeniden koşulur. 1,25 kat hız bozkırda bugün yok (yalnız eski bölümün `Loadout` Totem'i).
- **Denetim:** `check_feel` 214, `check_sword_sounds` 274; kopyada 24 denetim 2.750 madde, 0 kaldı. `check_feel` U'ya dört kez basar (takım değişmez, yazı değişmez) ve eski ayak kuralını bugünkü takımı kendi içinde listeye ekleyip çıkararak dener.
- **Araçlar:** `measure_step_overlap` ve `demo_step_d` C'yi karşılaştırma için yalnız kendi içlerinde diskten ekler (`_set_index`), dosyaya yazmaz.
- **Raporlar:** Şef'in not klasöründe `adim_sesi_d/` (`rapor.md`: D'nin bağlanması, film `adim_d_sonra_c.mp4`; `karar_sonrasi.md`: tuşun kalkması).

## 5. Yarım kalan
Yok.

## 6. Sıradaki adım (Şef başlatır)
- Adım sesinde bekleyen iş yok. İstenirse temizlik: `step_switch.gd`, `by_foot` kuralı, `StepSounds.next()` ve `chosen` (hepsi oyunda kullanılmıyor; silme kararı Şef'in).
- Birinci Kodlama'nın notunda adım sesi satırları ve iki denetim sayısı eskidi ("ADIM SESİ KARAR BEKLİYOR", dört takım; 209 ve 260). Güncellemesi ondadır.
- `tools/demo_step_sounds.gd` artık yalnız D'yi çeker; baştaki yorumu dört takım diyor.
