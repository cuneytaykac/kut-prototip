# Planın sayıları (24 Aralık 2026)

Hepsi geçici kopyada, başsız koştu (`%TEMP%/kut_anaoyun_plan`, `APPDATA` ayrı klasörde). Gerçek kaydın (`meta.json`, `settings.cfg`) md5'i önce ve sonra aynı; projede `design/ana_oyun/` dışında dosya değişmedi.

## Başlangıç denetimleri (işe başlamadan önceki hâl)
| Denetim | Geçti | Kaldı |
|---|---|---|
| `check_main_game` | 167 | 0 |
| `check_steppe` | 175 | 0 |
| `check_steppe_fight` | 151 | 0 |
| `check_damga` | 95 | 0 |
| `check_smash` | 100 | 0 |
| `check_feel` | 194 | 0 |

Kayıtlarda `SCRIPT ERROR` ya da `p_frame` satırı yok. Öteki denetimler koşturulmadı.

## Üç oda, tek can
`tools/measure_steppe -- <oda> 0 0 42 1 0 <0p | 1p>`: tempo "Hızlı", geliş Çakılanlar, 42'şer koşu, her oda dolu canla (5) başlar, **sert düşman kapalı**, Damga yok.

| Oda | Sıradan: süre | kayıp can | ölüm | Acemi: süre | kayıp can | ölüm |
|---|---|---|---|---|---|---|
| 1 | 18,6 sn | 1,17 | 0 / 42 | 21,3 sn | 3,07 | 9 / 42 |
| 2 | 11,0 sn | 0,76 | 0 / 42 | 12,1 sn | 1,67 | 0 / 42 |
| 3 | 21,9 sn | 0,90 | 0 / 42 | 23,6 sn | 2,14 | 2 / 42 |
| Toplam | 51,5 sn | 2,83 | | 57,0 sn | 6,88 | |

Kayıp can dağılımı (0, 1, 2, 3, 4, 5 can kaybeden koşu sayısı):
- Sıradan: 1. oda [14, 14, 8, 5, 1, 0], 2. oda [17, 18, 7, 0, 0, 0], 3. oda [17, 15, 7, 3, 0, 0]
- Acemi: 1. oda [2, 4, 11, 6, 10, 9], 2. oda [5, 17, 11, 5, 4, 0], 3. oda [3, 13, 9, 11, 4, 2]

**Hesap (ölçüm değil):** odalar birbirinden bağımsız sayılıp dağılımlar üst üste toplandı; can odalar arasında dolmuyor.
- Sıradan: 3. odaya varır %97, üç odayı tek canla bitirir %85.
- Acemi: 3. odaya varır %44, üç odayı tek canla bitirir %15.

**Ne söylemiyor:** oynatıcı robot, insan değil. Sert düşman kalıcı olunca sayılar zorlaşır; ateş Damgaları gelince kolaylaşır. İkisi de ölçülmedi. Kodlama'nın notundaki 3. oda sayısı (sıradan 0,93, acemi 2,57 ve %7 ölüm) başka tohumla alınmış; buradaki 0,90 ve 2,14 ile aynı yerde.

## Koddan okunanlar (denenmedi)
- `steppe_trial.gd`: ölünce `retry` (aynı oda), R `restart` (1. oda), son odadan `% level_count` ile başa döner. Kabuk bunları dışarıdan değiştirir: `player.died` bağlantısını kendi işlevine alır, R'yi `set_process_unhandled_key_input(false)` ile kapatır, `room_changed` son odadan 0'a dönünce bitiş ekranını açar.
- `player.gd` 123. satır: Yatıştır yalnız Kara İz sıfırdan büyükse çalışır; bozkırda Kara İz kaynağı yok.
- `hud.gd`: Kut Özü `Meta`'dan okunur, sıfırdan büyükse sağ üste çizilir; bozkır denemesinde de öyle.
- `enemy.gd`: Körmös ve Okçu 3, domuz 5 kıvılcım düşürür (`spark_drop`), bozkırda da.
- `check_main_game.gd` menüye iki yerde Enter basıp `GameWorld` bekler (168. satır); çekim araçları (`demo_gameplay`, `demo_main_*`, `measure_rooms`) `game.tscn`'i doğrudan yükler.
- `check_damga` ve `check_smash`, `game.tscn`'in bağımlılıklarında "trial" ve "smash" geçmemesini ister; `game.tscn` değişmediği için geçmeye devam eder.
- **2. teslimin tuzağı:** ateş Damgaları odadan odaya `Events.room_entered` ile temizlenir; bozkır denemesi bu sinyali hiç yaymıyor. `GroundDust` da aynı sinyalde toz rengini düz toprağa çevirir; sinyal `TrialTweaks.enter`'dan sonra yayılırsa bozkırın toz rengi kaybolur.
- Dışa aktarma: `export_presets.cfg` yok. `include_filter="*.ldtk"` `kul_bozkiri.ldtk`'yi de kapsar. Metin kaynaklarının ikiliye çevrilmesi bozkırın kliplerini de (Okçu, parry tepkisi) etkiler; bozkırla hiç denenmedi.

## Aşama 2: Kodlama'nın sert düşman teslimi üstünde (24 Aralık akşamı)
Kopya `%TEMP%/kut_anaoyun/proje`, kod klasörleri projeyle birebir aynı (`diff -rq` boş). Hepsi başsız, `--fixed-fps 60`, `APPDATA` ayrı klasörde.

**Denetim:** 25 denetim, hepsi çıkış 0, 0 kaldı, `SCRIPT ERROR` ve `p_frame` yok. `check_steppe_game` 53, `check_main_game` 167, `check_tough` 32, `check_kormos` 130, `check_steppe` 175, `check_steppe_fight` 151, `check_feel` 194, `check_smash` 100, `check_damga` 95, `check_wall_kick` 155, `check_leap` 159, `check_awareness` 158, `check_player_effects` 190, `check_parry` 162, `check_boar` 95, `check_chain` 78, `check_hold` 31, `check_totem` 61, `check_sword_sounds` 222, `check_parry_reel` 56, `check_knee_step` 33, `check_archer_aim` 53, `check_grass` 50, `check_hit_path` 45, ısı denemesi 57. `demo_short` 10,0 sn ama "alınan darbe 4" yazdı (Kodlama'nın notunda 0 bekleniyor; menüden geçmez, sert düşmanın eski bölüme girmesinden; Kodlama'ya yazıldı).

**Ders:** `--fixed-fps 60` unutulunca `check_steppe_game` beş satırda kalıyor (kare sayan beklemeler kayıyor). Bayrak şart.

**Üç oda, sert düşman AÇIK** (`measure_steppe -- <oda> 0 0 42 1 0 <0p|1p>`; her oda dolu 5 canla):

| Oda | Sıradan: süre | kayıp can | ölen | Acemi: süre | kayıp can | ölen |
|---|---|---|---|---|---|---|
| 1 | 18,4 sn | 1,52 | 1 / 42 | 21,7 sn | 3,21 | 9 / 42 |
| 2 | 10,9 sn | 0,83 | 0 / 42 | 11,9 sn | 1,62 | 0 / 42 |
| 3 | 22,1 sn | 1,10 | 0 / 42 | 24,0 sn | 2,45 | 5 / 42 |
| Toplam | 51,4 sn | 3,45 | | 57,6 sn | 7,28 | |

Kayıp can dağılımı: sıradan [10, 12, 11, 7, 1, 1], [15, 20, 6, 1, 0, 0], [13, 19, 4, 5, 1, 0]; acemi [1, 5, 8, 7, 12, 9], [2, 20, 13, 6, 1, 0], [3, 9, 11, 9, 5, 5].

**Hesap (ölçüm değil):** tek canla üç odayı bitirme sıradan %74 (önce %85), acemi %11 (önce %15); 3. odaya varma %93 ve %40. Oda geçişinde 1 can geri gelseydi: sıradan %93, acemi %34 (yalnız hesap; öneri olarak Şef'e yazıldı, yapılmadı).

**Film aracı** (`demo_steppe_game`, başsız, beş tohum): 21 → 67,3 sn; 11 → 70,7; 3 → 71,3; 7 → 72,0 (hepsi tek ölüm: savunmayan oyuncununki); 42 → 121 sn (oynatıcı 3. odada bir kez daha ölüp 1. odadan başladı). Savunmayan oyuncu 1. odada 11 saniyede ölüyor.

## Teslim 2: ateş Damgaları bozkırda (24 Aralık, 18:45)
Aynı tek kopya, yerinde eşitlendi (robocopy /MIR); sonunda kod klasörleri projeyle birebir aynı. `--fixed-fps 60`.

**Denetim:** 25 denetim, hepsi çıkış 0, 0 kaldı, `SCRIPT ERROR` yok. `check_steppe_game` 63 (on yeni satır ateşin), `check_main_game` 167, `check_damga` 95, `check_feel` 199 (Kodlama eklemiş), `check_tough` 32, `check_kormos` 130, bozkır 175 ve 151; ötekiler bir önceki bölümdeki sayılarla aynı.

**Denetimin denetimi (iki bozma, sonra geri konuldu):**
- Söndürme kapatılınca: "oda değişince ateş söner" kaldı VE her karede betik hatası çıktı (`Nonexistent function 'feed' in base 'previously freed'`). Neden: yanık iz (`GroundMark`) ilk düşmanın yanına, yani odanın içine konur ve odayla silinir; alevin izi (`LivingTrail`) dünyada kalır ve silinmiş yanığı beslemeye çalışır. Yani söndürme süs değil, şart.
- `kul_bozkiri.tscn`'den `start_damgas = ...` satırı silinince: oyun Damgasız çalışır, öteki 53 satır geçer, ateşin 6 satırı kalır (beklenen).

**Ateşin sayıları bozkırın ölçeğinde** (`FightPower.SCALE` 10; Körmös 42, Okçu 20, domuz 80 can): yanık vuruşu 10. Dash izi 3 vuruş (değdiği an, 1 sn, 2 sn) = 30: Körmös'ün canının %71'i, Okçu'yu 1 saniyede öldürür (2. vuruşta), domuzun %38'i. Kombonun son vuruşu 1 yanık = 10 ekler. Eski bölümde aynı iz Körmös'ün (6 can) yarısıydı.

**Üç oda, ateş Damgalarıyla** (`measure_steppe_fire -- <oda> 0 0 42 1 0 <0p|1p>`; sert düşman açık; her oda dolu 5 canla):

| Oda | Sıradan: süre | kayıp can | ölen | Acemi: süre | kayıp can | ölen |
|---|---|---|---|---|---|---|
| 1 | 17,8 sn | 1,19 | 0 / 42 | 19,2 sn | 2,55 | 7 / 42 |
| 2 | 10,3 sn | 0,60 | 0 / 42 | 11,2 sn | 1,26 | 0 / 42 |
| 3 | 20,3 sn | 0,76 | 0 / 42 | 22,5 sn | 2,19 | 4 / 42 |
| Toplam | 48,4 sn | 2,55 | | 52,9 sn | 6,00 | |

Dağılım: sıradan [15, 10, 12, 4, 1, 0], [22, 15, 5, 0, 0, 0], [20, 16, 3, 2, 1, 0]; acemi [1, 12, 9, 10, 3, 7], [9, 18, 11, 3, 1, 0], [4, 11, 13, 5, 5, 4].

**Hesap:** tek canla üç oda, Damgasız → Damgalı: sıradan %74 → %88, acemi %11 → %27. Süre 51,4 → 48,4 sn.

**Ateş sahnesi** (`demo_steppe_fire`, başsız, dokuz tohum): koşu başına 4 ile 12 dash izi, 14 ile 25 yelpaze, 3 ile 13 tutuşma; hiçbirinde betik hatası yok. Oynatıcı Okçu'yu hiç tutuşturmadı (dokuz koşuda 0): Okçu ortalama 1,5 vuruşta ölüyor, kombonun 3. vuruşuna kalmıyor. Okçu'nun yanışına ayrıca, elle tutuşturup bakıldı (`-Ek "21 3 okcu"`).

**Gözle bakılanlar** (film kareleri, not klasöründe `ana_oyun/teslim2_*`):
- Yerinde: alev toprakta, yükseltide ve tahta köprüde zemine oturuyor; havada atılan dash'in damlaları çukura düşüp aşağıda yanıyor; alev çırağın ve düşmanın arkasında, dekorun önünde; oda değişince ve ölünce hiçbir şey kalmıyor.
- Zayıf: duman açık gökte koyu noktalı bir leke gibi duruyor (eski bölümün karanlığında göze batmıyordu).
- Zayıf: 3. vuruşun patlaması ekranın dörtte biri boyunda, içindeki Körmös yaklaşık 0,3 sn seçilmiyor; sert düşmanın balta işareti o anda görünmeyebilir.
- Zayıf: ateş otu yakmıyor, kırılan eşyaya dokunmuyor (ot `GrassField.mow` ile biçilebiliyor ama ateş çağırmıyor).
- Zayıf: Okçu'nun ve domuzun alev noktaları ölçülmemiş (`burn_spots.tres`'te yalnız Körmös var); Okçu çömelince alev sırtının üstünde, ayakta durduğu yükseklikte kalıyor.
