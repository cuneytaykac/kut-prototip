# Devir notu: ana oyuna alma (24 Aralık 2026)

Bu oturum Şef'in alt oturumudur: işi Şef verir, soru ve rapor Şef'e gider. Proje: Godot 4.8, dal `kut`.

## Görev
Menüden açılan oyunu Kül Bozkırı'yla başlatmak: `scenes/trial/steppe.tscn`'de duran bozkırı ana oyunun ilk bölümü yapmak.
Kullanıcının kararı (24 Aralık): "Evet, bozkırla başlasın". Ocak, güçlenme, öteki duraklar ve boss bu işin parçası DEĞİL.

İki aşama:
1. **Plan** (kod yok): `design/ana_oyun/plan.md`, sayıları `olcum.md`. Şef kullanıcıya gösterir.
2. **Uygulama**: yalnız Şef "plan onaylandı" dedikten sonra, teslim teslim.

## Onay (24 Aralık)
Plan onaylandı; kullanıcı, aynen: "Evet, başlasın". Üç seçim: (a) ölünce 1. odadan, dolu canla; (b) dash ve kılıç ateşi Damgaları bozkırda baştan takılı, AYRI ikinci teslimde; (c) kıvılcım sayacı kalır, bitiş ekranı toplamı yazar.
Şef'in sınırları: 2. teslime Şef "geç" demeden başlanmaz. `steppe.tscn`'e yaslanan her şey, film ve ölçüm, Kodlama sert düşmanı projeye aldıktan sonra. Disk dar: tek geçici kopya, yeri teslimde Şef'e söylenir.

## Dosya alanı
- Yeni dosyalar (benim): `scenes/kul_bozkiri.tscn`, `scripts/world/steppe_game.gd`, `scripts/ui/steppe_end_screen.gd`, `scripts/ui/tempo_switch.gd`, `tools/check_steppe_game.gd/.tscn`, `tools/demo_steppe_game.gd/.tscn`.
- İzin verilen eski dosyalar (birer ikişer satır): `scripts/ui/hud.gd`, `scripts/ui/pause_menu.gd`, `scripts/ui/main_menu.gd`, `scenes/main_menu.tscn`. `tools/check_main_game.gd`'de sıra Kodlama'nın: "aldım" gelmeden yazılmaz.
- Dokunulmaz: oyuncu, düşmanlar, `scripts/trial/`, `data/trial/`, `scenes/trial/`, `scripts/world/game_world.gd`, `scenes/game.tscn`, `levels/`.
- `CLAUDE.md` tablosuna bu notun satırını Şef ekler; dokunma.

## Kurallar
- Hiçbir şey silinmez (eski hâller video serisi için malzeme). Eski bölüm (`scenes/game.tscn`, `levels/chapter1.ldtk`) çalışır kalır, menüden ulaşılmaz.
- Commit ve push yok. Kredi harcayan üretim yok. Dış servise hiçbir şey gönderilmez.
- Tasarım belgeleri (`design/tasarim.md`, `design/yol-haritasi.md`, `design/story/`, `design/oynanis/`) değişmez; çelişki plana yazılır.
- Kararı verilmiş şeyin eski hâli oyuncunun önüne çıkmaz; ekranda yalnız karar bekleyen deneme tuşu durur (bugün Tempo F8 / T).
- Sert düşman kalıcı (Kodlama aldı, 24 Aralık): tuşu yok, bozkırda hep açık; ona dokunma.
- Sınama yalnız başsız ve geçici kopyada: `APPDATA` ayrı klasöre gösterilir, gerçek kayda yazılmaz, md5 önce ve sonra karşılaştırılır (`design/kod/DEVIR.md` 2. ve 3. bölüm). Film yalnız `tools/film_gizli.ps1` ile.
- Her teslimde: temiz denetim sonucu (kaç geçti, kaç kaldı), oyun hızında kısa film, zayıf yan ilk cümlede.

## Bitenler
- **Aşama 1 planı (24 Aralık):** `plan.md` on madde cevaplı, `olcum.md` sayılar. Projede başka dosya değişmedi.
- Öneri özeti: yeni sahne `scenes/kul_bozkiri.tscn`, `steppe.tscn`'i miras alır, üstüne ince kabuk (duraklatma, ölünce 1. oda, bitiş ekranı, yalnız Tempo tuşu). `game.tscn` ve `steppe.tscn` değişmez. İki teslim: (1) menüden bozkır, (2) ateş Damgaları bozkırda.
- Ölçüm: başlangıçta altı denetim temiz (167, 175, 151, 95, 100, 194). Üç oda hatasız 52 sn; tek canla bitirme sıradan %85, acemi %15 (sert düşman kapalı, Damga yok).

## 1. teslim: PROJEDE, Şef'e teslim edildi (24 Aralık 18:15)
Menüdeki "Oyna" artık Kül Bozkırı'nı açar. Şef kendi temiz kopyasında deneyecek; "geç" demeden 2. teslime başlanmaz.

**Yeni dosyalar:** `scenes/kul_bozkiri.tscn`, `scripts/world/steppe_game.gd`, `scripts/ui/steppe_end_screen.gd`, `scripts/ui/tempo_switch.gd`, `tools/check_steppe_game.gd/.tscn`, `tools/demo_steppe_game.gd/.tscn` (`.uid` dosyalarıyla).

**Değişen eski dosyalar:**
- `scenes/main_menu.tscn`: üç satır (`game_scene = "res://scenes/kul_bozkiri.tscn"`, `subtitle = "Kül Bozkırı"`, `shows_progress = false`). **Geri alma: bu üç satırı sil**, menü eski bölümü açar.
- `tools/check_main_game.gd`: tek satır, `_start_from_menu` içinde menünün `game_scene`'ini `res://scenes/game.tscn`'e çevirir (bu denetim eski bölümün).
- `scripts/ui/hud.gd` (`shows_essence`), `scripts/ui/pause_menu.gd` (`abandon_note`), `scripts/ui/main_menu.gd` (`subtitle`, `shows_progress`): varsayılanları eski hâl.

**Kabuk nasıl çalışıyor:** yeni sahne `steppe.tscn`'i miras alır. `SteppeGame` düğümü dışarıdan dört şey yapar: `player.died`'ı `trial.retry`'dan söküp kendi `start_run`'ına bağlar (1. oda, dolu can, 0 kıvılcım, yeni tohum); `trial.set_process_unhandled_key_input(false)` ile R'yi kapatır; `HUDLayer/TrialSwitch`'i siler (F7/Y ve yazısı gider), yerine yalnız Tempo'yu yazan `TempoSwitch` durur; son odadan 0'a dönüşü `room_changed`'den yakalayıp bitiş ekranını açar. Kodlama'nın hiçbir dosyasına dokunulmadı.

**Yaslandığı adlar** (değişirse kabuk bozulur; Kodlama'ya yazıldı): `steppe.tscn`'de `HUDLayer/HUD` (index 0), `HUDLayer/TrialSwitch`, `ScreenFade` (index 3); `SteppeTrial`'da `retry`, `load_room`, `next_tempo`, `tempo_title`, `choice_changed`, `room_changed`, `player`, `loader`, `fade`, `max_hp`, `current_index`.

**Denetim** (kopya `%TEMP%/kut_anaoyun/proje`, kod klasörleri projeyle birebir aynı; Kodlama'nın sert düşman teslimi içinde): 25 denetim, hepsi 0 kaldı. `check_steppe_game` 53, `check_main_game` 167, `check_tough` 32, `check_kormos` 130, bozkır 175 ve 151, his 194; tam liste `olcum.md` sonunda. Gerçek kaydın md5'i önce ve sonra aynı. **`--fixed-fps 60` şart:** bayraksız koşunca `check_steppe_game` beş satırda kalır.

**Film:** ortak not klasöründe `ana_oyun/teslim1_menuden_bozkir.mp4` (70 sn, oyun hızı, `-Ek "21"`), temas sayfası `ana_oyun/teslim1_kareler.png`. Kodlama'dan önceki deneme filmi de orada (`teslim1_deneme_kodlama_oncesi.mp4`).

**Ölçüm (sert düşman açık):** üç oda sıradan 51,4 sn ve 3,45 can; acemi 57,6 sn ve 7,28 can. Tek canla bitirme sıradan %74, acemi %11.

**Bulunan ve düzeltilen:** bitiş ekranı açıldığı karede Esc'e basılınca bozkırın oda geçişi yarıda kalıp hata veriyordu; çıkışa zıplayarak giren oyuncu da ekranı görmeden "baştan"a basmış oluyordu. Bitiş ekranı ilk 0,5 saniye tuş almıyor.

## 2. teslim: PROJEDE, Şef KABUL etti (24 Aralık 19:15)
Şef 1. teslimi kabul etti (kendi kopyasında 26 denetim, 0 kaldı) ve "2. teslime geç" dedi. Dash ve kombo ateş Damgaları menüden açılan bozkırda baştan takılı.

**Değişen dosyalar (hepsi benim):** `scenes/kul_bozkiri.tscn` (Damga yuvası düğümü, `Game`'de `damga_slots` ve `start_damgas`), `scripts/world/steppe_game.gd` (takma, oda değişince söndürme: `put_out`), `tools/check_steppe_game.gd` (on satır). Yeni: `tools/demo_steppe_fire.gd/.tscn`, `tools/measure_steppe_fire.gd/.tscn`. Kodlama'nın hiçbir dosyasına dokunulmadı; `steppe.tscn` denemesi Damgasız kalır.

**Geri alma, tek satır:** `scenes/kul_bozkiri.tscn`'de `start_damgas = ...` satırını sil. Oyun Damgasız çalışır; `check_steppe_game`'in ateş satırları (6) kalır, onlar da çıkarılır.

**Söndürme şart:** `Events.room_entered` yayılmaz (toz rengi bozulur); onun yerine kabuk `room_changed`'de her `DamgaEffect`'in ve `FireStage`'in `clear`'ını çağırır. Çağrılmazsa yanık iz odayla silinir, alev izi kalır ve her karede betik hatası verir (denendi).

**Denetim, ölçüm, film:** `olcum.md` sonundaki "Teslim 2" bölümü. 25 denetim 0 kaldı (`check_steppe_game` 63). Damgalı bitirme: sıradan %88, acemi %27. Filmler not klasöründe: `ana_oyun/teslim2_ates_1_oda.mp4` (21 sn), `teslim2_ates_uc_oda.mp4` (51 sn), kareler ve yakın kesitler `teslim2_*.png`.

## Yarım kalanlar
- 2. teslimin Şef'e söylenen zayıf yanları (hiçbiri yapılmadı; ateşin kendisi `scripts/damga/`'da, benim alanım değil): duman açık gökte noktalı leke; 3. vuruş patlaması içindeki düşmanı 0,3 sn gizliyor; ateş otu ve kırılanları etkilemiyor; Okçu ve domuzun alev noktaları ölçülmemiş; dash izi bozkırın ölçeğinde Körmös'ün canının %71'i, Okçu'yu 1 sn'de öldürüyor; oynatıcı Okçu'yu hiç tutuşturmadı.
- Öneri olarak yazılan tek fikir: ateşin geçtiği yerde ot yansın (biçilsin). Onaysız yapılmaz.
- 1. teslimden kalan, Şef'in listesine aldığı zayıf yanlar: girişte bölge adı yok, bitiş ekranı sessiz, ayarlarda "Yatıştır" satırı, Tempo tuşu odayı dolu canla yeniden kuruyor. Oda geçişinde 1 can önerisi de orada.
- **Ham filmler SİLİNMEZ** (Şef, 24 Aralık 19:05): `%TEMP%/kut_anaoyun/film/ates_deneme.avi` (471 MB), `teslim2.avi` (193 MB). Temizlik bütün işler bitince kullanıcıyla birlikte yapılacak. Benim kendiliğimden sildiğim tek şey 39 MB'lık `okcu.avi` denemesiydi (Şef'e söylendi). Kopya toplam 743 MB.
- **Şef 2. teslimi KABUL etti** (24 Aralık 19:15): kendi temiz kopyasında, projenin 19:11'deki hâliyle (ara kare + İş 3b + Teslim 2 birlikte) 26 denetim, 0 kaldı (`check_steppe_game` 63, `check_main_game` 167, `check_damga` 95, `check_tough` 32), hata satırı yok, `demo_short` darbe 0. Oyunu menüden kullanıcıya yeniden açtı. Yeni iş yok; ham filmler ve geçici kopya yerinde kalır.

## Kodlama ile anlaşma (24 Aralık)
- Kodlama sert düşmanı projeye aldı ve "aldım" dedi; ben de aldım ve ona yazdım (18:05).
- Cevapları: `Tweaks` düğümü duruyor; `TrialSwitch`'te F7 / Y ve F8 / T duruyor, 8 ve yazısı yok; `Kormos.tough` salt okunur, hep dolu.
- Kodlama'nın sıradaki işleri: `assets/character/player_demirci` (143 resim/tres), `scripts/player/player_animator.gd`, `run_brake.gd`. Bunlara yazmıyorum.
- Kural sürüyor: yaslanılan adlar değişecekse önce haber. 2. teslimle eklenenler: `scenes/damga/damga_slots.tscn`, `data/damga/fire_dash.tres`, `fire_combo.tres`, `DamgaSlots.equip / equipped / damga_in`, `DamgaEffect.clear`, `FireStage.clear`; `tools/measure_steppe_fire.gd`, `measure_steppe.gd`'nin `_start` ve `world`'üne yaslanır.
- Kodlama İş 3b'yi projeye aldı (24 Aralık 18:46): `kormos.tscn`'de yeni parry tepkisi, `steppe_fight_1-3.tres` artık `kormos.tscn`'i kullanır, `steppe_kormos.tscn` durur ama kullanılmaz; `check_main_game.gd`'de `_check_parry`'de tek satır (benim `_start_from_menu` satırım yerinde). Kopya yerinde eşitlendi, üstünde koşuldu (19:00): `check_steppe_game` 63, `check_main_game` 167, `check_damga` 95, `check_steppe_fight` 151, hepsi 0 kaldı; `demo_steppe_fire` (21 ve 8 tohumu) ve `demo_steppe_game` (21) hatasız; `demo_short` yeniden darbe 0.
- Kodlama adım sesi işini (3c) projeye aldı (24 Aralık 19:27): `player.tscn`'de yeni `StepSounds` düğümü, `TrialSwitch`'te U tuşu ve "Adım sesi" yazısı, `ground_dust.gd`'de `is_on_wood` (`_earth` duruyor). Benim dosyalarıma dokunulmadı. Kopya yerinde eşitlendi, üstünde koşuldu (19:40): `check_steppe_game` 63, `check_main_game` 167, `check_damga` 95, hepsi 0 kaldı; `demo_steppe_fire` ve `demo_steppe_game` (21 tohumu) hatasız. **Bilinmesi gereken:** menüden açılan bozkırda `TrialSwitch` kabukça kaldırıldığı için U tuşu ve yazısı YOK; orada hep ilk adım sesi takımı çalar. Kullanıcı takımı menüden açılan oyunda seçecekse kabuğa Tempo yazısı gibi bir satır eklenir (`StepSwitch` hazır, `player` ister); Şef'e söylendi, istenmeden yapılmadı.
- Kodlama çırağın sıçrayış hareketini (`leap_tree`, `leap_bow`) projeye aldı (24 Aralık 19:44): yalnız resim, klip, `data/damga/sword_pose.tres` ve `tools/check_leap.gd`; oyun kodu ve benim dosyalarım değişmedi. Kopya yerinde eşitlendi, üstünde koşuldu (19:55): `check_steppe_game` 63, `check_main_game` 167, `check_damga` 95, `check_leap` 165, hepsi 0 kaldı; `demo_steppe_fire` ve `demo_steppe_game` (21 tohumu) hatasız.
- Kodlama Körmös'lere omuz mesafesini projeye aldı (24 Aralık, 20:00 dolayı): iç içe giren iki Körmös'ten biri yana kayar, menüden açılan oyunda da geçerli. Değişen: `kormos.gd`, `kormos.tscn`, `check_kormos.gd`, `measure_steppe.gd` (benim `measure_steppe_fire.gd` ona yaslanır). Kopya yerinde eşitlendi, üstünde koşuldu (20:10): `check_steppe_game` 63, `check_main_game` 167, `check_damga` 95, `check_kormos` 147, hepsi 0 kaldı; `demo_steppe_fire`, `demo_steppe_game` hatasız; `measure_steppe_fire` 1. ve 3. odada çalışıyor (yanık sayılıyor). `olcum.md`'deki Damgalı ve Damgasız sayılar omuz mesafesinden ÖNCE ölçüldü; yeniden ölçülmedi.
- Kodlama savunan Körmös denemesini (0 tuşu, yalnız bozkır denemesi) projeye aldı (24 Aralık, 20:30 dolayı). Menü oyununda YOK: kural veride kapalı (`data/enemies/kormos_guard.tres`, `is_on = false`), tuşun yazısı (`GuardSwitch`) kabuğun sildiği `TrialSwitch`'in çocuğu. Yeni ortak adlar: `RoomFight.made`, `FightWave.guards`, `FeelRules.guard`, `Kormos.guard`, `TrialTweaks.guards`. Kopya eşitlendi, üstünde koşuldu (20:40): `check_steppe_game` 63, `check_main_game` 167, `check_damga` 95, `check_kormos` 149, 0 kaldı; film sahneleri ve `measure_steppe_fire` hatasız. **Benim eklediğim tek şey:** `tools/check_steppe_game.gd`'ye bir satır ("savunan Kormos denemesi kapali, 0 tusu acmaz"; artık 64 madde). Kural veride açılınca satır kalıyor (denendi, veri geri konuldu). Biri `kormos_guard.tres`'te `is_on`'u açarsa savunan Körmös menü oyununun 3. odasına da gelir; bu satır onu yakalar.
- **Savunan Körmös KALICI oldu** (Şef, 24 Aralık gece; yukarıdaki "deneme" satırının yerini alır): `kormos_guard.tres` `is_on = true`, 0 tuşu ve yazısı kalktı, menüden açılan oyunun 3. odasına da gelir. `check_steppe_game`'deki satırımı Kodlama yeniden yazdı ("menu oyununda 3. odada savunan gelir, 0 tusu bir sey yapmaz"). `RoomFight.made` artık (wave, group, striker) verir; kabuğum ve araçlarım bu sinyale bağlı DEĞİL (bakıldı). Kopya eşitlendi, üstünde koşuldu: `check_steppe_game` 64, `check_main_game` 167, `check_damga` 95, `check_kormos` 149, 0 kaldı; film sahneleri ve `measure_steppe_fire` hatasız. Şef'e "temiz" dendi.
- **`olcum.md`'deki zorluk sayıları ESKİ** (Damgalı ve Damgasız süre, kayıp can, tek canla bitirme %88 / %27): omuz mesafesinden ve savunan Körmös'ten önce ölçüldü. Şef: yeniden ölçme. Biri bu sayılara bakacaksa önce yeniden ölçülür (`measure_steppe`, `measure_steppe_fire`).
- Adım sesi kararı çıkmış (`adim_d`, 24 Aralık; Şef'in hafıza dizininden okundu): menü oyununda U tuşu sorusu kapandı, eklenmedi.
- Şef'in disk kuralı (18:05): yeni proje kopyası yok; `%TEMP%/kut_anaoyun` yerinde güncellenir (robocopy /MIR, `.godot` hariç); kendiliğinden bir şey silinmez; ham avi bırakılmaz.

## Sıradaki adım
1. İki teslim de kabul edildi; kullanıcının oynayınca söyleyecekleri Şef'ten gelir. Düzeltme istenirse önce kopyada (`%TEMP%/kut_anaoyun/proje`; yerinde eşitle: robocopy /MIR, `.godot` hariç; yeni kopya yok), sonra projede.
2. Kodlama `steppe.tscn`, `kormos.tscn` (İş 3b) ya da `scripts/damga/` değiştirirse `check_steppe_game`'i yeniden koş (`--fixed-fps 60`).
3. Bu işin planındaki iki teslim de bitti. Yeni iş Şef'ten gelir; kendiliğinden başlama.
