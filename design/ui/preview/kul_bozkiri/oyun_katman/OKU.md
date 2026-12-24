# Kül Bozkırı: oyuna girecek katmanlar (küllü altın)

Kaynak: onaylı `h2_bozkir.png` ve beğenilen `h2_bozkir_v2.mp4`. Hepsi kodla çizildi. Resimlerde karakter, efekt ve saldırı ışığı yok.

**Ölçü:** 4 piksel = 1 birim, yani her resim oyunda `scale = 0.25`. Bütün sayılar `olculer.json` içinde; oyun onu okuyabilir.
**Önce bak:** `ornek_oda_film.mp4` (9,6 sn), `ornek_oda_uzun.png` (3840 piksel), `zemin_takimi_ornek.png` (zor biçimler), `ornek_kuru_dere.png` (oyundaki ikinci odanın ölçüsü), `denetim/dere_once_sonra.png`.

## 1. Katmanlar, arkadan öne

| Dosya | Boyut | Yatay kayma | Ufuk satırı | Hareket |
|---|---|---|---|---|
| `1_gok.png` | 1920 x 1200 | 0 | 824 | yok |
| `2_gunes.png` | 1500 x 1000 | 0,05 | 730 | dağa bağlı: merkezi dağ merkezinin 4 piksel sağında |
| `4_bulut_ufuk.png` | 2880 x 330 | 0,04 | 290 | sağa 3,33 piksel/sn (0,83 birim/sn) |
| `3_bulut_ust.png` | 3840 x 460 | 0,03 | 704 | sağa 10 piksel/sn (2,5 birim/sn) |
| `5_kul_perdesi.png` | 3840 x 690 | 0,03 | 684 | üst bulutla aynı hız |
| `6_dag.png` | 473 x 232 | 0,05 | 222 | yok |
| `7_tepeler.png` | 2880 x 130 | 0,10 | 104 | yok |
| `8_uzak_ova.png` | 2880 x 108 | 0,20 | -4 | yok |
| `9_orta_ova.png` | 3840 x 366 | 0,50 | -40 | yok |
| `6_ova_isigi.png` | 1700 x 250 | 0,05 | -4 | dağla birlikte kayar, orta ovanın üstüne çizilir; opaklığı 0,35 + 0,65 x yarık ışığı |
| `9_orta_ova_ot.png` | orta ova ile aynı | 0,50 | aynı | rüzgârla eğilir (bölüm 2) |
| arka duvar, nesneler, zemin | | 1 | | bayrak ve ot |
| `nesne/on_ot_*.png` | | 1,15 | | ot sallanması, 0,7 kat |

- **Dikey yer:** resmin üst kenarı (birim) = odanın asıl zemini - 46 - ufuk satırı / 4. Zemin 224 birimdeyse ufuk 178 birimde durur.
- **Döner şeritler:** bulutlar, perde, tepeler ve ovalar kendi genişliğinde başa sarar. Birim olarak: 2880 piksel = 720, 3840 piksel = 960.
- **Alçak zemin:** göğün üstünde 35, orta ovanın altında 55 birim pay var. Zemini 16. satırda olan odada (256 birim) göğün üstünde 4 birim açık kalır. Bir ekrandan yüksek odada gök dikeyde kameraya bağlanmalı; bu denenmedi.
- **Orta ova, yer değiştirme haritası:** `9_orta_ova_ot_boy.png` resim değildir, ekrana çizilmez.

### Dağın yarığı
Üç parça `6_dag.png` ile aynı yere konur, hale ayrı: `6_dag_yarik_isigi.png` (yanık), `6_dag_yarik_sonuk.png` (sönük), `6_dag_hale.png` (parlama).
`b` 0 ile 1 arasında: ışık = b, sönük = 1 - b, hale = 0,55 x nefes. Filmde b = 0,30 + 0,70 x nefes. Nefes yaklaşık 5 saniyede bir kabarır: 1,7 sn'de yükselir, 2,2 sn'de iner. b = 1 olunca onaylı resmin aynısıdır.

## 2. Rüzgâr
Tek formül, t saniye, X = 2π x / 3840 (x piksel), p = 2π t / 10,8:

`rüzgâr = 0,46 sin(3p - 7X) + 0,30 sin(5p - 12X + 1,3) + 0,24 sin(2p - 3X + 0,6)`

- **Ot nesneleri:** satır satır yana kayar, dibi sabit. Kayma = (0,45 + rüzgâr) x boy x 0,13 x v² (v: dipte 0, uçta 1). Tam piksele yuvarlanır.
- **Orta ovanın otu:** `boy = harita x 255 / 8` pikselin dibe uzaklığı. Kayma = 4,2 x (boy / 30)^1,5 x (0,35 + 0,65 rüzgâr); o kadar soldan okunur.
- **Bayrak bezi:** 12 kare, 100 ms, döngü 1,2 sn.
- **Uçan kül:** parçacık; sağa 46-120 piksel/sn, 2-3 piksel, `#fff3c4 #f0d692 #d6b876 #a9a37e`.

## 3. Zemin takımı
`zemin/zemin_acik.png` güneş gören yar, `zemin/zemin_koyu.png` toprağın altı. İkisinin yerleşimi aynıdır. `zemin/arka_yar.png` çukurun ve derenin arka duvarı.
Doku 32 x 4 hücrede bir döner: sütun = hücre x mod 32, satır = hücre y mod 4. Çalışan örnek: `araclar/dose.js`.

| Parça | Yer | Boyut | Hücre köşesine kayma |
|---|---|---|---|
| `dolgu` | 0, 0 | 2048 x 256 | [0, 0] |
| `ust` | 0, 256 | 2048 x 64 | [0, 0] |
| `ust_catlak` | 0, 320 | 2048 x 64 | [0, 0] |
| `sol` | 0, 440 | 56 x 256 | [-12, 0] |
| `sag` | 64, 440 | 56 x 256 | [-44, 0] |
| `alt` | 0, 384 | 2048 x 52 | [0, -40] |
| `dudak_sol_1` | 128, 440 | 34 x 64 | [-12, 0] |
| `dudak_sol_2` | 166, 440 | 34 x 64 | [-12, 0] |
| `dudak_sol_3` | 204, 440 | 34 x 64 | [-12, 0] |
| `dudak_sag_1` | 242, 440 | 34 x 64 | [-22, 0] |
| `dudak_sag_2` | 280, 440 | 34 x 64 | [-22, 0] |
| `dudak_sag_3` | 318, 440 | 34 x 64 | [-22, 0] |
| `kose_sol_1` | 356, 440 | 84 x 44 | [-8, -29] |
| `kose_sol_2` | 444, 440 | 84 x 44 | [-8, -29] |
| `kose_sag_1` | 532, 440 | 84 x 44 | [-76, -29] |
| `kose_sag_2` | 620, 440 | 84 x 44 | [-76, -29] |

`sol`, `dudak_sol` ve `kose_sol` kaymaları hücrenin sol kenarına; `sag` olanlar sağ kenarına; `alt` alt kenarına göredir.

**Diziliş sırası**
1. Boşlukta (yalnız zemin satırının altında) arka duvar. Yandaki dolu hücrenin altına 16 piksel girer. Üstüne `arka_dudak`.
2. Dolu hücreye `dolgu`. Açık kenardan içeri çekilir: yan 14, üst 8, alt 16 piksel. Böylece düz hücre kenarı görünmez.
3. Açık yana `sol` / `sag` (üst açıksa 8, alt açıksa 16 piksel kırpılır), açık alta `alt` (açık yandan 6 piksel içeride).
4. Açık üste `ust` (kuru dere tabanında `ust_catlak`), uçlarına `dudak` (3 çeşit).
5. Duvarın dibine `kose` (2 çeşit): yığılmış kül.

**Açık mı, koyu mu:** ikisi üst üste çizilir, koyunun opaklığı satır köşesine göre değişir: asıl zeminden 2 satır yukarıda 0, 1 satır yukarıda 0,2, zeminde 0,75, altında 1. Üst örtü, dudak ve köşe hep açık takımdan alınır.
**Derinlik:** toprağın içine indikçe `#081322` rengine karışır: 2 hücrede %10, 3'te %20, 4'te %28.
**Dipsiz çukur:** arka duvar `#050b16` rengine karışır, zeminde %80, bir satır altta %93.
**Kuru derenin duvarı (`arka_yar.png`):** gölge ve koyulaşma resmin içinde, ayrıca koyultma. Resim oyunun bugünkü döşeme kuralına göre kaydırıldı: derenin üst kenarı resmin 192. satırı, tabanı 191. satırı. Bu, üst kenarı 11. satırda (176 birim) olan 64 birim derinlikteki odaya uyar; 4 satır aşağı ya da yukarı kayan dere de uyar (7., 15. satır).
Başka yükseklikte dere açılırsa gölge yanlış yere düşer. Çözüm: duvar dünyaya göre değil derenin üstüne göre döşenir (resim satırı = derinlik + 192, 256'da başa sarar). 64 birimden derin dere için yeni resim gerekir.
**Kuru derenin tabanı (`ust_catlak`):** ilk satırdan başlayarak dolu; duvarla arasında ova görünmez.
**Çarpışma:** çizim hücre kenarından en çok 12 piksel (3 birim) taşar ya da girer. Çarpışma kutusu hücrede kalsın.

## 4. Nesneler
`yer`: resmin içinde zemine değen nokta (sol üstten, piksel). Zeminin üst kenarından 3 piksel aşağı konursa oturmuş görünür (ot 4 piksel). Nesneler zeminin arkasına, ot önüne çizilir.

| Dosya | Boyut | yer | Not |
|---|---|---|---|
| `bayrak_direk.png` | 36 x 285 | 6, 285 | bez ayrı |
| `bayrak_bez.png` | 2628 x 122 | -9, 282 | 12 kare, kare [219, 122], 100 ms; `yer` direğin dibiyle aynı nokta |
| `balbal_1.png` | 131 x 208 | 68, 201 |  |
| `balbal_2.png` | 108 x 182 | 50, 175 |  |
| `balbal_uzak.png` | 47 x 48 | 25, 48 | uzak ovaya, kayma 0,24 |
| `kagni_tekeri.png` | 196 x 130 | 98, 121 | soğuk gri ahşap, sol yanı küle gömülü |
| `kul_yigini_1.png` | 168 x 31 | 84, 24 |  |
| `kul_yigini_2.png` | 92 x 19 | 46, 12 |  |
| `ot_1.png` | 47 x 14 | 17, 13 | sallanır |
| `ot_2.png` | 69 x 28 | 28, 27 | sallanır |
| `ot_3.png` | 95 x 36 | 43, 35 | sallanır |
| `ot_4.png` | 73 x 50 | 18, 49 | sallanır |
| `ot_5.png` | 149 x 30 | 71, 29 | sallanır |
| `catlak_tas_1.png` | 155 x 75 | 77, 67 |  |
| `catlak_tas_2.png` | 109 x 51 | 58, 43 |  |
| `catlak_tas_3.png` | 96 x 96 | 42, 88 |  |
| `cakil_1.png` | 15 x 11 | 8, 9 |  |
| `cakil_2.png` | 24 x 14 | 13, 12 |  |
| `cakil_3.png` | 14 x 9 | 7, 7 |  |
| `cakil_4.png` | 33 x 17 | 17, 15 |  |
| `kok_1.png` | 109 x 121 | 31, 7 | yer = üst uç, yarın üst kenarına asılır |
| `kok_2.png` | 132 x 118 | 9, 66 | yer = sol uç, yar yüzünden çıkar; çevrilebilir |
| `kok_3.png` | 244 x 40 | 124, 31 |  |
| `on_ot_1.png` | 128 x 88 | 50, 87 | ön plan |
| `on_ot_2.png` | 114 x 69 | 35, 68 | ön plan |
| `on_ot_3.png` | 176 x 75 | 75, 74 | ön plan |

**Ön plan otu:** ucu zemin çizgisinin altında kalmalı (örnek odada 100 piksel altında). Çukurun ve derenin önüne konmaz: çukur a ile b arasındaysa `a` ile `1,15 x b` arasına ot koyma.

## 5. Denetim (`denetim/olcum.txt`)

| Soru | Sonuç |
|---|---|
| Şerit dikişi | Yedi şeridin hepsi temiz. Kaya dolgusunda ölçüm ince doku farkı gördü; 4 kat büyütülüp bakıldı, çizgi seçilmiyor |
| Zeminde delik | Örnek oda ve 6 rastgele biçim: 0 |
| Tekrar | Tepeler ve ovalar 3840 piksellik odada hiç başa sarmaz. Zemin dokusu 2048 pikselde döner, aynı ekranda iki kopya görünmez |
| Gri ton, çırak | Çevresinden 31-33 puan koyu |
| Gri ton, Körmös | Çevresinden 24-26 puan koyu |
| Gri ton, zemin | Basılan kenar ovadan 26 puan açık, toprak ovadan 36 puan koyu |
| Dere duvarının önünde | Çırak 27, Körmös 19 puan koyu |
| Dere duvarının sakinliği | Dövüş hizasında açıklık dalgalanması 6; baş üstünde 11 |
| Ovanın sakinliği | Açıklık dalgalanması 9-11; onaylı sahnede 12 |
| Saldırı turkuazı, ovada | Açıklık farkı 16, toplam fark 56 |
| Ateş turuncusu, ovada | Açıklık farkı 16, toplam fark 64 |
| İkisi, gök önünde | Açıklık farkı 8-9, toplam fark 53-60 |

**Efekt önerisi:** arka plan sakinleşmesin, efekt güçlensin. İki renk de ovadan rengiyle iyi ayrılıyor ama açıklıkları yakın; en zor yerlerde fark 1-2 puana iniyor. Parlak çekirdek ve 3 piksellik koyu dış çizgi (`#0a1622`) bunu çözer. Örnek: `denetim/efekt_onerisi.png` (solda düz renk, sağda öneri, altta gri hâli).

## 6. Kodlama'nın bilmesi gerekenler
- `design/` klasörünü Godot görmez. Seçilen PNG'ler `assets/` altına kopyalanmalı.
- **3 kat pencere (1440 x 810):** 1 resim pikseli 0,75 ekran pikseline düşer. Süzgeç `nearest` kalırsa gökte kareli desen oluşur. Arka plan katmanlarında `linear` süzgeç düzeltiyor. 4 katta (1920 x 1080) sorun yok.
- LDtk yükleyicisi yalnız Collision katmanını okuyor, kayan arka plan da yok. İkisi de yeni iş.
- Kuru derenin ve dipsiz çukurun yeri Collision'dan anlaşılmaz; haritada ayrı işaret gerekir.
- Açılmış hâlde bütün resimler yaklaşık 73 MB yer tutar. Zayıf bilgisayarda kare hızı ölçülmedi.
- En büyük resim 3840 piksel geniş.

## 7. Zayıf yanlar
- Körmös dere duvarının önünde 19 puan ayrılıyor; ovada 24-26. Gri teni gri toprağa yakın.
- Havada duran parçanın alt köşeleri biraz köşeli.
- Turkuaz ve ateş, gök önünde zıplarken en zayıf: açıklık farkı 8-9. Dere duvarında 18-19, ovada 16.
- Diz çökmüş savaşçılar bu takımda yok; üçüncü oda için ayrı iş.
- Filmde karakterin gölgesi yok, oyunun kendi kareleri olduğu gibi kullanıldı. Film oyundan çekilmedi, aynı kuralla kodla kuruldu.

## 8. Yeniden çizmek
`araclar/` içinde sırayla: `KUT_GENIS=1920 node katman.js`, `node zemin.js`, `node nesne.js`, `node oda.js uzun <dosya>`, `node oda.js dere <dosya>`, `node oda.js 0-287 <klasör>`, `python denetle.py <klasör>`.

## 9. Değişiklik, 23 Aralık (ikinci tur)
Değişen oyun dosyaları: `zemin/arka_yar.png`, `zemin/zemin_acik.png` ve `zemin/zemin_koyu.png` (yalnız `ust_catlak`), `nesne/kagni_tekeri.png`, `olculer.json` (yalnız `arka_ust_satir` eklendi). Ad, boyut ve yere değen noktalar aynı. Dere `araclar/dere.js` ile çizilir.
