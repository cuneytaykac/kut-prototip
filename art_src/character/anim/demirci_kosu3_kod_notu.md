# Yeni koşu: kod notu (24 Aralık 2026)

Paket hazır, **oyuna girmedi**. Godot'da açılmadı; içe aktarma ve oyunda sınama yapılmadı. Aşağıdaki kod da denenmedi.
Kaynak: Seedance videosu `demirci_kosu3_v1.mp4`, 38 çizim, yeni (bölge bölge) boyayla. Boya sayfası: `demirci_kosu3_paket/boya_sayfasi_bugun_yeni.png`.

## Düzeltme (24 Aralık, paket oyuna alındıktan sonra)
Boyada üç hata vardı: önlüğün omuz askısı bazı karelerde kırmızıydı (koşarken titrer), boyunda kırmızı leke vardı, arkadaki bileklik bazı karelerde deri yerine koyu kırmızıydı. Siluet, kare sırası ve sayılar değişmedi.
Paketten yeniden kopyalanacak 7 dosya (`assets/character/player_demirci/base/`): `apron/run_v2.png`, `arm/run_v2.png`, `arm_far/run_v2.png`, `head/run_v2.png`, `shirt/run_v2.png`, `apron.tres`, `arm.tres`. Sonra `--import`.
`data/trial/run_v2_foot_plant.tres` kopyalanmaz: oyundaki hâline giriş kareleri eklenmiş.

## Alırken
1. `demirci_kosu3_paket/oyun/` içini proje köküne kopyala, sonra `--import`.
   - Yeni dosyalar: `clips/run_v2.tres`, 12 katmanda `run_v2.png`, `data/trial/run_v2_foot_plant.tres`.
   - Üstüne yazılanlar: 12 `base/<katman>.tres`, `player_sprites.tres`, `data/damga/sword_pose.tres`. Bugünkü hâllerine yalnız `run_v2` satırları eklendi. Arada biri değiştiyse kopyalama, satırı ekle.
2. Klibin adı `run_v2`: eski koşu (`run`) yanında durur, tuşla karşılaştırılır. **Eski koşunun dosyaları silinmez.**

## Değişen sayılar
| Nerede | Bugün | Yeni koşu |
|---|---|---|
| Ayak tablosu (`FeelRules.plant`) | `run_foot_plant.tres` | `run_v2_foot_plant.tres` |
| Kare başına yol; tur | 3,264; 169,7 birim | 2,1667; 82,3 birim (130 hızda 633 ms) |
| Basışlar | altı | 6–14 ve 25–33; arada iki ayak da havada |
| Kalkıştan giriş (`RunBrake.run_frame`) | 8 | **11** |
| Adım tozu ve sesi (`FeelRules.step_frames`) | 4, 12, 20, 29, 38, 47 | **6, 25** |
| Dakikada adım | 276 | 189: ses ve toz seyrekleşir |
| Klip adı | `&"run"` | `player_animator.gd` 215, 222, 247; `ground_dust.gd` 8, 51 |

**Koşuya giriş karesi.** Bugün kalkış dışında hep 0'dan giriyor; yeni koşuda 0. karede iki ayak havada, iniş küçük bir sıçrama gibi görünür. Duruşu en az sıçratan kareler:

```gdscript
visual.play_at_speed(run_clip, speed)
match shown:                     # az önce görünen klip
	run_clip: pass
	&"run_start": visual.skip_to(11)
	&"dash": visual.skip_to(6)
	_: visual.skip_to(9)         # iniş, engele çıkış, vuruş
```

## Dikkat
- **Yolla oynasın** (`FootPlant`). Tabloyu senin kuralınla Python'da sınadım (60, 144, 180 Hz): basan ayak kaymıyor, sürekli koşuda bacak en çok 1,25 birim eğiliyor (bugünkü koşuda 4,07); kalkışta bir an 4,6.
- **`measure_foot_plant.py` bu klibin tablosunu yazmasın.** İkinci basışı 29 | 30. karede ikiye bölüyor (iki çizme yan yana), bacak yine 4,3 birim eğiliyor.
- Yedek, zamanla oynatılacaksa: kare 17 ms, `reference_speed` 127,45. O zaman 180 Hz ekranda ayak 10 piksele kadar kayar.
- Kareler **boyalı**. `karakter_al.py cirak` üstünden geçirme. `pack_player_demirci.py`'yi de çalıştırma: bütün çırağı boyasız (kahverengi) yazar.
- `sword_pose.tres`: el 13, 14 ve 27. karede kabzayı yarı örtüyor, oraya komşu karelerden ara değer yazdım. `pack_sword_pose.py` yeniden koşarsa Damga işareti o karelerde bir an 10 piksele kadar sıçrar. 28. karede kabza hiç görünmez.
- Kor katmanında yalnız ışıklı yuvarlak var; öteki hareketlerde çevresindeki kahverengi halka da o katmanda.
- Kalkış, duruş ve öteki hareketler hâlâ eski boyayla: koldaki bej leke koşuya geçince kaybolur. Onların boyası ayrı teslimle gelecek.

## Zayıf kareler
8 ve 9: uzak el bulanık, videoda da öyle. 31 ve 32: videonun 85 ve 86. kareleri bozuktu, yerlerine bir önceki turun aynı anları (47, 48) kondu.

## Yerine geçtiği dosyalar
`clips/run.tres` → `clips/run_v2.tres`; 12 katmanda `run.png` → `run_v2.png`; `run_foot_plant.tres` → `run_v2_foot_plant.tres`. Karar çıkınca kod yeni ada bakar, eskiler diskte kalır.

Paketi yeniden kuran: `python -B tools/demirci_kosu3_paketle.py <geçici klasör>` (oyuna yazmaz; aynı yolun bugünkü oyun dosyalarını bire bir verdiğini her seferinde sınar). Boyalı tek tek kareler: `demirci_kosu3_al2/<katman>/NN.png`; kök (158, 320).
