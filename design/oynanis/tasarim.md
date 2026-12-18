# Oynanış tasarımı: kızan silah

18 Aralık 2026, üçüncü sürüm: kalkan kalktı. Dayandığı hikâye: [hikaye-demirci.md](../story/hikaye-demirci.md). Kararlar: [kararlar.md](kararlar.md). Sayılar başlangıç değeridir ve bugünkü ölçüyle yazıldı (1 kare = 16 px). Yalnız ısı denemesi kutularla oynandı, o da kalkanlı hâliyle; kalkansız hâli robotla ölçüldü. **Denemedeki** diye işaretli sayılar oradan gelir ve kesin değildir; kalanı denenmedi. Ölçü: his. Her kuralın yanında oyuncunun ne gördüğü ve duyduğu yazılı.

## 1. Bir koşu

**Ocakta.** Eğri kılıcın örste duruyor. Geçen inişten getirdiğin demirle bir dal dövüyorsun: kombonun son vuruşu artık ileri bir dalga yolluyor. Bu kalıcı. Direkten bir Töz seçiyorsun: Kurt Tözü, atıldığın yerde gölgen kalacak. İniyorsun.

**İlk oda.** Kılıç soğuk ve gri, vuruşlar tok ses veriyor. İki körmös geliyor. Biri siniyor, üstüne atılıyor; dash'le içinden geçip arkasına dönüyorsun. Üç vuruş, kılıç turuncu. Öbürünün üstünden zıplıyorsun; iki kombo daha, ikincisi bitmeden körük sesi, kılıç beyaz. **Akkor.** Altı saniyen var; her vuruş daha sert, dash'in de artık kesiyor.

**Ödül.** Kurtardığın can kılıcına boyunun damgasını kazıyor: Od. Artık akkorken vurduğun tutuşuyor. Dört oda sonra Yel damgası geliyor. İkisi yan yana: dalgan geçtiği yeri yakıyor.

**Karar.** Seçkin bir düşman, akkor süren üç saniye. Vuruşu basılı tutuyorsun: **su verme**. Bütün ısı tek darbede boşalıyor, buhar tıslıyor, kılıç kararıyor. Yeniden ısıtman gerek.

**Ölünce.** Ocakta uyanıyorsun. Damgalar silinmiş, Töz direğe dönmüş. Getirdiğin demir ve dövdüğün dal duruyor.

## 2. Büyüme kuralları

Sayılar tavan değil, başlangıç paketidir.

| | İlk deneme | 1. bölge | Tam oyun, üç bölge (hedef tahmin) |
|---|---|---|---|
| Silah | 1 | 3 | 8–10 |
| Silah dalı | 0 | Silah başına 7 | Silah başına 7–10 |
| Töz | 0 | 5 | 12–15 |
| Damga / birleşim | 0 | 8 / 5 | 30 / 20 |
| Düşman | 1 | 6 + kalfa | 20 + kalfalar |
| Boss | 0 | 1 | 3 |
| Oda | Test odası | 16–20 | 50–60 |
| Koşu | – | 15–20 dk | 40–50 dk |

**Hiç değişmeyenler:** Koşuya tek silahla inilir, ocakta seçilir. Kalıcı her açılım demirle alınır. Silahı yalnız isabet ısıtır. Savunma dash, zıplama, eğilme ve kaymadır; kaçmanın ödülü yoktur. Hiçbir hareket oyuncuyu yerinde bekletmez. Damgalar yalnız ısıyla uyanır. Akkoru su verme harcar. Mor saldırıya dash yetmez. Yeni içerik yeni tuş istemez.

| Yeni | Yanıtlaması gerekenler |
|---|---|
| Silah | Nasıl ısınır (hızlı ve az mı, yavaş ve çok mu)? Akkor vuruşu ve su vermesi nasıl görünür? Zayıf yanı? Hangi tutuş ailesi? |
| Silah dalı | Hangi yeni vuruşu ya da biçimi verir? Sayı artırıyorsa reddedilir |
| Töz | Oyuncunun hangi tek hareketini değiştirir? |
| Damga | Uyanınca ne görünür? Su vermede ne yapar? Hangi damgayla birleşir? |
| Düşman | Nasıl kaçılır? Kaçınca nasıl cezalandırılır? Isıya ne yapar? Kiminle iyi soru sorar? |
| Boss | Isıyı nasıl sınar? Hangi üç ayrı kaçışı ister? |
| Bölge | Isıya getirdiği kural ne? |

**Çeşit artınca nerede sıkar, neyle tazelenir:** Silahlar aynı hızda ısınırsa benzeşir; her silahın ısınma biçimi ayrı olmalı (yay tam gerilince, kargı uçtan vurunca çok ısıtır). Düşmanlar kaçış yollarını tüketince ısıya verdikleri tepkiyle ayrılır: silahı soğutan, akkordan kaçan, yalnız akkorda yaralanan. Bölgeler ısıya kural ekler: Gözyaşı Gölü'nde suya değen silah soğur, Demir Kazanlar'da ortam ısıtır ama akkor kısa sürer (öneri).

## 3. Ana hareket: ısıt, döv, su ver

Silahın üç hâli var. Gösterge yok; ısı kılıcın renginden ve sesten okunur.

| Hâl | Isı | Görünen ve duyulan | Ne verir |
|---|---|---|---|
| Soğuk | 0–39 | Gri kılıç, tok ses | Düz vuruş |
| Kızıl | 40–99 | Uçtan kabzaya kızaran kılıç, çınlama, az kıvılcım | Kombonun son vuruşu damgaları uyandırır |
| Akkor | 100, sonra 6 sn | Körük sesi, kısa donma, beyaz-sarı kılıç, her vuruşta kıvılcım yağmuru | Her vuruş +1 hasar verir, zırhı keser, damgaları uyandırır |

**Isıtan ve soğutan**

| Olay | Isı |
|---|---|
| Kombonun 1. ve 2. vuruşu | +12 (denemedeki) |
| Havada ve aşağı vuruş | +12 |
| Kombonun 3. vuruşu | +18 (denemedeki) |
| Ağır vuruş | +27 (denemedeki) |
| 2,5 sn isabet yok | saniyede −12 (denemedeki) |
| Darbe yemek | −30; akkorken −2 sn |
| Dash, zıplama, kıl payı kaçış | Değişmez |

**Akkorken iki şey daha açılır:**

1. **Dash keser.** İçinden geçtiğin her düşman 1 hasar alır ve damgalar uyanır. Soğukken dash yalnız kaçıştır.
2. **Su verme açılır (kesin değil, denemede karar verilecek).** Vuruşu basılı tut (0,35 sn): geniş tek darbe, hasarı 3 + kalan her saniye için 1. Kazılı her damganın büyük etkisi çıkar. Buhar tıslar, ekran bir an ağarır, kılıç koyu maviye döner.

Akkorun sersemletme etkisi kalkanla gitti, yerine bir şey koymadım. Akkor zaten her vuruşu güçlendiriyor, zırhı kesiyor, damgaları uyandırıyor; bir etki daha eklemek hem okunmasını zorlaştırır hem düşmanı durdurup akışı keser.

**Karar:** Erken su verirsen büyük tek darbe alırsın, geç verirsen akkor vuruşlarını kullanmış ama küçük darbe almış olursun. Hiç vermezsen silah kararır ve ısı sıfıra düşer; su verdiysen 40'tan, kızıl başlarsın. Son 1,5 saniyede kılıç titreşir.

**Neden kombo sayacı değil:**
- Harcanır. Sayaç yalnız birikir; burada "şimdi mi, sonra mı" kararı var.
- İki yoldan dolar: hızlı kombo ya da tek ağır vuruş. Hangisi, düşmanın bıraktığı açıklığa bağlı.
- Odaya yayılır. Isı düşmandan düşmana taşınır; 2,5 sn içinde yeni birine yetişmen gerekir, bu da dash'e iş verir.
- Vurulunca sıfırlanmaz, bir basamak düşer. Kötü giden dövüş büsbütün çökmez.

**Hız (denemedeki değerler, kesin değil; robot ölçtü, his ölçülmedi):** Bir kombo 42 ısı verir, üçüncü kombo bitmeden akkor olunur. Hiç darbe yemeyen oyuncu tek körmösle yaklaşık 9,5 saniyede, üç körmösle 8,3 saniyede akkor olur; sürenin %37–43'ü akkor geçer. Hedefim üçte birdi. Gerçek oyuncu darbe yiyip soğuyacağı için sayıyı şimdi düşürmüyorum, oynayınca bakılacak.

## 4. Tuşlar

| Hareket | Klavye / fare | Kol | Durum |
|---|---|---|---|
| Yürü | A D, ok tuşları | Sol çubuk | Var |
| Zıpla | Boşluk | A | Var |
| Vur; basılı tut: ağır vuruş, akkorken su verme | J, sol fare | X | Var |
| Dash (atıl); eğikken kay | K, Shift | B | Var; kayma yeni |
| Eğil (yerde), aşağı vur (havada) | S, aşağı ok | Sol çubuk aşağı | Yeni |
| Etkileşim | E | Y | Var |
| Boşta | Q, L, sağ fare | LT, LB | Yatıştırma ve kalkan kalktı |

Su verme, eski Kut Hamlesi'nin yerini aldı; ayrı tuş yok. Boşalan tuşlara iş vermiyorum; oyuncu dört eylem tuşuyla (zıpla, vur, dash, aşağı) bütün dövüşü yapar. Çift basışla atılma ayarlardan kapatılabilmeli.

## 5. Öteki hareketler

**Savunma:** Kalkan, blok ve parry yok. Her saldırının kaçışı, karşındakinin duruşundan okunur.

| Kaçış | Neye yarar | Sınırı |
|---|---|---|
| İçinden dash | 72 px, 0,16 sn; sürerken darbe almazsın | Biter bitmez korumasızsın, 0,45 sn yenisi yok |
| Üstünden zıplama | Yerden giden saldırı | 48 px; yükseği aşmaz |
| Altından eğilme ya da kayma | Belden yukarı geçen saldırı | Yerden gideni geçmez |
| Menzil dışı kalma | Kalan, yayılan saldırı | Yer bırakır, vurmak için dönmen gerekir |

**İşaret rengi iki tane:** *Turkuaz*, dash içinden geçer. *Mor*, saldırı dash'ten uzun sürer ya da geniştir; zıpla, kay ya da uzaklaş. Renk "dash yeter mi"yi, duruş "nereden"i söyler.

**Akıcılık (denemede var):**
- Dash vuruşu her an keser.
- Vururken basılan zıplama, toparlanma başlayınca çıkar; toparlanırken yürünür.
- Dash sırasında basılan vuruş, dash biter bitmez çıkar.
- Ağır vuruş ve su verme toplanırken yürünür ve zıplanır.

**Vuruşlar**

| Vuruş | Nasıl | Hasar | İşi |
|---|---|---|---|
| Kombo | Vur ×3 | 1, 1, 2 | Temel ısıtma |
| Dash kesiği | Dash'ten hemen sonra vur | 1 | Hızlı giriş |
| Havada vuruş | Havada vur | 1 | Uçana yetişir |
| Aşağı vuruş | Havada aşağı + vur | 1 | Düşmandan sekersin, hava dash'in yenilenir |
| Ağır vuruş | Basılı tut, 0,35 sn | 3 | Zırh kırar, çok ısıtır |

Tuşa basınca ilk vuruş beklemeden çıkar; tuş hâlâ basılıysa ağır vuruş toplanır.

**Eğilme ve kayma:** Yerde aşağıyı basılı tut. Boy 30 px yerine 22 px, hız %50; alçak geçit 24 px. Tavan alçaksa kalkamazsın, vuramazsın. Eğikken dash alçaktan kaymaya döner; akkorken kayma da keser. Eğilirken de yürünür, durmak gerekmez.

## 6. Silah ağacı, Töz, Damga, Erlik teklifleri

Üç katman, üç ayrı soru:

| | Ne | Ne zaman | Neyi değiştirir |
|---|---|---|---|
| Silah ağacı | Ocakta, demirle | Kalıcı | Silahın vuruşlarını ve biçimini |
| Töz | Ata ruhu, bir tane | Koşu başında | Senin hareketini |
| Damga | Silaha kazınır | Koşuda, oda ödülü | Vuruşun etkisini |

**Silah ağacı kalıbı:** Her silahın gövdesi (temel vuruşları) ve üç kolu vardır: vuruş, biçim, ısı. Ayrıca damga yuvaları. Biçim dallarından aynı anda biri takılıdır, ocakta değiştirilir.

**Örnek, eğri kılıç:**

| Kol | Dal | Ne verir |
|---|---|---|
| Vuruş | Yankı | Son vuruş kısa bir dalga yollar |
| Vuruş | Dönüş kesiği | Dash'ten sonraki vuruş kendiliğinden arkanda kalan düşmana döner |
| Vuruş | Savuran | Ağır vuruş hafif düşmanı uçurur, çarptığı da devrilir |
| Biçim | Uzun ağız | Menzil uzar, ilk vuruş yavaşlar |
| Biçim | Çifte ağız | İkinci vuruş arkanı da keser, menzil kısalır |
| Isı | Kor oluğu | Akkor kendiliğinden biterse ısı sıfıra değil 40'a düşer |
| Yuva | Üçüncü damga yuvası | Başlangıçta iki yuva vardır |

**Töz'ler (5):** Adlar taslak, kaynakları denetlenmedi.

| Töz | Hareket | Ne değişir |
|---|---|---|
| Kurt | Dash | Dash attığın yerde gölgen kalır, düşmanlar 1 sn ona saldırır |
| At | Dash | İki dash hakkı; düşman öldürünce biri yenilenir |
| Boğa | Ağır vuruş | Ağır vuruşla omuz atıp 48 px ileri gidersin, önündekileri itersin |
| Kartal | Zıplama | İkinci zıplama; aşağı vuruş yere inince halka dalga |
| Geyik | Kayma | Kayma uzar, değdiğini devirir |

*Devrilmek:* düşman 0,6 sn yerde kalır, saldıramaz. Ek hasar almaz; boss devrilmez.

**Damgalar (8):** Kızılda son vuruşta, akkorda her vuruşta uyanır. Adlar taslak; boy adları hikâye işi.

| Damga | Uyanınca | Su vermede |
|---|---|---|
| Od | Vurulan tutuşur | Önünde ateş yayı kalır |
| Yel | Vuruş ileri bir kesik yollar | Kesik bütün odayı geçer |
| Kırağı | Vurulan yavaşlar | Çevredekiler donar |
| Çakın | Vuruş yakındaki bir düşmana sıçrar | Hepsine sıçrar |
| Kanca | Hafif düşman sana çekilir | Hepsi önüne toplanır |
| Yarık | Son vuruş yerde ilerleyen yarık açar | Yarık iki yöne gider |
| Tokmak | Vurulan geri savrulur | Çevredekiler devrilir |
| Can | Akkorken ilk öldürdüğün 1 can verir (odada bir kez) | Etkisi yok |

**Birleşimler (5):** Od + Yel = kesik geçtiği yeri yakar. Od + Kırağı = buhar bulutu, içindeki düşman ıskalar. Çakın + Kanca = sıçradığı düşmanları birbirine çeker. Kırağı + Yarık = donmuş düşman yarıkla kırılır. Yel + Çakın = kesik her değdiğinde sıçrar.

**Eski on Töz nereye gitti:**

| Eski | Yeni yeri |
|---|---|
| Ruh Fısıltısı, Yel Adımı, Pençe | Töz: Kurt, At, Kartal |
| Kıvılcım Çırağı, Sis Kancası, Çatlak Kıran | Damga: Çakın, Kanca, Yarık |
| Yankı, Savuran | Kılıç dalı |
| Kor İzi | Kalktı; akkor dash aynı işi görüyor |
| Ocak Nefesi | Kalktı; Boğa'nın yeni hareketiyle bağı kalmadı |

**Erlik teklifleri (Kara İz'in yerine):** Kendiliğinden dolan hiçbir ceza göstergesi yok. Silah yükseltmek hiçbir zaman cezalandırmaz, zorluğu da değiştirmez. Bunun yerine Erlik arada bir pazarlık eder: bir yanda kazanç, bir yanda bedel, ikisi de açık yazılı. İstersen alırsın, istemezsen bedelsiz geçersin.

| Teklif | Kazanç | Bedel |
|---|---|---|
| Kalfanın damgası | Üç damgadan birini seç | Sonraki dövüş odasında fazladan bir kalfa |
| Demir payı | 6 demir, ikinci dalgayı yenince senin | Sonraki dövüş odasına ikinci bir dalga gelir |
| Can avansı | Canın dolar | Sonraki 2 odada şifa çıkmaz |
| Hazır ateş | Sonraki 2 odaya akkor girersin | O odalarda birer düşman fazla |
| Uzun ateş | 3 oda boyunca akkor 9 sn | Aynı 3 odada tek darbe akkoru söndürür |
| Üçüncü yuva | Bu koşuda bir damga yuvası daha | Seçtiğin bir damga 2 oda uyur |
| Takas | Bir damganı istediğinle değiştir | Sonraki oda ödülü çıkmaz |

- **Kaç tane:** Koşuda en çok 2: biri bir ödül odasında, biri ara ocakta.
- **Üst üste:** Aynı anda tek teklif sürer; bedeli bitmeden yenisi sunulmaz.
- **Sınır:** Bedel en çok 3 oda sürer, boss odasına taşınmaz, can ya da demir silmez. Bitene kadar ekranda küçük bir işaret ve kalan oda sayısı durur.
- **Koşul:** Bedelin ödeneceği oda kalmadıysa o teklif çıkmaz.
- **Defter:** Aldığın teklifler ve dövdüğün dallar yalnız hikâyede anılır; oyunu etkilemez.

**Koda not:** Bugünkü Kara İz göstergesi, üç düzeyi, HUD'daki çubuğu ve yatıştırma kalkar. Dokunduğu yerler: birikinti ve dokunuş (yalnız can götürür), boss saldırıları, Sapma Odası'nın saniyede birikmesi, Küçük İye (yerine köz gelir).

### Ekonomi

İki birim var, üçüncüsü yok. Sayılar başlangıç önerisidir, **denenmedi**.

| | Demir | Kıvılcım |
|---|---|---|
| Ömrü | Kalıcı; ölünce hepsi kalır | Koşuluk; ölünce gider |
| Nereden | Demir kapısı 3, kalfa 3, Sapma 4, boss 12 | Her düşman 3–5 (bugünkü gibi), kıvılcım kapısı 10 |
| Koşu başına | Yarıda ölünce 5–8, boss yenilince yaklaşık 25 | Yaklaşık 60; yarısı ara ocağa kadar |
| Nereye | Yalnız ocakta: silah dalı ve yeni silah kalıbı | Ara ocakta ve ödül odasındaki tezgâhta |

| Demirle | Fiyat | Kıvılcımla | Fiyat |
|---|---|---|---|
| Bir silahın 1–2. dalı | 6 | Şifa, 2 can | 12 |
| 3–4. dalı | 10 | Üç damgadan birini seç | 25 |
| 5–6. dalı | 14 | Sunulan damgaları yenile | 6 |
| 7. dalı | 20 | | |
| Yeni silah kalıbı | 25 | | |

Fiyatı dalın kaçıncı alındığı belirler, sıra serbesttir. İlk koşuda ölen oyuncu bile bir dal dövebilmeli. Bir silahın tamamı 80, 1. bölgenin üç silahı kalıplarıyla 290 demir; koşu ortalaması 14 olursa yaklaşık 20 koşu. Ara ocakta eldeki 30 kıvılcım ya bir damgaya ya iki şifaya yeter; seçim budur.

**Boss ödülü:** 12 demir, ilk yenişte 24. Ayrıca can dolar, üç damgadan biri seçilir ve sonraki bölgenin yolu açılır. Uyanan kişiler ocakta durur ve konuşur, hiçbir şey açmaz.

**Erlik teklifleriyle bağı:** Tezgâhta bedel kıvılcımdır, Erlik'te risk; kıvılcımı yetmeyen oyuncunun ikinci yolu tekliftir ve teklif hiçbir zaman kıvılcım istemez.

**Koda not:** Kut Özü, 20 Özlük Ocak ağacı, ölünce taşınan kıvılcım payı ve Ocak harlama bedeli kalkar.

## 7. Düşmanlar

| Düşman | Saldırısı | Nasıl kaçılır | Nasıl cezalandırılır | Isıya ne yapar |
|---|---|---|---|---|
| Körmös (bugün Sis Kurdu) | 0,45 sn siner, düz atılır; turkuaz | İçinden dash (ya da üstünden zıplama). Geriye dash kurtarmaz | Toparlanırken arkasından kombo | Temel ısıtan |
| Albastı (bugün Kara İz Gölgesi) | Çevresinde büyüyen sis; mor. Yere cüruf bırakır, basmak 1 can | Menzil dışı kal | Sis sönünce cürufun üstünden zıplayıp gir | Akkor silahtan kaçar, uzaktan atar |
| Demir Gömlekli (yeni) | Balyozu yere vurur, geniş yer dalgası; mor | Üstünden zıpla | Balyoz saplıyken ağır vuruş; zırhını yalnız ağır ya da akkor keser | Soğukken zor, akkorken kolay |
| Cüruf Atan (yeni) | Göğüs hizasında art arda iki atış; arası dash beklemesinden kısa | Altından kay ya da eğilerek yürü | Yeniden doldururken yanına gir | Uzak durur, silahını soğutur |
| Obur (yeni) | Alçaktan dalar, hemen dönüp bir daha dalar | Dalışta üstünden zıpla | Havadayken aşağı vur, üstünden sek | Yakalarsa ısıyı sıfırlar |
| Çırak körmösler, 3–4 (yeni) | Sırayla, iki yandan dürter | Koşup hepsini bir yanına topla | Toplu kombo, akkor dash | Çok isabet, hızlı ısıtır |
| Kalfa (seçkin) | Bir türün kızgın hâli; ikinci saldırısı başka türün kaçışını ister, mordur | İki kaçış art arda | İkinci saldırıdan sonra | Uzun açıklık, tam kombo |

Dash yalnız Körmös'te tek başına yeter. Öbürlerinde yetmemesi renk süsü değil, süre ve biçimden gelir: saldırı 0,16 saniyeden uzundur, geniştir ya da ikincisi dash beklemesine denk gelir.

Albastı ve Obur adları hikâyeden; bedenleri ve davranışları bizim. Öbürleri uydurma.

**Karışım kuralı:** Bir odada en çok 2 tür ve 3–6 düşman; aynı anda en çok 2'si saldırır. İkisi ayrı kaçış ister.

| İkili | Sorduğu soru |
|---|---|
| Körmös + Albastı | İçinden dash atarsam nereye düşerim, cürufa mı? |
| Demir Gömlekli + çıraklar | Çıraklarla ısınıp zırhı akkorla mı keseyim, ağır vuruşu mu toplayayım? |
| Cüruf Atan + Obur | Altından mı, üstünden mi? |
| Körmös + Obur | Dash'i Körmös'e harcarsam Obur'a ne kalır? |

**Boss: Aldaçı.** Koddaki Orman İyesi'nin dövüşü ona devredilir: uyuyan dev yerine can almaya gelen elçi. Üç saldırı, üç kaçış:

| Saldırı | Kaçış | Bugünkü karşılığı |
|---|---|---|
| Kement, bel hizasında savrulur; mor | Altından kay | Kök süpürme; 0–14 px'ten 24 px ve yukarısına çıkar |
| Yere vuruş, iki yana dalga; mor | Üstünden zıpla | Aynı; dalga 16 px'ten yaklaşık 100 px'e uzar, yoksa dash geçer |
| Can kapma, üstüne atılır; turkuaz | İçinden dash | Yeni, 2. yarıda gelir |

Her saldırıdan sonra 1,3–1,5 sn açık kalır; bir kombo sığar. Katman, topladığı canların zırhıdır ve yalnız açıklıkta kırılır. Akkor vuruş iki katman kırar, su verme kalan saniye kadar. Devrilmez.

**Isı boss'ta nasıl korunur:** İki açıklığın arası 1,9–2,05 sn, soğuma 2,5 saniyede başlıyor. Her açıklıkta vuran oyuncunun silahı neredeyse hiç soğumaz; kaçıran soğur. Ek kural gerekmiyor (hesap, denenmedi).

Bugünkü "E ile arındır" adımı kalkar: katman bitince son vuruş topladığı canları salar. Katman 12'den 20'ye çıkmalı; yine de hatasız oyuncuda dövüş yarım dakikadan kısa sürer, sayı boss yapılırken artabilir.

## 8. Odalar ve koşu

- **Sıra:** Ocak (sabit) → 4–5 oda → ara ocak → 4–5 oda → boss.
- **1. bölgenin havuzu 16 odayla başlar:** 8 dövüş, 3 engel (eğilme, kayma, zıplama), 2 ödül, 2 kalfa, 1 Sapma. Her dövüş odasının 3 dizilimi olur.
- Dövüş odasında kapı, düşmanlar bitince açılır.
- **Ödüller:** damga (koşuda 3–4 tane), kıvılcım, demir, köz. Bazen iki kapı çıkar, üstünde ödül işareti olur.
- **Köz:** Od Ana'nın odada yanan küçük ateşi. Dokununca 2 can verir, sonra söner; koşuda 1–2 tane çıkar.
- **Ara ocak ve ödül odası:** kıvılcım tezgâhı burada. Erlik teklifi de burada gelir. Sapma Odası'nın riski artık birikme değil, daha zor dizilim.
- Isı odadan odaya taşınır ama düşmeye devam eder; hızlı geçen kızıl girer.
- **Süre:** 9 oda × 70 sn + iki ocak + boss ≈ 15 dk.

## 9. Çizim ve ses

- Kızan kılıç yeni çizim istemez: kılıç ayrı katman, rengi oyunda değişir. Kıvılcım, buhar ve damga parlaması efekttir.
- Dash ve vuruş hareketleri çizilmiş, oyuna bağlı değil. Yeni video isteyenler: hava vuruşları, eğilme (onaylı, üretilmedi).
- **Şef'e not:** Çizilmiş karakter kam çırağı (külah, saçaklı kaftan). Kahraman artık demirci çırağı; çizim ona göre yenilenecek. Çizilmiş kalkan katmanı ve blok hareketi oyunda kullanılmayacak.
- **Ses bu tasarımın yarısı.** En az yedi ses gerekir: soğuk vuruş, kızıl vuruş, akkor vuruş, körük (akkor girişi), buhar (su verme), kararma, titreşim uyarısı. Denemede yedisinin de geçici hâli var; asıl oyunda hiç ses yok.

## 10. Yapım sırası

1. **Isı denemesi (kuruldu).** Kutular, körmös, ısı, akkor, su verme, akkor dash, yedi geçici ses. Kalkanlı hâli oynandı; **kalkansız hâlini kullanıcı oynayacak.** Damga, Töz, ağaç yok.
2. **Kalabalık ve vuruşlar:** Albastı, çıraklar; ağır, havada, aşağı; eğilme ve kayma.
3. **Damgalar:** önce Od ve Yel ile birleşimleri, sonra kalanı.
4. **Töz, kıvılcım tezgâhı ve Erlik teklifleri:** önce üç teklif (Kalfanın damgası, Can avansı, Uzun ateş).
5. **Silah ağacı:** kılıcın 7 dalı, demir, ocak ekranı.
6. **Aldaçı.**
7. **Oda havuzu:** önce 6 oda, karışık sıra, kapanan kapılar.
8. **Çizimler**, kalan düşmanlar, ikinci ve üçüncü silah.
9. **2. bölge:** kalıplar doldurularak.

**1. adımı oynayınca bakılacaklar:**
1. Kılıcın ısındığını ekrana bakmadan, renkten ve sesten anlıyor musun?
2. Akkor olduğun an "şimdi güçlüyüm" diyor musun?
3. Su vermeyi ne zaman kullanacağını düşünüyor musun, yoksa hep aynı anda mı basıyorsun?
4. Darbe yiyince soğumak haklı mı geliyor, sinir bozucu mu?
5. Dash'le sıyrılıp hemen dönmek akıcı mı, yoksa kaçıp beklemek gibi mi?
6. Soğuk kılıçla geçen ilk saniyeler sıkıcı mı?
7. Kılıçla karşılama (parry) eksikliği duyuluyor mu?

Su vermenin kalıp kalmayacağına 3. soruyla, kılıçla parry olup olmayacağına 7. soruyla kullanıcı karar verecek; parry şimdilik tasarımda yok. 2 "hayır" ise ana hareket değişir; 6 "evet" ise ısınma hızlanır.

**Sonraya bırakılan, açık konular:** sondan sonra oyunun nasıl sürdüğü; damga adının etki adı mı (Od), boy adı mı görüneceği.

## 11. Riskler ve yapılmayacaklar

- **Sayaca dönmesi.** Su verme kararı gerçek değilse (hep son anda basılıyorsa) hareket ölür. 3. soru bunu ölçer.
- **Kazanan kazanır.** İyi oynayan ısınır, darbe yiyen soğur. Soğumanın 2,5 sn beklemesi ve tam soğumama bunu yumuşatır; yetmezse az canlıyken ısınma hızlanır.
- **Soğuk açılış.** Her odanın ilk saniyeleri düz kombo. Hızlı geçişte ısının taşınması bunun için var.
- **Akkor olağanlaşırsa** özel hissetmez. Robot ölçümü üçte biri şimdiden aşıyor; oyuncuda da öyle çıkarsa eşik yükselir.
- **Teklifler hep alınır ya da hiç alınmazsa** seçim değildir; kazanç ya da bedel ayarlanır. Can avansı en çok izlenecek olan.
- **Demir biriktirme işe dönerse:** Aynı dal için üç koşudan fazla beklemek sıkar; fiyatlar buna göre ayarlanır.
- **Dash her şeyi çözerse** dövüş tek tuşa iner. Düşman tablosu bunun için var; yeni düşman "dash yeter mi?" sorusuna hayır diyebilmeli.
- **Ceza vermek uzaklaşırsa.** İçinden dash atınca körmösle arada yaklaşık 170 px açılıyor, o ise 0,70 saniyede toparlanıyor. Yürüyüp bir dash daha atarak ancak yetişilir. Oynayınca kopuk gelirse körmösün atılışı oyuncunun biraz arkasında bitmeli.
- **Savunma ödülsüz.** Çekingen oyuncunun silahı soğuk kalır. Bu bilerek böyle; çok sert gelirse düşmanın açıklığı uzatılır, kaçışa ödül eklenmez.

**Yapılmayacaklar:** kalkan ve blok, kaçışa ödül, davul, silah kapma, "rün" sözcüğü, düşmana basılan damga, birden çok Töz yuvası, ayrı özel hamle tuşu, ısı için ekranda çubuk, dayanıklılık çubuğu, kendiliğinden dolan ceza göstergesi, koşuda silah değiştirme, üçüncü birim, iyeler, uyanan kişinin bir şey açması.

## 12. Hikâyeyle uyum

Hikâye metninin bugünkü hâliyle karşılaştırıldı.

| Hikâyede | Oynanışta | Durum |
|---|---|---|
| Vurdukça kızar, akkor olunca damgalar parlar | 3. bölüm | Uyumlu |
| "Vurulursan soğur" | Bir basamak soğur, sıfırlanmaz | Uyumlu |
| Silah yükseltmenin bedeli yok, Erlik yalnız yazar | Aynı | Uyumlu |
| Erlik arada bir şey önerir; borç isteyerek alınır | Erlik teklifleri | Uyumlu |
| Erlik'in adamları ocak ışığına giremez | Açılış dövüşü avluda, Aldaçı ışığın dışında | Uyumlu |
| Yeraltının demiri yaralar ama canını alamaz | Darbe can götürür, ölünce ocakta uyanırsın | Uyumlu |
| Silah kalıbını demirle kendin döversin, uyananlar yalnız konuşur | Aynı | Uyumlu |
| Od Ana'nın közü yaranı kapatır | Köz | Uyumlu |
| Savunma dash ve zıplama; Kor parlar, alev gibi sıçrarsın | 5. bölüm | Uyumlu |
| Yeraltında iye yok | Orman İyesi, Küçük İye ve arındırma kalktı | Uyumlu |
| Albastı demirden kaçar | Akkor silaha yaklaşmaz | Uyumlu |
| Aldaçı açılışta konuşur, aşağıda 1. boss | Aynı | Uyumlu |
| Mor rengin hikâyede karşılığı yok | Mor, dash'in yetmediği saldırı | Açık: Erlik'in soğuk demiri olabilir |
