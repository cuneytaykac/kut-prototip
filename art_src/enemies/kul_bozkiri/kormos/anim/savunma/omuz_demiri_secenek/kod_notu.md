# Savunan Körmös'ün dağ parçası: Kodlama'ya not (24 Aralık 2026)
Kanıt: `dag_parcasi_kanit.png`, `dag_parcasi_oyun_hizi.gif`. Godot'da açılmadı; resimlerden kuruldu.

> **Bağlanana kadar oyun yanlış görünür.** `guard/iron.png` değişti ama kod hâlâ `guard_plate.gdshader` ile boyuyor: duruşta parça bütünüyle turuncu olur, altındaki sıradan demir de görünmez; öteki hareketlerde eski turuncu leke sürer. Arada eski hâl gerekirse `Iron` düğümüne `iron_eski.png` verilir.

## Dosyalar (`assets/character/kormos/guard/`)
Her resim iki katman: `<ad>.png` taş (tek başına = korları sönmüş hâl), `<ad>_glow.png` kor (yalnız ışıyan pikseller, taşın tam üstüne). Yeni resimler önce `--import` ister.

| Resim | Nereye | Sütun×satır | Hücre | `offset` (`centered` kapalı) | Dolu kare |
|---|---|---|---|---|---|
| `iron_idle` | `Figure/Stance` | 4×3 | 115×122 | (10, -332) | 0–11 |
| `iron_walk` | `Figure/Walk` | 6×4 | 116×121 | (16, -350) | 0–23 |
| `iron_settle` | `Figure/Settle` | 4×2 | 117×120 | (12, -344) | 0–7 |
| `iron_attack` | `Figure/Attack` | 4×4 | 224×179 | (-64, -333) | 0–13 |
| `iron_hurt` | `Figure/Hurt` | 4×1 | 143×114 | (16, -328) | 0–3 |
| `iron_parry_reel` | `Figure/Reel` | 5×6 | 261×194 | (-61, -334) | 0–25 |
| `iron` | savunma pozu | tek | 539×411 | (-266, -371) | |
| `iron_eski` | savunma pozu, `Iron`'un ALTINA | tek | 539×411 | (-266, -371) | |

- Sütun×satır gövde sayfasıyla aynı, kare numarası da aynı. Hücre küçük; yeri `offset` verir.
- Klip katmanları ilgili `Figure/...` düğümüne `Body`'den sonra çocuk konursa `KormosVisual._set_frame` kareyi kendiliğinden yürütür (bütün çocuklara aynı kareyi yazıyor). Yalnız savunan Körmös'e eklenir, sıradan olana değil.
- Başın ve kalkık kolun örttüğü yer resimde zaten kesik; ek maske gerekmez.
- Pozda sıra: Body, Cloth, `iron_eski`, `iron`, `iron_glow`, Head, Weapon, Hands. `iron_eski` hep görünür ve soğuk durur.
- `tools/check_guard.gd` pozda altı katman bekliyor (`get_child_count() == 6`); sekiz olur.

## Boya
- **Kalkacak:** pozda `guard_plate.gdshader` (`plate_heat`), öteki resimlerde `guard_iron.gdshader`'ın omuz lekesi (`iron_heat` 0; gövde sıradan Körmös'ün boyasına dönebilir).
- **Taş:** gövdenin boyası (küçültme, güneş kenarı, hasar parlaması), ama kendi `ShaderMaterial`'ıyla ve `foot_shift` 0: hücre ölçüsü gövdeninkinden farklı.
- **Kor:** rengi resmin kendisinde; kızdırma hesabı YOK. Aynı küçültme, güneş kenarı olmadan. Hasar parlaması ikisine de.
- **Isı:** yalnız kor katmanının saydamlığı. Öneri: 0,85–1,0 arasında ağır soluma (yaklaşık 1,6 sn); sekmede bir an 1,0.

## Kırılma
- `iron_half_left` (54×108) ve `iron_half_right` (70×102), her birinin `_glow`'u var. Dönme noktası resmin ortası. Zincir yarılarda yok, kopmuş sayılır.
- Kırılınca klip katmanları ve pozdaki `iron` + `iron_glow` gizlenir; iki yarı ayrılıp düşer. Kor `cool_time` içinde 1 → 0, taş kalır: sönmüş hâl. Altta kalan sıradan demir gövde resminde (pozda `iron_eski`).
- Yarıların çıkış yeri, parça ortasına göre: sol (-13, -20), sağ (26, -17); resim pikseli, sola bakarken. Parça ortası pozda (45, -248); öteki kareler `dag_paket/iron_<klip>.json` → `omuz` (ayağa göre).
- Yarılar ayakta duruş açısındadır. Parça geriye yatıkken (attack 2–5, reel 0–4) kırılırsa ikisi de 90° saat yönünde dönük başlar; yerler sol (20, -13), sağ (17, 26).
- Sol yarı yüzün önüne düşmesin: ilk anda arkaya doğru açılsın. `IronShards` kıymıkları üstüne kalabilir; saçılma yeri aynı parça ortası.

## Ölüm
`AshDissolve` yalnız `Body`'yi küle çeviriyor. Demir kırılmadan ölürse parça havada asılı kalır: ya çözülme başlarken kırılma yolu çalışsın (önerim: parça düşsün), ya da katman da çözülsün.

## Ayrı kusur (parçadan bağımsız, eskide de olmalı)
Koda göre pozda güneş kenarı her katmana ayrı çiziliyor: kol, kuşak ve sargı sınırlarında ince açık çizgiler çıkar (kanıtta "savunma duruşunda"). Oyunda bakılmadı. Çözüm: kenar ışığı katmanlar birleştikten sonra hesaplansın (ör. `CanvasGroup`); kor bunun dışında kalsın.

## Kaynak
Depo kökünden `python -B art_src/enemies/kul_bozkiri/tools/kormos_dag.py <klasör>` resimleri yeniden kurar (oyuna yazmaz); `kormos_dag_kanit.py <klasör>` sayfayı ve GIF'i. Omuz izleri ve baş maskeleri `kaynak/`, paketin kopyası `dag_paket/`.
