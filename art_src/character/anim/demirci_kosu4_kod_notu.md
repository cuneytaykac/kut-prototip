# Yeni kollu koşu (`run_v3`): kod notu (24 Aralık 2026)

**En zayıf yanı koşudan çıkış:** kollar uçta daha açık, elin bir karede sıçraması her çıkışta biraz büyüdü (frende en çok 82 → 90 ekran pikseli). Bacaklar aynı kaldı. Frenin çaresi 4. adımda.
Paket hazır, **oyuna girmedi**. Godot'da açılmadı; içe aktarma ve oyunda sınama yapılmadı, aşağıdaki kod denenmedi.

## Adımlar
1. `demirci_kosu4_paket/oyun/` içini proje köküne kopyala, sonra `--import`.
   - Yeni dosyalar: `clips/run_v3.tres`, 12 katmanda `run_v3.png`, `data/trial/run_v3_foot_plant.tres`.
   - Üstüne yazılanlar: 12 `base/<katman>.tres`, `player_sprites.tres`, `data/damga/sword_pose.tres`. Hepsi bugünkü hâli + yalnız `run_v3` satırları (15:25'te bayt bayt sınandı). Arada biri değiştiyse kopyalama, satırı ekle.
2. `data/trial/steppe_feel.tres` 4. satır: `run_v2_foot_plant.tres` → `run_v3_foot_plant.tres`. Koşu yalnız bununla değişir.
3. Denetimler:
   - `tools/check_feel.gd` 79 ve 469: `run_v2` → `run_v3`. Basışlar (6, 25) ve girişler (11, 9, 6) aynı, öteki maddeler değişmez.
   - `tools/check_damga.gd` 767: `COVERED` içine `&"run_v3": [10]`.
4. Fren ve dönüş için ara kare: koşudan frene geçince ilk 0,033 sn `jump_land` 3 yerine `run_start` 1 dursun, toplam 0,14 sn değişmesin. Elin sıçraması ortalama 62 → 49, en çok 90 → 76; ikisi de bugünkünden iyi. `_show_brake` başta `shown != brake.clip` görünce sayacı sıfırlıyor: ara kare gösterilirken sıfırlanmamalı, yoksa orada takılır.

## Dokunma
- `run` ve `run_v2` dosyaları silinmez, yerinde kalır.
- `data/trial/run_v2_foot_plant.tres` değişmez.
- Çalıştırma: `pack_player_demirci.py` ve `karakter_al.py cirak` (boyayı bozar), `pack_sword_pose.py` (9, 10 ve 26. karenin elle verilen yerini siler), `measure_foot_plant.py --yaz` (ikinci basışı ikiye böler).

## Sayılar
| | `run_v2` | `run_v3` |
|---|---|---|
| Kare, süre, hız | 38, 17 ms, 127,45 | aynı |
| Kare başına yol; tur | 2,1667; 82,3 birim (633 ms) | aynı |
| Basışlar; toz ve adım kareleri | 6–14 ve 25–33; 6 ve 25 | aynı |
| Kalkıştan, inişten, dash'ten giriş | 11, 9, 6 | aynı |
| Ayak tablosu (`foot_x`, `lead_x`) | – | **yeniden ölçüldü** |
| Basan ayağın kayması | 0 | kendi tablosuyla 0; eski tabloyla 1,3 ekran pikseli |
| Bacağın eğilmesi, düz koşuda en çok | 1,25 birim | 1,25 birim (kalkışta basarken 4,7; `run_v2`'de 4,3; sınır 5) |
| Vuruştan koşuya giriş | 9 | **yeni**: 32, 25, 12; ağırdan 13; çakıştan 12 |

**Vuruştan giriş** (`entry_from`, tabloda yazılı): bacak ve gövdenin dönüşü daha yakın. Bir karede değişen bacak alanı 1. vuruşta %79 → 53, 2.'de 86 → 65, 3.'de 78 → 58, ağırda 78 → 58, çakışta 68 → 58. İstenmezse o beş kayıt silinir, 9'dan girer.

## Koşudan çıkış
Elin bir karede sıçraması, ekran pikseli: ortalama / en çok (iki elden kötüsü).

| Çıkış | `run_v2` | `run_v3` | Çare |
|---|---|---|---|
| Fren, dönüş | 59 / 82 | 62 / 90 | ara kareyle 49 / 76 |
| Zıplama | 57 / 67 | 65 / 79 | koşudan zıplarken `jump_rise` 3. kareden: 54 / 73 (isteğe bağlı) |
| Düşme | 34 / 61 | 46 / 78 | yok |
| Dash | 66 / 78 | 71 / 86 | yok, tek kare |
| Saldırı | 74 / 86 | 73 / 88 | yok; aynı sayılır |
| Ağır vuruş | 50 / 70 | 60 / 83 | yok |
| Duvara dayanma | 46 / 65 | 50 / 73 | yok |

En kötüsü hep iki ayak havadayken (0–2, 17–21, 35–37. kareler), kollar en açıkken. Değişen bacak alanı ortalaması bütün çıkışlarda aynı (fark en çok 1 puan).

## Kılıç (`sword_pose.tres`)
- El kabzanın önünden 4 karede geçiyor: **9** (yalnız siper görünür), **10** (yalnız topuz), **26** (siper ve sapın üstü örtülü), **25** (siperin ucuna değer).
- 9, 10 ve 26'ya komşu karelerden ara değer yazıldı. İşaretin altında kabza pikseli kalmayan tek kare **10**; orada el var.
- Kabzanın hiç görünmediği kare yok (`run_v2`'de 28).

## Zayıf kareler
- 3, 7 ve 8: videonun 57, 61, 62. karelerinde uzak el bozuktu, aynı anların önceki turdaki eşleri (20, 24, 25) kondu. 7. karede uzak el komşusuna göre 13 ekran pikseli atlıyor (ortalama 6).
- 33: uzak el hafif bulanık, videoda da öyle. 28: siperin arkasında küçük gri leke, videoda da var.
- Askılar her karede bütün görünüyor; `run_v2`'de arkadan görünen karelerde yalnız üst ucu vardı.

## "Güzel his" listesi
| Madde | Durum |
|---|---|
| a. Siluet | Karşılıyor: dirsek en çok 133° açılıyor (97), el bir turda 233 piksel yol alıyor (166) |
| b. Üç aşama | Uygulanmaz (döngü) |
| c. Ağırlık | Karşılıyor: baş bir adımda 7,5 piksel inip kalkıyor (7,8) |
| d. Zamanlama | Oyunda bakılmadı; tur aynı |
| e. Oyunun desteği | Oyunda bakılmadı; toz kareleri aynı |
| f. Tutarlılık | Karşılıyor: baş 65,7 × 66,1 piksel (65,1 × 66,4) |

## Kanıt
`demirci_kosu4_oyunda.gif` (bugün | yeni, oyun hızı ve boyu), `_oyunda_yavas.gif`, `demirci_kosu4_kaynak.gif` ve `_kaynak_kareler.png` (video | oyun), `demirci_kosu4_boya_sayfasi.png`, `demirci_kosu4_kucuk_bolgeler.png`.
Boyalı kareler: `demirci_kosu4_al2/<katman>/NN.png`; kök (158, 320).
Paketi yeniden kuran: `python -B tools/demirci_kosu4_paketle.py <geçici klasör>` (oyuna yazmaz).
