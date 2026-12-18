# Yol haritası: tam oyun

Son güncelleme: 18 Aralık 2026 · Yol haritası sohbeti tutar; Şef değişiklikleri ona iletir. Bu dosya durumun tek özetidir.
Geçerli belgeler: [hikâye](story/hikaye-demirci.md) (onaylı), [oynanış tasarımı](oynanis/tasarim.md) (3. sürüm, kalkansız), [oynanış kararları](oynanis/kararlar.md), [eksik listesi](gap/oyun-eksikleri.md) (eski tasarıma göre, beklemede).
Eskiyen, yalnız geçmiş olarak duranlar: story/hikaye-tek-sayfa.md, kara-iz-*.md, hikaye-yonleri.md, yeni-yonler.md, senaryo.md (mitoloji tablosu hâlâ kaynak).

## Yapılacaklar

Sıra kararı (18 Aralık 2026): önce ana karakter, sonra düşmanlar, sonra ötekiler. Kullanıcının sözü: "Önce anakarakteri yapalım da düşmanlara vs geçeriz [...] artık anakarakteri oyunda görmek istiyorum".
İşaretler: [x] bitti, [~] sürüyor, [ ] başlamadı.

**Dövüş denemesi**
- [~] Kalkansız ısı denemesi: kuruldu, oynanması bekleniyor · kullanıcıda

**1. Ana karakter**
- [x] Görünüş seçildi: demirci çırağı, çekiçsiz, genç
- [x] Kalkan sırttan çıktı, kusurlar düzeltildi, katman altları dolduruldu (11 katman: kın, çizme, pantolon, baş, yüz, gömlek, önlük, kılıç, kuşak, kor, kol)
- [x] Tek karelik duruş test odasında oyuncu olarak görünüyor (`scenes/test_room.tscn`, F6; Şef doğruladı; eski çırağa tek ayarla dönülür)
- [x] Genel görünüş, hareket üretimi için onaylandı (18 Aralık, "Evet, üret")
- [x] Bekleme (sade tek nefes, 2,8 sn), koşma ve geçiş kareleri: onaylı, test odasında
- [x] Zıplama, düşme, iniş (videodan): onaylı, test odasında
- [x] Üçlü kombo (videodan): onaylı, test odasında
- [~] Savurma izi ve toz efektleri · kod, kredisiz
- [~] Ağır vuruş: kareler hazır, bağlı değil (ana oyun kodunda ağır vuruş yok)
- [~] Dash: geçici, koşunun bir karesi
- [ ] Darbe alma, ölüm, su verme, eğilme, kayma · yok
- [ ] İkinci vuruş zayıf okunuyor
- [ ] Vuruştan sonra kılıcı kınına sokma hareketi yok
- [ ] Isı, kılıç kındayken görünmüyor · öneri: kabza ve kın ağzı da kızarsın; kullanıcı onaylamadı
- [ ] Alın bağının rengi · yanıt gelene kadar olduğu gibi
- Kredi: kalan 12.132 (gün başı 24.165). Plan: art_src/character/anim/kredi_plani.md
- [ ] Kılıcın üç hâli ayrı katman: soğuk, kızıl, akkor · sahibi yok
- [ ] Kor'un parlaması · sahibi yok
- [ ] Eski kam çırağını oyundan kaldır · sahibi yok

**2. Düşmanlar** (hepsinin tasarımı yazıldı, görünüşü yok; sırası gelmedi)
- [ ] Körmös · kodda eski hâli (Sis Kurdu) ve denemede kutu hâli var
- [ ] Albastı · kodda eski hâli var (Kara İz Gölgesi)
- [ ] Demir Gömlekli · kod yok
- [ ] Cüruf Atan · kod yok
- [ ] Obur · kod yok
- [ ] Çırak körmösler · kod yok
- [ ] Kalfa (seçkin) · kod yok
- [ ] Aldaçı (boss) · kodda eski hâli var (Orman İyesi)

**3. Ötekiler** (sırası gelmedi)
- [ ] Mekânlar
- [ ] Arayüz
- [ ] Ses

## Çerçeve (kullanıcının sözleri)

- "iskeleti çıkart değil de sen yine bugünkü gibi tasarla, oyunun çıkış süresi uzasın hiç önemli değil." Oyun küçültülmez; harita sırayı gösterir. Tarih yok, geçiş şartı var. Kredi engel değil, not.
- "hades tarzı bir çok oyun var; bizim farkımız 1. türk mitolojisinden gelme, ikinci ve asıl önemli olan oynanış mekanikleri ve hissiyatı."
- Oynanış önce gelir; hikâye kısa.

## Kesinleşenler

| Konu | Karar | Kullanıcının sözü |
|---|---|---|
| Ana düşman | Erlik Han; kötü değil, alacaklı yargıç; öldürülmez | "Doğrudan Erlik Han"; "Erlik daha kötü olsun" seçilmedi |
| Kahraman | Erlik'in demir dağına inen demirci çırağı | "Evet, demirci olsun" |
| Hikâye | hikaye-demirci.md oyunun temeli | "Evet, bu olsun" |
| Silahlar | Çeşit çeşit; ocakta kalıcı yükseltilir; silah kapma yok | "silah çeşitleri olur, onları upgrade ederim" |
| Damga | Silaha kazınan işaret; "rün" denmez | "Damga olabilir tamam" |
| Ceza göstergesi | Yok; yalnız isteğe bağlı Erlik teklifleri | "oyuncuyu neden cezalandırıyoruz"; "erlik teklifleri" |
| Kayma | Eğikken dash alçaktan kayar | "3. evet" |
| Kazanç | Demir kalıcı (ölünce kalır, silaha dal dövdürür); Kıvılcım koşuluk (şifa ve damga alır, ölünce gider). Eski Ocak ağacı ve eski birimler kalkar | Seçim: "İki şey: Demir ve Kıvılcım" |
| Oba | Uyananlar ocakta durur ve konuşur; hiçbir şey açmaz. Bütün açılımlar demirle | Seçim: "Yalnız hikâye olsun" |
| Silah sayısı | Koşuya tek silahla girilir, ocakta seçilir; geçiş yok | Seçim: "Tek silah, ocakta seçilir" |
| İyeler | Yeraltında iye yok. Orman İyesi'nin dövüşü Aldaçı'ya; şifa Od Ana'nın közünden | Seçim: "İyeler kalksın" |
| Eğilme | Var | 17 Aralık |
| Savunma | Kalkan, blok ve örs (kalkanla parry) yok. Savunma yalnız dash ve zıplama. Önceki "kalkan var" kararı geçersiz | 18 Aralık, ısı denemesini oynadıktan sonra: "kalkan olmasın ya, vazgeçtim" |
| Dash ödülü | Yok; kıl payı kaçış ısı vermez (Şef'in aktardığı yorum) | "herşeyde de kullanıcıyı ödüllendirmek bilemedim, dash te olabilir" |
| Üretim modeli | Durağan görsel Seedream; akan hareket için video serbest (Seedance 2.0 Mini 480p, 4 sn, yaklaşık 1.706 kredi). Kredi çok dikkatli harcanır; her onayda model adı ve bedel yazılır. Önceki "yalnız Seedream" kuralı geçersiz | 18 Aralık akşamı: "resimlerle yapamıyoruz, mecbur videoya döneceğiz" |
| Kare denetimi | Üretilen kareler oyuna alınmadan önce Şef bakar | "kontrol etmeden alma" |
| Karakter düzeni | Bekleme sade (tek nefes); 12 katmanlı modüler düzen sürer | "mevcut şekilde devam edelim, elleme" |
| Akıcılık | Ölçüt: hiçbir hareket oyuncuyu yerinde bekletmez (ölçütün açılımı Şef'in) | "akıcılık önemli bu arada" |
| Sabitler | Türk mitolojisi; 2D pixel art; davul yok; Töz ve Kor adları; her şey modüler; 294→147 px | Önceki günler |

**Genel olarak beğenilen, ayrıntısı onaylanmamış:** Töz = koşu başında seçilen ata ruhu; Damga koşuda toplanır; yükseltmeler sayı değil yeni vuruş verir ("çok güzel gidiyoruz").
**Denemeye bırakılan:** ana hareket "ısıt, döv, su ver" ve su verme ("denemede bakalım").

## Eksikler ve açık kararlar (18 Aralık sabah taraması)

### Kapananlar (18 Aralık sabah)
Kazanç ve para birimleri, obanın işlevi, koşudaki silah sayısı, iyeler. Kararlar yukarıdaki tabloda. Ekonominin sayıları (bir dal kaç demir) öneri olarak tasarıma yazılıyor, denenmedi.

### Kullanıcının sonraya bıraktıkları
1. **Sondan sonra oyun** ("Sonraya bırakalım"): 3. bölge tasarlanırken.
2. **Damganın adı** ("Sonraya bırakalım"): etki adı mı (Od), boy adı mı; damgaların tam listesi yazılırken. Aynı anda netleşecek: hikâyede damgayı kurtarılan can kazıyor, oyunda damga kıvılcımla da alınıyor (öneri: can kazır, kıvılcım bedeldir).

### Sırası gelince konuşulacak boşluklar
3. **Ses.** Oyunda hiç ses yok; tasarımın yarısı seste. Yön hiç konuşulmadı; ilk denemeye bile 8 geçici ses gerek (B1 açılınca).
4. **Arayüz.** Eski üç yön eski konsepte göreydi. Yeni ihtiyaç: ısı çubuğu yok, damga yuvaları, Töz, teklif işareti, demir ve kıvılcım sayacı (A7).
5. **Boss ödülü.** Oba bir şey açmadığı için boss yenmenin oyundaki ödülü ayrıca düşünülmeli.

### Karar bekleyenler
0. **Kılıçla karşılama (parry) olsun mu?** Kalkan kalkınca doğdu; Şef kullanıcıya soracak, yanıt gelmedi.
6. **Karakterin görünüşü: karar verildi (18 Aralık).** Demirci çırağı, çekiçsiz ("Çekiçsiz olsun"); yaş genç kalır ("Yaş böyle kalsın"); oyundaki çırağın piksel ölçütünde. Hedef: art_src/character/player_demirci/hedef_294.png, katmanlar parca/ (govde, onluk, kusak; cekic.png kapalı duruyor, betik rotus.py çekiçli kurar, yeniden çalıştırılırsa çekiç çıkarılmalı). Görünüş için harcama 318 kredi. Kalan iş ve güncel durum: Yapılacaklar, Ana karakter. Çekiç ocakta ve ileride silah olarak kullanılabilir (öneri).
7. **Oyunun adı:** Kut / DEMİR DAĞ / KOR. Marka kontrolü yapılmadı.
8. **Erlik tekliflerinin içeriği** (7 örnek yazıldı, onaylanmadı).
9. **Hikâyenin taslak yerleri:** replikler, iki sonun ayrıntısı, Koca Demirci'nin rolü.

### Oynanış önerileri (3. sürümde yazılı, kullanıcı onaylamadı)
- İşaret renkleri: turkuaz = içinden dash geçer, mor = dash yetmez.
- Düşman kaçış tablosu: her düşman "nasıl kaçılır, nasıl cezalandırılır" diye tanımlı.
- Aldaçı'nın üç saldırısı.
- Sersemleme yerine "devrilme".
- Boğa Tözü'nün yeni etkisi.
- Uzun ateş teklifinin bedeli.

### Doğrulanmayanlar
10. Töz'lerin hayvan adları, Yelbegen ve Tepegöz ayrıntıları kaynaktan doğrulanmadı.

### Oynanmadan bilinemeyenler
11. Kızan silah keyifli mi, su verme gerçek bir seçim mi. İlk deneme kalkanlı oynandı, izlenim olumlu ("bu tamam güzel"); kalkansız hâli oynanmadı.

### Eskiyen kayıtlar (temizlik)
12. Koddaki adlar: Totem, Kara İz, yatıştırma, Sis Kurdu, Orman İyesi.
13. Notion "Oyun Merkezi" eski hikâyeyi ve eski sistemleri anlatıyor.
14. Proje skill notu: "model pixel art" ve "eğilme ertelendi" yazıyor, ikisi de eski.
15. 33 maddelik eksik listesi eski tasarıma göre; yeniden elenmeli.
16. design/ ve art_src/ klasörleri git'te izlenmiyor; hiçbir tasarım dosyası commit edilmedi.

### Kalkan kararından doğan iş: bitti (18 Aralık)
tasarim.md 3. sürüm ve hikaye-demirci.md kalkansız yazıldı; Şef ikisini de doğruladı. Savunma dash, zıplama, eğilme ve kayma. Isı sayıları denemeden alındı (+12/+12/+18/+27, soğuma 2,5 sn). Akkorun sersemletmesi kalktı.

### Bir sonraki güncellemede düzeltilecek küçükler
- kararlar.md, "Açık" listesi: "Karakterin görünüşü" satırı eskidi; karar verildi (demirci çırağı, çekiçsiz).
- Oynanış sohbetinin kendi eklediği değişiklik (onay bekliyor): "Demir payı" teklifinin demiri ikinci dalga yenilince verilir.

## A. Tasarım kolu

| # | Tasarım | Durum |
|---|---|---|
| A1 | Dövüş: ısıt, döv, su ver; Erlik teklifleri | 3. sürüm yazıldı (kalkansız); önerileri onay, kendisi deneme bekliyor |
| A2 | Hikâye | Onaylı; replikler ve sonlar taslak |
| A3 | Silahlar: 8–10 silah, her birinin ısınma biçimi ve ağacı | Kılıç örnek; kullanıcı ayrıca açacak |
| A4 | Düşmanlar ve üç boss: 20 düşman | 1. bölge için 6 düşman ve Aldaçı taslak |
| A5 | Üç bölge ve odalar | 1. bölge taslak |
| A6 | Töz (12–15), Damga (30), ekonomi (demir, kıvılcım) | 5 Töz, 8 Damga taslak; ekonomi kararı verildi, sayılar öneri |
| A7 | Görünüş: karakter, mekân, düşman, efekt, arayüz | Karakterin görünüşü karara bağlandı (demirci çırağı, çekiçsiz, genç; art_src/character/player_demirci/hedef_294.png), hareketleri üretilmedi; gerisi başlamadı |
| A8 | Ses ve müzik (davul yok) | Başlamadı |

## B. Yapım kolu

| # | Yapım | Geçiş şartı | Kredi |
|---|---|---|---|
| B1 | Isı denemesi: test odası, kutular, tek körmös, 8 geçici ses | Kullanıcı oynar; akkor "şimdi güçlüyüm" dedirtiyor, su verme gerçek bir seçim | Yok |
| B2 | Dövüşün tamamı: kalabalık, bütün vuruşlar, eğilme ve kayma, ilk 6 düşman | Her düşman farklı bir hareket istiyor | Yok |
| B3 | Damga, Töz, Erlik teklifleri, silah ağacı, Aldaçı | İki koşu birbirinden farklı oynanıyor | Yok |
| B4 | Karışık odalar, kapılar, ödüller | Art arda iki koşu farklı geliyor | Yok |
| B5 | Tek odanın bitmiş hâli: çizim, ses, arayüz; parçalı düşman denemesi | Oda bitmiş oyun gibi görünüyor | Az |
| B6 | 1. bölge, tam çizimle | Baştan sona kutusuz oynanıyor | Çok |
| B7 | İkinci ve üçüncü silah | Üç silah farklı oynanıyor | Orta |
| B8 | 2. ve 3. bölge, iki son | Oyun baştan sona bitiyor | Çok |
| B9 | Dış deneme, denge, oyun kolu, dil, Steam sayfası, çıkış | Yabancı oyuncu anlatılmadan oynuyor | Az |

**B1 durumu (18 Aralık 2026): kalkansız hâli kuruldu, kullanıcının oynaması bekleniyor.** Sahne: `scenes/trial/heat_trial.tscn`; kullanıcı "ısı denemesini başlat" dedi, kuruldu ve kalkanlı hâlini oynadı. Sözleri: "bu tamam güzel"; "test odası oldugu için kalkan işi biraz kolaylaştırdı"; "kalkan olmasın ya, vazgeçtim". Kalkansız sürümde ısı yalnız isabetten geliyor; Şef doğruladı (57/57). Geçiş şartı aynı, henüz sağlanmış sayılmıyor.

Oynarken bakılacaklar:
- Geriye dash körmösten kurtarmıyor; sinir bozucu mu?
- İçinden dash sonrası arada yaklaşık 170 px açılıyor; akıcılığı bozuyor mu?
- Üç körmös fazla mı zor?
- Kılıçla parry eksikliği duyuluyor mu?

**B1 erken yapılmalı:** bütün silahlar, damgalar ve düşmanlar ısı hareketine dayanıyor. Keyifli değilse kâğıttaki her şey değişir. Düşman ve mekân çizimine B5'ten önce geçilmez; ana karakter istisna (18 Aralık, kullanıcı önce onu oyunda görmek istiyor).

## Kenarda bekleyen çizim işleri

Kın katmanı, eğilme hareketi (üretimi onaylıydı, üretilmedi). Hepsi karakterin yeni görünüşle yeniden üretilmesine bağlı. Savunma (kalkan) videosunun katmanlanması düştü: kalkan kalktı.
