# Depo (commit) oturumu devir notu

Son güncelleme: 24 Aralık 2026. Bu oturum temizlendiğinde hiçbir şey hatırlamaz; yarın yalnız bu notu okuyarak devam et.

## 1. Görev
Yalnız Şef'in (`local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0`) verdiği commit işleri. Kendi başına yeni iş açma. Kullanıcıya soru ve bitti raporu Şef'e gider (kısa, sade Türkçe; çoğu iş için en çok 2–3 satır: commit kimliği, dosya sayısı, kalan var mı).

## 2. Kurallar
- Dal `kut`. Push YOK (kullanıcı kendisi yapar).
- Kullanıcı istemeden commit YOK; Şef onayı iletmeden başlama. Yalnız ilgili oturumun dosyalarını al.
- amend / rebase / reset / stash / dal değiştirme yok; hook atlama yok.
- Dosya içeriğine dokunma; yalnız `git add` ve `git commit`.
- `.gitignore` zaten `.godot/` ve `art_src/character/anim/*_frames/` dışlıyor; ham kareleri zorla ekleme.
- 50 MB üstü tek dosya alma, raporla (GitHub sınırı 100 MB).
- Mesaj Türkçe, kısa başlık + 2–3 madde; sonuna şu satır: `Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>` (Şef'in verdiği satır; sistem hatırlatması başka derse Şef'inkini yaz).
- Yalnız işin kapsamındaki dosyaları al; kapsam dışı ya da konuyla ilgisiz dosyayı alma, Şef'e yaz. Gizli bilgi (`settings.local.json`, anahtar, token, `.env`) asla.
- Kişisel bilgi ve başkasına ait görseller dış servislere gitmemeli; depo GitHub'a gidiyor.

## 3. Commit yöntemi (adım adım)
1. `git rev-parse --short HEAD` ile ucun beklenen commit olduğunu doğrula.
2. `git status --short -uall`; ilk iki klasör düzeyinde say (`awk` + `uniq -c`). Kapsamla karşılaştır.
3. En büyük dosyalar: `git ls-files -o -m --exclude-standard -z | xargs -0 stat -c '%s %n' | sort -rn | head`. 50 MB üstü varsa alma.
4. Yarım dosya: son ~30 sn içinde değişen dosya varsa (başka oturum yazıyor) dışarıda bırak.
5. Tek commit istenmişse `git add -A`, iki commit istenmişse önce dar yol listesiyle birinci, sonra `git add -A` ile ikinci.
6. Mesajı `git commit -F -` ile heredoc'tan ver.
7. `git rev-parse --short HEAD`, `git show --stat --format= HEAD | tail -1`, `git status --short | wc -l` ile doğrula; raporla.
LF/CRLF uyarıları (`LF will be replaced by CRLF`) zararsız, raporlama.

## 4. Depo durumu (23 Aralık 2026)
- Uç `b822924`, dal `kut`; push edilmemiş. Kullanıcı push'u kendisi yapar.
- Commit sırası (eskiden yeniye): `769e8c3` (eski uç) → `3e77963` Körmös, `5e9e812` tasarım belgeleri → `0acff61` parry ana oyunda, `a773518` parry belgeleri → `e857604` Körmös nefesi v2 ve çizim sırası, `e88e067` Kül Domuzu, `ad2c7fb` kombo zinciri/ağır vuruş/ateş Damgası/Totem denemesi (iç içe olduğu için tek), `0c1c3b0` belgeler/skill'ler/araçlar, `73d8caf` Kül Bozkırı ve ocak çizimleri → `1f08422` test odası ve ana oyun bağları (+kılıç sesi düzeni, deneme), `b822924` kod devir notu.
- Dışarıda (diskte, commit'lenmedi): `art_src/audio/` (118, ses dosyaları; düzen klasör yoksa sessiz), okçu Körmös (179: `okcu_kormos/`, `tools/okcu_*`, `okcu_kormos_tasarim.md`; UI/UX yazıyor), `design/ui/preview/kul_bozkiri/` mp4'ler, `eski/` ve ilk GIF'ler (52), domuz ham dosyaları (200: `*_frames`, `video_kare`, `*_ham.png`, yerel/tav GIF, karşılaştırmalar), `design/depo/commit-plani.md` (22 Aralık, bayat). `.gitignore`a bunlar için satır eklenmedi.
- Yöntem notu: iç içe değişen dosyalarda konu bölmek yerine birleştir; her commit'te `git ls-tree` ile `res://` ve sınıf bağlarını doğrula; yol listesi `GIT_LITERAL_PATHSPECS=1` ve `--pathspec-from-file` ile verilir (özel karakterli yollar var).
- Önceki tur: `769e8c3` öncesi ilk büyük commit `67d90c7` (8101 dosya). Paket yaklaşık 270+ MiB; yeni en büyük commit `73d8caf` 55 MB (bozkır GIF'leri, tek dosya en çok 8,9 MB).
- 23 Aralık: yerel `main` düz ileri sarmayla `kut` ile aynı noktaya (`b822924`) getirildi (`git fetch . kut:main`; kullanıcı onayladı). Push edilmedi; push'u kullanıcı yapar (`origin/main` hâlâ `37e5461`).
### 24 Aralık: üç commit atıldı (push yok)
- Uç `kut`: `f3dadf2` oyun (kod, veri, sahne, assets; 1267 dosya), `88b4c47` art_src (çizim kaynakları, sesler; 1455), `9aecdf1` belgeler, CLAUDE.md, skill, Yırtık gök (820), ardından bu DEVIR'i alan küçük commit. Önceki uç `b822924`.
- DİKKAT: `git status` (varsayılan) klasörleri toplu gösterir; gerçek sayı için `git status --short -uall`. Bu turda 777 sanılan iş aslında 4309 dosya / 528 MB'dı; Şef kapsamı (a) olarak onayladı.
- Dışarıda bırakılanlar (diskte duruyor, silinmedi): 9 mp4 (121 MB: `design/ui/preview/kul_bozkiri/hareketli/*`, `oyun_katman/ornek_oda_film.mp4`, okçu `anim/*.mp4`, `demirci_tutunma3_v1.mp4`), ham kareler (`domuz_hareket_v1_frames/`, `domuz/video_kare/`, `*_ham.png`, kormos `bosta_kare_*`, `bosta_goz_isik_*`, okçu `anim/*_kare/`, `demirci_tutunma3_kare/`), `eski/` klasörleri, `commit-plani.md` (`firtina/` 4 dosya yanlışlıkla girdi, kalsın), `parry_tepki/ara` (2 ara kare, emin olunmadı; `parry_tepki/kare` 26 dosya yanlışlıkla girdi, küçük, kalsın). Bunlar `.gitignore`'a satır olarak eklendi (`*.mp4`, `*.avi`, `**/eski/`, `*_ham.png`, `*_kare/` kalıpları).
- Sonraki onaylı commit'te Şef'e sorulacaklar: dışarıdaki `parry_tepki/ara` girsin mi.
- Kılıç sesi düzeni taşındı: `sword_sounds.gd`, `varied_sound.gd` → `scripts/player/`, `sword_sound_rules.gd` → `scripts/data/`; `sword_sounds.tres/.tscn` silindi.
- Kişisel yol (`C:/Users/User/...`) `gorunus_2/**/araclar/*.py` betiklerinde ve bazı DEVIR notlarında var (ayar değil). E-posta/anahtar/token bulunmadı.

### 24 Aralık ikinci tur (16:00 dolayı): push yok
- `ea8ff94` oyun (kod, veri, sahne, assets, araçlar, `art_src/audio`; 379), `015dd6d` koşu çizim kaynakları, planlar, kredi (3325), `0f6d5ae` devir notları (karakter, kod), ardından bu notun commit'i. Önceki uç `0039c99`.
- Dışarıda (diskte): `demirci_boya2/` (2655) ve `demirci_boya2_paket/` (122; UI/UX o sırada yazıyordu, boya yarım), `tools/demirci_boya_{klip,paketle,sahip}.py`, `demirci_kosu3_kare_ham/` ve `demirci_kosu4_kare_ham/` (ham kareler), `parry_tepki/ara/`, `*.mp4` (.gitignore). Toplam 2860 dosya, 38 MB.
- Sonraki commit'te: boya2 bitince girsin mi Şef'e sor.

### 24 Aralık akşam, üçüncü tur: push yok
- Önceki uç `17c6d0e`. `382ca7e` Körmös boyun (18), `855990b` savunma duruşu kaynakları (19), `74935f4` adım sesi kaynakları (60), `8bafb00` yeni boya ve sıçrayış kaynakları (4764), `068d148b` oyun (479), `b5577c33` belgeler; ardından bu notun commit'i.
- Temiz kopya (`git archive`, `b5577c33`): 26 denetim (25 `check_*.tscn` + `tools/trial/check_heat_trial.gd`) çıkış 0, 2.892 geçti, 0 kaldı; gerçek kayıt md5 aynı.
- Dışarıda: `demirci_kosu3_kare_ham/`, `demirci_kosu4_kare_ham/`, `parry_tepki/ara/` (ham ve ara kareler), `.gitignore`'un dışladıkları (mp4, avi, eski/).
- `git status` satırı klasörleri toplu sayar: Şef'in 447 dediği iş gerçekte 5435 dosya / 96 MB'dı.

### 25 Aralık gece, dördüncü tur: push yok
- Önceki uç `5424f983`. `ca43880` omuz parçası kaynakları (50), `3607a20` parry ara kareleri (2), `6149fb5` savunan Körmös kalıcı + omuz parçası KAPALI (`piece_on = false`; 63), `d6d6833` belgeler (9), ardından bu notun commit'i.
- Temiz kopya (`d6d6833`): 26 denetim çıkış 0, 2.929 geçti, 0 kaldı (`check_guard` 119); gerçek kayıt md5 aynı.
- Dışarıda yalnız `demirci_kosu3_kare_ham/`, `demirci_kosu4_kare_ham/` (gelenek) ve `.gitignore`'un dışladıkları.

### 28 Aralık, beşinci tur (altı commit): push yok
- Önceki uç `65d91eae`. `140b1be9` okçu kaynakları (317), `9d941795` baltalı kaynakları (750), `464a3a15` okçu resimleri (23), `9ff1adf7` baltalı resim ve sesleri (100), `06f01a5b` kod, veri, sahne, denetimler (281), ardından belgeler commit'i (bu not dahil).
- Temiz kopya (`06f01a5b`): 32 denetim (31 `check_*.tscn` + `check_heat_trial`), 3.641 geçti, 9 kaldı; hepsi `design/kod/DEVIR.md`'de yazılı bilinenler (`archer_aim` 5, `awareness` 3, `steppe_fight` 1). Gerçek kayıt md5 aynı. Betik kalıbı: `git archive` + her denetime ayrı `APPDATA`.
- `check_totem` kaydında `SHADER ERROR` (`hot_iron.gdshaderinc`, başsız koşu); denetim 61/0. Dosyalar 22 Aralık'tan beri aynı. İş açılmadı (Şef).
- Dışarıda: `data/enemies/kormos_yeni_guard.tres` (`stance_time` 0,6 denemesi, karar yok; commit'te 1,2), `tools/measure_gecis_tepki.*`, `tools/demo_gecis_durus.*`, `design/dusman_gorunus/elit_sahne/`, `design/kul_kusu/`, `design/taslak/`, Aldaçı / Baş Körmös / Kül Kuşu kaynak ve araçları, `anim/akici/`, hareket raporu, ham kareler, `okcu_yeni/kare_eski/`, kullanıcının verdiği görseller, `__pycache__`.
- Elit ve Aldaçı'nın yalnız bağ yüzünden gereken kodu `06f01a5b`'de; çalışmaları bitmedi.
- `pack_kormos_yeni.py` ham karelerden okur; kareler ve videolar depoda yok, yalnız bu diskte.

### Sıradaki adım (yeni commit onayı gelince)
1. `git rev-parse --short HEAD`; `git status --short -uall` sayımı.
2. Şef'ten kapsam; 50 MB üstü ve son 30 sn'de değişen dosyayı dışarıda bırak; gizli bilgi taraması.
3. Konuya göre commit (Fable 5.2 trailer'ı); kod iç içeyse tek commit. Temiz kopyada denetimler (`design/kod/DEVIR.md` §3, her koşuya ayrı `APPDATA`); DEVIR dahil, Şef'e kısa rapor.

## 5. Bilinen pürüzler / Şef'e bildirilen açık konular
- Yazar e-postası kişisel bir Gmail adresi; push'la GitHub'da görünür. Kullanıcı isterse `noreply` adresine çevrilmeli (yalnız yeni commit'ler için `git config user.email`; eskiler push edilmediyse yeniden yazmak gerekir, bunu yalnız kullanıcı onayıyla).
- `.gitattributes` yok; `core.autocrlf=true`; 84 dosya LF kayıtlı, çalışma ağacında CRLF. Öneri: `* text=auto` ve `*.png binary`. Zorunlu değil.
- Depoyu şişirenler (silinmedi): `art_src/character/anim/` altında eski `*_v1…_v5` gif/mp4 yedekleri (ör. `demirci_run_karsilastirma*` ~35 MB), ~55 gif/mp4, eski `idle_katman_v1…v4`, `run_katman_v3…v5` klasörleri.
- Kaynağı belirsiz görseller: `art_src/character/anim/tools/kalkan_doku.png`, `art_src/character/player_demirci/kaynak_renkli.png` (kayıtlarla eşleşmedi; diğer her şey `prompts.md` / `harcama.md` ile eşleşiyor). `art_src/enemies/mist_wolf/` yeni, `prompts.md` ile geliyor.
- Gizli anahtar, token, `.env`, kişisel yol bulunmadı (ilk denetim). Yeni commit'lerde aynı tarama yapılmadı; şüphe varsa `git grep` ile bak.
- `.claude/skills/kut-karakter-hareketi/` commit'te (yerel ayar yok).
