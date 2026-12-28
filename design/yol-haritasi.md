# Yol haritası: tam oyun

Son güncelleme: 28 Aralık 2026 · Yol haritası sohbeti tutar; Şef değişiklikleri ona iletir. Bu dosya durumun tek özetidir.

**Geçerli belgeler:** [hikâye](story/senaryo.md) · [oynanış tasarımı](oynanis/tasarim.md) · [oynanış kararları](oynanis/kararlar.md) · [Kül Bozkırı'nın düşman görünüşleri](story/dusman-gorunus-kul-bozkiri.md) · [açık konular](acik-konular/OKU.md) · [kod devir notu](kod/DEVIR.md) ([ikinci kodlama](kod/DEVIR_2.md)) · [harcama](../art_src/harcama.md) · [ana oyuna alma](ana_oyun/DEVIR.md) · [yapım günlüğü](gunluk/gunluk.md)
**Yalnız geçmiş:** `story/eski/` ve [eksik listesi](gap/oyun-eksikleri.md).

## Şu an neredeyiz

**Odak (25 Aralık):** Kül Bozkırı'nı bitirmek. KARAR (kullanıcı, bölüm ne zaman bitmiş sayılır sorusuna): "BU üçü ilaveten bozkırın geriye kalan 2 bölümüde olmalı". Kül Bozkırı şunlarla biter: odalar (3 var; karar 15–20 odalık havuz, koşuda 8–10), kalan düşmanlar ve boss (Baş Körmös, Aldaçı), ocakla güçlenme (ocak, demir, ustalık, Damga takma) ve bozkırın kalan iki durağı. **25 Aralık akşamı değişti:** Kül Kuşu kapsamdan çıktı (aşağıda). Şef'in okuması (kullanıcıya söylendi, itiraz bekleniyor): "kalan iki bölüm" açık bozkırdan sonraki iki dövüş durağı, yıkık oba ve kurganlar.

**Kül Kuşu şimdilik eklenmiyor (25 Aralık akşamı, kullanıcı):** "o zaman bunu eklemeyelim, ya da küçültüp ana boss'un bir saldırısı yaptırabiliriz", sonra "şimdilik boss'un saldırılarından biri olabilir fikri kenarda dursun". Kenardaki fikir (karar değil): külden kartal Aldaçı'nın bir saldırısı olabilir. Kuş çalışması saklı, silinmez: iki oynanış çalışması, tutup fırlatma eki, üç tur görünüş (son hâli zırhsız, gerçek oranlı külden kartal ve oyun hızında deneme videosu). Yeri: Şef'in not klasöründe `kul_kusu/`, kaynaklar `art_src/enemies/kul_bozkiri/kul_kusu/`.

**Aldaçı kenarda (25 Aralık akşamı):** görünüşü ve kalan hamleleri kullanıcının kararını bekliyor ("bi kenarda dursun, kaybetme"). Dört elle çizilmiş yorum hazır, seçim yapılmadı.

**Kenarda, bölüm bitene kadar:** savunan Körmös ve ondan kalanlar, ağır vuruş işareti, cila, küçük ses onayları.

**En önemli gerçek (24 Aralık akşamı):** menüden açılan oyun artık Kül Bozkırı'yla başlıyor (commit'li). Eski ormanın altı odası silinmedi, menüden ulaşılmıyor. Ocak ve güçlenme daha yok.

**24 Aralık'ta değişti:** öğleden önce bozkır yalnız deneme sahnesindeydi (`scenes/trial/steppe.tscn`), menü eski ormanı açıyordu.

- Kullanıcı 24 Aralık'ta karar verdi: "Evet, bozkırla başlasın". Plan onaylandı ("Evet, başlasın"); 1. teslim bitti (menü, Esc, ölünce 1. oda, bitiş ekranı), 2. teslim (ateş Damgaları bozkırda) sürüyor ([plan](ana_oyun/plan.md)).
- Bozkırda olanlar: üç oda, Akşam altını görünüşü, Körmös, Okçu Körmös, Kül Domuzu. Ayrıca taş, ağaç ve yaydan sıçrama, kırılan eşya, çimen, duvara tutunma, devriye ve görüş.
- Ana oyuna şimdiden geçenler: yeni koşu, yeni dövüş sesleri, parry, kombo zinciri, ateş Damgaları, havada yön, fren ve toz, tuş işaretleri, sert düşman, çırağın yeni boyası.
- Henüz hiç yapılmayanlar: ocak, ustalık, demir, Damga takma ve öteki dört durak.
- Son commit `65d91eae` (25 Aralık gecesi), push'lu (push'u kullanıcı yapıyor). Kalan kredi 104.007.

## Kontrol listesi (24 Aralık 2026 akşamı)

İşaretler: [x] bitti, [~] sürüyor, [ ] başlamadı.

**Şu an yapılanlar (kimde)**
- [x] Yeni Okçu'nun görünüşü ve beş hareketi seçildi (27 Aralık, kullanıcı): devriye yürüyüşü (hız 28), koşu (60), atış, bekleme, vuruş yeme. Kareleri kullanıcı kendi dış aracında üretti, kredi harcanmadı. Ayrı test odasında çalışıyor (`scenes/trial/okcu_yeni_trial.tscn`); oyundan çekilen filme "Evet, iyi"
- [~] Yeni Okçu'da kalanlar: yukarı nişanda omuzdan kopuk duran kol, son denetimler, oynanış videosu · Kodlama
- [x] Yeni Okçu ana oyunda eskisinin yerine geçti (27 Aralık, kullanıcı: "Evet, geçsin"; "bu okcuyu ekle sen oyuna"). 17 oda/dalga verisi yeni Okçu'yu çağırıyor; eski Okçu'nun dosyaları duruyor, commit edilmedi. **27 Aralık'ta değişti:** önceki hâli "karar bekliyor"du
- [ ] Okçu'nun güvenli noktası · açık eksik, başlatılmadı: ince basamaktaki ya da taş sütun altındaki oyuncuya Okçu 20-35 sn hiç atmıyor; eski Okçu'da da vardı
- [x] Yeni Okçu hızlandı ve germede dönüyor (27 Aralık, kullanıcı oynadıktan sonra): "saldırı hızını arttırabiliriz… attıktan sonra tepki süresi yavaş"; "okunu çektikten sonra ve atana kadar arkasına geçersem tepki veremiyor, onu düzelttir". Atıştan sonra daha çabuk toparlanıyor, yay gerili iken arkasına geçen oyuncuya dönüyor; sayıları Şef seçti
- [ ] Zorluk · konuşuluyor, karar yok: "hemen ölüyorlar, oyunun zorluğu kalmıyor, konuşalım" (27 Aralık)
- [x] Yeni baltalının canı 65 ("Can: Yeni"; 28 Aralık, kullanıcı: "Çıkart"). 42 canla oyun kolaylaşmıştı; 65 canla robot ölçümünde zorluk eski baltalının düzeyine döndü (340 oda koşusu; ölüm sıradan 6 → 5, acemi 61 → 65). **28 Aralık'ta değişti:** önceki hâli "C tuşuyla Yeni / Eski denemesi, karar yok"tu
- [ ] Açık: acemi robot Büyük kurganda daha çok ölüyor (60 koşuda 27 → 37), ayar yapılmadı. 65 canla henüz kimse oynamadı
- [ ] "Düşman daha hızlı tepki versin" (kullanıcı, 28 Aralık) · konuşuluyor, karar değil: Şef savunma bekleyişini 1,2 → 0,6 sn önerdi, cevap bekleniyor
- [x] Yeni baltalı Körmös seçildi (27-28 Aralık, kullanıcı; kareler kullanıcının dış aracında): görünüş v1 ("Görünüş aynı zaten"), yürüyüş, koşu, balta vuruşu ve açık renkli izi ("kaldırma ben bunu görmek istiyorum oyunda"), vuruş yeme, parry yeme (ayakta sendeleme, v2: "Evet, bu olsun"), tek elli savunma ("tek elli olan olsun"), ölüm (göğüste kor çatlak, içi boş zırh küle döner: "Evet, böyle olsun"), fark etme ve turkuaz göz ışığı. Deneme odasında çalışıyor. Dizine çöken parry yeme v1 kenarda ("digerinide kenarda tut"). **27-28 Aralık'ta değişti:** önceki satır "ilk görünüş resmi geldi, seçilmedi"ydi
- [x] KARAR (28 Aralık): yeni baltalı oyuncunun vuruşunu geri çevirebilir ("bendüşmana vurunca beni parryleyebilsin", "Evet, parry'lesin"); aynı anda yalnız biri savunur; can artırmak yerine bu. Eski Körmös'teki savunma kuralı kapalı kalır
- [x] Yeni baltalı Körmös ana oyuna geçti (28 Aralık): menüden açılan bozkır yolundaki ve deneme bozkırındaki bütün baltalılar yeni; Baş Körmös eski görünüşünde. KARAR (28 Aralık): "bu videodaki gibi kalsin gerekirse ilerde duzeltiriz. Bunu ana oyuna alabiliriz". Commit edilmedi. **28 Aralık'ta değişti:** önceki hâli "geçiyor, sürüyor"du
- [~] Elit düşmanın can barının yeri: üç kredisiz seçenek (üstte ortada, altta ortada, düşmanın başında) · Karakter/UI · yeri ve görünüşü açık
- [~] Elit (Kül Bozkırı'nda Kaftanlı Bey / Kurgan Beyi adayı) çalışması sürüyor, karar değil: kırmızı kaftanlı görünüşe itiraz yok; omuz demiri düşebilir ama renk değiştirmesi (kızgın, akkor) reddedildi; elitin oyuncunun saldırısını engellemesi kullanıcının fikri ("bi göreyim"), kredisiz örnek hazırlanıyor; yürüyüş "iyileşmiş ama tam değil". Kod ve üretim onayı yok
- [~] Oda planı (yıkık oba 4 + kurganlar 4 oda, sonra havuzun kalanı) ve düşman/boss tarifleri (Baş Körmös, Aldaçı; Kül Kuşu 25 Aralık akşamı çıktı) · Oynanış · kredisiz
- [~] Oda zinciri: havuzdan dizilen koşu (açık bozkır → yıkık oba → ara ocak → kurganlar → boss), sonra yeni odalar kutularla · Kodlama 2 · kredisiz
- [~] Oyunun döngüsü kutularla: demir, ev ocağı, ustalık, Damga takma · Kodlama · kredisiz
- [x] Kül Kuşu'nun görünüş çalışması durdu: düşman olarak şimdilik eklenmiyor (25 Aralık akşamı); üç tur görünüş saklı
- [ ] Aldaçı'nın görünüşü ve kalan hamleleri · kenarda, dört yorum hazır, seçim yok
- [x] Menüdeki oyun bozkırla açılıyor · Ana oyuna alma, 1. teslim: menü, Esc, ölünce 1. oda, bitiş ekranı
- [~] Ateş Damgaları bozkırda da baştan takılı · Ana oyuna alma, 2. teslim
- [x] Sert düşman oyunun kalıcı hâli, 8 tuşu kalktı · Kodlama
- [x] Çırağın 26 hareketinin yeni boyası · Kodlama
- [x] Koşudan düşmeye ve ağır vuruşa geçişte ara kare · Kodlama
- [~] Körmös'ün parry tepkisi (0,4 sn) her yere alınıyor · Kodlama
- [x] Çırağın ağaçtan ve yaydan yeni sıçrayış hareketi oyunda (`leap_tree`, `leap_bow`). Parmak kusuru kabul edildi: ağaçta uzanan el işaret parmağıyla gösteriyor, kullanıcı oyunda bakıp "kalsın böyle" dedi; yeniden üretim yok
- [x] Körmös'lerde omuz mesafesi: iç içe giren iki Körmös'ten biri yana kayar ("Evet, verilsin", Şef daha sınıyor). Ölçü: üçü iç içe neredeyse bitti, iç içe inen balta yarıya indi, acemi ölümü yaklaşık 3 puan arttı (kabul edildi)
- [ ] Omuz mesafesinden kalan: dolanan Körmös arkadaşının içinden geçiyor; Okçu ve domuz kuralda yok · ayrı iş
- [x] Savunan Körmös (düşmanın oyuncuyu parry'lemesi) KALICI, bitti (24 Aralık gecesi; commit `6149fb5a`): 0 tuşu kalktı, 3. odanın son dalgasında yana iniyor (deneme ve menü oyunu). Şef sınadı: 27 denetim, 0 kaldı (`check_guard` 89). Kısa ölçüm (acemi, 200 koşu): ölüm %15,5'ten %12,5'e (gürültü içinde, artmadı). Kullanıcı filmi gördü, kararı yok.
- [x] Savunan Körmös'ün omuz parçası kalktı (25 Aralık gece yarısından sonra; sınandı: 27 denetim, 0 kaldı; commit `6149fb5a`). İlk hâl (düz turuncu top) "sırıtmış" bulundu; üç kredisiz seçenekten "1, dağ parçası" seçildi, oyunda o da reddedildi ("bu güzel mi sence, bunu kaldır"). KARAR ("Yalnız parça"): savunan Körmös kalır, omuz parçası yok, sıradan görünüşüyle gelir. Çizimler ve kod silinmedi, veride kapalı Kullanıcı denedi, karar sorusuna: "sana bıraktım, yap bitir artık". Şef'in verdiği kararlar: omuz demirini Q da kırar (ağır vuruş ve yere çakış da); bozkırın 3. odasının son dalgasında gelir (deneme sahnesi ve menüden açılan oyun); deneme tuşu (0) kalkar; tepeye inen değil, yanlara inenlerden biri olur. 60 can, omuz demiri
- [x] Savunan Körmös ŞİMDİLİK KAPALI (25 Aralık sabah; projede, sınandı: 27 denetim, 0 kaldı, `check_guard` 128; commit yok). Kullanıcı: "savunan körmösü kaldır şimdilik, ilerde bakarız ona bu bölümü bitirmeye yönelik konuşalım". `kormos_guard.tres` içinde `is_on = false`; kod, poz, ses, parça silinmedi
- [ ] **Beklemede, savunanla birlikte** (kapanmadı; kullanıcı savunanı açana kadar gündeme gelmez):
  - duruşa giriş ve çıkışta geçiş karesi (Karakter işi); kalıcı hâlde önce tek başına tanıtım; ilk duruş çoğu kez boşa gidiyor; kalabalıkta hangisinin savunan olduğu zor seçiliyor; iyi oynayan savunmayı neredeyse hiç görmüyor
  - görünüş: savunma duruşunda gövde kenarlarında ince sarı çizgiler; duruştaki omuz demiri yürüyüştekinden farklı çizilmiş olabilir; gelirken tanınmıyor; kırıldıktan sonra görünüşü değişmiyor
  - yana inince acemi savunmayı yarı yarıya az görüyor (seken vuruş %4,1'den %2,0'a; 200 savunanın 39'unda demir kırıldı)
  - belgeye yazılmayı bekleyen cümle: savunan yeni bir çeşit değil, baltalı Körmös'ün bir hâli; demiri ağır vuruş ve çakış da kırar (onay bekliyor, yazılmadı)
- [~] Tek Körmös, bakmadan basan oyuncuyu nasıl cezalandırsın · Oynanış · öneri bekleniyor, karar yok
- [x] Çırağın adım sesi: `adim_d` (kredisiz; toprağın dökülen taneleri kesilmeden). Kullanıcı oyunda C ile D'yi dinledi: "D olsun" (24 Aralık). Önce: "oyunu oynarken yürüme sesi hoşuma gitmedi onu da düzelttir", "alakasız bir sesti, bu zemine uygun bir ses ürettir". Karar tuşu U bugün kalkıyor · Kodlama 2. Bilinen yan: D'nin basışı C'den yumuşak, dövüşün altında kaybolabilir; tahta sesi değişmedi
- [x] Baltalı Körmös'ün boynundaki beyaz kayma düzeltildi ("baltalı kormosta boyun kısmında beyaz kayma var")
- [x] Yapım günlüğü ilk yazımı: 8 gün (17–24 Aralık), 19 seri konusu ([günlük](gunluk/gunluk.md), [konular](gunluk/konular.md))
- [~] Yapım günlüğüne her gün sonunda ekleme · Yapım günlüğü sohbeti

**Sırası belli olanlar (kullanıcının sırası)**
1. Önce düşmanın parry'si, sonra ağır vuruş işareti (24 Aralık: "ağır vuruş için işaret de olabilir ama öncesinde düşmanın seni parrylemesi işine bakacağız"). **25 Aralık'ta değişti:** düşmanın parry'si denendi, kalıcı oldu, şimdilik kapatıldı (savunan Körmös). Ağır vuruş işareti de bölüm bitene kadar kenarda; işaret için "olabilir" demişti, kesin onay değil.
2. Bozkır ana oyuna girer; ocak ve güçlenme ondan sonra (24 Aralık: "ocağı vs onları ekleyeceğiz zaten").
3. Kül Bozkırı bitmeden öteki bölgeler açılmaz (22 Aralık).

**Kül Bozkırı'nda başlamayanlar**
- Düşmanlar: [~] Baş Körmös (elit; Kaftanlı Bey / Kurgan Beyi adı aday, çalışma sürüyor) · [ ] Aldaçı (boss, kenarda). Kül Kuşu şimdilik eklenmiyor (25 Aralık akşamı)
- Duraklar: [~] açık bozkır (üç deneme odası) · [ ] yıkık oba · [ ] ara ocak · [ ] kurganlar · [ ] bozkırın sonu. Beş durak "olabilir", kesin onay yok.
- İskelet: [ ] ustalık · [ ] demir · [ ] Damga takma · [ ] ateşler (ev, ara, bölge) · [~] üç kapı (konuşuluyor, iki karar verildi; Kesinleşenler)

**Bekleyenler (kullanıcının sözünü ya da sırasını bekliyor)**
- Okçu Körmös'ün sesleri: üretim onayı sorulacak (en çok 145 kredi)
- Siperin kendi kırılma sesi: üretim onayı ister
- Kimse dinlemedi: nesne nesne kırılma sesleri, beş ağır ses, kütük sesi
- **Kapandı (24 Aralık gecesi):** Q çelişkisi. Kullanıcı onayladı ("Evet, yazdır"), `oynanis/tasarim.md`'ye yazıldı: savunan Körmös'ün omuz demirini Q da kırar; Baş Körmös'ün zırhı kuralı değişmedi
- Çırağın gömleği al oldu, ana oyunda da · kalsın mı sorulmadı
- Deneme sahnesinin 3. odası sıradan oyuncuya kolay
- Üç kapının kalan soruları ve ateşten ateşe hızlı yolculuğun kuralı
- Totemler: ertelendi (23 Aralık: "onu totem kısmına geçince baksak daha dogru"). Bir koşuda en çok üç ("Üç olsun"); Yel Adımı ("Beğendim") ve Örs ("bu da tamam") test odasında kapalı, elle denenmedi; Kül Sureti seçildi ("Beğendim, sonuncu olsun"), yapılmadı
- Yaydan sıçrayışta öne takla: kenarda, beğenildi (24 Aralık: "Şimdiki hali kalsın, bu fikirleri bi kenarda tut diğerleri gibi, beğendim bu fikri."). Yayın bugünkü toplanıp açılma hareketi kalıyor. Çizimi `art_src/character/anim/demirci_sicrayis_kareler.png` en alt satırda. Yapılırsa yay için yeni video gerekir (Seedance 2.0 Mini, en çok yaklaşık 2.450 kredi; kesin fiyat o zaman sorulur). Zayıf yanı: vuruşla ya da dash'le erken kesilince baş aşağı duruştan geçiş sert durabilir
- Ocağın görünüşü: kenarda ("bu kenarda kalsın bi süre, bu tam içime sinmedi")
- Daha önceden kalanlar: eğilme ve kayma (karar var, yapılmadı), ikinci silah, kurdun yeri ([açık konular](acik-konular/OKU.md))

## Bitenler (onaylı)

**22 Aralık'a kadar**
- [x] İlk iki Damga: dash ateşi ve kılıç ateşi · onaylı, ana oyunda baştan takılı (22 Aralık). Sıradaki Damga, her harekete ayrı liste onaylanınca
- [x] Parry · ayrı tuş Q, bütün düşmanlarda sert (kullanıcı, 20 Aralık: "serti begendim anaoyuna ekle bunları"), ana oyunda
- [x] Körmös ana oyunda · kredisiz; eski kurtların yerine beş Körmös, parry ile birlikte
- [x] Kül Domuzu · görünüşü ("Kabul, bu olsun"), hareketleri ("bu okey") ve parry'si onaylı: ilk Q demir yüzü kırar, sonrakiler normal parry; devrilme denendi, istenmedi ("Eski hâline dönsün"). Ana oyunda 2. odada tek, 3. odada bir Körmös'le; kullanıcı oynadı, "Böyle iyi" (21 Aralık). Ayrıntı: [hareket planı](../art_src/enemies/kul_bozkiri/domuz/domuz_hareket_plani.md), [istem](../art_src/enemies/kul_bozkiri/kul_domuzu_istem.md)
- [x] Kombo zinciri (dash ve parry kombonun sırasını silmez) ve ağır vuruşun yeni hazırlığı (ilk vuruş bitince başlar) · oynandı, ana oyunda (22 Aralık: "açık daha zevkli", "Evet, alınsın", "Yeni"). 22 Aralık'ta commit'sizdi, 23 Aralık'ta commit'lendi

**23 Aralık**
- [x] Kül Bozkırı'nın rengi küllü altın ("benim de önerim B")
- [x] Okçu Körmös'ün görünüşü: v11, sivri börk, koyu yüz sargısı, sırtta sadak ("geri kalan kısım olmuş"; "Koyu"; "2, yeni üretilen")
- [x] Okçu yürür ("okçu yürüsün"; "okçuı güzel olmuş"), sırtından ok çeker ("sırtından ok çekmeyide ürettir"), yukarı ve aşağı nişan alır ("B olsun"), oku bizim çizimimiz ("Bizimki olsun"). Deneme sahnesinde ("okçuyu da oyuna ekle, bitince odayı aç")
- [x] Körmös'ün nefesi kapandı ("bugunkü haliyele kalsın dokunma")
- [x] Körmös'ün parry tepkisi: balta yerde 0,4 sn ("0.4 saniye iyi"); yalnız denemede
- [x] Kül Bozkırı deneme sahnesi, üç oda ("tamam, odaları sana bıraktım")
- [x] Bölüm tasarımları sohbeti açıldı ("bunun için bölüm tasarımları alt sohbeti açsan daha dogru olur")
- [x] Taştan sıçrama denendi, beğenildi ("taştan sıçrama güzel"); beklemesi kalktı
- [x] Çimen tepki veriyor ("çimenlere de efekt ver, bunu da unutma.")
- [x] Duvara tek elle tutunma, videoyla yeniden yapıldı ("gide baktım olmus suan okey al"); yalnız denemede
- [x] Devriye ve görüş: düşman devriye atar, görünce fark eder, arkadaşına haber verir; yalnız denemede
- [x] İki oyuncu testi alındı; görüşleri ayrı sohbette değerlendirildi

**24 Aralık**
- [x] Kül Bozkırı'nın görünüşü: Akşam altını, oyunda görüldü ("bu sahne okey benim için")
- [x] Havada yön, fren ve toz, tuş işareti kalıcı, ana oyunda
- [x] Yeni dövüş sesleri `set_6`, ana oyunda ("Şimdi iyi")
- [x] Yeni koşu `run_v3` (yeni kollar), basan ayak kaymaz, ana oyunda
- [x] Sert düşman kararı ("sert düşman oyunun kendi hali olsun"); karşılık baltası parlıyor ("balta parlaması okey")
- [x] Yapım günlüğü sohbeti açıldı ("oyun yapıyorum" serisi için)
- [x] Akşam (yedi commit, `kut` dalının ucu `5424f983`; temiz kopyada 26 denetim 2.892 geçti; push yok): sert düşman kalıcı, 26 hareketin yeni boyası, koşudan çıkış ara karesi, menüden bozkır (1. teslim), ağaçtan ve yaydan yeni sıçrayış, Körmös'ün boynu düzeldi, adım sesi `adim_d` ("D olsun"), Körmös'lerde omuz mesafesi
- [x] Gece (commit `6149fb5a`): savunan Körmös kalıcı, 0 tuşu kalktı; 25 Aralık gece yarısından sonra omuz parçası kalktı ("Yalnız parça")
- [x] Commit'ler: sabah `f3dadf2`, `88b4c47`, `9aecdf1`; öğleden sonra `ea8ff94`, `015dd6d`, `0f6d5ae`, `17c6d0e`. Push yok

## Sıra önerileri (Şef'in; kullanıcı onaylamadı)

**22 Aralık'ta önerilen sıra, 24 Aralık'taki durumuyla:**
1. [x] Bölgenin görünüşü ve odaların çizimi · Akşam altını, üç deneme odası
2. [x] Okçu Körmös · deneme sahnesinde
3. [ ] Kül Kuşu (ad taslak) · 25 Aralık akşamı: şimdilik eklenmiyor
4. [ ] Aldaçı (boss)
5. [ ] Baş Körmös (elit)
6. [ ] Ustalık, demir ve Damga takma (kodda yok)
7. [ ] Ateşler: ev ocağı, ara ocak, bölge ocağı
8. [~] Sesler · dövüş sesleri tamam; Okçu'nun sesleri ve bazı anlar sessiz

**Sırası belli değil:** ikinci silah ([açık konu](acik-konular/OKU.md)).
**Sonra konuşulacak (kullanıcının fikri, 21 Aralık; karar değil):** güç odası ve kapalı odalar. 23 Aralık'ta üç kapı konusuna katıldı.

**Kredi:** kalan 104.007 (24 Aralık, ikinci koşu videosundan sonra; 20 Aralık'ta 121.134'e yükseltilmişti), yenilenme 20 Ocak 2027. 24 Aralık'ta 7.477 harcandı (iki koşu videosu ve sesler). Sıçrayış videosu onaylı (en çok 2.650), daha harcanmadı. Kullanıcı: "yine idareli kullanacağız"; her üretim model adı ve bedeliyle tek tek sorulur.

## Ana karakter

- [x] Oyunda: bekleme, koşu, zıplama, dash, üçlü kombo, ağır vuruş, havada vuruş, yere çakış ve kalkış, darbe alma, ölüm, elle asılıp çıkma (her kenarda). Dash boyaması kapalı.
- [x] 24 Aralık'ta eklendi: yeni koşu `run_v3`, basan ayak yere sabit, havada yön, fren ve toz. Gömleği ve kuşağı al oldu (kalsın mı sorulmadı).
- [~] Yalnız denemede: duvara tutunma; taştan, ağaçtan ve yaydan sıçrayış.
- [x] 24 Aralık akşamı: 26 hareketin yeni boyası, koşudan düşmeye ve ağır vuruşa geçişte ara kare.
- [x] 24 Aralık akşamı: ağaçtan ve yaydan sıçrayışın kendi hareketi oyunda (`leap_tree`, `leap_bow`). Yayda öne takla kenarda (Bekleyenler).
- [ ] Yapılmayan: kılıcı çekme ve sokma, eğilme, eğik yürüme, kayma.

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
| Körmös | Yürüyen dövüşçü; yarım ay ağızlı baltayla tek vuruş. Sert düşman: kalkmış baltayı yalnız ağır vuruş, çakış, Q ve kırılan eşya durdurur | Eski ormanda 2. oda 1, 3. oda 2, sapma odası 2. Bozkırda gökten çakılarak gelir, devriye atar; sert düşman her yerde; parry tepkisi 0,4 sn her yere alınıyor; omuz mesafesi var; savunan Körmös (oyuncuyu parry'leyen) şimdilik kapalı (25 Aralık; yapıldığı hâli: 3. odanın son dalgasında yana iner; omuz demirini Q, ağır vuruş ve çakış kırar; omuz parçası görünmez, sıradan görünüşüyle gelir). 27-28 Aralık: yeni baltalı Körmös seçildi (görünüş, yedi hareket, fark etme, turkuaz göz), vuruşu geri çevirebilir, aynı anda tek savunan; deneme odasında çalışıyor; ana oyuna geçişi Kodlama'da sürüyor. 28 Aralık'ta değişti: ana oyuna geçti, canı 65 ("Çıkart") |
| Kül Domuzu | Atılır | Ana oyunda ve denemede (21 Aralık'ta onaylı) |
| Okçu Körmös | Uzaktan atar; yürür, sırtındaki sadaktan ok çeker, diz çöker, ıslıklı ok; yukarı ve aşağı nişan alır | Bitti, yalnız deneme sahnesinde (2. ve 3. oda). Sesleri yok 27 Aralık: yeni Okçu (yeni görünüş, beş hareket) ayrı test odasında, "Evet, iyi"; ana oyuna geçmesi karar bekliyor. 27 Aralık'ta değişti: ana oyunda eskisinin yerine geçti ("Evet, geçsin"), commit yok. Açık eksik: ince basamakta ya da taş sütun altında 20-35 sn atmıyor. 27 Aralık: atıştan sonra hızlandı, gerili iken arkasına geçene dönüyor |
| Kül Kuşu (ad taslak) | Uçar. Kenardaki fikir: külden kartal Aldaçı'nın bir saldırısı olabilir | Şimdilik eklenmiyor (25 Aralık akşamı); çalışma saklı |
| Baş Körmös (elit) | İri, zırhlı. Düşmanın parry'si için adaydı (Oynanış'ın önerisi); 24 Aralık gecesi düşmanın parry'si savunan Körmös'le geldi. 26 Aralık: Kaftanlı Bey / Kurgan Beyi adı aday, kırmızı kaftanlı görünüşe itiraz yok, çalışma sürüyor | Kredisiz çalışma; kod ve üretim onayı yok |
| Aldaçı (boss) | Yerde savurur, canı yarıya inince havalanır | Başlamadı; görünüş ve kalan hamleler kenarda, dört yorum hazır, seçim yok |

## Çalışma düzeni (19 Aralık; 24 Aralık'ta eklendi)

- **Hızlı çalışma** (25 Aralık, kullanıcı: "hızlanmamız lazım", "kendi tarafındaki değişecek olanları da yap"): küçük kararları Şef verir; kullanıcıya yalnız zevk, kredi ve büyük yön sorulur. Biten iş toplu gösterilir. Cila ve küçük pürüzler Kül Bozkırı bitmeden açılmaz.
- **Karaktere yeni görünür parça yamayla girmez** (25 Aralık, Şef'in kuralı; savunan Körmös'ün omuz parçasından ders): kredisiz elle yama olarak oyuna alınmaz, düzgün üretimle önerilir.
- **İkinci kodlama sohbeti** (24 Aralık akşamı): "Kodlama 2" açıldı ([devir notu](kod/DEVIR_2.md)). Birinci Kodlama doluyken bekleyen kod işi ona verilir.

- **Kullanıcı açıkça onaylamadan tasarım belgesi değişmez** (22 Aralık). Şef önce senaryoya ve beş bölgeye bakar, çelişkiyi söyler, yazılacak satırı gösterir; yalnız onaylanan yazılır.
- **Yol haritası bundan ayrı** (24 Aralık, kullanıcı: "güncellet tabi, bunları ben sormadan yapman lazım, okey verdikçe güncellet"). Kullanıcının verdiği her karar sorulmadan bu belgeye işlenir.
- Şef ayrıntılarda görüşünü hazır getirir, işleri alt sohbetlere sormadan dağıtır.
- Kullanıcı onayı isteyenler: üretim (kredi), commit, push, belge değişikliği ve büyük yön kararları.
- **Onaylanınca eskisi görünmez** (24 Aralık: "onayladıysak daha eskileri görmeyelim test odasında olur mu"). Karar verilen denemenin tuşu aynı gün kalkar.
- **Hareket oyun hızında değerlendirilir** (24 Aralık: "yavaşken güzel ama bizim oyunda bu kadar yavaş değil ya, bu kriteri unutma").
- **Hiçbir şey silinmez** (24 Aralık: "dur silme ya EN SON SİLERİZ"). Eski hâller "oyun yapıyorum" serisinin malzemesi.
- **Sahnede anlamsız şey olmaz** (24 Aralık: "anlamsız hiç bir şey olmasın sahnede").
- **Hemen iş alınmaz** (24 Aralık, kullanıcı: "bundan sonra hemen iş alma ve bekle"). Uçuştaki işler bitince yeni iş başlatılmaz; önce disk temizliği konuşulur.
- **Disk temizliği önce gelir** (24 Aralık, disk doldu; kullanıcı: "bu işler bittikten sonra ben sana iş versem de yapma, storage'i temizlememiz lazım"). Uçuştaki işler bitince, yeni işten önce temizlik yapılır.
- Sonraya kalan kararlar "açık konular" sohbetinde toplanır: [liste](acik-konular/OKU.md).

## Kesinleşenler

| Konu | Karar | Kullanıcının sözü |
|---|---|---|
| Ana düşman | Erlik Han; kötü değil, alacaklı yargıç; öldürülmez | "Doğrudan Erlik Han"; "Erlik daha kötü olsun" seçilmedi |
| Kahraman | Erlik'in demir dağına inen demirci çırağı | "Evet, demirci olsun" |
| Hikâye | story/senaryo.md oyunun temeli | "Evet, bu olsun" |
| Silahlar | Çeşit çeşit; ocakta demirle yeni silah ve yeni vuruş (dal) açılır; silah kapma yok. 22 Aralık: hasarı silah değil **ustalık** artırır; çırağın seviyesi, 5 basamak, bütün silahlara işler, bölge başına bir. 19 Aralık: silahlar küçük, yalnız kombo ve ağır vuruş silaha özel, öbür hareketler ortak | "silah çeşitleri olur, onları upgrade ederim" |
| Damga | Silaha kazınan işaret; "rün" denmez. 21 Aralık: **kalıcı**, ölünce silinmez; üç yuva (kombo, ağır vuruş, dash), yalnız ocakta değiştirilir (22 Aralık'ta genişledi: her ateşte, bedava; Ateş kuralı satırı); ilk sürüm 9 Damga. 19 Aralık'ın dördüncü yuvası (yere çakış) şimdilik yok | "Damga olabilir tamam"; "yere çakışa bir şey koyma şimdilik, bunlar şimdilik yeterli"; "damgalar kalıcı olabilir ve oyuncu bunu isterse değiştirebilir"; "yalnız ocakta" |
| Totem (21 Aralık) | Kalıyor. Koşuluk: ocakta rastgele üçten biri seçilir, ölünce gider. 22 Aralık: bir koşuda en çok üç; ilk üç Totem Yel Adımı, Örs, Kül Sureti. Evde bedava, ara ocakta kıvılcımla (Ateş kuralı). 23 Aralık: **ertelendi**, Totem bölümüne geçince bakılacak | "totemler olsun bence, o oynanışa rastgelelik katan güzel bir detay"; "Üç olsun"; "onu totem kısmına geçince baksak daha dogru" |
| Ateş kuralı (22 Aralık) | Damga ve ustalık **her ateşte** değişir (ev ocağı, ara ocak, bölge ocağı), Damga değiştirmek bedava. Silah yalnız evde seçilir. Totem evde bedava, ara ocakta kıvılcımla. Satıcı ya da dükkân odası yok | "Evet, kesinleşsin" |
| Ocak (22 Aralık) | Menü değil, ışığın bittiği yer; seçimler kılıçla, körmösler ışığın kenarında bekler. Görünüşü yeniden açıldı, beklemede | "Evet, bu olsun"; "bu kenarda kalsın bi süre, bu tam içime sinmedi" |
| Kombo zinciri (22 Aralık) | Dash ve parry kombonun sırasını silmez; ağır vuruşun hazırlığı ilk vuruş bitince başlar | "açık daha zevkli"; "Evet, alınsın"; "Yeni" |
| Okçu Körmös (22 Aralık) | Düz asker, baltalıyla aynı ordudan, okları sırtına saplı; beden ince ama kaslı, sıska değil. Körmös çeşidi üçte kalır (baltalı, okçu, Baş Körmös). **23 Aralık'ta değişti:** oklar sırttaki sadakta; Okçu yürür (aşağıdaki satır) | "sırtına saplı olsun"; "tamam" |
| Kül Bozkırı'nın rengi (23 Aralık) | Küllü altın. Beş bölge yan yana görülüp seçildi. Mor, Ruhlar Yurdu için aday; o bölge sırası gelince konuşulacak | "benim de önerim B" |
| Sıra (22 Aralık) | Önce Kül Bozkırı bitecek, öteki bölgeler sonra | Şef'in aktardığı karar |
| Okçu Körmös (23 Aralık) | Görünüş v11: dik sivri börk, koyu yüz sargısı, kaslı gövde, sırtta çapraz sadak. Yürür; sadaktan ok çeker, diz çöküp atar. Yukarı ve aşağı nişanı B yolu (yarısı belden, yarısı omuzdan). Ok bizim çizimimiz, ElevenLabs'te üretilmez. Yalnız deneme sahnesinde | "geri kalan kısım olmuş"; "Koyu"; "2, yeni üretilen"; "okçu yürüsün bu efectleri de elevanlabs ile üretelim"; "sırtından ok çekmeyide ürettir"; "B olsun"; "Bizimki olsun"; "okçuyu da oyuna ekle, bitince odayı aç" |
| Körmös (23 Aralık) | Nefesi bugünkü gibi kalır. Parry'lenince baltası yerde 0,4 sn kalır (yalnız denemede; ana oyuna alınması sorulmadı) | "bugunkü haliyele kalsın dokunma"; "çok basit ve başlangıç seviyesi kalmıs bunu düzelttir"; "0.4 saniye iyi" |
| Deneme sahnesi (23 Aralık) | Kül Bozkırı önce ayrı deneme sahnesinde kurulur (`scenes/trial/steppe.tscn`), üç oda; odaların ayrıntısı Şef'e bırakıldı | "önce birinci bölümün tasarımını eklemeye başlayalım"; "tamam, odaları sana bıraktım" |
| Düşmanın gelişi (23 Aralık) | Külden kalkma yok, kül fırtınası kalktı. Körmös'ler yukarıdan gelir (gökten baltasıyla çakılır; 24 Aralık'ta oyunun hâli oldu) | "külden kalkma işi farklı bir şekilde olsa daha iyi olur"; "dagdan inmesi de güzel, haritama özgü bir şeyde bulabilrsin"; "fırtınadan emin değilim kaldırabiliriz bence bunu" |
| Kırıp parçalama (23 Aralık) | Ölçüt: vuruş ve sıçrayış bir şey kırar; her iş tarifine "ne kırılıyor, neye yarıyor" yazılır. Kırılma gücü "Daha sert" | "kırıp parçalama hissiyatı güzel olmalı, oyuncuyu onlar içine çeker" |
| Sıçrama nesnesi (23–24 Aralık) | Yanında dash basınca sıçratır; beklemesi yok. Yere göre seçilir: toprakta ağaç öncelikli, tahtada yay | "Evet, denensin"; "taştan sıçrama güzel"; "oyuncu dilediği gibi istediği zaman kullanabilsin"; "yere gre seçilsin bence ,zemindeyse agaç tasarımı daha güzel görünüyordu" |
| Çimen (23 Aralık) | Koşuda, dash'te, vuruşta ve çakışta tepki verir | "çimenlere de efekt ver, bunu da unutma." |
| Duvara tutunma (23 Aralık) | Tek elle tutunur, zıplayınca karşıya geçer, kılıç kayaya değince kırıntı çıkar. İlk hâli reddedildi, videoyla yenisi onaylı. Yalnız denemede | "tek eliyle tutunsun sonra diger taraftaki platformada zıplayınca geçsin ,ilaveten evet çıksın"; "bunu asla kabul etmem"; "gide baktım olmus suan okey al" |
| Kırılma sesi (23 Aralık) | Her nesnenin kendi sesi olur, iki genel ses yetmez | "nesne bazında olması lazım" |
| Geri dönen ok (23 Aralık) | Şimdilik yok; parry'lenen ok kırılıp düşer | "Şimdilik kalsın" |
| Üç kapı (23 Aralık, konuşuluyor) | Her bölümde üç kapı, içinde kazanılacak şeyler. Verilen kararlar: "güçlen, geri dön" kapısı bir bölgede en çok bir tane; ana hikâye kilitlenmez; o kapı üç şey verir (kendi demiri, yalnız orada bulunan Damga, kalıcı +1 can); ateşten ateşe hızlı yolculuk olacak, ayrıntısı konuşulacak | "bölümlerde 3 kapı olucak"; "En çok bir tane"; "Tamam 3 ü de olsun"; "ana hikaye kitlenmez bosu kestiyse diger hikayeye geçer" |
| Kül Bozkırı'nın görünüşü (24 Aralık) | Akşam altını. Ufuktaki demir dağ eritilmiş geçitli. Öteki çizim (Yırtık gök) bozulmadan saklanır | "ben altını seçtim"; "demir dagı eritilmiş olucak"; "bu diger tasarımıda bozma"; oyunda: "bu sahne okey benim için" |
| Dövüş sesi (23–24 Aralık) | 23 Aralık'ta `set_4` seçildi; 24 Aralık'ta yerine `set_6` geldi, her yerde oyunun sesi | "kılıc sesi set 4 benim için okey ben test ettim"; "dinledim, yeni takım daha iyi ama parry kısık kalmış"; "Şimdi iyi" |
| Havada yön, fren, tuş işareti (24 Aralık) | Kalıcı, ana oyunda da: havada yön, dönüşte fren ve toz, ilk taşta Shift ve ilk baltada Q işareti | "Tamam, bunu oyuna alabilirsin"; "fren sistemi okey"; "Kalsın"; "Kalsın, eksikler kapansın" |
| Koşu (24 Aralık) | Yeni video, yeni kollar (`run_v3`); basan ayak kaymaz; ana oyunda da | "kredili yap ama düzgün olsun artık lütfen"; "bak bu iyi"; "Evet, çevir"; "buda tamam" (Şef onay saydı) |
| Sert düşman (24 Aralık) | Oyunun kendi hâli: kalkmış baltayı kombonun üçüncü vuruşu durdurmaz; ağır vuruş, çakış, Q ve kırılan eşya durdurur. Karşılık baltası parlar. 23 Aralık'ın "Böyle kalsın" kararını (üçüncü vuruş baltayı düşürür) değiştirdi | "sert düşman oyunun kendi hali olsun"; "balta parlaması okey" |
| Ana oyun (24 Aralık) | Menüden açılan oyun Kül Bozkırı'yla başlar; eski bölüm silinmez. İş ayrı sohbette (Ana oyuna alma). Ocak ve güçlenme sonra. Plan onaylı; Şef'in önerdiği üç seçim tek "evet"le kabul edildi: ölünce 1. odadan dolu canla yeniden başlanır; dash ve kılıç ateşi Damgaları bozkırda da baştan takılı (ayrı 2. teslim); kıvılcım sayacı kalır, bitiş ekranı toplamı yazar | "Evet, bozkırla başlasın"; "ona verme, bunun için başka bir tane alt sohbet aç"; "ocağı vs onları ekleyeceğiz zaten"; "Evet, başlasın" |
| Sıra (24 Aralık) | Önce düşmanın oyuncuyu parry'lemesi (kredisiz deneme), sonra ağır vuruş işareti (işaret kesin değil) | "ağır vuruş için işaret de olabilir ama öncesinde düşmanın seni parrylemesi işine bakacağız" |
| Video serisi (24 Aralık) | Instagram'da "oyun yapıyorum, gün 1, gün 2" serisi; Yapım günlüğü sohbeti gün gün yazar | "ben bi video hazırlatmayı düşünüyorum oyun yapıyorum serisi onda lazım olur" |
| Elit can barı (26 Aralık) | Oyun genelinde önemli elit düşmanda can barı görünür. Yeri ve görünüşü açık | "bu oyun genelinde önemli elit düşmanında can barını görünmesi gerekir. oyunun arkaplanının yukarısındamı olur artık onu bir yere ekleriz" |
| Yeni Okçu (27 Aralık) | Görünüş ve beş hareket seçildi: devriye yürüyüşü (hız 28), koşu (60), atış, bekleme, vuruş yeme; kareler kullanıcının dış aracında, kredisiz. Ana oyuna geçmesi karar bekliyordu; 27 Aralık'ta geçti, 17 oda/dalga verisi yeni Okçu'yu çağırıyor, eski dosyalar duruyor | Filme: "Evet, iyi"; ana oyun: "Evet, geçsin", "bu okcuyu ekle sen oyuna" |
| Yeni baltalı Körmös (27-28 Aralık) | Görünüş v1; yürüyüş, koşu, balta vuruşu (açık renkli iziyle), vuruş yeme, ayakta parry yeme, tek elli savunma, ölüm (içi boş zırh küle döner), fark etme, turkuaz göz ışığı. Oyuncunun vuruşunu geri çevirebilir, aynı anda yalnız biri savunur, can artırmak yerine bu. Ana oyuna videodaki hâliyle alınır; 28 Aralık'ta geçti, canı 65 | "Görünüş aynı zaten"; "Evet, bu olsun"; "tek elli olan olsun"; "Evet, böyle olsun"; "Evet, parry'lesin"; "bu videodaki gibi kalsin gerekirse ilerde duzeltiriz. Bunu ana oyuna alabiliriz"; can 65: "Çıkart" |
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
| Üretim modeli | Durağan görsel Seedream; akan hareket için video serbest (Seedance 2.0 Mini 480p, 4 sn, yaklaşık 1.631 kredi). Önce kredisiz yol denenir (20 Aralık, Şef'in aktardığı düzen). Kredi çok dikkatli harcanır; her onayda model adı ve bedel yazılır. Önceki "yalnız Seedream" kuralı geçersiz. 24 Aralık: oyuncunun gördüğü hareket ve efektte ilk öneri düzgün üretim; onay yine model adı ve bedelle | 18 Aralık akşamı: "resimlerle yapamıyoruz, mecbur videoya döneceğiz"; 24 Aralık: "ben görsel kısmına önem veriyorum bunlar oynanışa etki eden kısımlar ürettirmeden korkma", "oyuncunun oyununa demek istedim, efektler animasyonlar için yani" |
| Kare denetimi | Üretilen kareler oyuna alınmadan önce Şef bakar | "kontrol etmeden alma" |
| Karakter düzeni | Bekleme sade (tek nefes); 12 katmanlı modüler düzen sürer | "mevcut şekilde devam edelim, elleme" |
| Akıcılık | Ölçüt: hiçbir hareket oyuncuyu yerinde bekletmez (ölçütün açılımı Şef'in) | "akıcılık önemli bu arada" |
| Sabitler | Türk mitolojisi; 2D pixel art; davul yok; Kor adı; her şey modüler; 294→147 px | Önceki günler |

**Genel olarak beğenilen, ayrıntısı onaylanmamış:** silah dalları sayı değil yeni vuruş verir ("çok güzel gidiyoruz"); sayıyı ustalık artırır (22 Aralık, onaylı: "bu güzel").
**19 Aralık'ta değişti:** "Isıt, döv, su ver" denemedeydi, rafa kalktı.
**23–24 Aralık'ta değişti:** Okçu'nun okları sırttaki sadakta, Okçu yürür ve sırtından ok çeker; kılıç sesi `set_4` yerine `set_6`; kombonun üçüncü vuruşu artık kalkmış baltayı durdurmuyor (sert düşman); kül fırtınası ve külden kalkma kalktı; Totemler ertelendi; tutunmanın ilk hâli reddedildi, yenisi geldi.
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
