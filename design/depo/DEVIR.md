# Depo (commit) oturumu devir notu

Son güncelleme: 20 Aralık 2026. Bu oturum temizlendiğinde hiçbir şey hatırlamaz; yarın yalnız bu notu okuyarak devam et.

## 1. Görev
Yalnız Şef'in (`local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0`) verdiği commit işleri. Kendi başına yeni iş açma. Kullanıcıya soru ve bitti raporu Şef'e gider (kısa, sade Türkçe; çoğu iş için en çok 2–3 satır: commit kimliği, dosya sayısı, kalan var mı).

## 2. Kurallar
- Dal `kut`. Push YOK (kullanıcı kendisi yapar).
- amend / rebase / reset / stash / dal değiştirme yok; hook atlama yok.
- Dosya içeriğine dokunma; yalnız `git add` ve `git commit`.
- `.gitignore` zaten `.godot/` ve `art_src/character/anim/*_frames/` dışlıyor; ham kareleri zorla ekleme.
- 50 MB üstü tek dosya alma, raporla (GitHub sınırı 100 MB).
- Mesaj Türkçe, kısa başlık + 2–3 madde; sonuna şu satır: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>` (Şef'in verdiği satır; sistem hatırlatması başka derse Şef'inkini yaz).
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

## 4. Depo durumu (20 Aralık 2026)
- Başlangıç ucu `769e8c3` (dal `kut`, `origin/kut`'a göre 1 önde). 19–20 Aralık işi iki commit olarak eklendi: (1) Körmös, oyun ve çizim (.gitignore, art_src, assets, data, scenes, scripts, tools); (2) tasarım belgeleri (design/ ve devir notları). Kimlikler için `git log`. Push'u kullanıcı yapar.
- 20 Aralık ikinci tur: uç `5e9e812` üstüne iki commit daha: (3) oyun, parry ana oyunda (project.godot, data, levels, scenes, scripts, tools, assets/trial); (4) belgeler (design, art_src, .claude/skills/kut-karakter-hareketi, parry GIF'leri). `design/ui/preview/gorsel/*.mp4` (20 MB, yeniden çekilebilir) .gitignore ile dışarıda, diskte duruyor. Push'u kullanıcı yapar.
- .gitignore genişledi: `art_src/enemies/**/anim/*_frames/`, `**/kullanici_ornekleri/`, `**/ornek/`, `olu_savasci_onizleme.png`, `olu_savasci_yerel.png` dışarıda (diskte duruyor, depoya girmez). `kormos/yerel_ornek_*.png` bizim 0 kredilik taslaklarımız, depoda.
- Eski commit listesi: ilk büyük commit `67d90c7` (8101 dosya), sonra `769e8c3`'e kadar 12 commit.
- Paket yaklaşık 269 MiB (ilk commit sonrası); yeni en büyük tek dosya ~8 MB.

## 5. Bilinen pürüzler / Şef'e bildirilen açık konular
- Yazar e-postası kişisel bir Gmail adresi; push'la GitHub'da görünür. Kullanıcı isterse `noreply` adresine çevrilmeli (yalnız yeni commit'ler için `git config user.email`; eskiler push edilmediyse yeniden yazmak gerekir, bunu yalnız kullanıcı onayıyla).
- `.gitattributes` yok; `core.autocrlf=true`; 84 dosya LF kayıtlı, çalışma ağacında CRLF. Öneri: `* text=auto` ve `*.png binary`. Zorunlu değil.
- Depoyu şişirenler (silinmedi): `art_src/character/anim/` altında eski `*_v1…_v5` gif/mp4 yedekleri (ör. `demirci_run_karsilastirma*` ~35 MB), ~55 gif/mp4, eski `idle_katman_v1…v4`, `run_katman_v3…v5` klasörleri.
- Kaynağı belirsiz görseller: `art_src/character/anim/tools/kalkan_doku.png`, `art_src/character/player_demirci/kaynak_renkli.png` (kayıtlarla eşleşmedi; diğer her şey `prompts.md` / `harcama.md` ile eşleşiyor). `art_src/enemies/mist_wolf/` yeni, `prompts.md` ile geliyor.
- Gizli anahtar, token, `.env`, kişisel yol bulunmadı (ilk denetim). Yeni commit'lerde aynı tarama yapılmadı; şüphe varsa `git grep` ile bak.
- `.claude/skills/kut-karakter-hareketi/` commit'te (yerel ayar yok).
