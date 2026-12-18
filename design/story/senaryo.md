# Kut — Senaryo incelemesi ve kurgu önerisi

Hazırlayan: senaryo alt oturumu · 17 Aralık 2026 · Durum: **taslak, kullanıcı onayı bekliyor**. Oyuna hiçbir şey girmedi.

## Özet (10 satır)

1. Elde tek bir hikâye taslağı var (Notion "Evren ve Hikâye"); rakip taslak yok. Oyundaki 4 diyalog bu taslağa uyuyor.
2. Omurga sağlam: Usta bir "canlı kilidi" açmaya çalıştı, mühürden Kara Sis sızdı, Usta Demir Dağ'da kilitli kaldı; çırak 3 bölümde onu izler, sonda "katı kilit" ile "bağları yeniden kurma" arasında seçer.
3. Eksik olanlar: çırağın isteği ve bedeli, karşıt gücün bir yüzü ve isteği, "canlı kilit"in ne olduğu, Kut Yankısı'nın anlamı ve ölüp Ocak'ta yeniden başlamanın hikâyedeki karşılığı.
4. Kavram sorunu: "Totem" sözcüğü Türkçe değil, Kuzey Amerika Ojibwe dilinden geliyor. Türk kamlarındaki karşılığı **töz**. "Muska" da İslam sonrası bir sözcük (Arapça *nüsha*).
5. Önerim **A yönü, "Zincir mi, Bağ mı?"**: büyük iyeler eskiden Demir Kazıklara bağlanmış canlı kilitler. Usta onları kurtarmak isterken mührü gevşetti. Çırak kırmayı ya da zincirlemeyi değil, bağı yenilemeyi öğrenir.
6. Her bölümün boss'u ayrı bir bağ türünü gösterir: Orman İyesi anlaşmayla, Kurgan Alpı yeminiyle, Usta ise kazayla bağlanmıştır. Final seçimi bu üç örnekle anlam kazanır.
7. Döngünün karşılığı: Göğüsteki kor, Usta'nın ocağından alınmış bir közdür. Çırak düşünce kor onu ocağa geri çeker, ocak da bunun için söner. Kılıç ve kalkan Usta'nın alp gençliğinden kalmadır: demir isi keser, kut arındırır (§5.7). Davul kullanıcı kararıyla çıktı.
8. İlk sürüm yeni mekanik istemiyor. Gereken yalnız metin ve mekân: 5 Usta kazıması, uyanış çeşitlemeleri, Ocak'a dönüş satırları ve Kut Yankısı sahnesi. 2. ve 3. bölüm sonraya kalır.
9. Bulduğum 9 çelişki ya da belirsizlik §1.3'te, kaynaklı ve uydurma bilgi ayrımı §2'de, 5 soru §6'da.
10. Doğrulayamadıklarım §7'de. TDV İslâm Ansiklopedisi sayfaları dışarıdan okunamadı (403); onlardan gelen bilgi arama özetine dayanıyor.

---

## 1. Bugünkü hikâye

### 1.1 Yazılı olan

| Konu | Ne yazıyor | Kaynak |
|---|---|---|
| Dünya | Üç katlı denge: Ülgen (gök), Yer-Su (orta), Tamag (yeraltı) | Notion · Evren ve Hikâye · Ana Çekirdek |
| Tehdit | Demir Kazıklar mühürdür; mühürdeki çatlaktan Kara Sis / Kara İz sızar | aynı yer |
| Kavramlar | Kut: yaşam/ruh ateşi ve gelişim kaynağı. İyeler: küçük kutsama ruhları ve arındırılan büyük koruyucular. Ocak: güvenli alan | aynı yer |
| Usta | "Canlı bir kilidi çözerek bağlı bir şeyi kurtarmaya ya da dengeyi rahatlatmaya" çalışırken sızıntıyı büyüttü ve Demir Dağ mühür hattına kilitlendi | aynı yer |
| Bölümler | 1 Sisli Kayın Ormanı · 2 Kızıl Bozkır ve Kurganlar (Alpagu mirası, mühürlerin canlı kilit olduğu anlaşılır) · 3 Tamag Eşiğindeki Demir Dağ (Usta'nın fedakârlık gerçeği, final) | aynı yer · Üç Bölüm Özeti |
| Final | 1) Mührü katı dengeyle kapatmak: Kara Sis bastırılır, Usta kalıcı bedel olarak kalır. 2) Bağları yeniden kurmak: Usta'nın bağı çözülür, denge kırılgan kalır | aynı yer · Final İkilemi |
| 1. Bölüm | 5 oda: Sönük Ocak, İlk Sis Hattı, Mühür Kayası ve Sapma, Son Ocak, Orman İyesi. Her odada bir rün/mühür ipucu | aynı yer · 1. Bölüm Kurgusu |
| Açılış | Anlatıcı: "Ocak sönmüş, külü soğumuş." Usta'nın İzi: "Kara Sis mühürden sızıyor. Ocağı harla, Kut'u koru." Çırak: "Usta… bu senin kazıman. Demek buradan geçtin." | [intro.tres:10-22](data/dialogs/intro.tres:10) |
| Boss uyanışı | "Kara İz… köklerimi… sarıyor…" / Çırak: "Seni kırmaya değil, arındırmaya geldim." Sonraki koşularda: "Yine sen… Kut'unu getirdin mi?" | [forest_spirit_wake.tres:10](data/dialogs/forest_spirit_wake.tres:10), [forest_spirit_wake_again.tres:10](data/dialogs/forest_spirit_wake_again.tres:10) |
| Kapanış | "Usta'n buradan geçti. Mührü içeriden zorlayan oydu." / "Kızıl Bozkır'a git. Kurganlar sıradaki mührü saklıyor." / Çırak: "Kut yankısı… ilk kez duyuyorum." | [forest_spirit_outro.tres:10-28](data/dialogs/forest_spirit_outro.tres:10) |
| Döngü | Ölüm koşuyu bitirir, Oda 1'deki Sönük Ocak'tan yeniden başlanır; kıvılcımın %25'i taşınır; Kut Özü ve hikâye bayrakları kalır | Notion · Mekanikler ve Totemler · Koşu Döngüsü; bayraklar [meta_save.gd:15](scripts/autoload/meta_save.gd:15) |
| Bölüm sonu | "Sıradaki: Kızıl Bozkır ve Kurganlar (yakında)" | [chapter_end_screen.gd:51](scripts/ui/chapter_end_screen.gd:51) |
| Görünüş | Genç kam çırağı: keçe külah, saçaklı kaftan, kırmızı kuşak, göğüste kor gibi parlayan muska, eğri kılıç; savunmada kalkan. **Davul yok** (kullanıcı kararı, 17 Aralık 2026) | Şef'in brifingi ve sonraki mesajı; `art_src/character/concepts/player_tur4_v1.png` (onaylı resimde davul var, karakter oturumunun işi) |

Ayrıca "Orman İyesi ve Diyaloglar — Tasarım" tuvalinde aynı diyaloglar ve "öldürülmez, arındırılır" ilkesi var. Hikâyeye yeni bir şey eklemiyor.

### 1.2 Yalnız ima edilen

- **Usta'nın kurtarmak istediği "bağlı şey"in ne olduğu** yazılmamış. "Ya da dengeyi rahatlatmak" ifadesi de bunun bilinçli olarak açık bırakıldığını gösteriyor.
- **"Mührü içeriden zorlayan oydu"**: Usta mührün öbür yanına geçmiş. Ama kendi isteğiyle mi, kamlık yolculuğuyla (ruhuyla) mı, yoksa bedeniyle mi geçti, belli değil.
- **Mühürlerin "canlı kilit" olması**: Bu bilgi 2. bölümde açılacak bir sır olarak verilmiş. Orman İyesi'nin köklerinin sarılması da büyük iyelerin kilidin kendisi olduğunu sezdiriyor, ama bu hiçbir yerde söylenmiyor.
- **Kut Yankısı**: Ödül olarak var (+5 Kut Özü), çırak onu "duyuyor". Neyin yankısı olduğu yazılmamış.
- **Çırağın neden seçildiği**: Hiç geçmiyor. Yalnız Usta'nın çırağı olduğu biliniyor.
- **Ocak'ın Usta'yla bağı**: Açılıştaki kazıma Ocak'ın başında. Usta'nın bu Ocak'tan geçtiği ima ediliyor.

### 1.3 Çelişkiler ve belirsizlikler

| # | Ne | Nerede | Önerim |
|---|---|---|---|
| Ç1 | **Usta nerede?** Notion'a göre Demir Dağ hattına kilitli. Diyaloglara göre ormandan "geçti" ve mührü "içeriden" zorladı. İkisi birden doğru olabilir, ama aradaki yol tanımsız | Notion Ana Çekirdek ↔ [forest_spirit_outro.tres:16](data/dialogs/forest_spirit_outro.tres:16) | A yönünde: Usta her mühürden geçerken onu kam yolculuğuyla içeriden gevşetti, en sonunda Demir Dağ'da takıldı (§5) |
| Ç2 | **Kara Sis ve Kara İz** aynı nesne gibi kullanılıyor ("Kara Sis / Kara İz sızıntısı"). Orman İyesi de "Kara İz köklerimi sarıyor" diyor | Notion; [forest_spirit_wake.tres:10](data/dialogs/forest_spirit_wake.tres:10) | Tanım: **Kara Sis** sızan şeyin kendisidir, **Kara İz** onun canlı üstünde bıraktığı kirdir. Göstergedeki "Kara İz" bu tanıma zaten uyuyor |
| Ç3 | **Koşu döngüsünün hikâyede karşılığı yok.** Her koşu Sönük Ocak'la başlıyor, ama hikâyede çırak Ocak'ı çoktan harladı | Notion Koşu Döngüsü; [game_world.gd:77](scripts/world/game_world.gd:77) | §4.A ve §5.4: Ocak, çırağı geri getirmek için kendi ateşini harcar. Bu yüzden her dönüşte söner |
| Ç4 | **Arındırılmış orman yeniden sisli.** Bölüm sonunda "Sis çekiliyor", sonra "[E] Yeni koşu" ile aynı sisli ormana dönülüyor | [forest_spirit_outro.tres:10](data/dialogs/forest_spirit_outro.tres:10) ↔ [chapter_end_screen.gd:52](scripts/ui/chapter_end_screen.gd:52) | Kısa vadede bölüm sonu yazısı "yolun açıldığını" söylesin. 2. bölüm gelince bölüm sonu Bozkır'a götürür. Orman, arındırma sonrası seyrek sisli bir çeşit olur (sonraya) |
| Ç5 | **İlk Totem nereden gelir?** Evren ve Hikâye'ye göre Oda 3'teki Sapma'dan, Mekanikler sayfasına ve koda göre ilk Ocak'tan | Notion ↔ [game_world.gd:221](scripts/world/game_world.gd:221) | Oynanış sorusu; oyun eksikleri oturumu not etmiş. Hikâye açısından ikisi de olur |
| Ç6 | **Kut Yankısı'nın anlamı yok**, yalnız sayı (+5 Öz) | [chapter_end_screen.gd:50](scripts/ui/chapter_end_screen.gd:50) | Arınan iyenin kutunda kalmış anı: Usta'nın oradan geçişi. Hikâyenin ana taşıyıcısı olur (§5.4) |
| Ç7 | **"Totem" sözcüğü** Ojibwe kökenli ve Türk kültürüne ait değil. Konseptle çelişiyor | [totem_catalog.tres](data/totem_catalog.tres), Notion | **Töz** (§2, Soru 1) |
| Ç8 | **"Muska"** Arapça *nüsha* sözcüğünden geliyor; İslam öncesi bir kam dünyasında zaman dışı kalıyor | karakter tanımı | Görünüş aynı kalsın; oyunda adı "kor" ya da "Ocak közü" olsun (Soru 2) |
| Ç9 | **"Alpagu"** yazımı: Kaynaklarda Uygurca biçim *alpagut* | Notion 2. Bölüm | "Alpagut" ya da yalnız "alp" |

Küçük not: Notion'daki "gümüş-gri kayınlar" Türkiye Türkçesinde kayın (*Fagus*) ağacına uyuyor. Altay ve Saha anlatılarındaki kutsal "kayın" ise çoğu çeviride huş ağacıdır. İkisi de olur, ama kutsal ağaç motifi kullanılacaksa bunu bilmek gerek (§2).

---

## 2. Mitoloji doğrulaması

Ayrım şöyle: **Kaynaklı** sütunu kaynakta yazanı aktarır. **Oyunda** sütunu bizim uyarlamamızdır ve uydurmadır. Yöreden yöreye değişen bilgiyi yöresiyle birlikte verdim. Kaynak numaraları §8'deki listeye gidiyor.

| Kavram | Kaynaklı bilgi | Oyunda (uyarlama/uydurma) | Not |
|---|---|---|---|
| **Kut** | Bedeni canlandıran güç; Eski Türkçe *qut*, "kutsama, talih". Hükümdarlık meşruiyetinin dayanağıdır: kağan gökten kut almıştır. Kutunu yitiren hükümdar düşer [1][2]. Saha (Yakut) inancında insanın üç kutu vardır: buor-kut (toprak), salgın-kut (esen/hareketli) ve iye-kut (ana); ölümde ayrı yerlere giderler [3][4]. Altaylılara göre kut gökte bulunan bir ruhtur [5, arama özeti] | Kut Kıvılcımı ve Kut Özü; arındırmada iyeye kut vermek | "Ruh ateşi" benzetmesi bize ait. Kaynaklarda kut ateş değil, güç/talih/can olarak geçiyor. Kut'un **kaybedilip geri getirilebilmesi** kaynaklı ve hikâyeye çok uygun |
| **Kam** | Altay'da şamana "kam" denir. Ana işi ruh kaybına bağlı hastalığı iyileştirmek ve ruhlarla aracılıktır [6][7]. Altay kamı Ülgen'e kurban sunmak için göğe yükselir; Radloff'un kaydettiği törende kayın gövdesindeki çentiklerden "tırmanır" [5, arama özeti][8] | Çırak, Usta | Kam hiyerarşisi ve okulu kaynaklarda farklı anlatılıyor; "usta–çırak" ilişkisi bizim sadeleştirmemiz |
| **Kam olma** | Kamlık soyla geçer ve çocuklukta hastalık ya da nöbetle belli olur; adayın kam bir atası vardır [9, ders notu]. Hastalık, ölümle yüz yüze gelme ya da sarsıntı "seçilme" sayılır; ardından eğitim ve erginlenme gelir [10]. Saha anlatısında ruhlar adayın ruhunu parçalayıp kemiklerini toplayarak yeniden kurar (Eliade'ye atfen) [9]. Sahada şaman hastalığına *menerik* denir [5, arama özeti] | Döngünün anlamı: her ölüm bir "yeniden kurulma" | Parçalanma anlatıları büyük ölçüde Eliade'ye ve Saha/Tuva kayıtlarına dayanıyor; Altay'a genellemek doğru olmaz. Genç bir kahramanda kanlı ayrıntı kullanılmamalı |
| **Ak kam / kara kam** | Altay'da yukarı dünya ruhlarıyla çalışan "ak", Erlik tarafıyla pazarlık eden "kara" kam ayrımı var; kara kamlık hoş karşılanmaz [11][12] | (kullanılmadı) | Usta'yı "kara kam" yapmak cazip ama ahlaki yükü ağır; önermiyorum |
| **Kam davulu** | Davul kamın **bineği**, tokmağı kamçısı sayılır (TDV "Davul" maddesi, somut kanıt göstermeden) [13, arama özeti]. Davul bir "canlandırma" töreniyle kutsanır; kam, davulun kasnağının yapıldığı ağacı ve derisinin hayvanını anlatır, ondan sonra davula başkası dokunamaz [14]. Derisine dünya ağacı ve evren resimleri çizilir [9][14] | **Kullanılmıyor.** Kullanıcı kararı (17 Aralık 2026): davul karakterden ve hikâyeden tamamen kalktı | Kaynak bilgisi kayıt için duruyor. Kamı davulsuz tanıtmanın yolu §5.7'de |
| **Kam giysisi** | Altay'da kamın tören giysisine *manyak* denir. Asıl parçası geyik derisinden bir ceket; üstündeki her simge ruhlar âlemini temsil eder, hayvan simgeleri kötü ruhlara karşı korur [49]. Kam giysisindeki aksesuarlar kamın koruyucusu sayılır [49] | Saçaklı kaftan ve keçe külah, çırağın kam olduğunu gösteren işaretler | Saçakların kaynaktaki karşılığını doğrulamadım; "kam giysisinin sarkıtları" diye anlatmak bizim uyarlamamız |
| **Alkış** | "İyi dilek" anlamında, sözün gücüne inançtan doğar. Kam ya da sıradan kişi alkışla Gök'e ve iyelere seslenir [50]. Altay avcıları ateş yakıp yiyecek sunarak alkış söyler, dağın iyesinden pay ister [50] | Yatıştırma (Q) ve arındırma = alkış. Bağ sonunda iyelerle anlaşma alkışla yenilenir | Ateş + sunu + iyeye seslenme üçlüsü kaynaklı; A yönünün "anlaşma" fikrine doğrudan zemin |
| **Demir** | Demir ve demirci kültü, ateş ve ocak iyesiyle birlikte eski Türk inancından halk inancına kalmış izler arasında sayılıyor; demir Anadolu halk hekimliğinde de kullanılıyor [51][52] | Kılıcın isi kesmesi, kalkanın göbeğindeki demir | Demirin kötü ruhu kaçırdığına dair somut uygulamayı makalelerden okumadım (§7) |
| **Muska** | Arapça *nüsha* ("yazılı şey") sözcüğünün Türkçe biçimi; İslami dönemin muskacılık geleneği [15] | Göğüsteki parlak nesne | Kam dünyasında karşılığı tözler ve kamın üstündeki koruyucu nesnelerdir. Ad zaman dışı (Soru 2) |
| **Töz / ongon** | Altay, Tuva, Hakas ve Saha kamları özel ruhlara ve onların biçim verilmiş nesnelerine *töz/tös*, *iyekil* ya da *emeget* der. Türkler *ongon* yerine daha çok *töz* sözcüğünü kullanmış; *ongon* Moğol terimidir [16][17] | "Totem" yerine önerilen ad | Mekanik değişmez, yalnız adı değişir |
| **Totem** | İngilizceye Ojibwe dilinden geçmiş (*ototeman*, "akrabalık grubu") [18] | Bugün oyunda var | Konsepte yabancı |
| **İye** | Bir şeyin, yerin ya da doğa varlığının sahibi ve koruyucu ruhu: orman, su, dağ, ev, ocak (od) iyeleri [19][20][21]. Ormana giren avcı ve yolcunun iyeye saygı göstermesi beklenir [22]. Altay avcı inançlarında av ve ruh ilişkisi kayıtlı [23] | Küçük İyeler, Orman İyesi | Yöresel adlar ve ayrıntılar çok değişken. Celal Beydili ve Deniz Karakurt sözlükleri derleme kaynak; onları açıp okumadım |
| **Ocak** | Mecaz anlamı: ev, aile, **soy**. Ocağın yanması soyun sürmesi sayılır; eski Türk inancında aile ocağı ataların kutsal yadigârıdır [24][25]. Od (ateş) iyesi kavramı var [21] | Usta'nın ocağı = çırağın bağlı olduğu soy. Döngünün merkezi | Ateşle arınma kaynaklı: 569 yılında Bizans elçisi Zemarkhos, Türk ülkesinde iki ateşin arasından geçirilerek arındırıldı; törende davul ve çan da kullanıldı [26] |
| **Yer-Su** | Orhun yazıtlarında *ıduk yer sub* ("kutsal yer-su") Gök Tengri ile birlikte anılır. Yer, su ve dağ ruhlarının toplamıdır ve görünür yurdu da ifade eder [27][28] | Orta dünya | Kaynaklı |
| **Ülgen** | Altay ve Sayan Türklerinde göğün yüce tanrısı, iyilikle anılır [12][29] | Gök katı | Altay'a özgü. Göktürk yazıtlarında yüce güç *Tengri*'dir. İkisini aynı tanrı gibi kullanmamak gerekir |
| **Erlik** | Altay inancında yeraltının hâkimi. Ülgen'in kardeşi ya da Kayra Han'ın yarattığı bir varlıkken başkaldırıp aşağı atılır (anlatıya göre ceza veren Ülgen de olur Kayra Han da). Dokuz kat yeraltı, oğulları ve kızları var [12][30]. İnsana hastalık verir, ruhu alıp yeraltına götürür; kam ruhu geri getirmeye çalışır [5, arama özeti][23] | **Notion'da hiç geçmiyor.** Önerim: sahneye çıkmasın, varlığı hissedilsin (Soru 3) | Tek başına "kötülük tanrısı" saymak bir sadeleştirme: Kam, Erlik'le pazarlık da eder. Onu kötü efendi yapmayın |
| **Tamag (Tamu)** | Türk inancında cehennem, yeraltında; anlatıların ortak öğesi **ateş**. Hakas'ta yöneticisi Tami Han, genelde Erlik [31]. Sözcük büyük olasılıkla Soğdca kökenli (*tmw*); "Tamag" biçimi bugün daha çok modern derlemelerde geçiyor [32][33] | Yeraltı katı | Wikipedia maddesinin kaynakları zayıf (bir site ve Burnakov 2011). "Tamag" adı kullanılabilir, ama "en eski biçim" diye sunulmamalı |
| **Körmös** | Altay'da ölü ruhları ve kötü ruhlar; bir kısmı Erlik'e hizmet eder ve insan ruhunu çalar [5, arama özeti][34] | 3. bölüm düşmanı olabilir (sonraya) | Wikipedia'daki "iyi körmös / kötü körmös" sınıflaması derleme niteliğinde |
| **Umay** | Kadınların ve çocukların koruyucusu. Kül Tigin yazıtında geçer. Hakas, Saha ve Altay'da çocuğun ruhu üç yaşına dek onun korumasındadır. Divanü Lügati't-Türk'te sözcük eşi (plasenta) anlamında da geçer [35][36] | Önerim: ana hikâyede değil, Ocak'ta tek bir ninni satırı ya da kutsal kayınla ilişkili tek bir an | Tanrıça mı, koruyucu ruh mu, araştırmacılar ayrışıyor. Çocuk karakterle duygusal bağ kurar ama aşırı kullanılmamalı |
| **Demir Kazık** | Kutup Yıldızı'nın adı: Göğü çadır gibi tutan kazık, yıldız sürüsünün bağlandığı direk. Kaşgarlı'da *temür kazuk*, Eski Türkçede *altun kazuk* [37][38] | **Oyunda yere çakılmış mühür kazıkları.** Bu bir uyarlama | Önerim: "Gökte Demir Kazık göğü tutar; yerde de eşi çakıldı ki alt dünya kımıldamasın." Böylece ad, anlamından kopmadan bağlanır (uydurma) |
| **Demirci ve kam** | Saha atasözü: "Demirci ile şaman aynı yuvadandır" [39][40]. Saha anlatısındaki K'daai Maqsin ilk demircidir; kamların ruhunu örsünde su verir gibi sertleştirdiği söylenir [41] | 3. bölümün Demircisi | K'daai Maqsin'in yeraltıyla ilişkisini kaynaklar desteklemiyor. Adını almayın, işlevinden esinlenin |
| **Ergenekon** | Demir dağın körükle eritilip yolun açılması; demircinin önderliği [42][43] | Demir Dağ yankısı (yalnız mekânda, anılmadan) | Türk mü, Moğol mu kökenli olduğu tartışmalı. Doğrudan anmak önerilmez |
| **Kurgan, balbal** | Mezarın çevresine dikilen taşlar. Yaygın görüşe göre ölenin öldürdüğü düşmanları temsil eder; anlamı ve kökeni tartışmalı ("ata" anlamı da öneriliyor) [44] | 2. bölüm: Kurgan Alpı ve balbal taşları | Tartışmalı olduğu hikâyede "bilinmezlik" olarak kalabilir |
| **Alp / alpagut** | Kahraman, yiğit. Hem ad, hem sıfat, hem unvan; Uygurca karşılığı *alpagut* [45] | Kurgan Alpı | — |
| **Kayın** | Altay anlatısında kayın ağacı Umay ve Ülgen'le birlikte yere indirilmiştir. Kurbandan sonra kayın dikilerek "kutlu orman" kurulur. Saha'da dünya ağacı dokuz köklü bir kayındır [46] | Sisli Kayın Ormanı | Türkiye Türkçesindeki kayın ile Sibirya metinlerindeki "kayın" (huş) farklı ağaçlar olabilir. Bunu kaynaklarda doğrulamadım (§7) |
| **Kara Sis, Kara İz, canlı kilit, Kut Yankısı, Kut Özü** | — | **Tamamen oyun için uydurulmuş** | Önerim: Kara Sis = Tamag ateşinin isi. Tamag'ı ateşle anlatan kaynaklara dayanıyor, ama is kısmı bizim uydurmamız |

**Benzetme uyarısı:** Hiçbir kavramı Yunan ya da İskandinav kalıbıyla anlatmadım. Erlik'i bir "yeraltı tanrısı arketipi", dünya ağacını başka mitolojilerdeki bir karşılığı gibi kurmak bizim konseptimizi sulandırır.

---

## 3. Eleştiri

**Kahramanın isteği, ihtiyacı ve kaybı belli mi?** Kısmen. İstek açık: Usta'yı bulmak. İhtiyaç ve kayıp yazılmamış. Finaldeki ikilem iyi bir kayıp taşıyor (Usta ya da dünyanın güveni), ama oraya kadar çırağın içsel bir yolu yok. Önerim:
- **İstek:** Usta'yı geri getirmek.
- **İhtiyaç:** Usta'nın yaptığını (tek başına kırmayı) tekrarlamamak, kendi kam yolunu bulmak. Kırmak ya da zincirlemek yerine bağ kurmayı öğrenmek.
- **Kayıp:** Ya Usta ya güvenli bir dünya. Her iki sonda da çocukluk biter, çünkü kam olmak yetişkinliğe geçmektir.

**Neden o seçilmiş?** Yazılmamış. Kaynaklı bir zemin var: Kamlık soyla geçer ve çocuklukta hastalıkla belli olur [9][10]. Önerim: Çırak küçükken "kamlık hastalığı" geçirdi; Usta onu kendi **ocağına** aldı. Ocak soy demektir [24][25], yani çırak Usta'nın soyundandır, kan bağı olmasa da. Usta'nın ocağıyla bağlı olan tek canlı o, bu yüzden Usta'nın ocağından aldığı kor onu tanır.

**Karşıt güç kim ve ne istiyor?** Bugün yalnız Kara Sis var: yüzü ve isteği olmayan bir çevre tehlikesi. Bu bir roguelite için yeterli değil. Önerim iki katmanlı (A yönü):
- **Tamag'ın basıncı (kişisiz):** Alt dünya kendi payını ister; kopan mühürlerden is (Kara Sis) sızar. Erlik onun sahibidir ama sahneye çıkmaz.
- **Demirci (kişili, 3. bölüm):** Kazıkları ilk çakan. Tek güvenlik yolunun zincir olduğuna inanır. Usta'yı son kazık olarak çakmak ister. Kötü değil, haklı bir yanı var: Zincir gerçekten tutar. Final ikileminin birinci seçeneğinin sesi odur.

**Orman İyesi neden bozulmuş, arındırması neyi değiştiriyor?** Bugünkü cevap "Kara İz köklerini sarıyor". Ama Kara İz neden ona ulaşıyor? Önerim: Orman İyesi bir canlı kilit. Eskiden insanlarla yaptığı anlaşma üzerine Demir Kazık köklerinden geçirilmiş. İnsanlar sunu vermeyi unutunca (ocaklar söndü) anlaşma zincire dönüştü; Usta da kazığı içeriden gevşetince is köklerine doldu. Arındırma kazığı sökmüyor, **anlaşmayı yeniliyor**: Kazık yerinde kalıyor ama artık acıtmıyor. Bu, 1. bölümün sonunda finalin küçük bir provası oluyor.

**Ölüp yeniden başlamanın hikâyedeki açıklaması ne?** Yok. (Davul bu açıklamadan çıktı.) İki seçeneği yan yana koyuyorum:

| | **(a) Kor çeker** · *önerim* | (b) Ocağın ataları çağırır |
|---|---|---|
| Ne olur | Göğüsteki kor, Usta'nın ocağından alınmış bir közdür. Çırak düşünce kutu Tamag'a inmez; kor sahibini kendi ocağına geri çeker. Ocak bunun için ateşini harcar ve söner | Ocak, ataların yadigârıdır. Çırak düşünce Usta'nın soyundan önceki kamların ruhları onu ocağın başına geri çağırır |
| Kaynaklı | Ocak = ev, aile, **soy**; ocağın yanması soyun sürmesi sayılır, aile ocağı ataların kutsal yadigârıdır [24][25]. Ateş arındırır [26]. Kam adayı ölüp yeniden kurulur [9] | Atalar kültü, eski Türk dininin üç ana öğesinden biri (Tanrı, Yer-Su, atalar) [53]. Kam adayının kam bir atası vardır [9] |
| Uydurma | Korun sahibini çekmesi; ocağın bunun için sönmesi; korun Usta'nın ocağından alınmış olması | Ataların çocuğu ocağa çağırması; Usta'nın soy ocağında atalar bulunması |
| Artısı | Ekranda zaten var (göğüsteki parıltı). Tek nesne hem görünüşü, hem dönüşü, hem finali taşır. Genç bir çocuğa uygun, sıcak bir imge | Konsepte çok yakın; Ocak'a dönüş satırlarına ses verir |
| Eksisi | Korun "neden" çektiği bir uydurma | Yeni sesler ve karakterler ister; görünür bir taşıyıcısı yok |

Önerim (a). (b)'den yalnız tat alınabilir: 10. ölümde ocaktan atalara ait tek bir satır duyulabilir. İki seçenekte de "her dönüş kamlık sınavının bir adımıdır" fikri kaynaklı zemin olarak kalır [9].

Mekanik karşılıklar:
- Ocak'ın her koşuda sönük olması: Ocak, çırağı geri getirmek için ateşini harcadı.
- Kıvılcımların %75'inin sönmesi: Dönüş yolunda sisin içine saçıldılar.
- Kut Özü'nün kalması: Ocak (yani soy) her dönüşte biraz güçleniyor. Ocak ağacı bu yüzden "ocak"ın ağacı.

**Totem, Öz, Ocak, muska, kılıç ve kalkanın hikâyedeki karşılığı ne?** (Davul kullanıcı kararıyla kalktı.)

| Öğe | Bugün | Önerim |
|---|---|---|
| Totem | Yok (yabancı sözcük) | **Töz** (ad önerisi, onaylanmadı): kamın taşıdığı küçük ruh nesneleri. Sapma odalarında unutulmuş eski kam tözleri bulunur |
| Kut Özü | Sayı | Ocak'ın, yani soyun birikmiş kutu. Arınan iyeler ve sapma odaları onu besler |
| Ocak | Güvenli alan | Usta'nın soy ocağı. Döngünün kalbi ve kapısı |
| Muska | Görünüş | Usta'nın ocağından alınmış bir **kor**: düşen çırağı ocağa geri çeker. Finalde ya demire verilir ya yeni bir ocak olur (§5.1) |
| Eğri kılıç | Silah | Usta'nın alp gençliğinden kalma. Demir, isi keser (§5.7) |
| Kalkan | Savunma | Usta'nın kılıcıyla birlikte ocağın başında asılıydı (§5.7) |

**Final ne söylüyor?** Bugünkü iki seçenek iyi: düzen mi, canlı denge mi. Ama oyuncu bu seçimin ağırlığını oyun boyunca hissetmiyor. A yönünde her bölüm bir bağlama türü gösteriyor:
- Orman İyesi: anlaşmayla bağlandı.
- Kurgan Alpı: kendi yeminiyle bağlandı.
- Usta: kazayla ya da fedakârlıkla bağlandı.

Final şunu sorar: **Bir kilit tutsak mı olmalı, yemin eden mi?** Konseptin özüne de denk düşüyor: Kam ruhları zorla değil, sunu ve pazarlıkla yönetir.

---

## 4. Kurgu yönleri

Üç yön de Notion'daki omurgayı koruyor: 3 bölüm, Usta'nın kilitlenmesi, final ikilemi ve "öldürmek değil arındırmak".

### A — "Zincir mi, Bağ mı?" (Canlı Kilitler) · **önerim**

- **Ana fikir:** Büyük iyeler, Tamag'ın ağzını kapatan Demir Kazıklara bağlanmış canlı kilitlerdir. Bağ eskiden bir anlaşmaydı (iye tutar, insanlar ocak yakıp sunu verir, kamlar alkışla anar [50]). Ocaklar sönünce anlaşma zincire döndü ve iyeler çürümeye başladı. Usta onları kurtarmak için kazıkları içeriden gevşetti; yaptığı iyilik dünyayı deldi.
- **Kahramanın yolculuğu:** Çırak önce Usta'yı kurtarmak için yola çıkar. Yolda Usta'nın neden kırdığını anlar ve onun hatasını görür. Sonunda kendisi bir kilit seçer.
- **Karşıt güç:** Tamag'ın basıncı (kişisiz) ve Demirci (zincirin savunucusu).
- **Döngünün anlamı:** Göğüsteki kor çırağı Usta'nın ocağına geri çeker. Her ölüm bir kamlık sınavıdır.
- **Son:** *Zincir*: Çırak korunu Demirci'ye verir, kor kazığa dövülür, Usta son kilit olarak kalır; dünya güvenli olur ama çırak artık geri dönemez. *Bağ*: Çırak korla kazığın dibinde kendi ocağını yakar, iyelerle anlaşmayı alkışla yeniler, Usta çözülür; denge kırılgandır ve ocakların yanık tutulması gerekir.

### B — "Bir Kut İçin Bir Kut" (Usta'nın Bedeli)

- **Ana fikir:** Usta'nın kurtarmak istediği "bağlı şey" çırağın kendi kutudur. Çırak küçükken hastalanınca Erlik kutunu almıştı. Usta, Tamag'a inip bir mührü gevşetme karşılığında o kutu geri aldı. Sızıntı bu pazarlıktan doğdu.
- **Yolculuk:** Çırak Usta'yı ararken gerçeği parça parça öğrenir: Dünyanın yarası kendi yaşamının bedelidir.
- **Karşıt güç:** Erlik'in alacağı ve onu toplayan körmösler.
- **Döngünün anlamı:** Çırak her öldüğünde Usta, kor üzerinden kendi kutundan biraz verip onu geri çeker. Döngünün bir bedeli var ve finalde bu açığa çıkar.
- **Son:** Çırak kendi kutunu geri verir (Usta kurtulur, çırak kam olarak Tamag eşiğinde kalır) ya da Usta'nın verdiği sözü kabul eder.
- **Güçlü yanı:** Duygusal olarak çok etkili. **Zayıf yanı:** Genç bir kahramana ağır bir suç yükü bindiriyor; ölümleri cezalandırıcı hissettirebilir; Erlik'i bir alacaklı kötü adama indirgiyor.

### C — "Kamlık Yolu" (Erginlenme)

- **Ana fikir:** Bütün yolculuk bir erginlenmedir: orman orta dünyadır, kurganlar ataların yeridir, Demir Dağ alt dünyanın eşiğidir. Usta kaybolmamıştır; mührü kendi kutuyla tutarken çırağın yolu yürümesini bekler, çünkü yeni bir kam gelmeden kilidi bırakamaz.
- **Karşıt güç:** Kara Sis bir sınavdır. Demirci, kamın ruhunu sertleştiren usta demircidir (Saha'daki demirci-kam bağından esinli [39][41]).
- **Döngünün anlamı:** Kaynaklı "ölüp yeniden kurulma" bunun doğrudan karşılığıdır.
- **Son:** Çırak kam olur, adını alır ve Usta'nın yerini (kilidi) devralır ya da kilidi yeni bir bağa dönüştürür.
- **Güçlü yanı:** Konsepte en sadık yön. **Zayıf yanı:** Çatışma zayıf; "her şey bir sınavmış" çözümü oyuncunun emeğini küçültebilir.

**Neden A?**
1. Notion'daki her öğeyi açık bırakmadan bağlıyor: canlı kilit, Alpagu mirası, "içeriden zorlama", final ikilemi.
2. Oyunun asıl fiilini, yani **arındırmayı**, hikâyenin kendisi yapıyor.
3. Konseptin çekirdeğine dayanıyor: İyeyle insan arasında karşılıklılık ve kamın aracılığı.
4. Yeni mekanik istemiyor; tek kişi yapabilir.

B'nin döngüye bedel yükleyen fikri ileride bir yan sır olarak eklenebilir. C'nin "ad alma" sonu A'nın *Bağ* sonuna eklenebilir.

---

## 5. Önerilen yön (A) ayrıntısı

### 5.1 Perde perde akış

| Perde | Bölüm / biyom | Ne olur | Boss ve hikâyedeki yeri |
|---|---|---|---|
| **I. Kor** | 1 · Sisli Kayın Ormanı | Çırak sönük ocakta Usta'nın kazımasını bulur. Ocağın başında Usta'nın eğri kılıcı ve kalkanı asılı; çırak ikisini alır. İlk ölümde kor onu ocağa geri çeker; döngü kurulur. Mühür Kayası'nda kazık içeriden çatlatılmıştır. | **Orman İyesi** · *anlaşmayla bağlı kilit*. Arınınca kazık kalır ama acıtmaz. İlk Kut Yankısı: Usta'nın kazığı gevşetirken söyledikleri |
| **II. Yemin** | 2 · Kızıl Bozkır ve Kurganlar | Balbal taşlarının arasından geçilir. Alpagut'un kurganı. Çırak mühürlerin canlı kilit olduğunu ve bazılarının **kendi isteğiyle** kilit olduğunu öğrenir. Usta'nın yolu burada bir kez durmuş: Usta alpı çözmeye çalıştı, alp yeminini bozmadı. Alp, çırağın kalkanını tanır: Usta'nın alplık yıllarından eski yoldaşıdır (öneri). | **Kurgan Alpı (Alpagut)** · *yeminle bağlı kilit*. Arınınca yeminini yeniler ve çırağa "kilit olmak bir seçimdir" der. İkinci Kut Yankısı: Usta'nın şüphesi |
| **III. Demir** | 3 · Tamag Eşiğindeki Demir Dağ | Tırmanış. Tepede, gökteki Demir Kazık'ın tam altında asıl kazık var; Usta onun içine takılmış (Orman İyesi'nin kökleri gibi). Körmösler is içinden çıkar (sonraki sürüm). | **Demirci (Demir Dağ İyesi)** · *zincirin bekçisi*. Arınınca savaşı bırakır ve iki seçeneği sunar: çekiç ya da kor |
| **Son** | Demir Dağ tepesi | **Zincir:** Çırak korunu Demirci'ye verir, kor kazığa dövülür, çırak çekici vurur. Usta kilit olarak kalır; sis biter ama Usta'nın kazımaları söner ve çırak bir daha ocağa dönemez. **Bağ:** Çırak koru kazığın dibine koyup kendi ocağını yakar, üç iyeyi alkışla anar, Usta çözülür. Sis incelir ama kalır; ocaklar yanık tutulmalıdır. İki sonda da çırak adını alır. | — |

### 5.2 Ana karakterler

- **Çırak (oyuncu):** Genç, meraklı, inatçı. Usta'yı taklit eder, ama yol boyunca onun hatasını görür. Az konuşur; kılıcı iyi kullanır ama alkışı yeni öğreniyor. Adı finalde verilir (Soru 4).
- **Usta:** Yaşlı kam, gençliğinde alp. Savaştan sonra kamlığa seçildi, silahını ocağın başına astı. İyileri seven, sabırsız biri. Sahnede yok; kazımalarıyla ve Kut Yankılarıyla konuşur. Hatası iyilik niyetinden doğdu.
- **Orman İyesi:** Yorgun, eski, yavaş konuşan bir iye. Çırağa ilk dersi verir: kırma, anla.
- **Kurgan Alpı (Alpagut):** Ölü bir yiğit, yeminine bağlı. Gururlu, kısa konuşur. Kilit olmayı seçmiş biri.
- **Demirci:** Kazıkları ilk çakan. Sert ama dürüst; zinciri savunur çünkü bir zamanlar bağın çöktüğünü görmüştür.
- **Küçük İyeler:** Sessizdir. Kara İz arttıkça uzaklaşırlar; mekânda dünyanın nabzıdırlar.
- **Erlik:** Görünmez. Adı yalnız bir kez geçer, Tamag'ın ağzında hissedilir (Soru 3).

### 5.3 Tekrar ölen oyuncuya hikâye nasıl açılır

Hikâye beş katmanda açılır. Hepsi var olan diyalog sistemine ve bayraklara uyar (`data/dialogs/*.tres`, `Meta.flags`).

1. **Ocak'a dönüş satırları:** 1., 3., 6. ve 10. ölümde Sönük Ocak'ta tek satırlık bir an; ocağın çıtırtısı ve Usta'nın sesinin yankısı. Örnekler: 1. ölüm: "Kor seni geri çekti. Ocak bunun için söndü." 3. ölüm: "Közü koru, çocuk. O seni hep buraya getirir." 6. ölüm: "Usta da ilk kez böyle düşmüştü." 10. ölüm, ocaktan atalara ait tek ses: "Bu ocak çok kamı geri çağırdı."
2. **Usta'nın kazımaları:** Her odada bir kazıma. İlk koşuda yalnız ilk iki satır okunur; Kut Özü arttıkça ya da Kut Yankısı alındıkça devamı ocak ışığında belirir.
3. **Uyanış çeşitlemeleri:** Orman İyesi her yeni denemede farklı bir satırla uyanır (3–5 satır). Her biri bir parça bilgi verir: "Demir köklerimde.", "Usta'nın kokusu üstünde.", "Sunu getiren yok artık."
4. **Kut Yankısı sahnesi:** Arınmadan sonra kısa bir sahne. Usta'nın o yerden geçişi tek renk bir siluetle gösterilir; asıl açılımlar burada olur.
5. **Sapma odaları ve tözler:** Riskli odalarda eski kamların bıraktığı tözler bulunur ve her biri bağlamayı anlatan tek bir satır taşır. Merak eden oyuncu için derinlik sağlar, ana yol için şart değildir.

Kor notu: Kor her dönüşte biraz kararır, ocak harlanınca yeniden parlar. Böylece döngü göğüsteki ışıkla, yazı kullanılmadan okunur. Finalde kor ya demire verilir ya ocak olur. Oyuncu bütün oyun boyunca bu nesneye bağlanmış olur.

### 5.4 Hikâyeyi yazı yerine oynanış ve mekânla anlatan 5 an

1. **Ocak ışığında kazıma:** Kazıma karanlıkta okunmaz, yalnız ocak harlanınca belirir. Oyuncu Ocak'ı harlamanın hem güvenlik hem bilgi olduğunu metin okumadan anlar.
2. **Ters çatlak:** Mühür Kayası'ndaki kazık dışarı doğru eğilmiş, çatlak içeriden açılmış. Çırak yaklaştıkça göğsündeki kor sönükleşir, çatlaktan uzaklaşınca yeniden parlar. "İçeriden zorlandı" bilgisi kapanış diyaloğundan önce gözle verilir.
3. **Kökteki demir:** Orman İyesi'nin gövdesinden paslı bir kazık geçiyor. Arındırmadan sonra kazık yerinde kalıyor ama çevresini yosun ve tomurcuk sarıyor. Bu, "Kırmadık, bağı yeniledik" fikrinin resmi.
4. **Yüzünü çeviren balballar:** 2. bölümde balbal taşları yol boyunca çırağa döner ve Kara İz arttıkça yaklaşır. Alp arınınca hepsi kurgana döner ve yol açılır.
5. **Gökteki Demir Kazık:** Demir Dağ'a tırmanırken Kutup Yıldızı hep tepede, asıl kazığın tam üstündedir. Final seçimi bu ikisinin arasında yapılır: Gökteki kazık göğü tutar, yerdeki kazık Usta'yı.

### 5.5 Ton için örnek diyalog (Kut Yankısı · 1. bölüm sonu taslağı)

> **Orman İyesi:** Demir hâlâ köklerimde. Ama artık acıtmıyor.
> **Çırak:** Sökebilirim. Usta'nın kılıcı keskin.
> **Orman İyesi:** Usta'n da öyle dedi. Sökmedi, gevşetti. Sis oradan girdi.
> **Çırak:** O hâlde ne yapayım?
> **Orman İyesi:** Kazığa dokunma. Ocağını yak, beni an.
> **Usta (yankı):** Zincir tutar, çocuk. Ama zincir sevmez.
> **Çırak:** …Kızıl Bozkır. Sen oraya mı gittin?
> **Orman İyesi:** Kurganlar onu gördü. Ölüler unutmaz.

Ton kuralları: kısa cümleler, bugünkü argo ve yabancı sözcük yok, "Tanrı" yerine "Gök". Arındırılan iye düşman gibi değil, yorgun bir yaşlı gibi konuşur.

### 5.6 İlk sürüm ve sonrası

**İlk sürüm (1. bölüm dikey kesiti; yalnız metin ve mekân, yeni mekanik yok):**
- Açılışta küçük düzeltme ve Ocak'a dönüş satırları (4 satır)
- Orman İyesi uyanış çeşitlemeleri (3–5 satır) ve yukarıdaki kapanış/Kut Yankısı sahnesi
- 5 Usta kazıması. Notion'daki 5 oda ipucu için zaten gerekli; oyun eksikleri listesinde B10 olarak geçiyor.
- §5.4'teki 1., 2. ve 3. mekân anları: ocak ışığında kazıma, ters çatlak, kökteki demir (çevre panosu G7 ile birlikte)
- Bölüm sonu yazısının hikâyeye uyması (Ç4)
- Ad kararları: Totem/Töz, muska/kor (Sorular 1–2)
- Kılıç ve kalkanın ocağın başında asılı durduğu açılış anı ve düşmanların is ve kıvılcım olarak dağılması (§5.7). Kalkan oyunda henüz yok; savunma mekaniği gelince hikâyesi hazır

**Sonraya:**
- 2. bölüm, Kurgan Alpı ve balballar
- 3. bölüm, Demirci, körmösler ve final
- İki son ve ad alma sahnesi
- Sapma odalarındaki töz satırları
- Arındırma sonrası seyrek sisli orman çeşidi
- B yönünden yan sır (isteğe bağlı)

### 5.7 Kılıç, kalkan, savaş ve davulsuz kam kimliği

**Kılıç ve kalkan nereden geliyor?** Usta, kam olmadan önce bir alptı (öneri, uydurma). Kaynaklarda kamlığa seçilmenin bir yolu ölümle yüz yüze gelmek ya da ağır bir sarsıntı geçirmektir [10]. Usta'nın kamlığı da bir savaştan sonra gelmiş olur. Eğri kılıcını ve kalkanını ocağın başına asmış, bir daha kullanmamış. Yola çıkarken onları da bırakmış, çünkü iyeleri silahla değil kutla kurtaracağına inanıyordu. Çırak ilk sahnede ikisini duvardan alır: Usta'nın bırakıp gittiği tek şey odur.

**Neden bir kam çırağı silah taşıyor?** Saha'da "demirci ile kam aynı yuvadandır" denir [39][40]; demir ve demirci kültü ocak ve ateş kültüyle birlikte eski inancın izleri arasında sayılır [51][52]. Oyunda demir **isi keser** ama **kuta dokunamaz** (uydurma). Kılıç Kara Sis'i yarar, kalkanın demir göbeği Kara İz darbesini tutar. Ama bir canı iyileştirmek ancak kut ve alkışla olur. Kalkan aynı zamanda ocağı simgeler: ocak nasıl ateşi rüzgârdan korursa, kalkan da koru korur (öneri).

**"Öldürmek değil arındırmak" ilkesiyle savaş nasıl bağdaşıyor?** İki ayrı düşman türü var:
- **Küçük düşmanlar canlı değil.** Sis Kurdu ve Kara İz Gölgesi Kara Sis'in biçim almış hâlidir, içlerinde yuttukları kut vardır. Kılıç onları dağıtınca is çözülür, yutulmuş kut kıvılcım olarak saçılır. Oyunda düşmanların Kut Kıvılcımı düşürmesi bunun karşılığıdır ([kut_spark.gd:3](scripts/objects/kut_spark.gd:3)). Ölüm değil, salıverme: yere ceset düşmez, is dağılır, kıvılcım kalır.
- **Büyük iyeler canlıdır.** Kılıç yalnız onların üstündeki Kara İz katmanını kırar. Arındırmayı kut ve alkış yapar. Bu, bugünkü boss mekaniğinin birebir karşılığı: önce katman kırılır, sonra pencerede E ile 3 Kut verilir.
- **Yazı kuralı:** Diyalogda ve arayüzde "öldür", "kan" sözcükleri kullanılmaz; "dağıt", "yatıştır", "arındır" kullanılır. Ölüm efekti is ve kıvılcımdır.

Kısacası savaş kabuğu kırar, arındırma canı iyileştirir. Çırağın yolculuğu da kılıcı iyi kullanan bir çocuktan, kılıcın yetmediği yeri bilen bir kama doğrudur. Bağ sonunda çırak kılıcı Usta'ya geri verebilir (öneri).

**Davul olmadan "genç kam çırağı" nasıl belli olur?**
- **Giysi:** Keçe külah ve saçaklı kaftan, kam giysisinin işaretleridir. Altay'da kamın tören giysisi *manyak*tır; üstündeki simgeler ruhlar âlemini temsil eder ve kamı korur [49]. Saçakların kaynaktaki karşılığı doğrulanmadı (§7).
- **Kor:** Göğüsteki ocak közü onu bir soya, bir ocağa bağlar; savaşçıda değil kamda olacak bir şeydir.
- **Alkış:** Yatıştırma (Q) ve arındırma bir alkıştır: el kaldırıp iyeye seslenmek. Kam ve iyeler arasındaki sözlü ilişki kaynaklı [50]. Karakter oturumu için not: Bu hareket davul çalmanın yerini alacak imza pozu olabilir (öneri).
- **İyelerle konuşma:** Küçük İyelere yaklaşıp kutsama alabilen, Usta'nın kazımalarını okuyabilen tek kişi odur.
- **Yaş:** Usta'nın kılıcı ona biraz büyük, kalkan biraz ağır (görünüş önerisi, karakter oturumunun kararı).

---

## 6. Kullanıcıya sorular

1. **"Totem" adı ne olsun?**
   - (a) **Töz** · *önerim*: Türk kamlarının sözcüğü, ses olarak da yakın.
   - (b) Totem kalsın: oyuncu tanıyor, ama konsepte yabancı.
   - (c) Başka bir ad (ör. "Ongon": Moğolca kökenli, önermem).
2. **Göğüsteki "muska"nın oyundaki adı ne olsun?** Görünüş değişmez.
   - (a) **Kor / Ocak közü** · *önerim*: hikâyede Usta'nın ocağından bir kor; davulun yerine dönüşü de o taşır.
   - (b) Muska kalsın: tanıdık, ama İslam öncesi dünyada zaman dışı.
   - (c) Ad hiç verilmesin, yalnız görünsün.
3. **Erlik hikâyede nasıl yer alsın?**
   - (a) **Sahneye çıkmasın; adı bir kez geçsin, varlığı Tamag'ın ağzında hissedilsin** · *önerim*
   - (b) 3. bölümde konuşan bir karakter olsun (kötü değil, alacaklı).
   - (c) Hiç anılmasın; yalnız "Tamag" denilsin.
4. **Çırağın bir adı olsun mu?**
   - (a) **Oyun boyu "Çırak" kalsın, adını finalde alsın** · *önerim*: kam olmanın işareti.
   - (b) Baştan bir adı olsun.
   - (c) Oyuncu adı kendisi koysun.
5. **Kurgu yönü hangisi olsun?**
   - (a) **A "Zincir mi, Bağ mı?"** · *önerim*
   - (b) B "Bir Kut İçin Bir Kut": daha duygusal, daha ağır.
   - (c) C "Kamlık Yolu": konsepte en yakın, çatışması zayıf.
   - (d) A'yı seç, ama B'nin "döngünün bedeli" sırrını sona ekle.

---

## 7. Doğrulayamadıklarım

- **TDV İslâm Ansiklopedisi "Şamanizm" ve "Davul" maddeleri** dışarıdan okunamadı (403). Erlik'in ruh alması, körmös, Altay'da kutun gökte olması ve *menerik* bilgileri arama özetinden geliyor. Basılı ya da tarayıcıdan bakılarak doğrulanmalı. (Davul bilgisi artık kullanılmıyor.)
- **Kam giysisindeki saçaklar:** *Manyak* kaynaklı, ama saçak ve şeritlerin anlamına dair bilgi bulamadım.
- **Demirin kötü ruhu kaçırması:** Demir kültü kaynaklı [51][52], ama Al Karısı'na karşı demir bıçak koyma gibi somut uygulamaları makalelerin içinden okumadım. Hikâyedeki "demir isi keser" kuralı bu yüzden uydurma sayılmalı.
- **"Kayın" sözcüğü:** Sibirya kaynaklarının Türkçe çevirilerinde geçen "kayın" huş ağacı mı, kayın mı? Kaynaklarda açık değil; bu benim tahminim.
- **Saha'daki üç kut:** Tek bir Türkçe makaleye ve bir İngilizce yayına dayanıyor. Bir Saha etnografisiyle karşılaştırılmadı.
- **K'daai Maqsin:** Bilgiler ansiklopedi ve popüler sitelerden geliyor; Saha destan metninden doğrulanmadı.
- **Dede Korkut'taki ad koyma (Boğaç Han):** Genel olarak bilinen bir motif, ama bu çalışmada metinden doğrulanmadı. Ad alma sonu bu motife dayanmadan da kurulabilir.
- **Kutsal ağaçlara bez bağlama** gibi halk pratiklerini kaynaksız olduğu için kullanmadım.
- **Celal Beydili ve Deniz Karakurt sözlükleri** (iye türleri listelerinin kaynağı) açılıp okunmadı.

---

## 8. Kaynaklar

Proje içi:
- Notion · Oyun Merkezi → "Evren ve Hikâye", "Mekanikler ve Totemler", "Stil, Motor ve MVP", "Yol Haritası" (17 Aralık 2026'da okundu)
- Tasarım tuvali "Orman İyesi ve Diyaloglar — Tasarım" (Main, Dialog panoları)
- Depo: `data/dialogs/*.tres`, `data/room_titles.tres`, `data/totem_catalog.tres`, `data/hearth_tree.tres`, `scripts/ui/chapter_end_screen.gd`, `scripts/ui/main_menu.gd`, `scripts/objects/lesser_spirit.gd`, `scripts/world/game_world.gd`, `scripts/autoload/meta_save.gd`
- `design/gap/oyun-eksikleri.md` (yalnız okundu)

Web (her bağlantının ne için kullanıldığı yanında):
1. [Kut (mythology) — Wikipedia](https://en.wikipedia.org/wiki/Kut_(mythology)): kutun tanımı, hükümdarlık, kut kaybı (sayfa okundu)
2. [Türk Kültüründe Kut Anlayışı — Kur'an/Küre Ansiklopedisi](https://kureansiklopedi.com/tr/detay/turk-kulturunde-kut-anlayisi-05099): kut ve meşruiyet
3. [Saha şamanları üzerine makale — DergiPark](https://dergipark.org.tr/en/download/article-file/115463): üç kut
4. [Yakut shamanism — Wikipedia](https://en.wikipedia.org/wiki/Yakut_shamanism) ve [europeanproceedings makalesi](https://www.europeanproceedings.com/article/10.15405/epsbs.2020.10.05.500): kutların ölümden sonraki yolu
5. [ŞAMANİZM — TDV İslâm Ansiklopedisi](https://islamansiklopedisi.org.tr/samanizm): Erlik, körmös, kut, menerik (**okunamadı, arama özeti**); ayrıca [madde PDF'i](https://cdn2.islamansiklopedisi.org.tr/dosya/38/C38012547.pdf)
6. [Şamanizm nedir — NTV](https://www.ntv.com.tr/turkiye/samanizm-nedir-saman-kimlere-denir,b1mvxcZ3f0OlU1fZZoqMDA): "kam" sözcüğü (popüler kaynak)
7. [Orta Asya şamanlarına özgü tedavi — DergiPark](https://dergipark.org.tr/en/download/article-file/757427): kamın iyileştirme işlevi
8. [Radloff, Aus Sibirien (1893 tarama)](https://www.rcin.org.pl//Content/80639/PDF/WA51_102327_PTG604-r1893_Aus-Sibirien.pdf): Altay at kurbanı ve kayın tırmanışı (birincil kaynak, ilgili bölüm okunmadı)
9. [Ankara Üniversitesi açık ders — şamanizm](https://acikders.ankara.edu.tr/mod/resource/view.php?id=172987): seçilme, parçalanma ve yeniden doğma, davul resimleri
10. [Kastamonu Üniversitesi açık ders](https://acikders.kastamonu.edu.tr/mod/resource/view.php?id=563): seçilme ve erginlenme
11. [Altay ve Uygur renk simgeciliği — DergiPark](https://dergipark.org.tr/en/download/article-file/3174245): ak ve kara kam
12. [Erlik — Wikipedia](https://en.wikipedia.org/wiki/Erlik): Erlik, kara kam
13. [DAVUL — TDV İslâm Ansiklopedisi](https://islamansiklopedisi.org.tr/davul) ve [madde PDF'i](https://cdn2.islamansiklopedisi.org.tr/dosya/9/C09023801.pdf): davul kamın bineği (**arama özeti**; davul artık kullanılmıyor)
14. [Atilla Bağcı çevirisi — Bitig](https://bitig.ogu.edu.tr/Storage/bitig/Uploads/11.-ATILLA-BAGCI-CEVIRI-PRINT-1.pdf): davulun canlandırılması, dokunma yasağı, üç dünya (davul artık kullanılmıyor)
15. [MUSKA — TDV İslâm Ansiklopedisi](https://islamansiklopedisi.org.tr/muska): Arapça *nüsha*
16. [Töz ve ongon — DergiPark](https://dergipark.org.tr/en/download/article-file/929841): Türklerin töz sözcüğünü tercih etmesi
17. [Töz ve yadacılık — DergiPark (USAD)](https://dergipark.org.tr/en/pub/usad/issue/51837/674374): töz
18. [Totem — Merriam-Webster](https://www.merriam-webster.com/word-of-the-day/totem-2019-08-06) ve [Totem — Wikipedia](https://en.wikipedia.org/wiki/Totem): Ojibwe kökeni
19. [Türk ve Kore Kültürlerinde İye Kavramı — Hacettepe](https://openaccess.hacettepe.edu.tr/handle/11655/35199)
20. [İye kitabı değerlendirmesi — DergiPark](https://dergipark.org.tr/en/download/article-file/759163): iye türleri
21. [Od iyesi — Wikipedia](https://en.wikipedia.org/wiki/Od_iyesi) ve [Su iyesi — Wikipedia](https://en.wikipedia.org/wiki/Su_iyesi)
22. [İye — Mythlok](https://mythlok.com/beings/iye/): orman iyesine saygı (popüler kaynak)
23. [Altay Türklerinde avcı inançları (Potapov) — DergiPark](https://dergipark.org.tr/tr/download/article-file/155330): ruhun alınması ve kamlıkla geri istenmesi
24. [OCAK — TDV İslâm Ansiklopedisi](https://islamansiklopedisi.org.tr/ocak): soy, aile ocağı, atalar yadigârı (arama özeti)
25. [ocak — Vikisözlük](https://en.wiktionary.org/wiki/ocak) ve [Habertürk, TDK anlamları](https://www.haberturk.com/ne-demek/ocak-ne-anlama-gelir): "ev, aile, soy"
26. [Zemarchus — Wikipedia](https://en.wikipedia.org/wiki/Zemarchus): ateşle arındırma (Menandros'a dayanır)
27. [Yer-sub — Wikipedia](https://en.wikipedia.org/wiki/Yer-sub): *ıduk yer sub*
28. [Erkoç 2024 — DergiPark](https://dergipark.org.tr/tr/download/article-file/1531789): kutsal yer-su ruhları
29. [Ülgen — Wikipedia](https://en.wikipedia.org/wiki/Ulgen)
30. [Erlik Han — Küre Ansiklopedi](https://kureansiklopedi.com/tr/detay/erlik-han-6d525) ve [Fuzuli Bayat, Evrenin yaratılması](https://panel.kku.edu.tr/Content/felsefe/dersler/erkend/evrenin_yaratilmesi_Fuzili_Bayat_Otuken_Yay_01.pdf): Erlik anlatısının çeşitleri
31. [Tamag — Wikipedia](https://en.wikipedia.org/wiki/Tamag): sayfa okundu; kaynakları zayıf (bkz. §2)
32. [tamu — Vikisözlük (Proto-Türkçe)](https://en.wiktionary.org/wiki/Reconstruction:Proto-Turkic/tamu): Soğdca köken
33. [Teke Dergisi makalesi](https://tekedergisi.com/DergiPdfDetay.aspx?ID=517): tamu ve cehennem
34. [Kormos — Wikipedia](https://en.wikipedia.org/wiki/Kormos)
35. [Umay — Wikipedia](https://en.wikipedia.org/wiki/Umay)
36. [Umay üzerine makale — DergiPark](https://dergipark.org.tr/tr/download/article-file/700991)
37. [Demir Kazık ve Kutup Yıldızı — DergiPark](https://dergipark.org.tr/tr/download/article-file/1473101)
38. [Arıkan, Çukurova Üniversitesi Türkoloji](https://turkoloji.cu.edu.tr/HALKBILIM/arikan.pdf): gök çadırı ve kazık
39. [Eliade, "Smiths and Shamans" — Matheson Trust](https://www.themathesontrust.org/papers/art/Eliade-Smiths_Shamans.pdf)
40. [A blacksmith and a shaman — SCFH](https://scfh.ru/en/papers/a-blacksmith-and-a-shaman/)
41. [Kudaai — Wikipedia](https://en.wikipedia.org/wiki/Kudaai): K'daai Maqsin (doğrulaması zayıf)
42. [Ergenekon Destanı — Küre Ansiklopedi](https://kureansiklopedi.com/tr/detay/ergenekon-destani-9d71e)
43. [Ergenekon'un kökeni tartışması — DergiPark](https://dergipark.org.tr/tr/download/article-file/3616365)
44. [Balballar — Belleten](https://belleten.gov.tr/tam-metin/3391/tur) ve [Kurgan stelae — Wikipedia](https://www.wikipedia.org/wiki/Balbals)
45. [ALP — TDV İslâm Ansiklopedisi](https://islamansiklopedisi.org.tr/alp)
46. [Kayın ağacı ve Altay inançları — DergiPark](https://dergipark.org.tr/en/download/article-file/2340042) ve [Nerin Yayın, efsanevi hayat ağacı](https://turkoloji.cu.edu.tr/HALKBILIM/nerin_yayin_efsanevi_hayat_agaci.pdf)
47. [Uno Harva, Altay Panteonu (tarama)](https://archive.org/download/KokTengri/Uno%20Harva%20-%20Altay%20Panteonu.pdf): genel başvuru (okunmadı; ileride ayrıntı için)
48. [Boghach Khan — Wikipedia](https://en.wikipedia.org/wiki/Boghach_Khan_Son_of_Dirse_Khan): ad koyma motifi (doğrulanmadı)
49. [Kaya ve Bay, Altay kam kostümü (manyak) — Folklor/Edebiyat](https://folkloredebiyat.org/DergiPdfDetay.aspx?ID=3805) ve [Eski Türk kam kostümlerinde mistik imgeler — YÖK Açık Bilim](https://acikbilim.yok.gov.tr/handle/20.500.12812/31655): kam giysisi ve koruyucu simgeler (arama özeti)
50. [Alkış ve sözün gücü — DergiPark](https://dergipark.org.tr/tr/download/article-file/4014145) ve [Erdem dergisi, su kültü ve alkış-kargış](https://www.erdem.gov.tr/tam-metin-pdf/1126/tur): kamın alkışla iyelere seslenmesi, Altay avcılarının ateş yakıp alkış söylemesi (arama özeti)
51. [Anadolu halk hekimliğinde demir unsuru — TR Dizin](https://search.trdizin.gov.tr/yayin/detay/273910): demirin halk inancındaki yeri (okunmadı)
52. [Al karısı ve eski Türk inancı izleri — DergiPark](https://dergipark.org.tr/en/download/article-file/324076): demir-demirci kültü, ocak iyesi, ateş (arama özeti)
53. [Ahmetbeyoğlu ve Şen, eski Türk dini — DergiPark](https://dergipark.org.tr/tr/download/article-file/1511258): Tanrı, Yer-Su ve atalar kültü (arama özeti)
