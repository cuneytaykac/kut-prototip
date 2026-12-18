# Kaynaklar: fiyatlar, istem parçaları, betikler

18 Aralık 2026'daki hâl. Fiyat ve düğümler değişebilir; üretimden önce doğrula.

## Fiyatlar (ödenen)

| Model | Ayar | Kredi |
|---|---|---|
| Seedream 5 Lite | 2K ya da 3K, 1 görsel | 106 (indirimli hak sürdükçe, son okumada 33; sonra liste fiyatı 212) |
| Seedance 2.0 Mini | 480p, 1:1, 4 sn | 1.629 |
| Seedance 2.0 Mini | 480p, 9:16, 4 sn | 1.706 |
| Seedance 2.0 Mini | 480p, 1:1, 5 sn | 2.036 |
| Seedance 2.0 Mini | 720p, 1:1, 4 sn | 3.665 |
| Kırpma ve tuval (`eleven_image_transform`) | – | 0 |

`estimate_only` Seedream'de liste fiyatını (212) söyler; Seedance 480p'de tahmin ile gerçek aynı çıktı.
Video ayarları: `generate_audio` false, adet 1, `start_frame` = başlangıç karesi. Çıktı saniyede 24 kare; 4 sn = 97 kare.

## Hazır düğümler (akış `ZwoizbQzxbh4fjS8MdzR`)

- `AVcDRqHf4trrXFqzpkwT`: oyundaki görünüş, bekleme ve koşu karesi yan yana, kılıç kında.
- `8tgIVJ39iiHjdlCR9x1x`: kılıç elde, 1:1, zemin `#038435`. Kombo, hava ve darbe videoları bununla başladı.
- `uqI3LH7zDtOPAWxciXAN`: zıplama için 9:16, kılıç kında, gri zemin; üstte %38 pay.

## İstem parçaları

Tam istemler `art_src/character/concepts/prompts.md` içinde. En son ve en temiz örnek: `demirci_darbe_olum_v1`.

- Kamera: "Camera exactly side-on and completely static: no zoom, no rotation, no panning, no shake. The character keeps the same scale the whole time."
- Kılıç: "exactly one sword… keeps exactly the same length, width and shape as in the start frame in every frame… no smear, no motion blur, no white arc, no second blade."
- Kın: "stays at the waist behind the hip and stays EMPTY the whole time; no second hilt, no pommel, no grey metal at the waist."
- Zemin: "one flat, uniform, matte green, the same green as in the start frame, unchanged in every frame."
- Siluet: "Every key pose is strong and instantly readable as a black silhouette."

Kılıç kındayken ilk kın cümlesi geçmez; "sword stays sheathed, no bare blade" yazılır.

## Betikler (`art_src/character/anim/tools/`)

Anim klasöründen çalışır: `python tools/<ad>.py`. Yalnız Pillow gerekir.

| Adım | Örnek (darbe ve ölüm) | Ne yapar |
|---|---|---|
| Kareye indirme | `demirci_darbe_video_kare.py` | Yeşili siler, oyun boyuna ve ortak palete indirir. Önce video kareleri `<video>_frames/` klasörüne çıkarılır (`extract_frames.py <video> <klasör>`; verdiği yerel adres tarayıcıda açılır, "bitti" yazınca durdurulur) |
| Önizleme | `demirci_darbe_video_onizleme.py` | Seçilen kareler, siluet, kullanılamaz kareler, aday GIF'ler |
| Sınırlar | `demirci_darbe_video_sinir.py` | Her karede parçaların elle okunan çokgenleri |
| Katmanlama | `demirci_darbe_video_katman.py` | Temizlik, 13 katman, birebir denetim, etiket resmi |
| Paket | `tools/pack_player_demirci.py` (proje kökünden) | Yeni klip buraya eklenir; `assets/character/player_demirci/` yazar |

Öteki örnekler: `demirci_hava_video_gif.py` (zıplama fiziğiyle GIF, kılıç ucu ve siper ölçüsü), `demirci_vurus2_aday.py` (vuruş alanı örtüşmesi), `demirci_vurus2_olc.py` (klip geçişinde kılıç ve baş sıçraması), `demirci_kombo_video_oyun.py` (solda video, sağda oyun).
Kod notu örneği: `art_src/character/anim/demirci_hava_video_kod_notu.md`.

Dikkat edilecekler:
- Renge göre etiketleme, yatan bedende bel çizgisi yatay varsayıldığı için şaşar; sınır dosyasında `bel` dikey verilir.
- Tuval boyu değişirse ortak modüldeki `O.W, O.H` de değiştirilir (darbe seti 680×600, kök (312, 542)).
- Kaynak klasör adı klip adından farklı olabilir: `plunge` ← `demirci_down_attack_katman`, `plunge_land` ← `demirci_down_land_katman`.

## Ölçüler

- Ekran = kaynak × 0,5. 1 dünya birimi = 8 kaynak pikseli = 1080p'de 4 ekran pikseli.
- Örtüşme: kılıcın çelik piksellerinin (namlu, siper) vuruş alanı içinde kalan payı; alan `data/player_*.tres` içinden okunur.
- Baş boyu: saç ve yüzün piksel alanından; 1. vuruşla karşılaştırılır. Namlu boyu: siperden uca.
- Bugünkü hazırlık süreleri: 1. ve 2. vuruş 50 ms, 3. vuruş 90 ms, havada vuruş klibi 70 ms.

## Oyundan çekim ve sınama

- Sınama komutu: `design/kod/DEVIR.md`, 3. bölüm (kopya proje, ayrı `APPDATA`, önce `--import`).
- Çekim: `tools/demo_moves.tscn`, Godot `--write-movie` ve `--fixed-fps 60`, yine ayrı `APPDATA` ile; çıkan filmden kırpılmış GIF yapılır (gerçek hız ve 4 kat yavaş).
- Önizleme sayfası: `design/ui/preview/index.html`; görüntü `gorsel/` klasörüne, kaydı `degisiklikler` listesinin en başına.
