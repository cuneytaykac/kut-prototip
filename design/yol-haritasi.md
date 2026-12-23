# Yol haritası: tam oyun

Son güncelleme: 22 Aralık 2026 · Yol haritası sohbeti tutar; Şef değişiklikleri ona iletir. Bu dosya durumun tek özetidir.

**Geçerli belgeler:** [hikâye](story/senaryo.md) · [oynanış tasarımı](oynanis/tasarim.md) · [oynanış kararları](oynanis/kararlar.md) · [Kül Bozkırı'nın düşman görünüşleri](story/dusman-gorunus-kul-bozkiri.md) · [açık konular](acik-konular/OKU.md) · [kod devir notu](kod/DEVIR.md) · [harcama](../art_src/harcama.md)
**Yalnız geçmiş:** `story/eski/` ve [eksik listesi](gap/oyun-eksikleri.md).

## Şu an neredeyiz

Demirci çırağı ana oyunda, hareketlerinin çoğu bitti; parry de (Q) ana oyunda. İlk iki düşman bitti, ikisi de ana oyunun odalarında ve kullanıcı ikisini de kabul etti ("Böyle iyi"): Körmös ve Kül Domuzu. Domuz henüz commit'li değil. Dash ve kılıç ateşi (Damga) onaylandı ve ana oyunda; Damga bulma ve ocakta takma henüz yok. Kombo zinciri ve yeni ağır vuruş ana oyunda, commit'siz. Güçlenme düzeni (ustalık) ve ateş kuralı 22 Aralık'ta onaylandı, kodda yok. Eski Totemler oyunda; yeni üçünden ikisi test odasında. Kalan kredi 121.134.

**Sıra (kullanıcının kararı, 22 Aralık):** önce Kül Bozkırı bitecek; öteki bölgelerin konusu ondan sonra açılır.

## Bitenler ve sürenler (onaylı)

İşaretler: [x] bitti, [~] sürüyor, [ ] başlamadı.

- [x] İlk iki Damga: dash ateşi ve kılıç ateşi · onaylı, ana oyunda baştan takılı (22 Aralık). Sıradaki Damga, her harekete ayrı liste onaylanınca
- [x] Parry · ayrı tuş Q, bütün düşmanlarda sert (kullanıcı, 20 Aralık: "serti begendim anaoyuna ekle bunları"), ana oyunda
- [x] Körmös ana oyunda · kredisiz; eski kurtların yerine beş Körmös, parry ile birlikte
- [x] Kül Domuzu · görünüşü ("Kabul, bu olsun"), hareketleri ("bu okey") ve parry'si onaylı: ilk Q demir yüzü kırar, sonrakiler normal parry; devrilme denendi, istenmedi ("Eski hâline dönsün"). Ana oyunda 2. odada tek, 3. odada bir Körmös'le; kullanıcı oynadı, "Böyle iyi" (21 Aralık). Ayrıntı: [hareket planı](../art_src/enemies/kul_bozkiri/domuz/domuz_hareket_plani.md), [istem](../art_src/enemies/kul_bozkiri/kul_domuzu_istem.md)
- [x] Kombo zinciri (dash ve parry kombonun sırasını silmez) ve ağır vuruşun yeni hazırlığı (ilk vuruş bitince başlar) · oynandı, ana oyunda, **commit'siz** (22 Aralık: "açık daha zevkli", "Evet, alınsın", "Yeni")
- [~] Totemler · bir koşuda en çok üç ("Üç olsun"). Yel Adımı ("Beğendim") ve Örs ("bu da tamam") yalnız test odasında, elle denenmedi. Kül Sureti seçildi ("Beğendim, sonuncu olsun"), yapılmadı. Eski Totemlerin Kara İz'e bağlı etkileri değişecek
- [~] Okçu Körmös görünüşü · sıska beden reddedildi, ince ama kaslı olacak; tek resim onaylı, ElevenLabs arızası yüzünden bekliyor
- [ ] Ocağın görünüşü · **beklemede** ("bu kenarda kalsın bi süre, bu tam içime sinmedi"); önce Kül Bozkırı'nın görünüşü, şu an konuşuluyor

## Kül Bozkırı'nda kalan (Şef'in sıra önerisi; kullanıcı onaylamadı)

1. [ ] Bölgenin görünüşü ve odaların çizimi · konuşuluyor
2. [ ] Okçu Körmös
3. [ ] Kül Kuşu (ad taslak)
4. [ ] Aldaçı (boss)
5. [ ] Baş Körmös (elit)
6. [ ] Ustalık, demir ve Damga takma (kodda yok)
7. [ ] Ateşler: ev ocağı, ara ocak, bölge ocağı
8. [ ] Sesler

**Sırası belli değil:** ikinci silah ([açık konu](acik-konular/OKU.md)).
**Sonra konuşulacak (kullanıcının fikri, 21 Aralık; karar değil):** güç odası ve kapalı odalar.

**Not (kullanıcı, 20 Aralık):** Körmös'ün boşta hâli oyunda fark edilmiyor. Ekli ve bağlı, ama nefes ekranda 1 px ve az görünüyor; v2 nefes yapıldı, oyuna bağlı, kullanıcı daha görmedi (`art_src/enemies/kul_bozkiri/kormos/anim/kormos_bosta_darbe_v1_notu.md`).

**Kredi:** 121.134 (kullanıcı yükseltti, 20 Aralık; sayaç 0), yenilenme 20 Ocak 2027. Bir video yaklaşık 1.631. Kullanıcı: "yine idareli kullanacağız"; her üretim yine tek tek sorulur. Körmös'ün boşta durması, darbesi ve ölümü kredisiz yapıldı; kalan düşmanlarda da önce bu yol denenir.

## Ana karakter

- [x] Oyunda ve commit'li: bekleme, koşu, zıplama, dash, üçlü kombo, ağır vuruş, havada vuruş, yere çakış ve kalkış, darbe alma, ölüm, elle asılıp çıkma (her kenarda). Dash boyaması kapalı.
- [ ] Yapılmayan: kılıcı çekme ve sokma, eğilme, eğik yürüme, kayma, ses.

## Bölgeler

| | Bölge | Boss | Ne zaman |
|---|---|---|---|
| 1 | Kül Bozkırı | Aldaçı | Prototip |
| 2 | Kemik Ormanı | Avcı (ad taslak) | Sonradan |
| 3 | Kara Irmak | Yelbegen | İlk çıkış |
| 4 | Ruhlar Yurdu | Kara kam (ad taslak) | Sonradan |
| 5 | Demir Saray | Erlik Han | İlk çıkış |

**Kül Bozkırı'nın düşmanları**

| Düşman | Dövüşte | Durum |
|---|---|---|
| Körmös | Yürüyen dövüşçü; yarım ay ağızlı baltayla tek vuruş | Bitti, ana oyunda (2. oda 1, 3. oda 2, sapma odası 2) |
| Kül Domuzu | Atılır | Tamam, ana oyunda (21 Aralık): görünüş, hareketler, parry ve yerleri onaylı |
| Kül Kuşu (ad taslak) | Uçar | Sırası gelmedi |
| Okçu Körmös | Uzaktan atar; omzundan ok söker, diz çöker, tek ok | Görünüş: ince ama kaslı, tek resim onaylı; ElevenLabs arızası yüzünden bekliyor |
| Baş Körmös (elit) | İri, zırhlı | Sırası gelmedi |
| Aldaçı (boss) | Yerde savurur, canı yarıya inince havalanır | Sırası gelmedi |

## Çalışma düzeni (19 Aralık)

- **Kullanıcı açıkça onaylamadan tasarım belgesi değişmez** (22 Aralık). Şef önce senaryoya ve beş bölgeye bakar, çelişkiyi söyler, yazılacak satırı gösterir; yalnız onaylanan yazılır.
- Şef ayrıntılarda görüşünü hazır getirir, işleri alt sohbetlere sormadan dağıtır.
- Kullanıcı onayı isteyenler: üretim (kredi), commit, push, belge değişikliği ve büyük yön kararları.
- Sonraya kalan kararlar "açık konular" sohbetinde toplanır: [liste](acik-konular/OKU.md).

## Kesinleşenler

| Konu | Karar | Kullanıcının sözü |
|---|---|---|
| Ana düşman | Erlik Han; kötü değil, alacaklı yargıç; öldürülmez | "Doğrudan Erlik Han"; "Erlik daha kötü olsun" seçilmedi |
| Kahraman | Erlik'in demir dağına inen demirci çırağı | "Evet, demirci olsun" |
| Hikâye | story/senaryo.md oyunun temeli | "Evet, bu olsun" |
| Silahlar | Çeşit çeşit; ocakta demirle yeni silah ve yeni vuruş (dal) açılır; silah kapma yok. 22 Aralık: hasarı silah değil **ustalık** artırır; çırağın seviyesi, 5 basamak, bütün silahlara işler, bölge başına bir. 19 Aralık: silahlar küçük, yalnız kombo ve ağır vuruş silaha özel, öbür hareketler ortak | "silah çeşitleri olur, onları upgrade ederim" |
| Damga | Silaha kazınan işaret; "rün" denmez. 21 Aralık: **kalıcı**, ölünce silinmez; üç yuva (kombo, ağır vuruş, dash), yalnız ocakta değiştirilir (22 Aralık'ta genişledi: her ateşte, bedava; Ateş kuralı satırı); ilk sürüm 9 Damga. 19 Aralık'ın dördüncü yuvası (yere çakış) şimdilik yok | "Damga olabilir tamam"; "yere çakışa bir şey koyma şimdilik, bunlar şimdilik yeterli"; "damgalar kalıcı olabilir ve oyuncu bunu isterse değiştirebilir"; "yalnız ocakta" |
| Totem (21 Aralık) | Kalıyor. Koşuluk: ocakta rastgele üçten biri seçilir, ölünce gider. 22 Aralık: bir koşuda en çok üç; ilk üç Totem Yel Adımı, Örs, Kül Sureti. Evde bedava, ara ocakta kıvılcımla (Ateş kuralı) | "totemler olsun bence, o oynanışa rastgelelik katan güzel bir detay"; "Üç olsun" |
| Ateş kuralı (22 Aralık) | Damga ve ustalık **her ateşte** değişir (ev ocağı, ara ocak, bölge ocağı), Damga değiştirmek bedava. Silah yalnız evde seçilir. Totem evde bedava, ara ocakta kıvılcımla. Satıcı ya da dükkân odası yok | "Evet, kesinleşsin" |
| Ocak (22 Aralık) | Menü değil, ışığın bittiği yer; seçimler kılıçla, körmösler ışığın kenarında bekler. Görünüşü yeniden açıldı, beklemede | "Evet, bu olsun"; "bu kenarda kalsın bi süre, bu tam içime sinmedi" |
| Kombo zinciri (22 Aralık) | Dash ve parry kombonun sırasını silmez; ağır vuruşun hazırlığı ilk vuruş bitince başlar | "açık daha zevkli"; "Evet, alınsın"; "Yeni" |
| Okçu Körmös (22 Aralık) | Düz asker, baltalıyla aynı ordudan, okları sırtına saplı; beden ince ama kaslı, sıska değil. Körmös çeşidi üçte kalır (baltalı, okçu, Baş Körmös) | "sırtına saplı olsun"; "tamam" |
| Kül Bozkırı'nın rengi (23 Aralık) | Küllü altın. Beş bölge yan yana görülüp seçildi. Mor, Ruhlar Yurdu için aday; o bölge sırası gelince konuşulacak | "benim de önerim B" |
| Sıra (22 Aralık) | Önce Kül Bozkırı bitecek, öteki bölgeler sonra | Şef'in aktardığı karar |
| Boylar (19 Aralık) | Gün (ateş), Gök (şimşek), Deniz (don). Aynı boydan iki Damga güçlenir, farklı boylar birleşip yeni etki doğurur | "Olsun" |
| Isı (19 Aralık) | "Isıt, döv, su ver" rafta, oyunun merkezi değil | Şef'in aktardığı karar |
| Bölgeler (19 Aralık) | Beş bölge; prototip 1, ilk çıkış 3 (1, 3 ve 5), hedef 5 | "ver" |
| Töz (21 Aralık) | Kalktı; Damga'ya çok benziyordu | "Tözü kaldırabiliriz çok benzer aynen" |
| Harita (21 Aralık) | Aradaki odalar her koşuda değişir, geriye dönülebilir; başlangıç, ara ocak ve boss odası sabit kalır (sabitler Şef'in kararı) | "harita sabit olmayacak, oyunun çeşitliliği önemli" |
| Düşmanın kaynağı (19 Aralık) | Düşman kara körmös. Kurt düşman değil, ayı kullanılmıyor | Şef'in aktardığı karar |
| Sıradan düşmanın hamlesi (20 Aralık) | Çok hamle eklenmez; Körmös tek vuruşla kalır. Çeşitlilik Okçu Körmös ve Baş Körmös'ten gelir | "şimdilik tek vurus kalsın" |
| Ceza göstergesi | Yok; yalnız isteğe bağlı Erlik teklifleri | "oyuncuyu neden cezalandırıyoruz"; "erlik teklifleri" |
| Kayma | Eğikken dash alçaktan kayar | "3. evet" |
| Kazanç | Demir kalıcı (ölünce kalır; ocakta ustalık, silah ve dal alır); Kıvılcım koşuluk (şifa ve Totem alır, ölünce gider, kalıcı bir şey yükseltmez). 22 Aralık: ölünce açılan son bölgenin başından inilir. Eski Ocak ağacı ve eski birimler kalkar | Seçim: "İki şey: Demir ve Kıvılcım" |
| Oba | Uyananlar ocakta durur ve konuşur; hiçbir şey açmaz. Bütün açılımlar demirle | Seçim: "Yalnız hikâye olsun" |
| Silah sayısı | Koşuya tek silahla girilir, ocakta seçilir; geçiş yok | Seçim: "Tek silah, ocakta seçilir" |
| İyeler | Yeraltında iye yok. Orman İyesi'nin dövüşü Aldaçı'ya; şifa Od Ana'nın közünden | Seçim: "İyeler kalksın" |
| Eğilme | Var | 17 Aralık |
| Savunma | Kalkan ve blok yok. PARRY VAR (19 Aralık, kullanıcı: "parry kalkmadı, o olacak"; silahla karşılama, biçimi öneri: oynanis/tasarim.md 4. bölüm). Savunma dash, zıplama ve parry. Önceki "kalkan var" kararı geçersiz | 18 Aralık, ısı denemesini oynadıktan sonra: "kalkan olmasın ya, vazgeçtim" |
| Dash ödülü | Yok; kıl payı kaçış ödül vermez (Şef'in aktardığı yorum) | "herşeyde de kullanıcıyı ödüllendirmek bilemedim, dash te olabilir" |
| Üretim modeli | Durağan görsel Seedream; akan hareket için video serbest (Seedance 2.0 Mini 480p, 4 sn, yaklaşık 1.631 kredi). Önce kredisiz yol denenir (20 Aralık, Şef'in aktardığı düzen). Kredi çok dikkatli harcanır; her onayda model adı ve bedel yazılır. Önceki "yalnız Seedream" kuralı geçersiz | 18 Aralık akşamı: "resimlerle yapamıyoruz, mecbur videoya döneceğiz" |
| Kare denetimi | Üretilen kareler oyuna alınmadan önce Şef bakar | "kontrol etmeden alma" |
| Karakter düzeni | Bekleme sade (tek nefes); 12 katmanlı modüler düzen sürer | "mevcut şekilde devam edelim, elleme" |
| Akıcılık | Ölçüt: hiçbir hareket oyuncuyu yerinde bekletmez (ölçütün açılımı Şef'in) | "akıcılık önemli bu arada" |
| Sabitler | Türk mitolojisi; 2D pixel art; davul yok; Kor adı; her şey modüler; 294→147 px | Önceki günler |

**Genel olarak beğenilen, ayrıntısı onaylanmamış:** silah dalları sayı değil yeni vuruş verir ("çok güzel gidiyoruz"); sayıyı ustalık artırır (22 Aralık, onaylı: "bu güzel").
**19 Aralık'ta değişti:** "Isıt, döv, su ver" denemedeydi, rafa kalktı.
**22 Aralık'ta değişti:** Damga artık "yalnız ocakta" değil, her ateşte değişir; Totem sayısı en çok üç.
**21 Aralık'ta değişti:** Töz kalktı; Damga dört yuvadan üçe indi ve kalıcı oldu (aynı gün önce "ölünce silinir" yazılmıştı, kullanıcı kastını açıkladı).

## Çerçeve (kullanıcının sözleri)

- "iskeleti çıkart değil de sen yine bugünkü gibi tasarla, oyunun çıkış süresi uzasın hiç önemli değil." Oyun küçültülmez; harita sırayı gösterir. Tarih yok, geçiş şartı var. Kredi oyunu küçültme gerekçesi değil; ama dikkatli harcanır, her üretim onaylanır.
- "hades tarzı bir çok oyun var; bizim farkımız 1. türk mitolojisinden gelme, ikinci ve asıl önemli olan oynanış mekanikleri ve hissiyatı."
- Oynanış önce gelir; hikâye kısa.

## 19 Aralık'ta değişti: eski bölümler

Aşağısı 18 Aralık'ın kaydıdır. Yukarıyla çelişen yerde yukarısı geçerli. Başlıca değişenler:
- Isı ana hareket değil; B1 ve ona bağlı sıra geçersiz.
- Düşman listesi değişti: Albastı, Demir Gömlekli, Cüruf Atan, Obur, çırak körmösler ve Kalfa yerine yukarıdaki liste.
- Üç bölge yerine beş bölge var.
- Ana karakterde "yok" ya da "geçici" yazan hareketlerin güncel hâli yukarıda.

Hâlâ geçerli olabilecek açık işler: ses, arayüz, boss ödülü, Erlik tekliflerinin içeriği, sondan sonra oyun.

### Yapılacaklar (18 Aralık)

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
- Kredi: o gün kalan 12.132 (gün başı 24.165); güncel sayı yukarıda. Plan: art_src/character/anim/kredi_plani.md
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

### Eksikler ve açık kararlar (18 Aralık sabah taraması)

#### Kapananlar (18 Aralık sabah)
Kazanç ve para birimleri, obanın işlevi, koşudaki silah sayısı, iyeler. Kararlar yukarıdaki tabloda. Ekonominin sayıları (bir dal kaç demir) öneri olarak tasarıma yazılıyor, denenmedi.

#### Kullanıcının sonraya bıraktıkları
1. **Sondan sonra oyun** ("Sonraya bırakalım"): 3. bölge tasarlanırken.
2. **Damganın adı** ("Sonraya bırakalım"): etki adı mı (Od), boy adı mı; damgaların tam listesi yazılırken. Aynı anda netleşecek: hikâyede damgayı kurtarılan can kazıyor, oyunda Damga aşağıda bulunuyor (22 Aralık: kıvılcım Damga almaz). 21 Aralık: Damga kalıcı oldu; nasıl kazanıldığı ve bedeli buna göre yeniden konuşulmalı.

#### Sırası gelince konuşulacak boşluklar
3. **Ses.** Oyunda hiç ses yok; tasarımın yarısı seste. Yön hiç konuşulmadı; ilk denemeye bile 8 geçici ses gerek (B1 açılınca).
4. **Arayüz.** Eski üç yön eski konsepte göreydi. Yeni ihtiyaç: ısı çubuğu yok, damga yuvaları, Totem, teklif işareti, demir ve kıvılcım sayacı (A7).
5. **Boss ödülü.** Oba bir şey açmadığı için boss yenmenin oyundaki ödülü ayrıca düşünülmeli.

#### Karar bekleyenler
0. **Kılıçla karşılama (parry) olsun mu?** YANITLANDI: olacak (19 Aralık), ayrı tuşla, Q, sert (20 Aralık).
6. **Karakterin görünüşü: karar verildi (18 Aralık).** Demirci çırağı, çekiçsiz ("Çekiçsiz olsun"); yaş genç kalır ("Yaş böyle kalsın"); oyundaki çırağın piksel ölçütünde. Hedef: art_src/character/player_demirci/hedef_294.png, katmanlar parca/ (govde, onluk, kusak; cekic.png kapalı duruyor, betik rotus.py çekiçli kurar, yeniden çalıştırılırsa çekiç çıkarılmalı). Görünüş için harcama 318 kredi. Kalan iş ve güncel durum: Yapılacaklar, Ana karakter. Çekiç ocakta ve ileride silah olarak kullanılabilir (öneri).
7. **Oyunun adı:** Kut / DEMİR DAĞ / KOR. Marka kontrolü yapılmadı.
8. **Erlik tekliflerinin içeriği** (7 örnek yazıldı, onaylanmadı).
9. **Hikâyenin taslak yerleri:** replikler, iki sonun ayrıntısı, Koca Demirci'nin rolü.

#### Oynanış önerileri (3. sürümde yazılı, kullanıcı onaylamadı)
- İşaret renkleri: turkuaz = içinden dash geçer, mor = dash yetmez.
- Düşman kaçış tablosu: her düşman "nasıl kaçılır, nasıl cezalandırılır" diye tanımlı.
- Aldaçı'nın üç saldırısı.
- Sersemleme yerine "devrilme".
- Uzun ateş teklifinin bedeli.

#### Doğrulanmayanlar
10. Yelbegen ve Tepegöz ayrıntıları kaynaktan doğrulanmadı.

#### Oynanmadan bilinemeyenler
11. Kızan silah keyifli mi, su verme gerçek bir seçim mi. İlk deneme kalkanlı oynandı, izlenim olumlu ("bu tamam güzel"); kalkansız hâli oynanmadı.

#### Eskiyen kayıtlar (temizlik)
12. Koddaki adlar: Kara İz, yatıştırma, Sis Kurdu, Orman İyesi.
13. Notion "Oyun Merkezi" eski hikâyeyi ve eski sistemleri anlatıyor.
14. Proje skill notu: "model pixel art" ve "eğilme ertelendi" yazıyor, ikisi de eski.
15. 33 maddelik eksik listesi eski tasarıma göre; yeniden elenmeli.
16. design/ ve art_src/ artık git'te izleniyor (18 Aralık'ta commit edildi); 19 Aralık belge değişiklikleri de commit'li (5e9e812).

#### Kalkan kararından doğan iş: bitti (18 Aralık)
tasarim.md 3. sürüm ve senaryo.md (eski adı hikaye-demirci.md) kalkansız yazıldı; Şef ikisini de doğruladı. Savunma dash, zıplama, eğilme ve kayma. Isı sayıları denemeden alındı (+12/+12/+18/+27, soğuma 2,5 sn). Akkorun sersemletmesi kalktı.

#### Bir sonraki güncellemede düzeltilecek küçükler
- kararlar.md, "Açık" listesi: "Karakterin görünüşü" satırı eskidi; karar verildi (demirci çırağı, çekiçsiz).
- Oynanış sohbetinin kendi eklediği değişiklik (onay bekliyor): "Demir payı" teklifinin demiri ikinci dalga yenilince verilir.

### A. Tasarım kolu

| # | Tasarım | Durum |
|---|---|---|
| A1 | Dövüş: ısıt, döv, su ver; Erlik teklifleri | 3. sürüm yazıldı (kalkansız); önerileri onay, kendisi deneme bekliyor |
| A2 | Hikâye | Onaylı; replikler ve sonlar taslak |
| A3 | Silahlar: 8–10 silah, her birinin ısınma biçimi ve ağacı | Kılıç örnek; kullanıcı ayrıca açacak |
| A4 | Düşmanlar ve üç boss: 20 düşman | 1. bölge için 6 düşman ve Aldaçı taslak |
| A5 | Üç bölge ve odalar | 1. bölge taslak |
| A6 | Damga (eski hedef 30; ilk sürüm 9), Totem, ekonomi (demir, kıvılcım) | Damga düzeni kararlı (21 Aralık); Totem etkileri yeniden tasarlanacak; ekonomi kararı verildi, sayılar öneri |
| A7 | Görünüş: karakter, mekân, düşman, efekt, arayüz | Karakterin görünüşü karara bağlandı (demirci çırağı, çekiçsiz, genç; art_src/character/player_demirci/hedef_294.png), hareketleri üretilmedi; gerisi başlamadı |
| A8 | Ses ve müzik (davul yok) | Başlamadı |

### B. Yapım kolu

| # | Yapım | Geçiş şartı | Kredi |
|---|---|---|---|
| B1 | Isı denemesi: test odası, kutular, tek körmös, 8 geçici ses | Kullanıcı oynar; akkor "şimdi güçlüyüm" dedirtiyor, su verme gerçek bir seçim | Yok |
| B2 | Dövüşün tamamı: kalabalık, bütün vuruşlar, eğilme ve kayma, ilk 6 düşman | Her düşman farklı bir hareket istiyor | Yok |
| B3 | Damga, Totem, Erlik teklifleri, silah ağacı, Aldaçı | İki koşu birbirinden farklı oynanıyor | Yok |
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

### Kenarda bekleyen çizim işleri

Kın katmanı, eğilme hareketi (üretimi onaylıydı, üretilmedi). Hepsi karakterin yeni görünüşle yeniden üretilmesine bağlı. Savunma (kalkan) videosunun katmanlanması düştü: kalkan kalktı.
