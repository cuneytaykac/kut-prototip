# Demirci çırağı animasyonları: devir notu (18 Aralık 2026)

Kullanıcı videoya sadık görünüşü beğendi; son isteği beklemenin sade olmasıydı. Sade bekleme (2,80 sn) kullanıcıya gösterildi ve ONAYLANDI: "Olmuş, devam".

## Geçerli dosyalar (bu klasörde)
- Kaynak: `demirci_idle_v1.mp4`, `demirci_run_v2.mp4`; kareleri `demirci_idle_v1_frames/`, `demirci_run_v2_frames/` (silme, değiştirme).
- Ara kare: `demirci_{idle,run,gecis}_video_kare/`. Katman: `demirci_{idle,run,gecis}_katman/` (12 katman, `birlikte/`, `klip.json`).
- Kanıt (solda video, sağda oyun): `demirci_{idle,run}_video_oyun.gif` ve `.png`.
- Oyundaki paket: `assets/character/player_demirci/`. Kod: `scripts/data/character_clip.gd`, `scripts/player/player_visual.gd`, `player_animator.gd`.
- Eskiler `_v1`…`_v5` ekli. Bekleme `_v3`: kısa hâl, `_v4`: karışık bulunan uzun hâl. Koşu `_v5`: tek turlu hâl.

## Betikler (sırayla)
Bu klasörde: `python tools/demirci_video_kare.py` → `python tools/demirci_video_katman.py [idle] [run] [gecis]`
Proje kökünde: `python tools/pack_player_demirci.py`, sonra bu klasörde `python tools/demirci_video_oyun.py`
- `demirci_video_katman.py`, `demirci_run_katman_v4.py` (kol sınırları) ve `demirci_ortak.py` dosyalarını kullanır; `demirci_idle_v1_iz.json` da gerekli. Silme.
- Sınama, proje kökünde: `Godot_v4.8-stable_win64_console.exe --headless --path . --import`, sonra
  `… --headless --fixed-fps 60 --path . --script art_src/character/anim/tools/demirci_sinama_hareket.gd` (ve `demirci_sinama_gecis.gd`, `demirci_sinama_ziplama.gd`, `demirci_sinama_vurus.gd`, `demirci_sinama_dash.gd`).

## Yöntem ve yasaklar
- Video karesi → gri zemin ve Kor parıltısı silinir → 2,4 kat küçültülür → 96 renklik ortak palet, Kor'a ayrı 12 ton → 12 katman.
- Ölçüt: oyundaki hâl, videonun piksele inmiş hâli gibi görünmeli. Katmanlar birleşince kareyle birebir aynı olmalı (betik denetler).
- Yasak: eski duruştan parça yapıştırma, elle kol kurma, ölçüp kaydırma, koyultma, doku ekleme. Kılıç hep ayrı katman.
- Üretim (kullanıcı 18 Aralık akşamı güncelledi): bekleme ve koşuda kullanılan yol sürer, yani hareket için video üretilebilir; ama kredi çok dikkatli harcanır. Her üretimden önce modelin adı ve bedeli Şef üzerinden kullanıcıya söylenir, onay alınır; çağrı asla yinelenmez; generations_count 1. Durağan görseller Seedream. Pencere açma, commit yok. Çekiç ve kalkan yok.

## Bugünkü durum
- Bekleme: video 37–54, tek ileri geri; 34 kare, 72 ms, iki uçta 250 ms, toplam 2,80 sn. Göz kırpma yok (videoda 58. karede).
- Koşu: video 42–93, üç tam tur; 52 kare, 48 ms. `reference_speed` 68; 130 hızda yaklaşık 1,9 kat oynar.
- Geçiş: koşu videosu 5 ve 6; `run_start`, ters sırayla `run_stop`; 84 ms, girdiyi bekletmez.
- Zıplama, düşme, iniş: VİDEODAN (`demirci_jump_v1.mp4`, 18 Aralık). Betikler: `demirci_jump_video_kare.py` → `demirci_jump_video_katman.py` (sınırlar elle, 12 katman, kare ile birebir denetim; bacak arasında kalan zemin artığı silinir) → paket → `demirci_jump_video_oyun.py` (kanıt ve ölçü). Kareler: yükselme 22, 23, 24, 26, 28, 31; düşme 42, 43, 44, 46, 47, 48 (ikisi de son karede durur; 48'den sonrası bacak uzadığı için alınmadı); iniş 62, 66, 70, 76, 81 (oyunda 150 ms). Havada baş, beklemedeki yükseklikte durur; figür uzayınca taban yere göre sabit kalır, baş yükselir.
- Eski (`_v3_resim`, oyunda değil): Zıplama, düşme, iniş: görselden (Seedream; yükselme ve iniş `demirci_jump_resim_v2.png`, düşme `demirci_jump_resim_v3.png`; eski düşme `_v1`, kullanıcının reddettiği yükselme (eller havada, oturur gibi) `_v2_red` ekiyle duruyor), her biri tek duruş. Betikler: `demirci_resim_kare.py` → `demirci_resim_katman.py` → paket → `demirci_resim_oyun.py` (kanıt ve ölçü). Yer ve ölçek: `demirci_jump_resim.json`. Kullanıcı onayı bekliyor.
- Görünüşü tutan referans: oyundaki bekleme ve koşu kareleri yan yana (akışta sandbox düğümü AVcDRqHf4trrXFqzpkwT, yeniden kullanılabilir). Eski duruş (hedef_294) referans olunca yüz ve renk tutmadı (`_v1`).
- Yeni görseller Godot'da bir kez içe aktarılmalı; sınama projenin ayrı kopyasında yapıldı.
- Vuruşlar: VİDEODAN (`demirci_kombo_v1.mp4`, 18 Aralık). Betikler: `demirci_kombo_video_kare.py` → `demirci_kombo_video_katman.py` (sınırlar `demirci_kombo_video_sinir.py` içinde, elle) → paket → `demirci_kombo_video_oyun.py` (kanıt: `demirci_kombo_video_oyun.gif`). Sınama: `demirci_sinama_vurus.gd`. Etiket denetimi: `demirci_kombo_video_etiket_{0,1,2}.png`.
  - Kılıç videonun kendi pikseli: `sword` = kabza, `blade` = yalnız namlu (13. katman; ısı rengi yalnız buna uygulanır). Kılıç boyu kareden kareye oynar, kabul edildi.
  - Süreler `data/player_combo.tres` ile aynı; hazırlık + isabet bir klip, toparlanma (`_rec`) ayrı klip. Kare numaraları video, isabet karesi klibin sıfırdan sayılan karesi:
    `attack_1` 16, 17, 22, 24 (130 ms, isabet 2 = video 22), `_rec` 26, 28 (140 ms); `attack_2` 29, 30, 31 (130 ms, isabet 1 = video 30), `_rec` 33, 37 (140 ms); `attack_3` 37, 40, 45, 46 (190 ms, isabet 2 = video 45), `_rec` 48, 54, 56, 58 (260 ms).
    Ağır (animatöre bağlı DEĞİL; süreler deneme sahnesinin ayarından): `heavy_windup` 68, 70, 72, 78 (350 ms), `heavy` 90, 92, 95, 97 (160 ms, isabet 2 = video 95), `heavy_rec` 100, 108, 110, 113 (300 ms).
  - Beyaz izli 18, 19, 41–43, 93, 94 kullanılmadı; iz artığı olan 20 ve 44 de alınmadı. Beldeki ikinci kabza silindi; başka piksel değişmedi.
  - Animatör aşamayı `PlayerCombat`'tan okur; isabet anında klip geride kalmışsa isabet karesine atlar. Kaçıncı vuruş olduğu için dışa açık alan yok, `combat._index` okunuyor.
- Hasar: kendi hareketi yok, beklemenin ilk karesi durur.
- Atılma (`dash`): GÖRSELDEN (`demirci_dash_v1.png`, Seedream, 18 Aralık), tek kare, yerde ve havada dash boyunca durur. `demirci_dash_katman.py` (sınırlar elle, 12 katman, birebir denetim) → paket. Renkler: her katman yalnız kendi parçasının bekleme ve koşudaki renklerine eşlenir. Denetim: `demirci_dash_katman_onizleme.png`; ölçü: `demirci_dash_olc.py`; sınama: `demirci_sinama_dash.gd`. Eski hâl (koşunun 1. karesi): `demirci_dash_katman_v1_kosu/`, oyunda değil.

## Bilinen kusurlar
- Dash: baş koşuya göre ekranda 4–6 px önde, 20–23 px aşağıda (bekleme → dash 20/28); ara kare yok. Gövde yaklaşık 25° yatık (istenen 45°); kararı kullanıcı test odasında verir.
- Vuruş: 1. (17 → 22), 3. (40 → 45) ve ağır (92 → 95) vuruşta kılıç bir karede büyük açı atlar; savurma efekti gelene kadar boşluk görünür. 2. vuruş kesişten çok kılıç kaldırma gibi okunur, vuruş alanı ise alçakta. 1. ve 2. vuruştan sonra durulursa hareket doğrudan beklemeye atlar (videoda dönüş karesi yok). Göğüs parıltısı 56, 58, 90, 92, 110, 113'te gövdeden biraz taşar. 33'te kol ve kılıç bulanık. 72'de yüz kolun arkasında.
- Zıplama geçişlerinde baş (ekran pikseli, yatay/dikey): bekleme → yükselme 1/4; koşu → yükselme 15/10; yükselme → düşme 2/4 (kısa zıplamada 3/4); düşme → iniş çömelmesi 12/45 (aşağı); iniş → bekleme 8/3; düşme → koşu 10/25. Kalan kusurlar: yüz videoda izleyiciye biraz daha dönük; düşmenin sonunda bacak yaklaşık %15 uzun; kuşak ucu uzun, kın gri ve namluya benziyor; 70. karede (inişte 34 ms) kın görünmüyor; yükselmenin ilk üç karesinde kol Kor'u örtüyor.
- Koşu beklemeden biraz koyu (ten %8, kuşak %20) ve öne eğik olduğu için 10 px kadar kısa. Videolardan geliyor.
- Koşuda video 49 ve 57 hafif hayaletli. Beklemede kının ucu kırmızı kurdele gibi.
- Koşunun 59–93 karelerinde kol sınırı otomatik eşlendi; kıyafet değişince el, paça ve önlük askısı düzeltme ister.
- Ayak kayması 52 karelik koşuda ölçülmedi (eski 13 karede ortalama %6). Oyun penceresinde gözle bakılmadı.

## Sırada (Şef'in onayıyla)
- Hasar, su verme hareketleri; ağır vuruşun ana oyuna bağlanması; hangisi ve hangi bedelle, Şef söyler.

## Şef'in eki (sohbet temizlendikten sonra okunacak)
- Bu sohbetin geçmişi kullanım süresini korumak için temizlendi; bu not ve aşağıdaki dosyalar yeterlidir, eski konuşmayı arama.
- Onaylı duruş ve katmanlar: `art_src/character/player_demirci/hedef_294.png`, `katman/`. İstemler: `art_src/character/concepts/prompts.md`. Harcama: `art_src/harcama.md` (her üretim aynı gün yazılır).
- Kalıcı kurallar proje hafızasında: modüler katman, 294 px çizim → ekranda 147 px, 2D pixel art, sade bekleme, kaynağa sadık çevirme, davul ve kalkan yok.
- Raporlar Şef'e, en çok 5 satır. Yalnız başsız sınama. Resimleri yalnız doğrulama gerekince aç.
