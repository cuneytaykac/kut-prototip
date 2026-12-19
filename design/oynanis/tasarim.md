# Oynanış tasarımı

19 Aralık 2026, dördüncü sürüm (akşam düzeltmesi: **parry var**, ilk sürümde her düşman tek hamle): ısı merkezden çıktı ve **rafta** ([Ek A](#ek-a-rafta-ısıt-döv-su-ver)). Merkez artık akıcı hareket, harekete takılan Damgalar ve her biri ayrı karşılık isteyen düşmanlar. Hikâye: [senaryo.md](../story/senaryo.md). Kararlar: [kararlar.md](kararlar.md).

**İşaretler:** *Onaylı*: kullanıcının kararı. *Öneri*: bizim, onaylanmadı. *Oyunda*: ana oyunda var, sayısı koddan. Ölçü birimi "birim"dir (1 kare = 16 birim). Onaylı ya da oyunda denmeyen her sayı öneridir ve denenmedi.

## 1. Bir koşu

**Ocakta.** Eğri kılıcın örste duruyor. Geçen inişten getirdiğin demirle bir dal dövüyorsun: kombonun son vuruşu artık ileri bir dalga yolluyor. Bu kalıcı. Bir Töz seçip iniyorsun.

**İlk oda.** Kül Bozkırı, sönmüş ocaklar. İki Körmös ağır adımlarla geliyor: sivri miğferli, ölü bozkır savaşçıları. Biri baltasını iki eliyle kaldırıyor, boş gözleri turkuaz yanıyor; dash'le içinden geçiyorsun, balta yere saplanıyor. Arkasından tam kombo. Öbürünün baltası inerken kaçmıyorsun; kılıcınla karşılıyorsun. Çelik çınlıyor, Körmös geriye savruluyor, kombo onun.

**Ödül.** Kurtardığın can, Gök boyundan. Damgasını ağır vuruşuna kazıyor: ağır vuruşun artık şimşek çaktırıyor. Üç oda sonra Gün'den bir can: dash'in ateş izi bırakıyor. İkisi birleşiyor; şimşeğin düştüğü yer yanıyor.

**Karar.** Kül Domuzu yeri eşeliyor, arkanda bir Okçu Körmös yay geriyor. Domuzun üstünden zıplarsan yanında inersin, ama ok havada yakalar. İçinden dash atarsan ikisinden de kurtulursun, ama domuza yetişmen uzar.

**Ölünce.** Ocakta uyanıyorsun. Damgalar silinmiş, Töz ocağa dönmüş. Demir ve dövdüğün dal duruyor.

## 2. Büyüme kuralları

| | Prototip: Kül Bozkırı (hedef, öneri) | Tam oyun, beş bölge (tahmin) |
|---|---|---|
| Silah | 3 | 8–10 |
| Töz | 3 | 12–15 |
| Boy / Damga | 3 / 12 | 6 / 24 |
| Düşman | 4 + elit (onaylı) | 20 + elitler |
| Boss | Aldaçı (onaylı) | 5 |
| Oda | 16–20 | 80–100 |
| Koşu | 15–20 dk | Bölge sayısına göre yeniden hesaplanacak |

**Bölgeler (onaylı):** Kül Bozkırı, Kemik Ormanı, Kara Irmak, Ruhlar Yurdu, Demir Saray. Prototip yalnız Kül Bozkırı. İlk çıkış 1, 3 ve 5 (senaryo).

**Hiç değişmeyenler:**
- Koşuya ocakta seçilen tek silahla inilir. Kalıcı her açılım demirle alınır.
- Hareket, dash, tutunma, havada vuruş ve yere çakış bütün silahlarda ortaktır. Silaha özel olan yalnız yerdeki kombo ve ağır vuruştur.
- Damga bir harekete takılır. Yeni içerik yeni tuş istemez.
- Kalkan ve blok yok. **Parry var** (onaylı; biçimi öneri, 4. bölüm). Dash'in ve zıplamanın ödülü yok. Hiçbir hareket oyuncuyu yerinde bekletmez.
- Kaçılamayan düşman hamlesi yok.

| Yeni | Yanıtlaması gerekenler |
|---|---|
| Silah | Kombosu ve ağır vuruşu nasıl başka bir ritim verir? Zayıf yanı ne? |
| Silah dalı | Hangi yeni vuruşu ya da biçimi verir? Yalnız sayı artırıyorsa reddedilir |
| Töz | Oyuncunun hangi tek hareketini değiştirir? |
| Boy | Gücü dört harekette nasıl görünür? Eski boylarla hangi çiftleri kurar? |
| Düşman | Nasıl kaçılır, kaçınca nasıl cezalandırılır? Kiminle iyi soru sorar? |
| Bölge | Dersi ne? Boss'u bu dersi nasıl sınar? |

**Çeşit artınca nerede sıkar:** Silahlar yalnız hasarla ayrılırsa benzeşir; ritimle ayrılmalı. Boylar hep "vurunca ek hasar" verirse birbirinin rengi olur; her birinin işi ayrı kalmalı (6. bölüm).

## 3. Hareketler

| Hareket | Klavye / fare | Kol | Durum |
|---|---|---|---|
| Yürü | A D, ok tuşları | Sol çubuk | Oyunda; 130 birim/sn |
| Zıpla | Boşluk | A | Oyunda; 48 birim |
| Dash | K, Shift, aynı yöne çift basış | B | Oyunda; 72 birim, 0,16 sn; sürerken darbe almazsın, bitince 0,45 sn bekler |
| Kombo | J, sol fare ×3 | X | Oyunda |
| Ağır vuruş | Yerde basılı tut, 0,35 sn | X | Oyunda; toplarken yürünür |
| Havada vuruş | Havada vur | X | Oyunda; aynı zıplamada yinelenir |
| Yere çakış ve kalkış | Havada aşağı + vur | Aşağı + X | Oyunda; dümdüz iner, çarpıştan 0,2 sn sonra serbestsin, kalkışı her hareket keser |
| Elle asılıp çıkma | Kenara doğru yön tuşu | Sol çubuk | Oyunda; her kenarda, 50–96 birim yükseklikte |
| Darbe, ölüm | – | – | Oyunda; 0,25 sn sersemlik, 0,8 sn dokunulmazlık |
| Etkileşim | E | Y | Oyunda |
| Eğilme, kayma | S; eğikken dash | Aşağı; B | **Yapılmadı** (karar duruyor) |
| Kılıç çekme, sokma | – | – | **Yapılmadı** |
| Parry | L, sağ fare (öneri) | LB | **Yapılmadı**; 4. bölüm |
| Boşta | Q | LT | Koddaki yatıştırma kalkacak |

Dash'te karakteri boyayan renk kapalı (onaylı). Çift basışla dash ayarlardan kapatılabilmeli.

**Vuruşlar (oyunda):**

| Vuruş | Hazırlık / isabet / toparlanma | Hasar | Önde erişim |
|---|---|---|---|
| Kombo 1 ve 2 | 50 / 80 / 140 ms | 1 + 1 | 28 birim |
| Kombo 3 | 90 / 100 / 260 ms | 2 | 35 |
| Ağır | 350 basılı + 60 / 100 / 300 ms | 3 | 35 |
| Havada | 70 / 80 / 140 ms | 1 | 38 |
| Yere çakış | İniş / 80 / 120 ms | 2 | 29, arkada 19 |

Tam kombo 0,99 saniyedir ve 4 hasar verir; son vuruşu 0,63 saniyede değer. Düşmanın açığı buna göre ölçülür. Oyuncunun canı 5.

**Akıcılık:** Dash vuruşu her an keser. Toparlanırken zıplanır. Ağır vuruş toplanırken ve toparlanırken yürünür.

## 4. Savunma

| Kaçış | Neye yarar | Sınırı |
|---|---|---|
| İçinden dash | Kısa süren her saldırı | Bitince korumasızsın, 0,45 sn yenisi yok |
| Üstünden zıplama | Yerden giden saldırı | 48 birim; yükseği aşmaz |
| **Parry** (öneri) | Önden gelen turkuaz saldırı | Zamanlama ister; arkadan geleni ve moru karşılamaz |
| Menzil dışı kalma | Duran ya da yayılan saldırı | Vurmak için dönmen gerekir |
| Altından eğilme, kayma | Belden yukarı geçen saldırı | Yapılmadı; prototip düşmanları bunu istemez |

**İşaret rengi (öneri):** *Turkuaz*, dash içinden geçer **ve parry karşılar**. *Mor*, ikisi de yetmez; zıpla ya da uzaklaş. Parry'ye üçüncü renk gerekmiyor: oyuncu tek soru öğrenir, "turkuaz mı, mor mu?"

### Parry: silahla karşılama

**Kesin olan:** Parry var, kalkan ve blok yok (kullanıcı, 19 Aralık: "parry kalkmadı [...] o olucak"). Kalkan olmadığı için silahla yapılması **Şef'in çıkarımı**. Aşağısı **öneri**, denenmedi.

**Bir an.** İki Körmös arasındasın. Öndeki baltasını iki eliyle başının arkasına kaldırıyor, gözleri turkuaz yanıyor. Dash atarsan arkadakinin yanına düşersin. Bekliyorsun; balta inerken karşılama tuşuna basıyorsun. Kılıcın yukarı kalkıyor, çelik çınlıyor, oyun bir an donuyor. Balta geri tepiyor, Körmös sendeliyor. Sen yerindesin ve serbestsin: tam kombo, üstüne bir vuruş daha.

**İki seçenek:**

| | A. Ayrı tuş (önerim) | B. Vuruşla karşılama |
|---|---|---|
| Nasıl | L, sağ fare ya da LB'ye isabetten hemen önce bas | Vuruşun tam düşmanın vuruşuna denk gelirse karşılar |
| Artısı | Bilerek yapılır, öğrenilir, hissi net | Yeni tuş ve video istemez, çok akıcı |
| Eksisi | Bir tuş ve bir video | Tuşa basıp durunca rastgele olur; basılı tutunca gelen ağır vuruşla karışır |
| Benzeri | Nine Sols (2D, parry merkezde), Sekiro | Hollow Knight'ta iğnelerin çarpışması |

Oyun örnekleri genel bilgidir, kaynak açılmadı. **A'yı öneriyorum:** parry bir beceri anı olmalı, tesadüf değil. Boşalan kalkan tuşuna oturuyor.

| A'nın kuralları | Değer |
|---|---|
| Pencere | Basınca hemen açılır, 150 ms |
| Başarı | Saldırı kesilir, can gitmez. Düşman 1.100 ms sersemler; sen hemen serbestsin, yeni parry hazır. 80 ms duraksama, çınlama, kıvılcım |
| Ödül | **Yalnız açıklık.** Can, kıvılcım ya da gösterge vermez |
| Iska | 300 ms ne vurabilirsin ne karşılayabilirsin. Yürür, zıplar, dash atarsın. Başka bedel yok |
| Yön ve yer | Yalnız baktığın yönden, yalnız yerde |
| Karşılanan | Turkuaz yakın saldırılar; ok kırılıp düşer, Okçu uzakta olduğu için sersemlemez |
| Karşılanmayan | Mor saldırılar, yer dalgası, arkadan gelen |
| Boss ve elit | Hamle kesilir, sersemlik 500 ms. Baş Körmös'ün zırhını kırmaz |

- **Neden 150 ms:** Pencere ile ıska beklemesi birlikte 450 ms. Tuşa basıp durmak saldırıların ancak üçte birini karşılar. Zor gelirse önce pencere 200'e çıkar.
- **Dash'ten farkı:** Dash güvenlidir ve kalabalıktan çıkarır; balta indikten sonra tam komboya (4 hasar) yer açar. Parry yerinde tutar, tam kombo ve bir vuruşa (5 hasar) yer açar. Fark bilerek küçük: parry bilmeyen oyuncu da oyunu bitirebilmeli.
- **Akıcılık:** Parry vuruşu her an keser; yürürken yapılır; basılı tutmanın işi yok, yani bekleme duruşu doğmaz. Başarılı parry'den sonra her hareket hemen çıkar.
- **Ağaç ve silahlar:** Parry bütün silahlarda ortaktır.
- **Damga, yalnız soru:** Parry beşinci yuva olsun mu? Olursa 12 Damga 15'e çıkar; onaylı düzen dört yuva, o yüzden eklemedim.

**Gereken karakter hareketi:** Tek kısa hareket: kılıç yukarı kalkar, çarpma karesi, vuruşa hazır duruş. Bir video, yaklaşık 1.700 kredi. Eski savunma videoları kalkanlı ve eski karakterle, kullanılamaz. Önce videosuz, var olan bir kombo karesiyle denenebilir.

**Kod işi:** Yeni tuş eylemi ve oyuncuda ayrı bir parry bileşeni. Asıl iş vuruş iletiminde: bugün düşmanın vuruşu yalnız hasar, yön ve konum taşıyor. "Karşılanabilir mi" bilgisi ve vuranın kendisi eklenmeli ki düşman sersemletilebilsin. Düşmanda sersemleme durumu da yok, o yazılacak.

## 5. Silahlar ve silah ağacı

Silahlar küçüktür: bir yeni silah, bir kombo ve bir ağır vuruş demektir. İlk silah eğri kılıç. Ötekiler açık; ikinci için çekiç aday.

**Ağaç kalıbı (öneri):** Her silahın iki kolu vardır: vuruş ve biçim. Biçim dallarından aynı anda biri takılıdır, ocakta değiştirilir.

| Eğri kılıç (öneri) | Dal | Ne verir |
|---|---|---|
| Vuruş | Yankı | Kombonun son vuruşu kısa bir dalga yollar |
| Vuruş | Dönüş kesiği | Dash'ten sonraki ilk vuruş arkanda kalan düşmana döner |
| Vuruş | Savuran | Ağır vuruş hafif düşmanı uçurur, çarptığı da sersemler |
| Biçim | Uzun ağız | Menzil uzar, ilk vuruş yavaşlar |
| Biçim | Çifte ağız | İkinci vuruş arkanı da keser, menzil kısalır |

Eski yedi daldan ikisi düştü: Kor oluğu ısıyla birlikte rafta; üçüncü damga yuvasının yeri kalmadı, çünkü yuvalar artık dört hareket.

## 6. Damga, Töz, Erlik teklifleri

| | Ne | Ne zaman | Neyi değiştirir |
|---|---|---|---|
| Silah ağacı | Ocakta, demirle | Kalıcı | Kombo ve ağır vuruşun biçimi |
| Töz | Ata ruhu, bir tane | Koşu başında | Bir hareket (açık konu) |
| Damga | Kurtarılan can kazır | Koşuda | Takıldığı hareketin etkisi |

**Damga (onaylı):** Dört yuva vardır: kombo vuruşu, ağır vuruş, dash, havadan yere çakış. Boylar Gün (ateş), Gök (şimşek) ve Deniz (don). Aynı boydan iki Damga birbirini güçlendirir, farklı boylar birleşir.

**Her boyun işi ayrı (öneri):** Gün yeri tutar, yanan yer kalır. Gök sıçrar, uzaktakine yetişir. Deniz yavaşlatır, düşmanın açığını uzatır.

| On iki Damga (öneri) | Gün · ateş | Gök · şimşek | Deniz · don |
|---|---|---|---|
| **Kombo** (son vuruş) | Vurulan tutuşur | En yakın ikinci düşmana sıçrar | Vurulan yavaşlar |
| **Ağır vuruş** | Önünde ateş yayı kalır | Vurduğun yere şimşek iner | Vurulan kısa süre donar |
| **Dash** | Arkanda ateş izi kalır | İçinden geçtiğin işaretlenir, işaretliye şimşek iki kat vurur | İçinden geçtiğin yavaşlar |
| **Yere çakış** | Çevrende ateş halkası | Yakındaki üç düşmana çakar | Yer buz tutar, basan kayar |

| Çift (öneri) | Etki |
|---|---|
| Gün + Gün | Yanma daha uzun sürer ve yakındakine geçer |
| Gök + Gök | Şimşek bir düşmana daha sıçrar |
| Deniz + Deniz | Yavaşlayan düşman ikinci isabette donar |
| Gün + Gök | Yıldırımın düştüğü yer yanar (senaryodaki örnek) |
| Gün + Deniz | Buhar: içindeki düşman ıskalar |
| Gök + Deniz | Donmuş düşman şimşeği çevresine dağıtır |

- Her yuvada tek Damga durur. Dolu yuvaya gelen, istersen eskisinin yerine geçer.
- Çift etkisi iki Damga nerede olursa olsun açılır; bir koşuda 3–4 Damga, 1–3 çift demektir.
- Boss ve elit donmaz, yalnız yavaşlar.
- "İşaret" bir Damga etkisidir; eski "düşmana damga basma" hareketi geri gelmedi.

**Töz: açık konu.** Kesin olanlar: koşu başında bir tane, hareketi değiştirir. Hikâyede Töz, aru körmöse (temiz ata ruhu) uyarlanır. **Kurt Tözü kullanılmıyor:** kullanıcı dash'e ya da vuruşa eklenen kurt efektini istemedi. Kurdun yeri ayrıca açık ([kurt.md](../acik-konular/kurt.md)). Eski fikirler Ek B'de.

**Erlik teklifleri:** Kendiliğinden dolan ceza göstergesi yok; silah yükseltmek cezalandırmaz (onaylı). Erlik arada bir pazarlık eder, kazanç da bedel de açık yazılıdır, istemezsen bedelsiz geçersin. İçerikleri öneri:

| Teklif | Kazanç | Bedel |
|---|---|---|
| Elitin damgası | Üç Damgadan birini seç | Sonraki dövüş odasında fazladan bir elit |
| Demir payı | 6 demir, ikinci dalgayı yenince senin | Sonraki dövüş odasına ikinci bir dalga gelir |
| Can avansı | Canın dolar | Sonraki 2 odada şifa çıkmaz |
| Takas | Bir Damganı istediğinle değiştir | Sonraki oda ödülü çıkmaz |

- **Kaç tane:** Koşuda en çok 2: biri bir ödül odasında, biri ara ocakta.
- **Üst üste:** Aynı anda tek teklif sürer; bedeli bitmeden yenisi sunulmaz.
- **Sınır:** Bedel en çok 3 oda sürer, boss odasına taşınmaz, can ya da demir silmez. Bitene kadar ekranda küçük bir işaret ve kalan oda sayısı durur.
- **Koşul:** Bedelin ödeneceği oda kalmadıysa o teklif çıkmaz.
- **Defter:** Aldığın teklifler ve dövdüğün dallar yalnız hikâyede anılır; oyunu etkilemez.

Hazır ateş ve Uzun ateş ısıyla birlikte rafta. Üçüncü yuva düştü.

**Koda not:** Kara İz göstergesi, düzeyleri, HUD çubuğu ve yatıştırma kalkar; Küçük İye'nin yerine köz gelir. Kut Özü, 20 Özlük Ocak ağacı, ölünce taşınan kıvılcım payı ve Ocak harlama bedeli kalkar.

### Ekonomi

İki birim var (onaylı), sayılar öneri ve **denenmedi**.

| | Demir | Kıvılcım |
|---|---|---|
| Ömrü | Kalıcı; ölünce hepsi kalır | Koşuluk; ölünce gider |
| Nereden | Demir kapısı 3, elit 3, Sapma 4, boss 12 | Her düşman 3–5, kıvılcım kapısı 10 |
| Koşu başına | Yarıda ölünce 5–8, boss yenilince yaklaşık 25 | Yaklaşık 60; yarısı ara ocağa kadar |
| Nereye | Ocakta: silah dalı, yeni silah kalıbı | Ara ocakta ve ödül odasındaki tezgâhta |

| Demirle | Fiyat | Kıvılcımla | Fiyat |
|---|---|---|---|
| Bir silahın 1–2. dalı | 6 | Şifa, 2 can | 12 |
| 3–4. dalı | 10 | Üç Damgadan birini seç | 25 |
| 5. dalı | 14 | Sunulan Damgaları yenile | 6 |
| Yeni silah kalıbı | 25 | | |

Bir silahın beş dalı 46 demir. Üç silah, iki yeni kalıpla 188 demir; koşu ortalaması 14 olursa yaklaşık 13 koşu. Dal sayısı artarsa bu da uzar. Ara ocakta eldeki 30 kıvılcım ya bir Damgaya ya iki şifaya yeter.

**Boss ödülü:** 12 demir, ilk yenişte 24. Can dolar, üç Damgadan biri seçilir, sonraki bölgenin yolu açılır. **Teklifle bağı:** Tezgâhta bedel kıvılcımdır, Erlik'te risk.

## 7. Düşmanlar: Kül Bozkırı

Kadro ve roller onaylı; saldırı, kaçış ve ceza öneri. Bölgenin dersi: **hazırlığı oku, kaç ya da karşıla, açığa vur.**

**İlk sürüm (Şef kararı, 19 Aralık):** her düşman tek hamleyle çizilir. Körmös'ün yer süpürmesi ve domuzun dişi **sonra**; birer ek video demekler.

| Düşman | Rolü | Saldırısı | Nasıl kaçılır | Nasıl cezalandırılır |
|---|---|---|---|---|
| **Körmös** | Yürüyen dövüşçü | Baltayı iki eliyle tepeden indirir (turkuaz). Sonra: yeri süpürür (mor) | İçinden dash ya da parry | Balta saplıyken tam kombo |
| **Kül Domuzu** | Atılan | Uzun düz koşu (turkuaz). Sonra: diş atar | Üstünden zıpla, içinden dash ya da parry | Kayarak durunca ağır vuruş |
| **Kül Kuşu** (ad taslak) | Uçan | Yukarıda süzülür, bulunduğun yere çapraz dalar | Yerini değiştir, dalışın altından koş | Yükselirken havada vuruş |
| **Okçu Körmös** | Uzaktan atan | Bel hizasında tek ok, arası uzun (turkuaz) | Okun içinden ona doğru dash; parry oku kırar | Yay gererken yanına gir |
| **Baş Körmös** (elit) | İri, zırhlı | Baltayı art arda iki kez indirir, ikincisi hızlı (turkuaz) | İki kaçış art arda; ilkini dash, ikincisini parry | Yalnız ikinci indirmeden sonra; zırhı ağır vuruş ve yere çakış kırar |

**Elit (onaylı):** sıradan düşman ile boss arası; bazı odalarda çıkar, iyi ödül bırakır.

**Karışım kuralı (öneri):** Bir odada en çok 2 tür, 3–6 düşman; aynı anda en çok 2'si saldırır. İki ayrı düşmanın isabeti arasında en az 0,65 sn olur: dash ve beklemesi 0,61 saniyedir, daha sık gelirse kaçılamayan an doğar.

| İkili | Sorduğu soru |
|---|---|
| Körmös + Kül Domuzu | Baltadan dash'le çıktığım yerden domuz geçiyor mu? |
| Körmös + Okçu | Yakındakini mi bitireyim, uzaktakine mi yetişeyim? |
| Kül Domuzu + Kül Kuşu | Yukarıya mı bakayım, yere mi? |

### Boss kuralları (öneri)

Her boss kendi bölgesinin dersinin sınavıdır. 2–3 aşaması olur. Her hamlenin okunur bir hazırlığı, her hamlenin en az bir açık kaçışı vardır. Kaçılamayan hamle yoktur.

**Aldaçı (iki aşaması onaylı, hamleler öneri):**

| Aşama | Hamle | Kaçış |
|---|---|---|
| 1. Yerde | Geniş savuruş (turkuaz) | İçinden dash ya da parry |
| 1. Yerde | Yere vuruş, iki yana dalga (mor) | Üstünden zıpla |
| 2. Havada, canı yarıya inince | Dalış (turkuaz) | Yerini değiştir, dash ya da parry; yere saplanınca açık |
| 2. Havada | Körmös çağırır, en çok 2 | Öncelik seç |

Havadayken ona havada vuruşla ve asılıp çıkılan platformlardan yetişilir. Koddaki Orman İyesi'nin iskeleti (hazırlık, vuruş, 1,3–1,5 sn açık) başlangıç olur. "Arındır" adımı kalkar; son vuruş topladığı canları salar. Koddaki yer dalgası 16 birim uzunlukta ve dash'le geçiliyor; mor kalacaksa yaklaşık 100 birime uzamalı.

## 8. Dövüş tarifi: Körmös ve Kül Domuzu

Düşman videolarının istemine temel olacak. Görünüşleri: [dusman-gorunus-kul-bozkiri.md](../story/dusman-gorunus-kul-bozkiri.md). **Bütün sayılar başlangıç önerisi;** çırağın oyundaki sayılarıyla hesaplandı, oynanmadı. Menzil düşmanın ortasından ölçülür. Her isabet 1 can götürür.

### Körmös

Ölü bir bozkır savaşçısı: iri, kül grisi tenli, sivri miğferli, iki elinde uzun saplı yarım ay ağızlı balta (görünüşü onaylı). Yavaş yürür, vurmadan önce baltayı başının arkasına kaldırır. Saldırı işareti gözleridir: sakinken boş, hazırlıkta turkuaz yanar (onaylı, ton geçici). Tehlikesi tek başına değil, ikisi iki yanındayken.

| | |
|---|---|
| **Can** | 6. **Açılıştaki körmösler 4** (Şef kararı): ilk tam kombo dağıtsın |
| **Kaç vuruşta ölür** | Tam kombo + 2 vuruş (5 isabet) · 2 ağır vuruş · yere çakış + tam kombo |
| **Yürüyüş** | 60 birim/sn; 150 birimden görür. Önündeki Körmös'e 24 birimden çok sokulmaz |
| **Hamle arası** | 200 ms yürür ya da bekler |
| **Ödül** | 3 kıvılcım |

| Hamle | Hazırlık | İsabet | Toparlanma | Menzil | Karşılığı |
|---|---|---|---|---|---|
| **Balta** (turkuaz). Önünde 34 birimden yakınsan | **600 ms:** 450 baltayı iki eliyle başının arkasına kaldırır, 150 donar | 100 ms | **800 ms:** 600 balta saplı, 200 söker | Önde 40, yerden 45 yüksek | İçinden dash: arkasına düşersin, tam kombo sığar. **Parry: karşılanır**, balta geri teper. Yüksek olduğu için zıplama geçmez |
| **SONRA: yer süpürme** (mor). Arkasındaysan ya da üst üste iki balta indirişinden sonra | **550 ms:** çömelir, baltayı yere yatırır | 250 ms | **600 ms:** dengesini toplar | İki yana 40, yerden 16 yüksek | Üstünden zıpla, yere çakışla in. Dash yetmez: saldırı dash'ten uzun. Parry karşılamaz |

| Vurulunca | Ne olur |
|---|---|
| Her isabet | Küçük kül püskürmesi (Şef kararı); bedenden parça kopmaz |
| Kombo 1 ve 2, havada vuruş | Kısa irkilme (120 ms), 2 birim itilir. Hamlesi **kesilmez** |
| Parry | Hamlesi kesilir, 1.100 ms sersemler. Bu sırada yediği kombo süreyi kısaltmaz |
| Kombo 3, ağır vuruş, yere çakış | Hamlesi **kesilir**, 300 ms sersemler, 17–20 birim itilir; ayılınca beklemeden yeni hamleye başlar |
| Ölünce | Beden ve zırh küle dağılır; yukarı kaçan ışık yok |

İlk sürümde arkasına geçersen yalnız döner ve yeniden balta kaldırır.

**Hesap:** Parry'den sonra tam kombonun ardındaki ilk vuruş 1,04 saniyede değer, 1,1 saniyeye sığar. Kombonun son vuruşu Körmös'ü ittiği için bu vuruşun erişimi sınırda; denemede bakılacak. Dash + tam kombonun son vuruşu 0,79 saniyede değer; Körmös isabetten sonra 0,8 sn toparlandığı için sığar. Sersemleyen Körmös, sen durmadan vursan da ikinci kombonun son vuruşundan 0,09 sn önce indirir: tuşa basıp durmak onu kilitlemez.

### Kül Domuzu

Uzaktan düz gelir, durunca savunmasızdır. Körmös'ün tersi: alçak, hızlı, yatay.

| | |
|---|---|
| **Can** | 8 |
| **Kaç vuruşta ölür** | 2 tam kombo (6 isabet) · 2 ağır vuruş + 1 yere çakış · 3 ağır vuruş |
| **Yürüyüş** | 35 birim/sn; 180 birimden görür |
| **Hamle arası** | 700 ms; mesafe açmak için geri yürür |
| **Ödül** | 5 kıvılcım |

| Hamle | Hazırlık | İsabet | Toparlanma | Menzil | Karşılığı |
|---|---|---|---|---|---|
| **Koşu** (turkuaz). 60–180 birim uzaktaysan | **700 ms:** 550 kafası yerde, iki kez eşeler; 150 donar. Yön burada kilitlenir | Koşu boyunca, en çok 600 ms; 380 birim/sn | **1.200 ms:** 250 kayar, 950 soluklanır. Duvara çarparsa 1.600 | Bulunduğun yerin 30 birim ötesinde durmaya başlar; 28 yüksek | Üstünden zıpla: yanında inersin. İçinden dash: kolay, ama yetişmek yarım saniye sürer. **Parry: karşılanır**, domuz önünde durur; yürümen gerekmez ama en zor zamanlama budur. Geriye dash kurtarmaz |
| **SONRA: diş** (turkuaz). Önünde 36 birimden yakınsan | **400 ms:** kafasını yana eğer | 120 ms | **600 ms** | Önde 38, yerden 36 yüksek | İçinden dash, parry ya da geri çekil |

| Vurulunca | Ne olur |
|---|---|
| Kombonun üç vuruşu, havada vuruş | Kül dökülür, en çok 3 birim itilir. Hamlesi kesilmez |
| Parry | Koşusu kesilir, 1.100 ms sersemler; sen 12 birim geri kayarsın, kontrol sende kalır |
| Ağır vuruş, yere çakış | Hazırlıkta ya da toparlanırken 400 ms sersemler ve hamlesi kesilir. **Koşarken durmaz**, hasar alır |
| Ölünce | Koşarken ölürse kayarak dağılır |

İlk sürümde yanına girersen vurmaz; geri geri yürüyüp koşu mesafesi açar.

**Hesap:** 150 ms'lik parry penceresinde domuz 57 birim yol alır: boyundan biraz fazla. Koşuya karşı dash'in 0,09 sn payı var. Zıplayınca ayağın 0,43 sn yeterince yüksekte kalır, domuz en çok 0,24 saniyede geçer. Dash'ten sonra yürüyerek yaklaşık 0,55 saniyede yetişilir ve bir kombo sığar.

### Video için çekim listesi (öneri)

Her hamlede hazırlık, isabet ve toparlanma ayrı ayrı kesilebilmeli; süreler oyunda ayarlanır, bu yüzden aralarında belirgin duruşlar olmalı.
- **Körmös:** yürüyüş, balta indirme, irkilme ve sersemleme. Sersemleme parry için de kullanılır: balta geri teper, gövde arkaya açılır. Yer süpürme sonra.
- **Kül Domuzu:** yürüyüş, eşeleme ve koşu ve kayarak duruş, sersemleme. Diş sonra.
- Dağılma, kül püskürmesi ve kül tozu efekttir, göz ışığı ayrı katmandır; hiçbiri videoya gömülmez. Temas tek başına hasar vermez.

## 9. Odalar ve koşu

- **Sıra:** Ocak → 4–5 oda → ara ocak → 4–5 oda → boss. Yaklaşık 15 dk.
- **Havuz 16 odayla başlar (öneri):** 8 dövüş, 3 engel, 2 ödül, 2 elit, 1 Sapma. Her dövüş odasının 3 dizilimi olur; kapı düşmanlar bitince açılır.
- **Engel odaları bugünkü hareketlerle kurulur:** zıplama, dash, asılıp çıkma. 50 birime kadar zıplanır; asılma için güvenli tasarım sınırı 90 birim. Eğilme isteyen oda, eğilme yapılınca.
- **Ödüller:** Damga (koşuda 3–4), kıvılcım, demir, köz. Bazen iki kapı çıkar, üstünde ödül işareti olur.
- **Köz:** Od Ana'nın küçük ateşi. Dokununca 2 can verir, sonra söner; koşuda 1–2 tane.
- **Ara ocak ve ödül odası:** kıvılcım tezgâhı burada, Erlik teklifi de burada gelir.

## 10. Çizim ve ses

- Demirci çırağı ana oyunda oyuncu olarak açık; 3. bölümdeki "oyunda" hareketlerin görünüşü bağlı.
- Damga etkileri, yanma, şimşek ve don efekttir; karakter karelerine gömülmez.
- Asıl oyunda hiç ses yok. Dövüş tarifi sessiz denenirse his eksik ölçülür; en az: hafif vuruş, ağır vuruş, hazırlık uyarısı, parry çınlaması, koşu ve eşeleme, dağılma.

## 11. Yapım sırası (öneri)

1. **Körmös, Kül Domuzu ve parry, kutuyla.** 8. bölümün sayıları, düşman başına tek hamle; önce tek tek, sonra üç Körmös, sonra ikisi birlikte. Kredi yok.
2. **Kalan kadro:** Okçu Körmös, Kül Kuşu, Baş Körmös.
3. **Damga:** önce Gün ve Gök, iki yuva, bir birleşim. Sonra on ikisi.
4. **Silah ağacı, demir, tezgâh, teklifler;** karar verilince Töz.
5. **Aldaçı.**
6. **Oda havuzu:** önce 6 oda.
7. **İkinci ve üçüncü silah.**
8. **Kara Irmak.**

**1. adımı oynayınca bakılacaklar:**
1. Hamleyi renge bakmadan, duruştan anlıyor musun?
2. Dash dışında bir kaçışı kendiliğinden kullanıyor musun?
3. Cezaya yetişiyor musun, yoksa açık kapanıyor mu?
4. İki Körmös arasında sıkışmak zor mu, haksız mı?
5. Körmös 6 canla uzun mu geliyor?
6. Parry bilerek yapılan, tatmin eden bir an mı? Dash'i gereksiz kılıyor mu, ya da tersi?

## 12. Riskler ve yapılmayacaklar

- **Dash her şeyi çözerse** dövüş tek tuşa iner. İlk sürümde mor saldırı olmadığı için bu risk yüksek: Körmös ve domuz dash'le de parry'yle de geçilir. Domuzun uzaklaşan açığı ve ikili odalar bunu kısmen dengeler; yetmezse ilk eklenecek şey yer süpürme.
- **Parry her şeyi çözerse** oyuncu yerinde bekler. Arkadan gelen, mor saldırı ve kalabalık bunun için; yine de beklenirse sersemlik kısalır.
- **Yürüyüp uzaklaşmak yeterse:** Körmös'ün hazırlığı 0,6 sn, o sürede 78 birim yürünür. Tek Körmös'ten herkes yürüyerek kaçar; ikincisi ve Okçu bunu kapatmalı.
- **Isı çıkınca dövüşün kendi ritmi kalmadı.** Boşluğu Damgalar ve düşmanlar doldurmalı. Damgasız ilk odalar sıradan gelirse ilk Damga daha erken verilir.
- **Birleşimler ekranı doldurursa** düşman hazırlığı görünmez olur. Etki sönük kalmalı, işaret parlak.
- **Teklifler hep alınır ya da hiç alınmazsa** kazanç ya da bedel ayarlanır.
- **Demir biriktirme işe dönerse:** aynı dal için üç koşudan fazla beklemek sıkar.

**Yapılmayacaklar:** kalkan ve blok, dash'e ve kıl payı kaçışa ödül, davul, silah kapma, koşuda silah değiştirme, "rün" sözcüğü, düşman olarak kurt, dash'e ya da vuruşa kurt efekti, birden çok Töz yuvası, ayrı özel hamle tuşu, dayanıklılık çubuğu, kendiliğinden dolan ceza göstergesi, üçüncü birim, iyeler, uyanan kişinin bir şey açması.

## 13. Hikâyeyle uyum

| Hikâyede | Oynanışta | Durum |
|---|---|---|
| Beş bölge, kadro, boylar, dört yuva, tek silah | Aynı | Uyumlu |
| Isı rafta | Ek A | Uyumlu |
| İlk kombo bir körmösü dağıtır | Açılıştaki körmösler 4 can, kombo 4 hasar | Uyumlu |
| İlk ağır vuruş üçünü de savurur | Ağır vuruş önündekilerin hepsine değer, 20 birim iter | Üçü de öndeyse uyumlu |
| Can, damgasını kendisi kazır | Tezgâhta kıvılcımla da alınır | Açık: can kazır, kıvılcım bedeldir denebilir |
| "Savunma: dash ve zıplama" | Parry de var | **Eksik:** metne silahla karşılama eklenmeli |
| Kurt bizim tarafta | Düşman değil, Töz'ü yok | Açık konu |
| Albastı ve Obur düşmanlar arasında | Kül Bozkırı kadrosunda yok | Sonraki bölgelere (Ek B) |
| Mor rengin karşılığı yok | Mor, dash'in yetmediği saldırı | Açık |

---

## Ek A. Rafta: ısıt, döv, su ver

> **RAFTA (19 Aralık 2026).** Kullanıcı denemeyi oynadı: "bana tam geçmedi". Oyunun merkezi değil. İleride tek bir silahın ya da bir Töz'ün özelliği olabilir. Sayılar kaybolmasın diye aynen duruyor; oynanan sürüm `scenes/trial/heat_trial.tscn`.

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

**Isı boss'ta nasıl korunur:** İki açıklığın arası 1,9–2,05 sn, soğuma 2,5 saniyede başlıyor. Her açıklıkta vuran oyuncunun silahı neredeyse hiç soğumaz; kaçıran soğur. Ek kural gerekmiyor (hesap, denenmedi).

**Isıyla birlikte rafa kalkanlar:** Damganın ısıyla uyanması, su vermedeki büyük etkiler, Kor oluğu dalı (akkor kendiliğinden biterse ısı 40'a düşer), Hazır ateş teklifi (2 odaya akkor girersin, birer düşman fazla), Uzun ateş teklifi (3 oda akkor 9 sn, tek darbe söndürür), her silahın ayrı ısınması, bölgelerin ısı kuralları, ısının odadan odaya taşınması, yedi ısı sesi.

**Denemenin soruları:**
1. Kılıcın ısındığını ekrana bakmadan, renkten ve sesten anlıyor musun?
2. Akkor olduğun an "şimdi güçlüyüm" diyor musun?
3. Su vermeyi ne zaman kullanacağını düşünüyor musun, yoksa hep aynı anda mı basıyorsun?
4. Darbe yiyince soğumak haklı mı geliyor, sinir bozucu mu?

## Ek B. Bekleyen eski fikirler

Hiçbiri onaylı değil; geçerli kadronun ve boyların yerini tutmaz.

**Düşman fikirleri, başka bölgeler için:** Albastı (yayılan sis; uzak dur, sis sönünce gir), Obur (alçaktan iki kez dalar; üstünden sek), Demir Gömlekli (geniş yer dalgası; zıpla, zırhını ağır vuruşla kır), Cüruf Atan (bel üstünden iki atış; altından kay), çırak körmösler (kalabalık; bir yana topla). Eski seçkin "Kalfa"nın yerini elit aldı.

**Töz fikirleri:** At (iki dash hakkı), Boğa (ağır vuruşla 48 birim ileri omuz), Kartal (ikinci zıplama, yere çakışta halka dalga), Geyik (kayma uzar; kayma yapılmadı). Kurt çıktı.

**Eski sekiz Damga:** Od, Çakın ve Kırağı'nın işi Gün, Gök ve Deniz'e geçti. Yel, Kanca, Yarık, Tokmak ve Can sonraki boylar için duruyor. Eski tabloları:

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
