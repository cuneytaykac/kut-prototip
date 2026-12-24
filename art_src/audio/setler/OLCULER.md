# Kılıç sesi takımları: ölçüler (22 Aralık 2026)

Kulakla dinlenmedi, yalnız ölçüldü. Hepsi 44,1 kHz, 16 bit, tek kanal. "Gürlük" en gür 100 ms'nin kulak ağırlıklı düzeyi. "Telefonda" kalın seslerin (350 Hz altı) düştüğü hâlde gürlük kaybı; 0'a yakın olan telefonda da duyulur. `set_0` ilk turun sesleridir, ölçüsü düzeltilmedi (`savurma_3` = `savurma_1`, `isabet_3` = `isabet_1`).

Ölçü: isabet, iniş, çakışta en gür an ilk 10 ms içinde; savurma en çok 250 ms, isabet 300, hazırlık 410, iniş 700, çakış 600; tepe en çok −1 dB.

## Adım sesi: `adim_d` SEÇİLDİ (24 Aralık 2026)

Kullanıcı oyunda C ile D'yi dinledi: "D olsun". `adim_a`, `adim_b`, `adim_c` ve `set_6` silinmez.

| Takım (toprak) | Uzunluk (ms) | Enerjinin %90'ı (ms) | Kabarma (ms) | Ağırlık merkezi (Hz) | Gürlük (dB) |
|---|---|---|---|---|---|
| **`adim_d`** | 211 | 60 | 23 | 1637 | −34 |
| `adim_c` | 103 | 20 | 5 | 877 | −34 |

Tahta sesleri iki takımda aynı dosyadır; kullanıcı tahtayı beğendi, dokunulmaz. Tarif: `darbe_uret/adim_4.mjs` (kredi harcamaz).

## Son karşılaştırma: set_4 ve set_5 (23 Aralık 2026)

`set_4` kullanıcının seçimidir: savurmalar `set_2`, ötekiler `set_1` ile birebir aynı. `set_5` aynı seslerin ince ayarlısıdır; savurmaları `set_4` ile aynı dosyadır. Her hücrede önce `set_4`, sonra `set_5`. "Telefonda" 400 Hz altını duyurmayan bir hoparlörün taklididir. Kulakla dinlenmedi.

| Ses | Süre (ms) | Gürlük (dB) | Ağırlık merkezi (Hz) | 150–400 Hz payı (%) | 3–6 kHz payı (%) | 20 dB sönüş (ms) | Telefonda gürlük (dB) | Telefonda gövde (dB) | Tepe (dB) |
|---|---|---|---|---|---|---|---|---|---|
| `savurma_1` | 219 | −24,0 | 1215 | 23 | 4 | 150 | −24,8 | −7,6 | −16,5 |
| `isabet_1` | 223 | −16,0 | 3093 / 2745 | 2 / 9 | 34 / 30 | 100 | −16,1 / −16,4 | −19,1 / −13,5 | −7,1 / −6,5 |
| `isabet_2` | 209 / 203 | −16,0 | 3284 / 2943 | 3 / 6 | 36 / 31 | 100 | −16,2 / −16,4 | −18,4 / −11,3 | −5,9 / −6,1 |
| `isabet_3` | 205 / 207 | −16,0 | 3573 / 2961 | 1 / 8 | 33 / 25 | 90 | −16,1 / −16,4 | −19,8 / −12,1 | −5,8 / −6,0 |
| `inis_1` | 501 / 490 | −14,0 / −13,5 | 2080 / 1523 | 11 / 24 | 22 / 15 | 170 | −14,6 | −9,3 / −9,8 | −4,7 / −4,5 |
| `inis_2` | 531 / 521 | −14,0 / −13,5 | 2030 / 1626 | 6 / 16 | 20 / 14 | 170 / 165 | −14,4 / −14,6 | −11,7 / −10,4 | −4,6 / −4,2 |
| `cakis_1` | 438 / 439 | −14,5 / −12,0 | 759 / 683 | 16 / 24 | 3 / 1 | 145 / 190 | −16,1 / −13,6 | −8,5 / −6,1 | −5,1 / −2,7 |
| `cakis_2` | 426 / 453 | −14,5 / −12,0 | 557 / 549 | 25 | 3 / 1 | 155 / 195 | −17,0 / −14,1 | −9,7 / −6,4 | −4,0 / −2,4 |
| `hazirlik` | 410 / 480 | −21,0 / −20,4 | 1795 / 1843 | 4 / 6 | 15 | 410 / 480 | −21,2 / −20,7 | −5,1 / −5,4 | −15,1 / −13,0 |

En gür an, isabet, iniş ve çakışta ilk 5 ms içinde (iki takımda da). On isabet 270 ve 200 ms arayla dizildi: iki takımda da gürlük ve tiz birikmedi.

Hazırlık `set_5`'te 480 ms: oyunda 417 ms'de inişle kesilir. `set_4`'ün 410 ms'lik dosyası inişten 7–26 ms önce bitiyor.

## Savurma: boşa on savuruş (270 ms arayla)

Savurmalar 22 Aralık gecesi baştan kuruldu (kullanıcı en kötü sesin savurma olduğunu söyledi). Yenilerde ham kayıt yok. "Keskinlik" kaba bir tahmindir, yüksek olan daha batıcıdır. Yeni takımlarda savuruşlar üst üste binmez, gürlük de birikmez.

| Takım | En kısık isabete göre (dB) | 3–6 kHz en sivri yer (dB) | 3–6 kHz payı (%) | Baş ve son 3 ms (dB) | Keskinlik |
|---|---|---|---|---|---|
| `set_0` | −0,1 | +4,8 | 4,2–68,6 | −26,1 | 2,96 |
| `set_1` | −8,0 | +1,8 | 9,5–17,8 | −52,0 | 1,71 |
| `set_2` | −8,0 | +1,6 | 3,7–4,5 | −50,9 | 1,63 |
| `set_3` | −8,0 | +1,8 | 5,3–13,0 | −54,9 | 1,61 |

## set_0

| Ses | Süre (ms) | En gür an (ms) | Tepe (dB) | Gürlük (dB) | Telefonda (dB) | Uygun |
|---|---|---|---|---|---|---|
| `savurma_1` | 250 | 5–10 | −1,0 | −16,1 | −0,5 | evet |
| `savurma_2` | 250 | 10–15 | −1,0 | −16,1 | −0,6 | evet |
| `savurma_3` | 250 | 5–10 | −1,0 | −16,1 | −0,5 | evet |
| `isabet_1` | 300 | 50–55 | −7,3 | −16,0 | −0,8 | geç |
| `isabet_2` | 300 | 50–55 | −2,0 | −16,0 | −0,8 | geç |
| `isabet_3` | 300 | 50–55 | −7,3 | −16,0 | −0,8 | geç |
| `hazirlik` | 378 | 355–360 | −4,2 | −16,0 | −1,5 | evet |
| `inis_1` | 301 | 25–30 | −7,3 | −16,0 | −0,6 | geç |
| `inis_2` | 700 | 15–20 | −4,2 | −16,0 | −0,7 | geç |
| `cakis_1` | 459 | 10–15 | −2,5 | −16,0 | −0,7 | geç |
| `cakis_2` | 366 | 20–25 | −1,0 | −16,4 | −1,6 | geç |

## set_1

| Ses | Süre (ms) | En gür an (ms) | Tepe (dB) | Gürlük (dB) | Telefonda (dB) | Uygun |
|---|---|---|---|---|---|---|
| `savurma_1` | 196 | 45–50 | −17,1 | −24,0 | −0,8 | evet |
| `savurma_2` | 170 | 50–55 | −16,7 | −24,0 | −0,8 | evet |
| `savurma_3` | 223 | 45–50 | −16,7 | −24,0 | −1,0 | evet |
| `isabet_1` | 223 | 0–5 | −7,1 | −16,0 | −0,8 | evet |
| `isabet_2` | 209 | 0–5 | −5,9 | −16,0 | −0,9 | evet |
| `isabet_3` | 205 | 0–5 | −5,8 | −16,0 | −0,7 | evet |
| `hazirlik` | 410 | 390–395 | −15,1 | −21,0 | −1,2 | evet |
| `inis_1` | 501 | 0–5 | −4,7 | −14,0 | −1,3 | evet |
| `inis_2` | 531 | 0–5 | −4,5 | −14,0 | −1,2 | evet |
| `cakis_1` | 438 | 0–5 | −5,1 | −14,5 | −2,6 | evet |
| `cakis_2` | 426 | 0–5 | −4,0 | −14,5 | −3,6 | evet |

## set_2

| Ses | Süre (ms) | En gür an (ms) | Tepe (dB) | Gürlük (dB) | Telefonda (dB) | Uygun |
|---|---|---|---|---|---|---|
| `savurma_1` | 219 | 50–55 | −16,5 | −24,0 | −1,8 | evet |
| `savurma_2` | 194 | 45–50 | −14,7 | −24,0 | −1,9 | evet |
| `savurma_3` | 245 | 45–50 | −16,5 | −24,0 | −2,4 | evet |
| `isabet_1` | 274 | 0–5 | −5,8 | −16,0 | −2,0 | evet |
| `isabet_2` | 234 | 0–5 | −6,1 | −16,0 | −1,6 | evet |
| `isabet_3` | 260 | 0–5 | −4,7 | −16,0 | −1,6 | evet |
| `hazirlik` | 410 | 390–395 | −15,6 | −21,0 | −0,9 | evet |
| `inis_1` | 539 | 0–5 | −4,9 | −14,0 | −2,1 | evet |
| `inis_2` | 554 | 0–5 | −4,2 | −14,0 | −2,9 | evet |
| `cakis_1` | 517 | 0–5 | −4,8 | −14,5 | −2,8 | evet |
| `cakis_2` | 479 | 0–5 | −5,7 | −14,5 | −1,8 | evet |

## set_3

| Ses | Süre (ms) | En gür an (ms) | Tepe (dB) | Gürlük (dB) | Telefonda (dB) | Uygun |
|---|---|---|---|---|---|---|
| `savurma_1` | 211 | 50–55 | −17,9 | −24,0 | −1,2 | evet |
| `savurma_2` | 205 | 50–55 | −18,4 | −24,0 | −0,8 | evet |
| `savurma_3` | 229 | 50–55 | −18,5 | −24,0 | −1,2 | evet |
| `isabet_1` | 250 | 0–5 | −6,6 | −16,0 | −2,3 | evet |
| `isabet_2` | 250 | 0–5 | −6,0 | −16,0 | −2,0 | evet |
| `isabet_3` | 250 | 0–5 | −7,1 | −16,0 | −1,7 | evet |
| `hazirlik` | 410 | 380–385 | −15,7 | −21,0 | −1,2 | evet |
| `inis_1` | 329 | 0–5 | −5,8 | −14,0 | −2,6 | evet |
| `inis_2` | 349 | 0–5 | −5,1 | −14,0 | −3,5 | evet |
| `cakis_1` | 423 | 0–5 | −5,1 | −14,5 | −2,2 | evet |
| `cakis_2` | 353 | 0–5 | −3,2 | −14,5 | −4,0 | evet |

Yeniden üretme: `node takim_uret/uret.mjs`, sonra `python takim_uret/sayfa_kur.py` ve `python takim_uret/son_kur.py` (kredi harcamaz).
