# Oynanış tasarımı

22 Aralık 2026, sekizinci sürüm: **kombo zinciri, ağır vuruşun yeni hazırlığı ve üç Totem işlendi**; bölge ocağı ve ateş kuralı eklendi; Kül Bozkırı'nın akışı 9. bölümde, şimdilik. Isı **rafta** ([Ek A](#ek-a-rafta-ısıt-döv-su-ver)). Hikâye: [senaryo.md](../story/senaryo.md). Kararlar: [kararlar.md](kararlar.md).

**İşaretler:** *Onaylı*: kullanıcının kararı. *Öneri*: bizim, onaylanmadı. *Şimdilik*: kullanıcı "olabilir" dedi, kesin onay değil. *Oyunda*: ana oyunda var, sayısı koddan. Ölçü birimi "birim"dir (1 kare = 16 birim). Onaylı ya da oyunda denmeyen her sayı öneridir ve denenmedi.

## Kavramlar

Oyunun sözlüğü. Tek başına okunabilir.

| Kavram | Nedir | Nereden gelir | Neye yarar | Ölünce |
|---|---|---|---|---|
| **Demir** | Kalıcı para | Demir kapısı, elit, Sapma Odası, boss | Her ateşte ustalık, evde silah ve vuruş açar | Kalır |
| **Kıvılcım** | O koşunun parası | Ölen düşmanlar | Ara ocakta şifa ve Totem alır | Gider |
| **Ustalık** | Çırağın seviyesi, 5 basamak | Her ateşte demirle | Bütün silahların hasarını artırır | Kalır |
| **Damga** | Bir harekete takılan özel güç | Aşağıda bulunur | O hareketi değiştirir: ateş, şimşek, don | Kalır, takılı olduğu yerde |
| **Totem** | Koşuluk güç, en çok üç tane | Evde bedava, ara ocakta kıvılcımla, zor oda ya da elitte | O koşuyu ötekilerden farklı kılar | Gider |
| **Silah ve vuruş (dal)** | Silahın kendisi ve ona eklenen yeni vuruşlar | Evde demirle | Kombo ve ağır vuruşun biçimini değiştirir | Kalır |
| **Kor** | Göğsündeki ateş parçası | Hikâyenin başında | Ölünce seni ocağa geri çeker | Kalır |
| **Köz** | Yerde yanan küçük ateş | Bazı odalarda | 2 can verir, sonra söner | Yenilenir |
| **Ocak** | Evdeki ocak; menü değil, ışığın bittiği yer | Hep orada | Takma, geliştirme, silah seçme | Burada uyanırsın |
| **Ara ocak** (sohbette: mola ateşi) | Yolun ortasındaki durak | Her bölgede bir tane | Damga, ustalık; kıvılcımla şifa ve Totem | – |
| **Bölge ocağı** | Boss'un beklediği sönmüş ocak | Boss yenilince yakılır | Can, ustalık, Damga; sonraki iniş buradan | Yanık kalır |
| **Bölge, oda, koşu** | Dünyanın parçası, bölgenin parçası, bir iniş | – | – | Açılan bölge kalır, koşu biter |
| **Güç odası** | Boss'a yetecek gücü bulduğun oda | Ayrıntısı konuşulmadı | Büyük olasılıkla Damga verir | – |
| **Sapma Odası** | Ana yoldan ayrılan zor oda | Yoldaki yan kapı | Zor dövüş, iyi ödül | – |
| **Elit** | Sıradan düşmanla boss arası | Bazı odalarda | İyi ödül bırakır | Yeniden çıkar |
| **Boss** | Bölgenin sonundaki büyük düşman | Bölgenin son odası | Yenilince sonraki bölgeyi ve ustalığı açar | Canı dolar |
| **Erlik teklifleri** | İsteğe bağlı pazarlık | Ödül odası, ara ocak | Kazanç verir, bedel ister | Biter |
| **Dash** | Kısa, hızlı atılma | Baştan sende | Saldırının içinden geçersin | Kalır |
| **Parry** | Saldırıyı kılıçla karşılama, Q | Baştan sende | Düşmanı sersemletir | Kalır |
| **Zincir** | Hareketleri kombonun sırasını bozmadan bağlamak | Baştan sende | Kaçsan da komboyu bitirirsin | Kalır |

"Bugün" satırları 22 Aralık'ta koda bakılarak yazıldı. Oyunda bugün eski bir para düzeni var (Kut Özü ve kıvılcım); yenisi onu kaldıracak.

**Güçlenme**

- **Demir.** Aşağıdan getirdiğin, ölünce kaybetmediğin para. Ustalığa her ateşte, silah ve dala evde harcanır. *Örnek: yarıda öldün, 6 demirin var; duruyor, sonraki koşuda üstüne eklenir.* **Onaylı**, miktarlar öneri. **Bugün:** yok.
- **Kıvılcım.** Düşman öldükçe saçılır, o koşuda, yalnız ara ocakta ateşin yanında harcanır; satıcı yoktur. **Kalıcı hiçbir şeyi yükseltmez.** Üç işi var: şifa almak, Totem almak, önüne gelen Totem seçeneklerini yenilemek. *Örnek: ara ocakta 30 kıvılcımın var; ya bir Totem ya iki şifa alırsın.* **Onaylı**, fiyatlar öneri. **Bugün:** var, eski işiyle: ocak yakar, Kara İz siler, ölünce dörtte biri kalır.
- **Ustalık.** Silahın değil, **senin** seviyen; hangi silahı alırsan al geçerlidir. 5 seviye var, her bölge birini açar; boss'u yenmeden sonrakini alamazsın. *Örnek: Kül Bozkırı'nda 1. seviyeyi aldın. Demirin artsa da 2. seviye için önce Aldaçı'yı yenmen gerekir.* **Onaylı**, hasar ve fiyat öneri. **Bugün:** yok.
- **Damga.** Bir hareketine takılan özel güç. Bir kez bulursun, hep senindir; her ateşte bedava takar ve değiştirirsin. Ustalığın arttıkça Damganın hasarı da artar. *Örnek: Ateş Damgası kombona takılı; son vuruşun düşmanı tutuşturur.* **Onaylı:** kalıcı oluşu ve her ateşte değişmesi. **Onaylı değil:** her harekete ayrı Damga (parry dahil) kullanıcının isteğidir, ama Ateş, Deprem, Serap, Gök Gürültüsü listesi henüz öneridir. **Bugün:** ana oyunda ateşin ikisi (kombo ve dash) baştan takılı, ağır vuruşunki yalnız test odasında. Bulma ve ateşte takma yok.
- **Totem.** Yalnız o koşu için aldığın güç; oynayışını değiştirir. En çok üç tane taşırsın, dördüncüsü çıkarsa biriyle değiştirirsin. *Örnek: Örs'ü aldın; bu koşuda baltayı karşılayıp açığa vurmaya bakarsın. Ölünce gider.* **Onaylı:** koşuluk oluşu, üç sınırı. Yel Adımı, Örs ve Kül Sureti **beğenildi, denenecek.** **Bugün:** eski ve zayıf 6 tane var; üç yenisi yok.
- **Silah ve vuruş (dal).** Silah kombonu ve ağır vuruşunu belirler; koşuya tek silahla inersin. Dal, o silaha eklenen yeni bir vuruştur. *Örnek: Yankı dalı açılınca kombonun son vuruşu ileri bir dalga yollar.* **Onaylı**, dalların listesi öneri. **Bugün:** yalnız eğri kılıç var, dal yok.

**Yerler**

- **Kor.** Ocaktan sıçrayıp göğsüne yapışan ateş. Hikâyenin parçasıdır; toplanmaz, harcanmaz. *Örnek: ölürsün, Kor seni ocağa çeker.* **Onaylı** (hikâye). **Bugün:** ölünce yeni koşu başlar, ama Kor oyunda görünmez.
- **Köz.** Bazı odalarda yanan küçük ateş, bedava şifa. *Örnek: 2 canın kaldı, köze dokundun, 4 oldu.* **Onaylı**, sayılar öneri. **Bugün:** yok; işini Küçük İye yapıyor.
- **Ocak.** Evdeki ocak; ölünce burada, küllerin içinde uyanırsın. Ustalık, silah seçimi, Damga ve ilk Totem burada, hepsi kılıçla vurarak; menü yok. *Örnek: örse üç kez vurup ustalık aldın, bir oyma kırdın, karanlığa dash attın.* **Onaylı.** **Bugün:** ilk odada var; can doldurur, ilk Totem'i verir, eski Ocak ağacını açar.
- **Ara ocak.** Bölgenin ortasındaki durak, boss'tan önceki hazırlık. *Örnek: boss'a 2 canla geliyordun; sönük ateşi kılıcınla yaktın, kıvılcımla şifa aldın, yolda bulduğun Damgayı taktın.* Sohbette adı "mola ateşi". **Onaylı:** Damga ve ustalık burada da değişir. Fiyatlar öneri. **Bugün:** 4. odada bir ocak var; yalnız can doldurur.
- **Ateş.** Evdeki ocak, ara ocak ve bölge ocağının ortak adı; köz sayılmaz. Yoldakiler sönüktür, kılıcınla yakarsın. Evdeki ateş hep yanar (Şef'in yorumu; dayanağı Od Ana'nın "Sönmeyecek" sözü). Işığın içi güvenlidir. *Örnek: Damganı değiştirdin, ışığın dışında bekleyen Körmös'te denedin.* **Onaylı**; dışarıda kaç düşman bekleyeceği denenmedi. **Bugün:** yok.
- **Bölge ocağı.** Bölgenin sonundaki sönmüş ocak; boss onun bekçisidir. Boss'u yenince yakarsın; canın dolar, ustalık alır, Damga takarsın. *Örnek: Aldaçı'yı yendin, ocak yandı; ölürsen evde uyanır, buradan inersin.* **Şef'in seçimi**, koşunun buradan sürmesi **öneri.** **Bugün:** yok.
- **Bölge.** Kendi düşmanları ve boss'u olan büyük parça; beş tane. *Örnek: Kül Bozkırı, sonunda Aldaçı.* **Onaylı.** **Bugün:** tek bölüm var, eski orman adlarıyla.
- **Oda.** Bölgenin içindeki tek alan; dövüş, engel, ödül olabilir. Odaların dizilişi her koşuda değişir. *Örnek: geçen sefer ilk oda Körmös'tü, bu sefer domuz.* **Onaylı**, kuruluşu açık. **Bugün:** 5 oda ve bir Sapma Odası; sıra hep aynı, geri dönülmez.
- **Koşu.** Ocaktan inişinle ölümün arasında geçen bir oyun. *Örnek: indin, 6 oda geçtin, öldün; bir koşu bitti.* **Onaylı.** **Bugün:** var, her koşu 1. odadan başlar.
- **Güç odası.** Boss'a gücü yetmeyenin aradığı gücü bulduğu oda. *Örnek: uçan boss'a yetişemiyorsun; odada bulduğun Damga uzağa vuruyor.* Kullanıcının fikri, **sonra konuşulacak**. **Bugün:** yok.
- **Sapma Odası.** İstersen girdiğin zor yan oda. *Örnek: canın dolu, girdin; bütün düşmanları yenince bir Totem ve demir aldın.* **Öneri.** **Bugün:** var; ödülü Totem ve eski para, içeride kara sis birikir.

**Düşmanlar ve pazarlık**

- **Elit.** Sıradan düşmandan iri ve zor, boss'tan küçük. *Örnek: Baş Körmös baltayı iki kez indirir; yenince 3 demir, üstüne Damga ya da Totem'den birini seçersin.* **Onaylı**, ödülü Şef kararı. **Bugün:** yok.
- **Boss.** Bölgenin sınavı. Yenince sonraki bölge ve sonraki ustalık açılır. *Örnek: Aldaçı önce yerde dövüşür, canı yarılanınca havalanır.* **Onaylı.** **Bugün:** yerinde eski Orman İyesi var; ateşle tutuşmuyor, bu eksik.
- **Erlik teklifleri.** Erlik bir kazanç ve bedelini açıkça söyler; istemezsen bedelsiz geçersin. *Örnek: canın dolar, ama sonraki iki odada şifa çıkmaz.* **Onaylı**, içerikleri öneri. **Bugün:** yok.

**Savunma**

- **Dash.** Kısa atılma; o anda darbe almazsın, düşmanın içinden geçersin. Kaçışa ayrıca ödül yok. *Örnek: balta inerken içinden geçtin, Körmös'ün arkasındasın.* **Onaylı.** **Bugün:** var.
- **Parry.** Saldırı değecekken Q'ya basarsın; kılıç saldırıyı karşılar, düşman sersemler. *Örnek: baltayı karşıladın, Körmös 1,9 saniye açık; tam kombo rahat sığar.* **Onaylı**, sayıları öneri. **Bugün:** var; eski boss'un hamleleri karşılanamaz.
- **Zincir.** Dash ve parry kombonun sırasını silmez; kaldığın yerden vurursun. *Örnek: iki kez kestin, balta kalktı; içinden geçip döndün, üçüncü vuruşu indirdin.* **Onaylı** ("açık daha zevkli"). **Bugün:** ana oyunda.

### Ölünce ne kalır, ne gider (onaylı)

| Kalır | Gider |
|---|---|
| Ustalık | Totemler |
| Harcanmamış demir | Kıvılcım |
| Açılan silahlar ve vuruşlar | Bölgede gelinen yer |
| Damgalar, takılı oldukları yerde | Odaların dizilişi |
| Açılan bölgeler | |

Ocakta canın dolu uyanırsın. Düşmanlar ve boss'un canı da yenilenir.

**Örnek.** Kara Irmak'ta öldün: ustalığın 3, 8 demirin, 20 kıvılcımın, 2 Totem'in vardı. Ocakta uyanırsın: ustalığın hâlâ 3, 8 demirin duruyor, Damgaların takılı. 20 kıvılcım ve 2 Totem gitti. Yeni bir Totem seçer, **yaktığın son ocaktan**, yani Kara Irmak'ın başından inersin; Kül Bozkırı'nı baştan geçmezsin, istersen dönersin. Odalar başka dizilmiştir.

### En çok karışanlar

- **Demir / Kıvılcım:** Demir kalır, seni kalıcı güçlendirir. Kıvılcım o koşuda biter, yalnız şifa ve Totem alır.
- **Damga / Totem:** Damga senindir, bir harekete takılır, ölünce kalır. Totem o koşunundur, rastgele gelir, ölünce gider.
- **Kor / Köz:** Kor göğsündedir, seni ocağa döndürür. Köz yerdedir, can verir.
- **Ocak / Ara ocak / Bölge ocağı:** Ocak evdedir, orada uyanırsın. Ara ocak yolun ortasıdır, kıvılcım orada harcanır. Bölge ocağı sondadır, boss yenilince yakılır. Damga ve ustalık üçünde de değişir, silah yalnız evde.

## 1. Bir koşu

**Ocakta.** Eğri kılıcın örste duruyor. Geçen inişlerden getirdiğin demirle ilk ustalığını alıyorsun: her silahla daha sert vuruyorsun, kılıcının ilk dalı da açılıyor (öneri), kombonun son vuruşu ileri bir dalga yolluyor. Bu kalıcı. Geçen koşularda bulduğun Damgalar da duruyor; ikisini takıyorsun: Gün kombona, Gök ağır vuruşuna. Sonra önüne rastgele üç Totem geliyor, birini seçiyorsun: Örs; sersem düşmana her vuruşun kombonun son vuruşu gibi iniyor. Bu yalnız bu koşu için. İniyorsun; yollar geçen seferkiyle aynı değil.

**İlk oda.** Kül Bozkırı'nın açık düzlüğü; ufukta Erlik'in demir dağı, daha küçücük ([akış](#kül-bozkırının-akışı-dağa-yürüyorsun-şimdilik), şimdilik). İki Körmös ağır adımlarla geliyor: sivri miğferli, ölü bozkır savaşçıları. Biri baltasını iki eliyle kaldırıyor, boş gözleri turkuaz yanıyor; dash'le içinden geçiyorsun, balta yere saplanıyor. Arkasından tam kombo. Öbürünün baltası inerken kaçmıyorsun; kılıcınla karşılıyorsun. Çelik çınlıyor, Körmös geriye savruluyor, kombo onun.

**Birleşim.** Kombon bir Körmös'ü tutuşturuyor. Ağır vuruşunun şimşeği düştüğü yeri yakıyor: Gün ile Gök birleşti. Baltasını karşıladığın öbürü akkor kesiliyor, üç vuruşta dağılıyor; o da Totem'inden.

**Ödül.** Bir eliti yeniyor, bir can kurtarıyorsun. Damga ile Totem arasında seçiyorsun: Deniz Damgası. Artık senin, ölsen de gitmez; sıradaki ateşte takarsın.

**Yol ayrımı.** İki yoldan birini seçmiştin. Öbüründe ne kaldığını merak edip geri dönüyorsun.

**Karar.** Kül Domuzu yeri eşeliyor, arkanda bir Okçu Körmös yay geriyor. Domuzun üstünden zıplarsan yanında inersin, ama ok havada yakalar. İçinden dash atarsan ikisinden de kurtulursun, ama domuza yetişmen uzar.

**Ölünce.** Küllerin içinde uyanıyorsun; ışığın kenarında turkuaz gözler bekliyor. Totem gitmiş. Ustalığın, demirin, dalın ve Damgaların duruyor. Boş yuvana Deniz'i takıyorsun, önüne üç yeni Totem geliyor. Yaktığın son ocaktan iniyorsun; Aldaçı'yı henüz yenmedin, o yüzden evdeki ocaktan, yine Kül Bozkırı'na.

## 2. Büyüme kuralları

| | Prototip: Kül Bozkırı (hedef, öneri) | Tam oyun, beş bölge (tahmin) |
|---|---|---|
| Silah | 3 | 8–10 |
| Boy / Damga | 3 / 9 (onaylı) | 6 / 18 (yere çakış da açılırsa 24) |
| Totem | 10–12 (bugün oyunda 6) | 30 |
| Düşman | 4 + elit (onaylı) | 20 + elitler |
| Boss | Aldaçı (onaylı) | 5 |
| Oda | 16–20 | 80–100 |
| Koşu | 15–20 dk | Bölge başına 15–20 dk; koşu açılan son bölgeden başladığı için uzamaz |

**Bölgeler (onaylı):** Kül Bozkırı, Kemik Ormanı, Kara Irmak, Ruhlar Yurdu, Demir Saray. Prototip yalnız Kül Bozkırı. İlk çıkış 1, 3 ve 5 (senaryo).

**Hiç değişmeyenler:**
- Koşuya evde seçilen tek silahla inilir, koşu boyunca değişmez (onaylı). Ustalık, silah ve dal demirle alınır; Damga bulunur, demir isteyip istemediği **açık** (6. bölüm).
- Ustalık oyuncunundur, bütün silahlara işler. Düşman yalnız bölgeye göre güçlenir, oyuncunun gücüne göre değil ve ondan yavaş (onaylı; 6. bölüm).
- Hareket, dash, tutunma, havada vuruş ve yere çakış bütün silahlarda ortaktır. Silaha özel olan yalnız yerdeki kombo ve ağır vuruştur.
- Damga bir harekete takılır, kalıcıdır, her ateşte bedava değişir (onaylı). Totem koşuluktur, en çok üç taşınır (onaylı). Yeni içerik yeni tuş istemez.
- Harita sabit değildir, geriye dönülebilir (onaylı).
- Kalkan ve blok yok. **Parry var** (onaylı; ayrı tuş Q, hissi sert; 4. bölüm). Dash'in ve zıplamanın kendi ödülü yok; Damga ya da Totem ekleyebilir. Hiçbir hareket oyuncuyu yerinde bekletmez.
- Kaçılamayan düşman hamlesi yok.

| Yeni | Yanıtlaması gerekenler |
|---|---|
| Silah | Kombosu ve ağır vuruşu nasıl başka bir ritim verir? Zayıf yanı ne? |
| Silah dalı | Hangi yeni vuruşu ya da biçimi verir? Yalnız sayı artırıyorsa reddedilir; sayıyı ustalık artırır |
| Boy | Gücü üç harekette nasıl görünür? Oynayışı mı değiştiriyor, yalnız hasarı mı? Yalnız hasarsa reddedilir. Eski boylarla hangi çiftleri kurar? |
| Totem | Koşuyu değiştirecek kadar güçlü mü? Etkisi gözle görülüyor mu? Hangi Damgalarla birleşiyor? Onlarsız da işe yarıyor mu? |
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
| Ağır vuruş | Yerde basılı tut: önce ilk vuruş çıkar, bitince 0,35 sn hazırlık | X | Oyunda; toplarken yürünür. Hazırlığın ilk vuruştan sonra başlaması onaylı ("Yeni"), ana oyunda |
| Havada vuruş | Havada vur | X | Oyunda; aynı zıplamada yinelenir |
| Yere çakış ve kalkış | Havada aşağı + vur | Aşağı + X | Oyunda; dümdüz iner, çarpıştan 0,2 sn sonra serbestsin, kalkışı her hareket keser |
| Elle asılıp çıkma | Kenara doğru yön tuşu | Sol çubuk | Oyunda; her kenarda, 50–96 birim yükseklikte |
| Darbe, ölüm | – | – | Oyunda; 0,25 sn sersemlik, 0,8 sn dokunulmazlık |
| Etkileşim | E | Y | Oyunda |
| Eğilme, kayma | S; eğikken dash | Aşağı; B | **Yapılmadı** (karar duruyor) |
| Kılıç çekme, sokma | – | – | **Yapılmadı** |
| Parry | Q; yedek L, sağ fare | LB | *Oyunda*; 4. bölüm |
| Yatıştırma | R | – | Oyunda; tasarımda **kalkacak**, tuşu boşalacak |

Dash'te karakteri boyayan renk kapalı (onaylı). Çift basışla dash ayarlardan kapatılabilmeli.

**Vuruşlar (oyunda):**

| Vuruş | Hazırlık / isabet / toparlanma | Hasar | Önde erişim |
|---|---|---|---|
| Kombo 1 ve 2 | 50 / 80 / 140 ms | 1 + 1 | 28 birim |
| Kombo 3 | 90 / 100 / 260 ms | 2 | 35 |
| Ağır | İlk vuruş (1 hasar) bitince 350 + 60 / 100 / 300 ms | 3 | 35 |
| Havada | 70 / 80 / 140 ms | 1 | 38 |
| Yere çakış | İniş / 80 / 120 ms | 2 | 29, arkada 19 |

Tam kombo 0,99 saniyedir ve 4 hasar verir; son vuruşu 0,63 saniyede değer (duraksamalarla ölçülen 0,73). Basılı tutmak da 0,73 saniyede 4 hasar eder: ikisi denk. Düşmanın açığı buna göre ölçülür. Oyuncunun canı 5.

**Akıcılık:** Dash ve zıplama vuruşu toparlanırken keser; ağır vuruşun 60 ms'lik hazırlığını da keser. Ağır vuruş toplanırken ve toparlanırken yürünür.

**Kombo zinciri (onaylı, 22 Aralık; kullanıcı test odasında oynadı: "açık daha zevkli", ana oyuna: "Evet, alınsın"; ana oyunda):**

- Dash ve parry kombonun sırasını silmez; bitince 0,25 sn içinde sıradaki vuruş çıkar. Zıplama, havada vuruş, ağır vuruş ve darbe siler.
- Dash sürerken basılan vuruş 20 birim ileri atılır, hasarı artmaz.
- Dash basışı 0,20 sn hatırlanır.
- Zincirler: Kaç ve Bitir, Birinden Ötekine, Karşıla ve İndir (0,73 sn'de 4 hasar), Çak ve Biç, Peşinden Yetiş ([ayrıntı](kombo-fikirleri.md)).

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

**Kesin olan (kullanıcı):** Parry var, kalkan ve blok yok (19 Aralık: "parry kalkmadı [...] o olucak"). Ayrı tuşla yapılır, tuşu Q (20 Aralık: "ayrı bir tuş olsun, hissiyatı güzel olması lazım"). Çarpmanın hissi bütün düşmanlarda **sert** ("Hep sert olsun"). Silahla karşılama Şef'in çıkarımı.

**Durum:** Ana oyunda açık (20 Aralık, kullanıcı: "serti begendim anaoyuna ekle bunları"); eski kurtların yerinde beş Körmös var. Aşağıdaki sayılar denemenin sayılarıdır, kullanıcı kararı değildir. Geçerli kaynak: `data/player_parry_hard.tres` (sert), `data/player_parry.tres` (şimdi kullanılmayan yumuşak hâl), `design/kod/DEVIR.md`.

**Bir an.** İki Körmös arasındasın. Öndeki baltasını iki eliyle başının arkasına kaldırıyor, gözleri turkuaz yanıyor. Dash atarsan arkadakinin yanına düşersin. Bekliyorsun; balta inerken karşılama tuşuna basıyorsun. Kılıcın yukarı kalkıyor, çelik çınlıyor, oyun bir an donuyor. Balta geri tepiyor, Körmös sendeliyor. Sen yerindesin ve serbestsin: tam kombo, elin hızlıysa üstüne bir ağır vuruş.

| Kural | Bugünkü deneme |
|---|---|
| Tuş | Q; yedek sağ fare, L, kolda LB |
| Pencere | Basınca hemen açılır, 200 ms. Art arda basınca 100, sonra 60 ms; 500 ms bekleyince ya da başarınca yine 200 |
| Başarı | Saldırı kesilir, can gitmez. Düşman 1.900 ms sersemler: tam kombo rahat sığar, üstüne ağır vuruş yalnız 0,1 sn içinde başlarsan. Sen hemen serbestsin |
| His (sert) | 180 ms duraksama, yönlü sarsıntı, düşman 22 birim savrulur, kıvılcım, parlama, çınlama ve tok darbe |
| Ödül | **Yalnız açıklık.** Can, kıvılcım ya da gösterge vermez |
| Iska | 100 ms ne vurabilirsin ne karşılayabilirsin. Art arda ıskada yalnız parry'nin beklemesi 300, sonra 450 ms'ye uzar. Yürüme, zıplama, dash hep serbest |
| Yön ve yer | Yalnız baktığın yönden, yalnız yerde |
| Karşılanan | Bugün Körmös'ün baltası ve Kül Domuzu'nun koşusu. Tasarımda turkuaz yakın saldırılar; ok kırılıp düşer, Okçu sersemlemez |
| Karşılanmayan | Mor saldırılar, yer dalgası, arkadan gelen |
| Boss ve elit (öneri) | Hamle kesilir, sersemlik 500 ms. Baş Körmös'ün zırhını kırmaz. Orman İyesi bugün karşılanamaz, ayrı kod ister |
| KARAR 24 Aralık 2026: | Savunan Körmös'ün omuz demirini Q da kırar; Baş Körmös'ün zırhı kuralı değişmedi. |

- **Tuşa basıp durmak:** Robot ölçümünde saldırıların en çok beşte birini karşılar; doğru anda basan 30'da 30 tutturur. Yarım saniyede bir basan hâlâ yarıya yakınını karşılar.
- **Dash'ten farkı:** Dash güvenlidir ve kalabalıktan çıkarır; balta indikten sonra tam komboya yer açar. Parry yerinde tutar ve daha çok yer açar (6 canlı Körmös'e tam kombo ve iki vuruş). Parry bilmeyen oyuncu da oyunu bitirebilmeli; fark denemede tartılacak.
- **Akıcılık:** Parry vuruşun hazırlığını ve toparlanmasını keser, isabet anını kesmez; yürürken yapılır; basılı tutmanın işi yok. Başarılı parry'den sonra her hareket hemen çıkar. Sert his uzun dondurduğu için kalabalık dövüşte akıcılığa bakılacak.
- **Ağaç ve silahlar:** Parry bütün silahlarda ortaktır.
- **Damga:** Kullanıcı parry'nin de kendi Damgası olsun istiyor (22 Aralık); hangisi olacağı onaylı değil. "Parry'ye Damga takılmaz" (21 Aralık, Şef'in önerisi) GEÇERSİZ.

**Karakter hareketi:** Bugün ikinci vuruşun var olan bir karesi kullanılıyor, çizim üretilmedi. Yürürken basınca ayaklar kısa süre kayar, kılıç duruşa girerken ve çıkarken bir karede belirip kaybolur. Kendi hareketi istenirse bir video gerekir, ayrı onay.

## 5. Silahlar ve silah ağacı

Silahlar küçüktür: bir yeni silah, bir kombo ve bir ağır vuruş demektir. İlk silah eğri kılıç. Ötekiler açık; ikinci için çekiç aday.

**Ağaç kalıbı (öneri):** Her silahın iki kolu vardır: vuruş ve biçim. Biçim dallarından aynı anda biri takılıdır, evde değiştirilir. Her ustalık seviyesi elindeki silahın bir dalını da açar; kalanlar demirle alınır.

| Eğri kılıç (öneri) | Dal | Ne verir |
|---|---|---|
| Vuruş | Yankı | Kombonun son vuruşu kısa bir dalga yollar |
| Vuruş | Dönüş kesiği | Dash'ten sonraki ilk vuruş arkanda kalan düşmana döner |
| Vuruş | Savuran | Ağır vuruş hafif düşmanı uçurur, çarptığı da sersemler |
| Biçim | Uzun ağız | Menzil uzar, ilk vuruş yavaşlar |
| Biçim | Çifte ağız | İkinci vuruş arkanı da keser, menzil kısalır |

Eski yedi daldan ikisi düştü: Kor oluğu ısıyla birlikte rafta; "fazladan damga yuvası" dalının yeri kalmadı, çünkü her yuva bir harekettir.

## 6. Ustalık, Damga, Totem, Erlik teklifleri

| | Ne | Ne zaman | Neyi değiştirir |
|---|---|---|---|
| Ustalık | Her ateşte, demirle; bölge başına bir seviye | Kalıcı | Bütün silahların ve Damgaların hasarı |
| Silah ağacı | Evde, demirle | Kalıcı | Kombo ve ağır vuruşun biçimi |
| Damga | Aşağıda bulunur, her ateşte takılır | Kalıcı | Takıldığı hareketin etkisi |
| Totem | Evde, ara ocakta, zor oda ya da elitte; hep üçten biri | Koşuluk; ölünce gider | O koşunun oynanışı |

**Ustalık (onaylı, 22 Aralık, kullanıcı: "bu güzel"):**

- Çırağın seviyesidir, silahın değil; bütün silahlara işler. 5 seviye, demirle her ateşte alınır, kalıcıdır.
- Her bölge bir seviye açar. Boss yenilmeden sonraki seviye alınamaz; yolunu, boss'un beklediği bölge ocağı açar (Şef'in seçimi). Fazla demir silah ve dal açar ya da birikir.
- Ölünce evdeki ocakta uyanılır, yakılan son ocaktan, yani açılan son bölgenin başından inilir; istenirse eski bölgeye dönülür.
- Düşman yalnız bölgeye göre güçlenir, oyuncunun gücüne göre değil ve ondan yavaş.
- Damganın hasarı ustalıkla büyür. Bağışıklık yok, boss da tutuşur (bugün tutuşmuyor, eksik).

**Sayılar (öneri, denenmedi):** ustalık başına hasar ilk değerin +%25'i, bölge başına düşman canı ilk değerin +%15'i; ikisi de üst üste toplanır, katlanmaz. 6 canlı Körmös, yalnız kombo (1 + 1 + 2), kaç isabette ölür:

| Bölge | Körmös'ün canı | Bölgeye girişte | Seviye alınınca | Hiç yükseltmeden |
|---|---|---|---|---|
| 1. Kül Bozkırı | 6 | 5 | 4 | 5 |
| 2. Kemik Ormanı | 6,9 | 5 | 4 | 6 |
| 3. Kara Irmak | 7,8 | 5 | 4 | 6 |
| 4. Ruhlar Yurdu | 8,7 | 4 | **4** | 7 |
| 5. Demir Saray | 9,6 | 4 | **4** | 8 |
| 5. seviyeyle Kül Bozkırı'na dönünce | 6 | 3 (bir tam kombo) ya da tek ağır vuruş | | |

- **Sorun:** 4. ve 5. bölgede yeni seviye Körmös'te hissedilmiyor, isabet sayısı değişmiyor.
- **Önerimiz: düşman canı +%20.** O zaman beş bölgenin hepsinde girişte 5, seviye alınınca 4 isabet olur; yükseltmeyen 5, 6, 7, 8, 9 isabet vurur. Düşman yine oyuncudan yavaş güçlenir.
- **Koda not:** Can ve hasar bugün tam sayı; 1,25 hasar yazılamaz. Küsuratlı can ya da bütün sayıları büyütmek gerekir.

**İlk deneme (öneri):** yalnız Kül Bozkırı'nda 1. seviye ve üç Totem: Yel Adımı, Örs, Kül Sureti.

**Damga (onaylı, 21 Aralık):** Üç yuva vardır: kombo vuruşu, ağır vuruş, dash. Her yuvada bir Damga durur. Yere çakışa şimdilik Damga konmaz. **Kalıcıdır:** bulununca sende kalır, ölünce silinmez. **Her ateşte bedava** takılır ve değiştirilir (22 Aralık). İlk sürüm 3 boy × 3 hareket = **9 Damga**. Boylar Gün (ateş), Gök (şimşek) ve Deniz (don). Aynı boydan iki Damga birbirini güçlendirir, farklı boylar birleşir.

> **GEÇERSİZ (aynı gün, kullanıcı kastını açıkladı):** Damganın ölünce silinmesi, her koşuda yolda yeniden bulunması ve ocakta seçilen başlangıç Damgası.

**Nereden gelir (öneri):** Güç odalarından, elitlerden ve boss'lardan. Aynı Damga ikinci kez çıkmaz; hepsi bulununca yerine Totem ya da demir gelir. Bulunması demir istemez; "her kalıcı açılım demirle" kararıyla ilişkisi **açık**.

**Hangi ateş (onaylı, 22 Aralık: "Evet, kesinleşsin"):** üçü de; ev, ara ocak, bölge ocağı. Koşuda bulduğun Damgayı boss'tan önce takar, hemen denersin.

**Etki kuralı (öneri):** Damga oynayışı değiştirir; hasar yüzdesi veren Damga yok. İşareti kılıçta görünür, etki kılıçtan çıkar.

**Her boyun işi ayrı (öneri):** Gün yeri tutar, yanan yer kalır. Gök sıçrar, uzaktakine yetişir. Deniz yavaşlatır, düşmanın açığını uzatır.

> **Not (22 Aralık):** Kullanıcı her harekete ayrı Damga istiyor, parry dahil; o zaman dördüncü yuva gelir ve bu tablo ile çiftler değişir. İlk liste önerisi Ateş (kombo), Deprem (ağır vuruş), Serap (dash), Gök Gürültüsü (parry); **henüz onaylı değil** ([araştırma](damga-hareket-arastirma.md)). Karar çıkana kadar tablo duruyor.

| Dokuz Damga (öneri) | Gün · ateş | Gök · şimşek | Deniz · don |
|---|---|---|---|
| **Kombo** (son vuruş) | Vurulan tutuşur | Yandaki düşmana sıçrar | Vurulan yavaşlar |
| **Ağır vuruş** | Önünde ateş duvarı kalır | Vurduğun yere şimşek iner | Vurulan kısa süre donar |
| **Dash** | Arkanda ateş izi kalır | İçinden geçtiğin işaretlenir; ona sonraki vuruşun şimşek çaktırır | İçinden geçtiğin yavaşlar |

**Sonraya: yere çakış.** Şimdi yapılmaz (kullanıcı: "yere çakışa bir şey koyma şimdilik"). Eski öneri kaybolmasın diye duruyor:

| Sonraya | Gün · ateş | Gök · şimşek | Deniz · don |
|---|---|---|---|
| **Yere çakış** | Çevrende ateş halkası | Yakındaki üç düşmana çakar | Yer buz tutar, basan kayar |

| Çift (öneri) | Etki |
|---|---|
| Gün + Gün | Yanma daha uzun sürer ve yakındakine geçer |
| Gök + Gök | Şimşek bir düşmana daha sıçrar |
| Deniz + Deniz | Yavaşlayan düşman ikinci isabette donar |
| Gün + Gök | Yıldırımın düştüğü yer yanar (senaryodaki örnek) |
| Gün + Deniz | Buhar: içindeki düşman ıskalar |
| Gök + Deniz | Donmuş düşman şimşeği çevresine dağıtır |

- Her yuvada tek Damga durur. Çıkardığın kaybolmaz, her ateşte yeniden takılır.
- Çift etkisi iki Damga nerede olursa olsun açılır; üç yuva doluyken en çok 3 çift eder.
- Boss ve elit donmaz, yalnız yavaşlar.
- "İşaret" bir Damga etkisidir; eski "düşmana damga basma" hareketi geri gelmedi.

**Totem (onaylı, 21 Aralık: "totemler olsun bence, o oynanışa rastgelelik katan güzel bir detay"):** Koşuluktur, ölünce gider. **Güçlü olmalıdır; koşuyu farklı kılan odur.** Bir koşuda **en çok üç** tane taşınır (onaylı, 22 Aralık: "Üç olsun").

**İlk üç Totem (kullanıcı beğendi, 22 Aralık; oyunda denenmedi):**

| Totem | Ne yapar | Kullanıcının sözü |
|---|---|---|
| **Yel Adımı** | Kılıcın değince dash hemen dolar | "Beğendim" |
| **Örs** | Sersem ya da açıktaki düşmana her vuruş kombonun son vuruşu sayılır: 2 hasar | "bu da tamam" |
| **Kül Sureti** | Dash'e başladığın yerde 1,2 sn külden bir çırak kalır, seninle vurur, 1 hasar | "Beğendim, sonuncu olsun" |

Kalan sekiz fikir ve puanlar: [totem-fikirleri.md](totem-fikirleri.md).

| Sıra | Nereden | Bedel |
|---|---|---|
| 1 | Evdeki ocak | Yok |
| 2 | Ara ocakta, ateşin yanı | Kıvılcım |
| 3 | Zor oda (Sapma) ya da elit | Dövüş |

Her birinde rastgele üçten biri seçilir. Üçü doluyken gelen, biriyle değiştirilir. Bu dağıtım kullanıcıya anlatıldı, itiraz etmedi.

- **Bugün oyunda:** eski 6 Totem ve 2 yuva; Ocak ağacıyla 4'e çıkar.
- **Eskiler (öneri):** Yel Adımı ve Kıvılcım Çırağı'nın adı kalır, etkisi değişir. Ocak Nefesi, Çatlak Kıran, Sis Kancası, Ruh Fısıltısı ve Rezonans kalkar.
- **Boşa düşmesin (öneri):** Sunulan üçü ayrı oynayışlardandır; en az biri takılı Damgalarla birleşir.

**Örnek oyunlar (Şef'in aktardığı):** Rogue Legacy 2'de kalıcı rün ile koşuluk relik yan yana durur; Hollow Knight'ta tılsım yalnız bankta değişir.

**Töz kalktı (onaylı, 21 Aralık):** Damga ile aynı işi yapıyordu. Dash'e ya da vuruşa eklenen kurt efekti de yok; kurdun yeri ayrıca açık ([kurt.md](../acik-konular/kurt.md)). Eski Töz fikirleri Ek B'de.

**Erlik teklifleri:** Kendiliğinden dolan ceza göstergesi yok; silah yükseltmek cezalandırmaz (onaylı). Erlik arada bir pazarlık eder, kazanç da bedel de açık yazılıdır, istemezsen bedelsiz geçersin. İçerikleri öneri:

| Teklif | Kazanç | Bedel |
|---|---|---|
| Elitin totemi | Üç Totemden birini seç | Sonraki dövüş odasında fazladan bir elit |
| Demir payı | 6 demir, ikinci dalgayı yenince senin | Sonraki dövüş odasına ikinci bir dalga gelir |
| Can avansı | Canın dolar | Sonraki 2 odada şifa çıkmaz |
| Takas | Bir Totemini, sunulan üçünden biriyle değiştir | Sonraki oda ödülü çıkmaz |

- **Kaç tane:** Koşuda en çok 2: biri bir ödül odasında, biri ara ocakta.
- **Üst üste:** Aynı anda tek teklif sürer; bedeli bitmeden yenisi sunulmaz.
- **Sınır:** Bedel en çok 3 oda sürer, boss odasına taşınmaz, can ya da demir silmez. Bitene kadar ekranda küçük bir işaret ve kalan oda sayısı durur.
- **Geri dönünce (öneri):** "Sonraki oda" ilk kez girilen oda demektir; temizlenmiş odaya dönmek bedeli ödetmez.
- **Koşul:** Bedelin ödeneceği oda kalmadıysa o teklif çıkmaz.
- **Defter:** Aldığın teklifler ve dövdüğün dallar yalnız hikâyede anılır; oyunu etkilemez.

Hazır ateş ve Uzun ateş ısıyla birlikte rafta. Eski "fazladan yuva" teklifi de düştü; yuva sayısı üç harekete bağlı.

**Koda not:** Kara İz göstergesi, düzeyleri, HUD çubuğu ve yatıştırma kalkar; Küçük İye'nin yerine köz gelir. Kut Özü, 20 Özlük Ocak ağacı, ölünce taşınan kıvılcım payı ve Ocak harlama bedeli kalkar.

### Ekonomi

İki birim var (onaylı), sayılar öneri ve **denenmedi**.

| | Demir | Kıvılcım |
|---|---|---|
| Ömrü | Kalıcı; ölünce hepsi kalır | Koşuluk; ölünce gider |
| Nereden | Demir kapısı 3, elit 3, Sapma 4, boss 12 | Her düşman 3–5, kıvılcım kapısı 10 |
| Koşu başına | Yarıda ölünce 5–8, boss yenilince yaklaşık 25 | Yaklaşık 60; yarısı ara ocağa kadar |
| Nereye | Her ateşte ustalık; evde silah kalıbı ve dal | Yalnız ara ocakta, ateşin yanında; kalıcı bir şey almaz |

| Demirle | Fiyat | Kıvılcımla | Fiyat |
|---|---|---|---|
| Ustalık 1 | 10 | Şifa, 2 can | 12 |
| Ustalık 2, 3, 4, 5 | 30'ar | Üç Totemden birini seç | 25 |
| Bir silahın 1–2. dalı | 6 | Sunulan Totemleri yenile | 6 |
| 3–4. dalı | 10 | | |
| 5. dalı | 14 | | |
| Yeni silah kalıbı | 25 | | |

**Not (kıvılcım dengesi):** Ödül odasında harcama kalktı. Ara ocaktan sonra kazanılan yaklaşık 30 kıvılcım, koşu sonraki bölgenin ara ocağına varmazsa boşa gider. Sayılar değişmedi, denemede bakılacak.

**Ustalık ne zaman dolar:** 1. seviye en çok iki yarım koşu. Sonrakiler için boss'u yendiğin koşunun yaklaşık 25 demiri ve bir yarım koşu; demiri dala harcadıysan daha uzun. Fiyat 10'da kalsaydı yeni bölgeye girer girmez alınırdı. Aynı nedenle boss'un ilk yenişte 24 demir vermesi kalktı.

**Toplam:** iki yarım koşuya bir boss yenişi sayılırsa koşu başına ortalama yaklaşık 13 demir.

| | Demir | Koşu |
|---|---|---|
| Beş ustalık | 130 | 10 |
| Oyunu bitirmek: bölge başına iki yarım koşu, bir yeniş | 190 kazanılır; 60'ı silah ve dala kalır | 15 |
| Her şey: beş ustalık, iki yeni kalıp, üç silahın bütün dalları | 272 | 21 |
| Yalnız prototip: ustalık 1, iki yeni kalıp, bütün dallar | 192 | 15 |

Bir silahın beş dalı 46 demir. Hesapta ustalıkla gelen beş dal tek silaha gitti; prototipte gelen tek dal en ucuzu. Dal ya da silah artarsa toplam uzar.

**Boss ödülü:** 12 demir. Bölge ocağı yakılır: can dolar, sonraki bölge ve sonraki ustalık açılır. Bulunmamış bir Damga verir (hepsi bulunduysa üç Totemden biri). **Teklifle bağı:** Ateşin yanında bedel kıvılcımdır, Erlik'te risk.

## 7. Düşmanlar: Kül Bozkırı

Kadro ve roller onaylı; saldırı, kaçış ve ceza öneri. Bölgenin dersi: **hazırlığı oku, kaç ya da karşıla, açığa vur.**

**İlk sürüm (Şef kararı, 19 Aralık):** her düşman tek hamleyle çizilir. Körmös'ün yer süpürmesi ve domuzun dişi **sonra**; birer ek video demekler.

| Düşman | Rolü | Saldırısı | Nasıl kaçılır | Nasıl cezalandırılır |
|---|---|---|---|---|
| **Körmös** | Yürüyen dövüşçü | Baltayı iki eliyle tepeden indirir (turkuaz). Sonra: yeri süpürür (mor) | İçinden dash ya da parry | Balta saplıyken tam kombo |
| **Kül Domuzu** | Atılan | Uzun düz koşu (turkuaz). Sonra: diş atar | Üstünden zıpla, içinden dash ya da parry | Kayarak durunca ağır vuruş |
| **Kül Kuşu** (ad taslak) | Uçan | Yukarıda süzülür, bulunduğun yere çapraz dalar | Yerini değiştir, dalışın altından koş | Yükselirken havada vuruş |
| **Okçu Körmös** | Uzaktan atan | Omzundan ok söker, diz çöker, gerer, bel hizasında tek ok atar (turkuaz) | Okun içinden ona doğru dash; parry oku kırar | Ok sökerken yola çık, gererken yanında ol |
| **Baş Körmös** (elit) | İri, zırhlı | Baltayı art arda iki kez indirir, ikincisi hızlı (turkuaz) | İki kaçış art arda; ilkini dash, ikincisini parry | Yalnız ikinci indirmeden sonra; zırhı ağır vuruş ve yere çakış kırar |

**Okçu Körmös (kullanıcı, 22 Aralık):** sıradan ve düz bir düşman, baltalıyla aynı ordudan. Okları "sırtına saplı olsun". Saldırı uyarısı omzundan ok sökmesidir; yanına girince zayıftır. Körmös çeşidi üçte kalır: baltalı, okçu, Baş Körmös (kullanıcı: "tamam"). Oku **ıslık çalarak** gelir (kullanıcı: "Evet, ıslıklı"): kısa ve pes ses, okçu ekran dışındayken de duyulur; asıl uyarı yine turkuaz göz. Öneri: aynı odada en çok iki okçu.

- **Hazırlık (öneri, denenmedi): 800 ms.** 350 oku söker, 450 diz çöküp gerer. Sonra 700 ms toparlanır. 150 birimden atar.
- **Yetişme:** 150 birimden kısa koşu, dash ve ileri atılan vuruş 0,36 sn sürer; 0,25 sn tepkiyle 0,61. Ok çıkmadan 0,19 sn pay kalır.
- **Zayıflığı (öneri):** kılıcın her isabeti atışını keser; yakın saldırısı yoktur.

**Elit (onaylı):** sıradan düşman ile boss arası; bazı odalarda çıkar, iyi ödül bırakır. Ödülü (Şef kararı, 22 Aralık): 3 demir; üstüne oyuncu birini seçer: bulunmamış bir Damga ya da üç Totem'den biri. Bütün Damgalar bulunduysa yalnız Totem.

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
| Parry | Hamlesi kesilir, 1.900 ms sersemler (deneme sayısı). Bu sırada yediği kombo süreyi kısaltmaz |
| Kombo 3, ağır vuruş, yere çakış | Hamlesi **kesilir**, 300 ms sersemler, 17–20 birim itilir; ayılınca beklemeden yeni hamleye başlar |
| Ölünce | Beden ve zırh küle dağılır; yukarı kaçan ışık yok |

İlk sürümde arkasına geçersen yalnız döner ve yeniden balta kaldırır.

**Hesap:** Parry'den sonra tam kombo 0,99, üstüne ağır vuruşla 1,8 saniye sürer; 1,9 saniyelik sersemliğe ancak 0,1 saniyelik tepkiyle sığar. İlk vuruş ve ağır vuruş (Karşıla ve İndir) 0,73 saniyede 4 hasar eder. Dash + tam kombonun son vuruşu 0,79 saniyede değer; Körmös isabetten sonra 0,8 sn toparlandığı için sığar. Sersemleyen Körmös, sen durmadan vursan da ikinci kombonun son vuruşundan 0,09 sn önce indirir: tuşa basıp durmak onu kilitlemez.

### Kül Domuzu

> Domuz artık oyunda. Aşağıdaki sayılar ilk tasarımın; parry dışında koda uydurulmadı. Geçerli sayılar `data/enemies/boar.tres` ve `design/kod/DEVIR.md`.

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
| İlk parry (Q) | Koşusu kesilir, **yüzündeki demir kırılır**; domuz 1,9 sn açık kalır. Kırılma ona hasar vermez, 12 birim iter; 70 birim içindeki öteki düşmanlar 1 hasar alıp sersemler. Demiri kırık domuz her vuruştan 1 fazla hasar alır |
| Sonraki parry'ler | Normal parry: 1,9 sn sersemler, kırılma yok. Demiri yalnız Q kırar |
| Ağır vuruş, yere çakış | Hazırlıkta ya da toparlanırken 400 ms sersemler ve hamlesi kesilir. **Koşarken durmaz**, hasar alır |
| Ölünce | Koşarken ölürse kayarak dağılır |

İlk sürümde yanına girersen vurmaz; geri geri yürüyüp koşu mesafesi açar.

**Hesap:** 200 ms'lik parry penceresinde domuz 76 birim yol alır: boyunun bir buçuk katı. Koşuya karşı dash'in 0,09 sn payı var. Zıplayınca ayağın 0,43 sn yeterince yüksekte kalır, domuz en çok 0,24 saniyede geçer. Dash'ten sonra yürüyerek yaklaşık 0,55 saniyede yetişilir ve bir kombo sığar.

### Video için çekim listesi (öneri)

Her hamlede hazırlık, isabet ve toparlanma ayrı ayrı kesilebilmeli; süreler oyunda ayarlanır, bu yüzden aralarında belirgin duruşlar olmalı.
- **Körmös:** yürüyüş, balta indirme, irkilme ve sersemleme. Sersemleme parry için de kullanılır: balta geri teper, gövde arkaya açılır. Yer süpürme sonra.
- **Kül Domuzu:** yürüyüş, eşeleme ve koşu ve kayarak duruş, sersemleme. Diş sonra.
- Dağılma, kül püskürmesi ve kül tozu efekttir, göz ışığı ayrı katmandır; hiçbiri videoya gömülmez. Temas tek başına hasar vermez.

## 9. Odalar ve koşu

**Harita (onaylı, 21 Aralık):** Sabit değil, koşudan koşuya değişir; geriye dönülebilir. Nasıl kurulacağı **açık**. Aşağısı öneri:

- **Geri dönüş:** Temizlenen oda boş kalır. Yoksa geri dönmek kıvılcım toplama işine döner.
- **İki yönlü odalar:** Asılmayla en çok 90 birim çıkılır; daha yüksek bir iniş geri dönüşü keser, basamak ister.
- **Nereden inilir (onaylı):** Açılan son bölgenin başından; istersen eski bölgeden. Orası yaktığın son bölge ocağıdır (Şef'in seçimi).
- **Ocakta (onaylı, 22 Aralık: "Evet, bu olsun"):** Tek ekranlık bir yer; dar ışık, ötesi karanlık. Düşman ışığa giremez, kenarında bekler. Totem oyması kırılır, ustalık için örse üç kez vurulur, Damga dikili taştan kılıca geçer. İniş karanlığa dash; kapı ve bekleme yok. **Görünüşü yeniden konuşuluyor**, yerleşim ve durumlar öneri: [ocak-tasarimi.md](ocak-tasarimi.md).
- **Ateş kuralı (kesin, 22 Aralık: "Evet, kesinleşsin"):**

| | Ev | Ara ocak | Bölge ocağı |
|---|---|---|---|
| Damga (bedava), ustalık (demirle) | Değişir | Değişir | Değişir |
| Silah | Seçilir | – | – |
| Totem | Bedava | Kıvılcımla | – |

- **Ateşin çevresi (onaylı yön, denenmedi):** Yoldaki ateş sönüktür, kılıçla yakılır. Evdeki ateş hep yanar (Şef'in yorumu; dayanağı Od Ana'nın "Sönmeyecek" sözü). Işığın içi güvenli, süre sınırı yok. Dışında çoğu zaman düşman bekler; dövüşü oyuncu başlatır, yeni gücünü orada dener. Kaç düşman, ne sıklıkta ve hangi ateşte kimse olmayacağı oynayarak ayarlanır.
- **Bir bölgenin sırası (en kısa yol):** Ocak → 4–5 oda → ara ocak → 4–5 oda → boss → bölge ocağı. Bölge başına yaklaşık 15 dk; geri dönüşler buna eklenir. Koşunun bölge ocağından sonraki bölgeye sürmesi **öneri**.
- **Havuz 16 odayla başlar (öneri):** 8 dövüş, 3 engel, 2 ödül, 2 elit, 1 Sapma. Her dövüş odasının 3 dizilimi olur; kapı düşmanlar bitince açılır.
- **Engel odaları bugünkü hareketlerle kurulur:** zıplama, dash, asılıp çıkma. 50 birime kadar zıplanır; asılma için güvenli tasarım sınırı 90 birim. Eğilme isteyen oda, eğilme yapılınca.
- **Ödüller:** Totem, kıvılcım, demir, köz. Bazen iki kapı çıkar, üstünde ödül işareti olur.
- **Köz:** Od Ana'nın küçük ateşi. Dokununca 2 can verir, sonra söner; koşuda 1–2 tane.
- **Ara ocak:** kıvılcım yalnız burada, ateşin yanında harcanır.
- **Ödül odası:** ödülünü bedava verir. Erlik teklifi burada ya da ara ocakta gelir.
- **Güç odası:** kullanıcının fikri, sonra konuşulacak ([kararlar.md](kararlar.md), Açık). Ayrıntısı yok; öneride Damganın bir kaynağı.

### Kül Bozkırı'nın akışı: dağa yürüyorsun (şimdilik)

> **Şimdilik, kesin onay değil (22 Aralık 2026):** Akış Şef'in önerisi, kullanıcı "olabilir" dedi. Dağ ve yıkık oba kullanıcının fikri. Oda sayıları, Kül Kuşu'nun yeri ve kurallar bizim önerimiz; hiçbiri denenmedi. **Bugün:** yok, ana oyunda eski ormanın odaları var.

Erlik'in demir dağı bütün oyunun hedefidir; kapısı beşinci bölgede, Demir Saray'dadır (kullanıcı düzelttirdi, 22 Aralık 2026). Kül Bozkırı'nda ufukta küçük ve ulaşılmazdır; oyuncu nereye gittiğini ona bakarak bilir. Durakların sırası sabittir, içlerindeki odalar her koşuda değişir. Başlangıç, ara ocak ve boss yerinde kalabilir.

| Durak | Yer | Düşman | Dövüşte ne öğretir | Yerin dövüşe etkisi | Oda (öneri) |
|---|---|---|---|---|---|
| **1. Açık bozkır** | Boş düzlük, uzakta dağ | İlk iki Körmös | Hazırlığı oku: içinden dash ya da parry, sonra tam kombo | Saklanacak yer yok. İki Körmös iki yandan gelmeli, yoksa yürüyüp uzaklaşmak yeter | 2 |
| **2. Yıkık oba** | Çökmüş çadırlar, devrik kağnı, sönmüş ocaklar. Erlik'e borcunu ödeyememiş eski bir oba (uydurma) | Kül Domuzu; sonra Körmös'le birlikte | Hattan çık: üstünden zıpla, içinden dash ya da parry | Domuz çadırın içinden fırlar. Kağnı duvar sayılır: koşan domuz çarparsa 1,6 sn açık kalır (duvar kuralı oyunda) | 2–3 |
| **3. Ara ocak** | Obanın ortası; kılıçla yakınca yıkıntılar aydınlanır | Işığın dışında bekleyenler | Yeni Damga ya da Totem hemen denenir | Işığın içi güvenli, dövüşü sen başlatırsın | 1, sabit |
| **4. Kurganlar ve balballar** | Mezar tepeleri, dikili taşlar | Okçu Körmös; sonra Körmös'le birlikte. İçi açık kurganda Baş Körmös | Uzaktakine yetiş: tırman, yay gerilirken yanında ol | Okçu tepede, Körmös iki tepenin arasındaki çukurda: yukarıda ok, aşağıda balta | 2–3, ayrıca Sapma |
| **5. Bozkırın sonu** | Kül rüzgârı, kopuk dev zincirler, Kemik Ormanı'na geçen yol | Kül Kuşu; sonra Kül Domuzu'yla. Yolun başında Aldaçı | Yukarıyı da oku: dalıştan çekil, yükselirken havada vur | Zincirler asılıp çıkılan platformdur; aynısı Aldaçı'nın alanında da durur | 2, ayrıca boss |

**Oda sayısı (öneri):** en kısa yolda 8–10 oda: ara ocaktan önce 4–5, sonra 4–5. Bu bölümün başındaki bölge sırasıyla aynı. Oda başına 1, ara ocağa 1, boss'a 3 dk sayılırsa 12–14 dk eder; Sapma ve geri dönüşle 15–20 dk hedefine girer (kâğıt hesabı).

**Kül Kuşu bozkırın sonuna yakışır (öneri):**
- Dalışı, Aldaçı'nın havadaki dalışının küçüğüdür; boss'tan hemen önce öğretir.
- Kül Domuzu ile ikilisi hazır (7. bölüm); oyuncu domuzu o sırada tanıyordur.
- Kaynaktaki akrabası üör, kötü ölmüş ya da gömülmemiş ölünün ruhudur; kuş sürüsü gibi uçar, fırtına çıkarır ([kaynak](../story/dusman-kaynak-kormos-cesitleri.md)). Kül rüzgârına uyar, kurganın gömülü ölüsüne uymaz.

**Kurallar (öneri):**
- **Düşman durağında tanıtılır,** tanıdıktan sonraki koşularda öteki duraklara da karışır. Kavramlar'daki "bu sefer domuz" örneği o koşulardandır.
- **Domuzun çadırdan çıkışı vurmaz:** önce keçe kabarır, domuz çıkar, sonra her zamanki hazırlığı başlar. Önünde yaklaşık 270 birim basamaksız düzlük ister (bugünkü yerleri 272).
- **Ok bel hizasında kalır, aşağı nişan almaz:** asılıp çıkarken 0,32 sn ne dash ne parry var. Okçu bu yüzden karşı tepeden, aynı yükseklikten tehlikelidir. İki tepenin arası tek zıplama ve dash'le geçilmeli; yoksa ok çıkmadan yetişme hesabı (7. bölüm) tutmaz.
- **Balbal siper değil, basamaktır.** Siper oyuncuyu bekletir. Basamak en çok 48 birim, asılma en çok 90.
- **Rüzgâr oyuncuyu itmez,** yalnız uzağı örter; turkuaz gözü ve gökteki kuşu örtmez.
- **Obada yalnız ara ocak yakılır.** Ötekiler çökük ve külle doludur, yoksa oyuncu hepsine vurur.
- **Baş Körmös yalnız kurganda değildir;** onaylı kural "bazı odalarda" der, bozkırın sonunda da çıkabilir. Kurganda Sapma'nın 4 demiri ile elitin 3 demiri toplanır mı, **açık**.

**Zayıf yanları:**
1. **En büyüğü: koşular benzeşir.** Prototipte her şeyi açmak yaklaşık 15 koşu (Ekonomi); oyuncu aynı beş durağı aynı sırayla 15 kez geçer. 16 odalık havuz duraklara bölününce her odayı yaklaşık iki koşuda bir görür. Karşılığı: tanınan düşmanların karışması, durak içinde iki yol, havuzun 20 odaya yaklaşması. Yetmezse ilk esnetilecek şey durakların sırasıdır.
2. **Kurganda bulunan Damga geç kalır.** Ara ocak arkada kalmıştır; oyuncu geri dönmezse Damgayı ancak boss'tan sonra takar. Oysa ateş kuralının nedeni bulunanın hemen denenmesiydi. Öneri: Sapma, 4. durağın ilk odasından ayrılsın, dönüş bir oda olsun. Güç odası da ilk iki durakta olmalı.
3. **Açık bozkır en boş durak.** Tek düşman, düz yer. İki odadan uzun sürmemeli.
4. **Oba, çırağın kendi obası sanılabilir.** Yarı yarıya küle gömülü, çok eski görünmeli.
5. **Kül Kuşu'nu öğrenmeye iki oda kalıyor,** üstelik kül rengi kuş kül rengi gökte zor seçilir.

## 10. Çizim ve ses

- Demirci çırağı ana oyunda oyuncu olarak açık; 3. bölümdeki "oyunda" hareketlerin görünüşü bağlı.
- Damga ve Totem etkileri, yanma, şimşek ve don efekttir; karakter karelerine gömülmez.
- Asıl oyunda hiç ses yok. Dövüş tarifi sessiz denenirse his eksik ölçülür; en az: hafif vuruş, ağır vuruş, hazırlık uyarısı, parry çınlaması, koşu ve eşeleme, dağılma.

## 11. Yapım sırası (öneri)

1. **Körmös, Kül Domuzu ve parry, kutuyla.** 8. bölümün sayıları, düşman başına tek hamle; önce tek tek, sonra üç Körmös, sonra ikisi birlikte. Kredi yok.
2. **Kalan kadro:** Okçu Körmös, Kül Kuşu, Baş Körmös.
3. **Damga:** önce Gün ve Gök, iki yuva, bir birleşim. Sonra üç boy, üç yuva: dokuzu.
4. **Ustalık ve Totem denemesi:** Kül Bozkırı'nda 1. seviye; Totemler Yel Adımı, Örs, en son Kül Sureti. Sonra silah ağacı, demir, ara ocak, teklifler.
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
- **Isı çıkınca dövüşün kendi ritmi kalmadı.** Boşluğu Damgalar ve düşmanlar doldurmalı. İlk koşuda hiç Damga yok; bu yüzden ilk Damga ilk odalarda gelmeli.
- **Hep aynı üç Damga takılırsa** koşular benzeşir. Damga kalıcı olduğu için çeşitliliği Totem taşımalı; etkisi zayıf kalırsa bu risk büyür.
- **Dokuz Damga çabuk biterse** elit ve boss ödülü tükenir. Koşu başına kaç Damga geleceği ayarlanmalı.
- **Birleşimler ekranı doldurursa** düşman hazırlığı görünmez olur. Etki sönük kalmalı, işaret parlak.
- **Teklifler hep alınır ya da hiç alınmazsa** kazanç ya da bedel ayarlanır.
- **Ocak her ölümde aynı kalırsa** sıkar. Uyanmadan inişe 2 saniye yetmeli, hiçbir şey durdurmamalı.
- **Işıkta durup dışarıdaki düşman kesilirse** güvenli yer hileye döner. Düşman, kılıcın ışıktan yetişemeyeceği kadar geride beklemeli (öneri).
- **Demir biriktirme işe dönerse:** aynı seviye ya da dal için üç koşudan fazla beklemek sıkar.
- **Ustalık hissedilmezse** yalnız sayı olur. İsabet sayısı düşmeli ve yanında bir dal gelmeli.
- **Eski bölgede demir toplamak:** güçlü oyuncu Kül Bozkırı'nda kolay demir toplar. Ustalık sınırı bunu tutar; dallar için sorun olursa eski bölgenin demiri azalır.

**Yapılmayacaklar:** kalkan ve blok, dash'e ve kıl payı kaçışa ödül, davul, ateş dışında Damga değiştirme, satıcı ve dükkân odası, silah kapma, koşuda silah değiştirme, ocakta dövülen cevher, koşuluk kılıç kademesi, 10 seviye, silah başına ayrı seviye, oyuncuya göre güçlenen düşman, "rün" sözcüğü, düşman olarak kurt, dash'e ya da vuruşa kurt efekti, Töz, hasar yüzdesi veren Damga (öneri), ayrı özel hamle tuşu, dayanıklılık çubuğu, kendiliğinden dolan ceza göstergesi, üçüncü birim, iyeler, uyanan kişinin bir şey açması.

## 13. Hikâyeyle uyum

| Hikâyede | Oynanışta | Durum |
|---|---|---|
| Beş bölge, kadro, boylar, üç yuva, tek silah, Töz yok, değişen harita | Aynı | Uyumlu; her harekete ayrı Damga onaylanırsa ikisi de değişir |
| Ustalık 5 seviye, demirle ocakta; yakılan bölge ocağı sonrakini açar | Aynı; ocağı boss yenilince yakarsın | Uyumlu (ocak Şef'in seçimi) |
| 1. seviyenin yolu baştan açıktır, demirle alınır (hikâyedeki nedeni öneri) | Aynı, 10 demir | Uyumlu |
| Ölünce evde uyanma, yakılan son ocaktan iniş; kalanlar ve gidenler | Aynı; o ocak açılan son bölgenin başıdır | Uyumlu (ocak Şef'in seçimi) |
| Erlik'in adamları ocak ışığına giremez | Işığın kenarında bekler, çıkmadan saldırmazlar | Uyumlu |
| Kıvılcım yalnız o inişte şifaya ve Totem'e harcanır | Aynı | Uyumlu |
| Totem külden oyma: evde üçten biri, yolda kıvılcımla ya da düşmanın külünden | Evde, ara ocakta, zor oda ya da elitte; en çok üç | Uyumlu (oyma Şef'in seçimi) |
| Erlik demir, Totem ya da can önerir | Aynı | Uyumlu |
| Dash'le içinden geçilene sonraki vuruş şimşek çaktırır | Aynı (öneri) | Uyumlu |
| Isı rafta | Ek A | Uyumlu |
| İlk kombo bir körmösü dağıtır | Açılıştaki körmösler 4 can, kombo 4 hasar | Uyumlu |
| İlk ağır vuruş üçünü de savurur | Ağır vuruş önündekilerin hepsine değer, 20 birim iter | Üçü de öndeyse uyumlu |
| Kurtarılan can, damgasını silaha kazıtır | Damga güç odası, elit ve boss'tan gelir (öneri), her ateşte takılır | Açık: bu yerlerde bir can kurtarılıyor denebilir |
| Savunma: dash, zıplama ve parry | Aynı | Uyumlu |
| Kurt bizim tarafta | Düşman değil | Açık konu |
| Açılışta yer yarılır, yeraltına düşülür; dağ ilk kez uzakta görünür | Dağ ufukta, kapısı Demir Saray'da | Uyumlu |
| Albastı ve Obur düşmanlar arasında | Kül Bozkırı kadrosunda yok | Sonraki bölgelere (Ek B) |
| Mor rengin karşılığı yok | Mor, dash'in yetmediği saldırı | Açık |

---

## Ek A. Rafta: ısıt, döv, su ver

> **RAFTA (19 Aralık 2026).** Kullanıcı denemeyi oynadı: "bana tam geçmedi". Oyunun merkezi değil. İleride tek bir silahın özelliği olabilir (Töz seçeneği 21 Aralık'ta düştü). Sayılar kaybolmasın diye aynen duruyor; oynanan sürüm `scenes/trial/heat_trial.tscn`.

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

**Töz fikirleri (Töz kalktı, 21 Aralık; hareket fikirleri kayıt için duruyor):** At (iki dash hakkı), Boğa (ağır vuruşla 48 birim ileri omuz), Kartal (ikinci zıplama, yere çakışta halka dalga), Geyik (kayma uzar; kayma yapılmadı). Kurt çıktı.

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
