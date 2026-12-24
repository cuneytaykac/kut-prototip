# Dövüş sesleri listesi

Sıra: 1 kılıç → 2 dash → 3 parry → 4 ateş Damgası. Bir adım seçilmeden ötekine geçilmez.
Durum (23 Aralık 2026): kılıç sesinde oyunda `setler/set_4` çalıyor (savurma takım 2'den, öteki sesler takım 1'den; `assets/audio/sword` ile birebir aynı). İnce ayarlı `setler/set_5` kullanılmıyor. İlk turun 15 adayı (21 kredi) kullanılmıyor. Kırılan eşyanın sesleri nesne nesne yeniden üretildi: `setler/kirilma_4` (25 dosya), insan dinlemedi, oyuna girmedi. Öteki kırıp parçalama sesleri ve ot `setler/kirilma_3` (18 dosya); oradaki `tas` ve `tahta`yı kullanıcı oynayınca beğenmedi. `kirilma_3` yapay dinleyicinin sınavını geçmedi; dinleyicinin kısa seste güvenilir olduğu da gösterilemedi, artık kullanılmıyor. 2., 3. ve 4. adım başlamadı.

## Bugün oyunda olan
Koda bakıldı: kılıç, isabet, ağır vuruş, yere çakış, dash, zıplama ve adımda ses yok. Parry, domuzun demir kırılması ve ateş Damgası `assets/trial/*.wav` içindeki geçici sesleri çalar.

## 1. adım: kılıç

Süreler koddan: `data/player_combo.tres`, `player_heavy.tres`, `player_slam.tres`, `player_hold.tres` ve klip kareleri. "0" hareketin ilk karesidir.

| Ses | Ne zaman başlar | Sesin tepesi | En uzun | Çeşit (son hâl) | İlk tur |
|---|---|---|---|---|---|
| Hafif savurma | Vuruşun ilk karesi | 1. ve 2. vuruş 50 ms, 3. vuruş 90, havada 70 | 250 ms | 3 | 3 aday |
| İsabet | Düşmana değdiği kare | Hemen | 300 ms, gövdesi 150 | 3 | 3 aday |
| Ağır vuruş hazırlığı | Hazırlık başlayınca | Sona doğru yükselir | 410 ms (350 + 60) | 1 | 3 aday |
| Ağır vuruşun inişi | Hazırlıktan 60 ms sonra, kılıç yerdeyken | Hemen | 700 ms | 1–2 | 3 aday |
| Yere çakış | Ayak yere değince | Hemen | 600 ms | 1–2 | 3 aday |

- İki hafif vuruşun arası 270 ms, isabet varsa 315 ms (45 ms duraksama). Kuyruk bunu geçmemeli.
- 3. vuruş aynı savurmanın kalın perdesiyle, havada vuruş aynı savurmayla denenir; ayrı üretim yok.
- Bir savuruş birkaç düşmana değerse isabet bir kez çalar (`is_first_target()`).
- Hazırlık yarıda bırakılabilir: ses hemen kısılabilmeli. Kombo tuşunu geç bırakan oyuncuda da hazırlık bir an başlar; ses yumuşak girmeli, yoksa boşuna duyulur.
- Ağır vuruş ve çakış boşa inince de çalar (kılıç yere vurur); düşmana değerse üstüne isabet biner.
- Ağır vuruşta bugün şimşek YOK. Şimşek, senaryoda Gök boyunun ağır vuruş Damgası için örnek. Bu yüzden şimdiki iniş demir ve yer sesi; çatırtı o Damga yapılınca ayrı ses olur.

### İlk turun adayları
Model: ElevenLabs Sound Effects v3 (`eleven_text_to_sound_v3`). İstemlerde proje adı ve kişi bilgisi yok.

| Aday | Süre | Yön | İstem |
|---|---|---|---|
| `1_kilic_savurma_A` | 0,5 sn | İnce, keskin çelik | Fast sword swing, thin steel blade slicing air, crisp short whoosh, dry, close-mic |
| `1_kilic_savurma_B` | 0,5 sn | Daha ağır, dolgun demir | Quick swing of a heavy iron sword, low airy whoosh, dense and short, dry, close-mic |
| `1_kilic_savurma_C` | 0,5 sn | Hafif çınlayan demir | Fast sword slash through air with a faint metallic shimmer, tight and short, dry, close-mic |
| `2_isabet_A` | 0,5 sn | Tok gövde | Blade striking a dry hollow body, dull solid thud, short, dry, close-mic |
| `2_isabet_B` | 0,5 sn | Tok, sonunda kül | Sword chop into packed ash and charcoal, tight thud followed by a brief dry powder scatter, close-mic |
| `2_isabet_C` | 0,5 sn | Demir ağırlıklı | Sword hitting old rusted iron armor, blunt metallic clank, muffled and short, dry, close-mic |
| `3_agir_hazirlik_A` | 0,5 sn | Körük nefesi | Short bellows breath drawing in, rising air pressure, dry, close-mic |
| `3_agir_hazirlik_B` | 0,5 sn | Gerilen demir | Iron blade scraping slowly upward, rising metallic tension, short, dry, close-mic |
| `3_agir_hazirlik_C` | 0,5 sn | Kızışan kor | Glowing embers flaring up, rising crackle and low hiss, short, dry, close-mic |
| `4_agir_inis_A` | 1,0 sn | Örs çınlaması | Heavy iron sword slammed into hard ground, deep solid thud with a short anvil ring, dry, close-mic |
| `4_agir_inis_B` | 1,0 sn | Taş kıran | Massive blade cracking stone ground, sharp impact with short rock debris, dry, close-mic |
| `4_agir_inis_C` | 1,0 sn | Balyoz | Sledgehammer striking glowing iron on an anvil, single brutal hit, short ring, dry, close-mic |
| `5_yere_cakis_A` | 1,0 sn | Toprak ve kül | Sword plunged into dry earth from above, heavy impact with a burst of dust and ash, close-mic |
| `5_yere_cakis_B` | 1,0 sn | Demir saplanır | Iron blade stabbed deep into packed dirt, punchy thud and a brief metal quiver, dry, close-mic |
| `5_yere_cakis_C` | 1,0 sn | Taş ve demir | Body and iron sword crashing down onto stone, hard impact with short gravel scatter, dry, close-mic |

Bedel (`estimate_only`, indirim içinde): 0,5 sn 2,75, 1 sn 5,5 kredi. 9 × 2,75 + 6 × 5,5 = **57,75 kredi**. Sorgudan önce ve sonra sayaç 932 / 121.134.

## Nesne nesne kırılma: `kirilma_4` (23 Aralık 2026)

Kullanıcının sözü: "seslerde sorun var kayayı kırma yada tahtayı kırma gibi degilde aşırı basit genelk kullanmıssın nesne bazında olması lazım seslerinde digerleri okey gibi duruyor". `tas` ve `tahta`nın yerine her nesneye kendi sesi. 18 yeni kayıt, 60 kredi. Kulakla dinlenmedi, yalnız ölçüldü.

Tarif `kirilma_uret/nesne.mjs`, ölçü `kirilma_uret/olc_nesne.mjs` (ikisi de kredi harcamaz), kayıtlar `ham_kirilma/nesne/`. Kod notu, Şef'in ortak not klasöründe `sesler_nesne/kod_notu.md`.

| Ses | Nesne | Süre (ms) | Ağırlık merkezi (Hz) | Alt gövde (250 Hz altı) | Ayrı vuruş | Gürlük (dB) |
|---|---|---|---|---|---|---|
| `kir_perde` | Çatlak kaya perdesi | 1464 / 1300 | 221 / 352 | %59 / %42 | 21 / 17 | −12,0 |
| `kir_iri_tas` | Yan yana iki iri kaya | 640 / 808 / 752 | 358 / 167 / 272 | %40 / %70 / %50 | 8 / 8 / 7 | −15,5 |
| `kir_yassi_tas` | Yassı taş | 348 / 332 / 372 | 2476 / 2416 / 2342 | %1–2 | 1 / 3 / 3 | −18,2 |
| `kir_dik_tas` | Dikili taş | 524 / 468 / 568 | 466 / 771 / 609 | %35 / %17 / %23 | 4 / 1 / 4 | −17,6 / −16,3 / −16,6 |
| `kir_teker` | Kağnı tekeri | 756 / 652 / 708 | 466 / 648 / 534 | %30 / %22 / %29 | 10 / 9 / 12 | −14,5 |
| `kir_direk` | Bayrak direği ve bezi | 860 / 776 / 792 | 1147 / 1138 / 653 | %8–11 | 9 / 8 / 8 | −16,9 / −17,9 / −18,2 |
| `parca_tas` | Yere düşen taş parçası | 64–80 | 208–463 | %30–79 | – | −21,0 ile −22,3 |
| `parca_tahta` | Yere düşen tahta parçası | 56–72 | 481–722 | %3–7 | – | −21,1 ile −22,1 |

- **Ayrılık:** dört ölçüden en az ikisinde bütün çeşitleriyle ayrı duran çift "ayrı" sayıldı. 28 çiftin 28'i ayrı. İlk kuruluşta 4 çift yakındı; düzey ve dizilişi bu ölçüye bakarak değiştirdim. Yani ölçü tasarıma yön verdi, bağımsız bir kanıt değil. Kulağa nasıl geldiğini söylemez.
- **Ayrı vuruş** küçük dökülmeleri de sayar; iri taşta "3–4 ağır parça" yerine 7–8 çıkması bundan.
- **Kendi kaydı:** hiçbir `kir_*` sesi başka nesnenin kaydını kullanmaz. `parca_tas` önceki işin iki taş kaydından ve `dik_tas_3`'ten kesildi.
- **İşlem az:** baş boşluğu atıldı, kuyruk söndürüldü, düzey ayarlandı. Ek olarak perdeye 7 dB, tekere 4 dB alt (180 Hz altı) verildi. Yapay çatlak ya da gürültü yok.
- **Diziliş:** model bir istemde çoğu kez tek olay verdi (yalnız çıt ya da yalnız devrilme). İkisi aynı nesnenin kayıtlarından art arda dizildi. Dökülmeyi süren bir olay olarak anlatan istemler dolu geldi; kısa istem uzunundan iyi çalıştı.
- **Zayıf yanlar:** `yassi_tas_3` kaydı kısık geldi (tepe −23 dB), yalnız arka plan dökülmesi olarak kullanıldı. `kir_yassi_tas` çok tiz, cam gibi gelebilir. `kir_direk`in yere düşüşünde 339 Hz'lik oyuk bir tahta tınısı var. `parca_tahta_2` ile `_4` aynı çift vuruştan.

| Kayıt | İstem | Üretim |
|---|---|---|
| `perde_1` (3 sn) | Massive boulder wall cracking and collapsing, deep heavy rock slabs crashing down one after another, gravel sliding to a stop, close-mic, dry | `anxNflLR4MV7y4YLKNoL` |
| `perde_2` (3 sn) | Thick rock wall giving way, deep grinding crack, huge stone slabs collapsing and tumbling over each other, loose gravel trickling after, close-mic, dry | `YXQJqX0VlCaVWSZyx3xx` |
| `iri_tas_1` | Big solid boulder splitting in half with a thick, dull stony crack, three heavy chunks thudding onto packed dirt, close-mic, dry | `f615Qylsmr4vc21cMn1a` |
| `iri_tas_2` | Large round boulder bursting apart with a blunt stony crunch, heavy rock lumps tumbling and knocking together on hard ground, close-mic, dry | `8KpapnunuSfUYLirPumT` |
| `yassi_tas_1` (1,5 sn) | Thin flat slate slab snapping into pieces, sharp brittle crack, small flat stone shards clattering, short, close-mic, dry | `RTnYWQiQS8kYDI7skau2` |
| `yassi_tas_2` | Thin slate roof tiles shattering and spilling over each other, brittle flat stone shards clattering, close-mic, dry | `m3sknR8isi5yEtRpf7Jt` |
| `yassi_tas_3` | Flat sandstone slab breaking apart, dry brittle stone snap, several thin stone flakes sliding and clattering down, close-mic, dry | `2kdpufbOoMXDaJCdfSi3` |
| `dik_tas_1` | Tall standing stone snapping at its base with one hard sharp crack, then toppling and landing with a single heavy thud on earth, close-mic, dry | `z7OKzUvK7PoqUked2pbD` |
| `dik_tas_2` | Heavy stone pillar toppling over and slamming down on earth, deep weighty impact, rubble crumbling and settling, close-mic, dry | `8M8CaQp5VsBGFGcLFCle` |
| `dik_tas_3` | Tall rock column falling over and crashing onto packed dirt, hard stone crack followed by one deep heavy body slam, close-mic, dry | `5clZXDSOw0vdkgDvFwJm` |
| `teker_1` | Thick dry oak plank splitting in half with a deep woody crack, stringy fibers tearing, heavy wooden block thumping onto hard dirt, close-mic, dry | `yGLyvYYd6ZQzjhJ17WVU` |
| `teker_2` | Old wooden wagon smashed apart, thick planks splintering and crunching, heavy timber chunks tumbling and knocking together, close-mic, dry | `eLKykF5xZxSHjQTv1Tv3` |
| `teker_3` | Thick solid wooden cart wheel breaking to pieces, loud dry timber crack, heavy planks splitting, falling and knocking on hard dirt, close-mic, dry | `t2DjP6RnjK8HDWdyOu12` |
| `direk_1` (2,5 sn) | Thin dry wooden pole snapping in two with one sharp crack, then the long stick clattering down on hard ground, close-mic, dry | `uArknEx6fOutixPlrFQT` |
| `direk_2` | Long dry wooden stick breaking with a crisp snap and rattling down on hard ground, light hollow knocks, close-mic, dry | `PUm6x1TMvNDTCP8ky8th` |
| `direk_3` | Long wooden pole falling flat onto hard ground, hollow wooden clatter, bouncing and rolling to a stop, close-mic, dry | `W71nnjsrAHc6rNeUL2x6` |
| `bez_1` | Heavy linen flag flapping twice and crumpling to the ground, soft cloth rustle, close-mic, dry | `Y1Nh3rXRFzw5PiQHJ2F6` |
| `parca_tahta_1` (3 sn) | Small dry wooden blocks dropped one at a time on hard ground, separate short hollow knocks, close-mic, dry | `sWyRT5ZoBFOFXZb2FGos` |

Süresi yazmayanlar 2 sn. Hepsi `eleven_text_to_sound_v3`, istem etkisi 0,6, döngü kapalı, akış `LWSlsFHFokus1wbBpE4F`.

## Kırıp parçalama (23 Aralık 2026)

`tas` ve `tahta` dışındakilerin son hâli `setler/kirilma_3/` (o ikisinin yerine yukarıdaki `kirilma_4`); öncekiler `kirilma_1/` ve `kirilma_2/` (adlar aynı). Kaynaklar `ham_kirilma/` (8 ses, 26,7 kredi), tarif `kirilma_uret/kirilma.mjs` (kredi harcamaz, aynı sesi yeniden kurar). Kuruluş: tek sert darbe, kısa nefes, sonra parçalar. `kirilma_1` ve `kirilma_3` yapay dinleyiciyle sınandı, `kirilma_2` yalnız ölçüldü; hiçbirini insan dinlemedi.

### `kirilma_1` kör sınavı (`gemini-2.5-flash-llm`, 59 kredi)
Dinleyiciye ne olduğu söylenmedi. Tek ses, tek video sorulunca verdiği cevaplar:

| Ses | Cevap | Sonuç |
|---|---|---|
| `kirilma_1/tas_1` | "A short, sharp tearing sound, like paper or fabric, followed by a softer, rustling sound." | Geçmedi: taş değil, yırtılan kâğıt |
| Birleşik an (`cakis_1` + `isabet_1` + `yer_1` + `govde_1`) | "A single, loud, sharp crack of breaking wood, followed by a brief, soft rustling sound." | Geçmedi: kırılma var, ama tahta; dökülen parça değil hışırtı |
| Taşın ham kaydı (`tas_kaynak_1`) | "A single, sharp crack of wood breaking, followed by the sound of wood pieces falling and scattering." | Kaynak da tahta duyuldu, ama parçalar dökülüyor |

- Sekizer seslik iki toplu soruda dinleyici ilk cevabını bütün sıralara kopyaladı (birinde "small branch breaking", ötekinde "metallic clang"); sessizliği iki kez de bildi. Bu iki cevap sayılmaz. `yer`, `govde`, `tahta`, `kiymik`, `firla` tek başına sorulmadı.
- Sebep ölçüldü: dökülen parçaların ağırlık merkezi ham taşta 525 Hz, `kirilma_1`'de 1258 Hz. Parçaların gövdesi fazla kesilmişti.
- `kirilma_2`: `yer`, `tas` ve `govde` yeniden kuruldu (parçalar kalın, seyrek, ayrı ayrı; sürekli serpinti kısık). Merkez `tas` 616 ve 555, `yer` 429 ve 452, `govde` 907–1173 Hz. `tahta`, `kiymik`, `firla` birinciyle aynı dosya. Taş gibi duyulup duyulmadığı bilinmiyor.
- Yeniden kurmak: `node kirilma.mjs` birinci, `node kirilma.mjs "" 2` ikinci, `node kirilma.mjs "" 3` üçüncü sürüm.

### `kirilma_3`: sönen vuruş, ot sesi
Değişenler aşağıda; `yer`, `govde`, `kiymik`, `firla_2` ve `birlikte.wav` ikinci sürümle aynı dosya.
- `tas`: tek kısa darbe, 60–120 Hz tok gövde, sonra araları açılan, sesi azalan 5–6 ayrı parça. Yeni kaynak `tas_kaynak_2` (granite balyoz).
- `tahta`: vuruş söner, 100 ms'de kaynağın kendi kırılması olduğu gibi gelir.
- `firla_1`: yükselen hava 60 ms geç başlar; vuruş sönmeden geldiği için iniş 7,8 dB'de kalıyordu.
- `ot`: kılıç kuru otu biçer. Yumuşak hışırtı ve birkaç ince sap çıtı, kaynak `ot_kaynak_1`. Kaynak üç biçme yerine tek biçme çıktı; üç çeşit onun ayrı yerlerinden kesildi.

| Dosya | İniş (dB) | Süre (ms) | Gürlük (dB) | Tepe (dB) |
|---|---|---|---|---|
| `tas_1`, `tas_2` | 19,9 / 19,4 (önce 5,1 / 3,8) | 1014 / 876 | −12,3 | −1,5 |
| `tahta_1`, `_2`, `_3` | 41,8 / 35,5 / 47,2 (önce 7,8 / 7,7 / 7,5) | 491 / 500 / 504 | −13,9 | −2,2 / −2,4 / −2,6 |
| `firla_1`, `firla_2` | 16,9 / 20,7 (`firla_1` önce 7,8) | 394 / 360 | −13,9 | −3,5 / −3,9 |
| `ot_1`, `_2`, `_3` | 11,8 / 12,2 / 18,4 | 179 / 160 / 134 | −27 | −17 |
| Değişmeyen: `yer`, `govde`, `kiymik` | 23–30 / 32–41 / 16–21 | | | |

- İniş: ilk 20 ms ile 80–100 ms arasındaki gürlük farkı. Kapı 12, taşta 15 dB. `ot_1` 11,8'de: vuruş değil biçme, dinletmeye engel sayılmadı. Karşılaştırma: `isabet_1` 14,6, `cakis_1` 9,4.
- `tas` parçaları 142 ms'de (`tas_2` 146), `tahta` parçaları 100 ms'de başlar.
- `kirilma_2`'ye göre taş 2 dB, tahta 1 dB daha kısık ölçülür. Oyunda az kalırsa en çok 1,5 dB açılabilir.
- `ot` −27 dB: savurma −24 ölçülüyor, ot onun 3 dB altında. Tarifteki −20 savurmanın üstüne çıkardı.

### `kirilma_3` kör sınavı (23 Aralık, tek ses tek video)
Soru hepsinde aynı, ipucu yok; `temperature` 0, `max_output_tokens` 60 (500 ile tahmin soru başına 7,2 kredi, 60 ile 1,1). `ot_1` videoda 9 dB açıldı.

| Ses | Cevap | Sonuç |
|---|---|---|
| `tas_1` | "A single piece of wood is broken. It starts with a sharp crack, followed by a brief, softer splintering sound." | Kaldı: tahta |
| Birleşik an | "A single, sharp, tearing sound, like paper or fabric, followed by silence." | Kaldı |
| `tahta_1` (parça parça dizilen ilk hâli) | "A short, sharp, tearing sound, like paper or fabric, followed by a brief, softer rustle." | Kaldı |
| `govde_1` | "A short, sharp tearing sound, like paper or fabric, followed by a brief, softer rustle." | Kaldı |
| `yer_1` | "A single, sharp, tearing sound, like paper or fabric, followed by silence." | Kaldı |
| `ot_1` | "A single piece of paper is torn. It starts with a sharp rip, followed by a continuous tearing sound." | Kaldı |
| `kiymik_1` | "A single, sharp, dry, and short sound of paper being torn." | Kaldı |
| `firla_1` | "A single, sharp, tearing sound, like paper or fabric being ripped quickly." | Kaldı |

İkinci tur: taş, tahta ve yer ham kayda yakın kuruldu (yapay çatlak yok, dökülme kaynağın kendisi). Kredi dört soruya yetti:

| Ses | Cevap | Karar |
|---|---|---|
| Ham kayda yakın `tas_1` | "A single sheet of paper is torn in half, then torn again, and then again." | Kaldı, ilk hâline dönüldü |
| Birleşik an (yeni `yer_1` ile) | "A paper-like material is torn. It starts with a sharp rip, followed by a continuous tearing sound." | Kaldı |
| Ham kayda yakın `tahta_1` | "A single, sharp, loud crack, like a whip or a small firecracker." | Kaldı (tahta demedi), ama kâğıttan çıktı: yeni hâli takımda. `_2` ve `_3` aynı tarifle kuruldu, sorulmadı |
| Ham kayda yakın `yer_1` | "Paper is torn. It starts with a sharp rip, followed by a continuous tearing sound." | Kaldı, ilk hâline dönüldü |

- **Bu sınav seslerin kötü olduğunu da iyi olduğunu da göstermiyor.** Birleşik an ile `yer_1` aynı cümleyi aldı; ikisine de "sonrası sessizlik" dendi, oysa enerjinin %41'i ve %35'i ilk 120 ms'den sonra geliyor. `yer_1`'in 3 kHz üstü yalnız %1; yırtılan kâğıt tizde olur. Dinleyici kısa vuruşta kalıp cevap veriyor gibi; bu bir çıkarım, bilinen gerçek bir kayıtla sınanmadı.
- Yeni kredi harcanacaksa önce bilinen gerçek bir taş ve tahta kaydı sorulmalı. Onlar da "kâğıt" çıkarsa bu dinleyici bırakılır.
- Komut `dinlet/kirilma_3_komut.sh` (tek çalıştırma, sekiz video). Girdiler (`generation_id` → ad): `TOFum4wzbbJvFrgcRNVT` yer.mp3, `XgIg3wLlhDP85so9r9cQ` tas.mp3, `WcnHkaejkORx8qJ0GPmF` tas2.mp3, `qxjS59Jvv5ryEkg7UubW` tahta.mp3, `8Tm8KcKQocki5EsVZlaa` govde.mp3, `oaMVvxo3VJ6dtiLRGwnD` yigin.mp3, `9Wd3JvfT2u5J83R6fPN6` demir.mp3, `qdLNWjQ3sjNeF9LlcKWf` ot.mp3, `FTG10xlaEleZkCrMnsNo` agir.mp3, `UN9PnsOzGS2LBSYWMRcY` cakisham.mp3.

### `kirilma_1` ölçüleri

| Dosya | An | Süre (ms) | Gürlük (dB) | Telefonda gürlük, 300 Hz üstü (dB) | Tepe (dB) | Alt gövde, 60–250 Hz payı, ilk 100 ms (%) |
|---|---|---|---|---|---|---|
| `yer_1` | Çakışta yer çatlar | 802 | −11,4 | −12,6 | −4,0 | 30 |
| `yer_2` | Çakışta yer çatlar | 762 | −11,4 | −12,6 | −4,0 | 32 |
| `govde_1` | Çakışla ölen düşman parçalanır | 880 | −13,4 | −13,9 | −5,0 | 16 |
| `govde_2` | Çakışla ölen düşman parçalanır | 870 | −13,4 | −13,8 | −5,0 | 11 |
| `govde_3` | Çakışla ölen düşman parçalanır | 865 | −13,4 | −14,7 | −5,0 | 41 |
| `tas_1` | Kaya perdesi kırılır | 1003 | −10,4 | −11,9 | −2,5 | 43 |
| `tas_2` | Kaya perdesi kırılır | 962 | −10,4 | −12,0 | −2,5 | 41 |
| `tahta_1` | Araba tekeri, sancak direği | 517 | −12,9 | −13,5 | −3,1 | 18 |
| `tahta_2` | Araba tekeri, sancak direği | 488 | −12,9 | −13,7 | −3,1 | 16 |
| `tahta_3` | Araba tekeri, sancak direği | 549 | −12,9 | −14,0 | −3,6 | 20 |
| `kiymik_1` | 1 küçük taş, 2 kopan kıymık | 273 | −16,9 | −17,5 | −5,1 | 20 |
| `kiymik_2` | 1 küçük taş, 2 kopan kıymık | 280 | −16,9 | −17,5 | −5,2 | 9 |
| `firla_1` | Taş çırağı fırlatır | 346 | −13,9 | −14,4 | −3,6 | 17 |
| `firla_2` | Taş çırağı fırlatır | 360 | −13,9 | −15,2 | −3,9 | 22 |

### `kirilma_2` ölçüleri (yalnız değişenler)

| Dosya | Süre (ms) | Gürlük (dB) | Telefonda gürlük, 300 Hz üstü (dB) | Tepe (dB) | Alt gövde, 60–250 Hz payı, ilk 100 ms (%) |
|---|---|---|---|---|---|
| `yer_1` | 757 | −11,4 | −13,1 | −4,0 | 29 |
| `yer_2` | 752 | −11,4 | −12,8 | −4,0 | 27 |
| `govde_1` | 816 | −13,4 | −14,0 | −5,0 | 20 |
| `govde_2` | 807 | −13,4 | −14,0 | −5,0 | 12 |
| `govde_3` | 836 | −13,4 | −14,2 | −5,0 | 26 |
| `tas_1` | 1020 | −10,4 | −12,0 | −2,6 | 38 |
| `tas_2` | 962 | −10,4 | −12,1 | −2,5 | 38 |

Bağlarken (üç sürümde de aynı sayılar; `kirilma_2` ve `kirilma_3`'te en yüksek tepe −1,1 dB):
- Karşılaştırma: `isabet` −16, `cakis` −14,4 dB.
- Çakışta yer çatlarsa: `cakis` −8, `isabet` −12, `yer` −3, `govde` −5 dB; `govde` 15 ms geç. 36 bileşimin en yüksek tepesi −1,0 dB. Hepsi aynı karede çalacaksa −10, −12, −4, −7. Kısılmazsa tepe +5,2 dB olur ve ses patlar.
- Bu anda düzey rastgele oynatılmaz (bugünkü ±1 dB payı bitirir). Aynı karede birkaç düşman ölürse tek `govde` çalar.
- Dökülme dosyaların içinde: `yer` ve `govde` 120 ms'de, `tas` 50 ms'de başlar (`kirilma_3`'te 142–146 ms). `ot` savurmayla birlikte çalar, dökülmesi yok. Donma süresi değişirse yeniden kurulmalı.

## Teslim ölçüsü (her ses)
Baştaki boşluk en çok 10 ms (savurma ve hazırlıkta tepe tablodaki karede), kuyruk tablodaki süreyi geçmez. Süre, tepe ve gürlük ölçülür; kulakla dinlenmez, kararı kullanıcı verir. Davul tınısı yok.
