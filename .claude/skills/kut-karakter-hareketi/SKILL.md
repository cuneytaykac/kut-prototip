---
name: kut-karakter-hareketi
description: "Kut'ta oyuncu ya da düşman için yeni hareket veya duruş üretirken, videodan kare çevirirken, katmanlara ayırırken, oyuna paketlerken ya da önizlerken kullan."
---

# Kut: karakter hareketi üretme

> Sanat yönü 2D pixel art; `kut-prototip` skill'indeki "3D modellerden üretilen pixel art" satırı geçersiz.

**Düşman hareketi yapıyorsan önce 8. bölümü oku:** orada bazı kurallar çıraktan farklı (kredisiz yol, baş değiştirme, tek parça kare).

Betik adları, komutlar, fiyat tablosu ve istem parçaları: [kaynaklar.md](kaynaklar.md). Güncel durum ve kusurlar: `art_src/character/anim/DEVIR.md`.
Sıra: eldekine bak → bedeli sor → üret → kareleri seç → çevir → önizle → katmanla → paketle → sına → göster.

## 1. Hangi araç ne zaman

**Önce eldekine bak.** Gereken kareler var olan videolarda olabilir. Bekleme–koşu geçişi ve 2. vuruşun düzeltmesi böyle, kredisiz çıktı. Körmös'ün boşta durması, darbesi ve ölümü de kredisiz yapıldı ve kabul edildi.

| İhtiyaç | Araç |
|---|---|
| Tek, durağan duruş | Seedream 5 Lite (`bytedance-seedream-5-lite`), 106 kredi |
| Akan ya da gergin hareket | Seedance 2.0 Mini (`bytedance-seedance-v2-mini`), 480p, sessiz, 4–5 sn, 1.629–2.036 kredi |

480p yeter: yüz ve giysi tuttu, bize 294 px boy gerekiyor. Bir videoya iki ya da üç hareket sığar (zıplama + düşme + iniş; darbe + ölüm); sayı arttıkça bozulma artar.

**Resmin tuttuğu yerler:** dash (tek duruş) ve asılı duruş (sonra videonun başlangıç karesi oldu).
**Resmin tutmadığı yerler (ders):**
- Zıplama: üç deneme ve 6 karelik sayfa. Kullanıcı: "resimlerle yapamıyoruz, mecbur videoya döneceğiz". Yalnız inişin çömelmesi tuttu.
- Havada ve aşağı vuruş: referanstaki koşu adımını kopyaladı, kılıç yanlış boyda çıktı. İkisi de reddedildi.
- Kombo başlangıcı: iki denemede de kılıç kısalmadı. Temizlenip videonun başlangıç karesi oldu, yani hareketi yine video verdi.

**Kredi kuralları**
- Önce `estimate_only` ile kesin bedel alınır. Tahmin de üretim aracını çağırır; işi veren "üretim aracı çağırma" dediyse önce sor.
- Onay sorusunda modelin ADI ve BEDELİ yazılır. Onaysız üretim yok; habersiz model değişikliği yok.
- Şef bir üst sınır verir. Tahmin sınırı aşarsa üretme, sor.
- `model_id` her çağrıda açıkça yazılır, adet 1. Çağrı ASLA yinelenmez: sonuç gelmediyse durumuna bakılır, yeniden çalıştırılmaz.
- Üretimden önce ve sonra hesap sayacı okunur. Harcama aynı gün `art_src/harcama.md`'ye, istem ve sonuç `art_src/character/concepts/prompts.md`'ye yazılır.
- Başkasına ait görsel ve kişisel bilgi dış servise yüklenmez.

## 2. Video istemi kalıbı

- **Başlangıç karesi** oyundaki görünüştür (referans düğümü `kaynaklar.md`'de). Eski duruş (`hedef_294`) referans olunca yüz ve renk tutmadı.
- **Hareket** saniye aralıklarıyla yazılır; her anahtar duruş ayrı ve açık: gövde, kollar, bacaklar, kılıcın yönü. "Siyah gölgeden okunur" istenir.
- **Kamera** tam yandan ve sabit: yakınlaşma, dönme, kayma, sarsıntı yok. Karakter yerinde hareket eder, boyu değişmez.
- **Kadraj payı:** figür ve kılıcın ucu hep içeride. Yerdeki vuruşta figür karenin yarısı boyunda; zıplamada dikey kare ve üstte boşluk.
- **Zemin** düz ve tek renk. Kılıç çekiliyse yeşil: gri zemin namluyla karışıyor. Yer çizgisi, gölge, toz, hız çizgisi, kıvılcım istenmez.
- **Giysi ve yüz** tek tek sayılır: "başlangıç karesindekiyle aynı".

| Bilinen kusur | Önlem |
|---|---|
| Alın bağından kurdele çıkar | "short closed headband without any ribbon, tail or loose end". Yalnız "without any loose ribbon" yetmedi |
| Belde ikinci kabza | Başlangıç karesinden temizle; "scabbard stays EMPTY, no second hilt, no grey metal at the waist" |
| Kılıç uzar | "keeps exactly the same length"; yine de oynar, her karede ölçüp raporla |
| Beyaz izli kareler, çift namlu | "no smear, no white arc, no second blade"; yine de çıkar, o kareler kullanılmaz |
| Bulanık yüz ya da el | Yanındaki temiz kareyi seç |
| Görünmeyen saldırganın kılıcı kadraja girer | O kareler kullanılmaz |

**Engelli hareket (asılma, tırmanma):** engel düz mavi blok (#285AE6), zemin yeşil; hem `start_frame` hem `end_frame` verilir. Asılma gibi anahtar duruşu model kendiliğinden yapmaz: istemde açık yazılır ya da başlangıç karesi olarak verilir. Seedream bloğu üç boyutlu ve canlı renkli çizer; palete oturtmak gerekir.

İstem bu kusurları azaltır, bitirmez. Üretimden sonra kareler tek tek gözle taranır.

## 3. Kare seçme ve çevirme

**Ölçüt:** oyundaki hâl, videonun piksele inmiş hâli gibi görünür. Kullanıcı üretim aracında gördüğünü oyunda aynen görmek istiyor.

**Yasak (çırakta):** eski duruştan parça yapıştırma, katman kaydırarak hareket uydurma, koyultma, doku ekleme, elle çizim, elle kol kurma. Kusur varsa düzeltme, raporla. Düşmandaki istisnalar 8. bölümde.

- Beyaz izli, çift namlulu, kadraj dışına taşan kare kullanılmaz. Hafif bulanık yumuşatma karesi ancak başka kare yoksa alınır ve raporda yazılır.
- Çizim 294 px, ekranda 147 px boy (1080p). Büyütme ve kamera yaklaştırma reddedildi.
- 13 katman, arkadan öne: uzak kol, kın, çizme, pantolon, baş, yüz, gömlek, önlük, kılıç (kabza), namlu, kuşak, kor, kol. Parça karede görünmüyorsa o katman boş kalır.
- Kılıç hep kendi katmanlarında, yere düşse bile. Namlu ayrı, çünkü ısı rengi yalnız ona uygulanır.
- Katmanlar üst üste gelince kareyle birebir aynı olmalı; betik denetler. Alttaki katmanın örtülü yeri kendi rengiyle dolar, tam giyimde görünmez.
- Etiketler renkli denetim resmine bakılarak doğrulanır; gözle bakmadan paketleme.

**Temizlik yalnız şunlar için serbest:** zemin artığı, korun zemine taşan halesi, tasarımda olmayan parça (kurdele, ikinci kabza), namluya bulaşan leke. Silinen yerin altına yeni çizgi uydurulmaz. Her temizlik raporda yazılır.
**Yerleştirme:** kare bütün hâlinde yerleştirilir; parçalar birbirine göre oynatılmaz. Yürüyüş gibi döngülerde bütün kareler AYNI kaydırmayla konur: kareleri tek tek ayağa hizalamak gövdenin iniş çıkışını kırar, hareket robotik görünür. Kareler eşit süreyle oynar, kare atlanmaz.

**Kare birleştirme:** farklı videoların ve bir resmin kareleri tek klipte birleşebilir. Koşulu: her kare bütün hâlinde köke oturur ve başın kareden kareye adımı ölçülür.
**Geçiş klibi:** ayak yerinde kalır, baş düzenli ilerler, klip her karede kesilebilir. Ayrı klip olur ki eski süreler bozulmasın.

**Bekleme sade olur:** tek nefes hareketi, ileri geri, uçlarda kısa duraklama (onaylanan 2,8 sn). Uzatmak için yeni hareket eklenmez, yavaşlatılır.

## 4. "Güzel his" denetim listesi

Kullanıcı onaylı. Her yeni hareketin raporunda her madde için **karşılıyor / kısmen / karşılamıyor** ve nedeni yazılır.

| Madde | Ölçüt |
|---|---|
| a. Siluet | 147 px'te düz siyah gölgeden okunur; kılıç gövdenin dışına taşar; başka hareketle karışmaz |
| b. Üç aşama | Gerilme: ters yöne açılma. Vuruş: isabet karesinde kol ve kılıç tam uzanmış. Kalış: isabetten sonra duruş bir an tutulur |
| c. Ağırlık | Güçlü vuruşta gövde de hareket eder; darbede baş ve gövde geriye gider, ayak yerden kesilir; inişte dizler kırılır |
| d. Zamanlama | Tuştan isabete en çok ~100 ms (ağır vuruş hariç); toparlanma hareket, dash ve zıplamayla kesilir; hiçbir hareket oyuncuyu yerinde kilitlemez |
| e. Oyunun desteği | İsabette kısa duraklama ve sarsıntı; kılıç izi; yere değen harekette toz; kılıç vuruş alanının içinden geçer (örtüşme yüzdesi ölçülür) |
| f. Tutarlılık | Baş boyu ve kılıç boyu öteki kliplerle aynı, fark sayıyla raporlanır; tasarımda olmayan şey temizlenir |

Harekete uymayan madde "uygulanmaz" diye yazılır. Oyunda bakılmadan bilinemeyen (d, e) "oyunda bakılmadı" diye yazılır, karşılıyor sayılmaz.

## 5. Çıktılar ve adlar

Hepsi `art_src/character/anim/` içinde:
- **Önizleme** `demirci_<iş>_onizleme.png`: seçilen kareler, 147 px hâlleri, siluet satırı, en altta kullanılamaz kareler.
- **Aday GIF** `demirci_<iş>_aday.gif` (oyun hızı) ve `_aday_yavas.gif` (4 kat yavaş).
- **Kanıt:** solda video, sağda oyun; düzeltmede solda eski, sağda yeni.
- **Katmanlar** `demirci_<klip>_katman/<katman>/NN.png` ve `klip.json` (kareler, süreler, isabet karesi, ayak kökü).
- **Paket** `assets/character/player_demirci/`. Tekrar paketlemede eski klipler değişmemeli: öncesinde ve sonrasında sağlama toplamı al. Paketten geri birleştirilen kare kaynakla aynı olmalı.
- **Eski hâller silinmez:** değişen `_vN`, reddedilen `_red` ekiyle saklanır.
- **Kod notu:** süreler, isabet karesi, kılıç ucu ve siperin köke göre yeri, namlu kutusu, dönüş karesi olup olmadığı.

Efektler (iz, toz, parıltı, kül) karelere gömülmez; oyunda ayrı çizilir.
**Efektin inceliği:** oyunun üslubu yüksek ayrıntılı piksel sanatı. Tanecik karakterin ayrıntısı kadar ince (0,25 birim = 1080p'de 1 piksel) ve karakterin kendi renginde olur. İri kareli ölüm külü "bizimki tam pixel art değil" diye geri döndü. Göstermeden önce dokuya yakından bak. Vuruş külü ve kıvılcımlar kullanıcı kararıyla iri kalır.

## 6. Onay sırası

1. Oturum üretir, önizlemeyi ve raporu Şef'e yollar.
2. Şef kendi gözüyle bakar. Kötüyse oyuna girmez ve açıkça söylenir.
3. Oyuna alınır, test odasında gösterilir. Oyundan çekim, önizleme sayfasının başına tarihle eklenir (`design/ui/preview/index.html`).
4. Kullanıcı onaylar.
5. Commit'i depo oturumu atar.

Görünüş ve davranış kararı kullanıcının, teknik karar Şef'in. Kullanıcı beğenmezse önce kaynakla oyundaki hâli yan yana koy; yeni üretim önerme.

## 7. Oyuna bağlama

- Oyuna bağlamayı Kodlama sohbeti yapar; UI/UX kareleri, ölçüleri ve kod notunu verir. Şef ikisini de yapmaz.
- Klip adlarını Şef baştan sabitler; kod oturumu aynı anda o adlarla çalışır. Adı sonradan değiştirme.
- `player_animator.gd` ve `player_visual.gd`'ye kimin dokunacağını Şef söyler; aynı anda tek oturum. Söylenmediyse dokunma.
- Oynanış sayılarını (hız, vuruş süresi, hasar) hareket oturumu değiştirmez; öneriyi kod notuna yazar.
- Yeni resimler önce `--import` ister, yoksa yüklenmez.
- Yalnız başsız (`--headless`) sınama, sırası Şef'ten alınarak. Kullanıcının açık Godot'u kapatılmaz.
- Gerçek kayda yazılmaz: sınama ayrı `APPDATA` klasörüyle koşar. Projeyi kopyalamak yetmez, kopya da aynı kayda yazar. Komut: `design/kod/DEVIR.md`, 3. bölüm.

## 8. Düşman hareketi (Körmös'ten dersler)

Sıra: yerel taslak (kredisiz) → kullanıcı onayı → temiz gövde → yürüyüş → saldırı → boşta ve darbe → ölüm. Yürüyüş önce gelir; duruş ve vuruş ona bağlanır. Şablon: `art_src/enemies/SABLON_dusman_tasarim.md`.

**Kredi yalnız yürüyüş ve saldırıya gider (birer video).** Kalanı yerelde:

| Hareket | Nasıl |
|---|---|
| Boşta durma | Onaylı duruş tek parça hâlinde yumuşak eğilir (8 kare, 1,8 sn). Omuz 4, baş 2 kaynak pikseli iner; ayak sabit |
| Darbe | Vuruş videosunun karesi ve onaylı duruş, geriye eğilmiş (4 kare, 300 ms). "Geriye itilme" okunur, "savrulma" okunmaz; kabul edildi |
| Ölüm | Darbenin en açık karesi + kodla küle dönüş (`AshDissolve`), çizim yok |

- **Palet:** indirme zayıf renkleri yutar (kuşak griye döndü). Toprağa giren silahın ağzı bozuk çıkar; aynı videonun temiz karesinden tamamlanır.
- Eğme tek parça yapılır; parçaları ayrı kaydırmak altta boşluk açar.
- **Baş:** video yüzü bozar (Körmös'te kurukafaya döndü). Onaylı baş her karede aynı resim olarak oturtulur ve düzgün bir yol izler. Hafif gövde titremesi iyi, baş titremesi istenmez.
- **Göz ışığı** ayrı katmandır; yalnız saldırı hazırlığında yanar.
- Videodan gelen kareler onaylı görünüşle yan yana konup düzeltilir: renk, zincir, kuşak ve balta ağzı videoda kayar.
- **Hamle sayısı:** sıradan düşmana tek hamle. Yeni hamle önerme; çeşitlilik başka düşmanlardan gelir.
- **Görünüş:** düşman heybetli savaşçıdır, acınası değil. Soğuk renk; sıcak renk yalnız çırağın ve Töz'ün. Referans resimde istenmeyen parça varsa model onu kopyalar: önce yerelde sil.
- Zorluk sayıları (hız, bekleme, aralık) kod oturumunun; kullanıcı oynayarak karar verir.
