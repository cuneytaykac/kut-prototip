# Oynanış araştırması: savaşta eksik olanlar ve kalkanla savunma

17 Aralık 2026 · Yalnız araştırma; kod, sahne ve Notion değişmedi. Kod satırları `kut` dalındaki son commit'e göre (`8f02340`). Önceki eksik listesindeki maddeler numarayla anılıyor ([oyun-eksikleri.md](oyun-eksikleri.md)).

Kullanıcı kararı (Şef üzerinden): "davul yerine bu savaş oyunu ya, ona yönelik şeyler olmalı, davul yerine kalkan olabilir. Türk mitolojisine uygun." Bu sürüm buna göre yazıldı: savunma kalkanla, öneriler savaş ağırlıklı.

## Özet

1. Benzer 10 oyunun eleştirilerinde en çok övülenler vuruşun hissi, ikinci bir saldırı türü ve her koşuda farklı yapı kurmak. Tek silahla tekrara düşen savaş en sık şikâyet.
2. Kut'ta hareket sağlam ama savaşta tek fiil var: 3 vuruşluk kombo. Savunma yalnız atılma ve zıplama.
3. **Savunma önerisi: basılı tutunca blok, ilk anda basınca karşılama** (Dead Cells'teki kalkan modeli). Kalkanı kaldırmak basılı bloğu doğal kılıyor; tam anında karşılama ustalığı ödüllendiriyor.
4. Bloğun sınırı: art arda vuruş alan kalkan sarsılır, mor uyarılı Kara Sis saldırıları kalkanı geçer. Yoksa oyuncu kalkanın arkasına saklanır.
5. Tarihsel kalkan: bozkırda küçük, yuvarlak, hafif kalkanlar; söğüt ya da kamış örgü, deri kaplama, ortada demir göbek. Osmanlı örnekleri müzelerde belgeli; Göktürk kalkanı için yalnız ikincil kaynak buldum.
6. Önerdiğim kalkan: deri kaplı söğüt örgü, yaklaşık 45-50 cm, demir göbekli, üstünde bir damga. Genç ve hafif giyimli bir çırağa uyuyor.
7. **Önce bu üçü:** (1) kalkanla savunma, (2) vuruş hissi ve düşmanın vurulma tepkisi, (3) Kut Hamlesi (vurdukça dolan güçlü bir özel saldırı).
8. Silahlardan genç çırağa en yakışanlar: elindeki eğri bıçak ve ikincil olarak kısa yay. Topuz ve mızrak sonraya, balta dışarıda (reddedilen karakter yönünü çağrıştırıyor).
9. **Acil animasyon kararı:** kalkan yalnız yeni kliplere değil, var olan 12 klibin hepsine giriyor (koşu, zıplama, vuruş). Karakter çizimi sürdüğü için kalkanın nerede taşınacağı ve davulun karakterde kalıp kalmayacağı şimdi kararlaştırılmalı.
10. Dövüşe hizmet etmeyen öneriler (Kara İz'in cazibesi, çift zıplama, duvar) geri plana alındı.

## 1. Benzer oyunlar ne yapıyor

İncelenen oyunlar: Dead Cells, Hollow Knight (ve Silksong), Blasphemous, Prince of Persia: The Lost Crown, Nine Sols, Katana ZERO, Skul: The Hero Slayer, Salt and Sanctuary, Rogue Legacy 2. Bilgiler wiki, rehber ve eleştiri yazılarından; oyunlar oynanarak denenmedi.

| Alan | Dead Cells | Hollow Knight | Blasphemous | Prince of Persia: TLC | Skul | Rogue Legacy 2 | Diğerleri |
|---|---|---|---|---|---|---|---|
| Savunma | Kalkan eşyasıyla blok ve karşılama, yuvarlanma | Kılıçla karşılama, atılma | Karşılama, kayma | Karşılama (sarı/kırmızı kuralı), kayma | Atılma | Şövalye sınıfında blok | Nine Sols: karşılama merkezde; Salt: blok + dayanıklılık |
| Silahlar | ~50 silah, 2 ana + 2 yetenek yuvası | Tek kılıç, güçlendirilir | Tek kılıç | Tek takım, muskalarla değişir | Kafatasına göre değişir | Sınıfa göre değişir | Katana ZERO: tek kılıç |
| Vuruş çeşitleri | Silaha göre; yere çakılma | Yukarı, yan, aşağı (sekme); şarjlı Kılıç Sanatları | Şarjlı vuruş, aşağı vuruş, havada vuruş | Hava kombosu, aşağı vuruş, yay ve çakram | Kafatasına göre | Sınıf silahı + aşağı vuruş | — |
| İkinci saldırı | Yetenekler (bomba, tuzak, taret) | Ruh harcayan büyüler | Dualar | Athra Hamleleri (vurdukça dolar) | Kafatası yetenekleri | Sınıf yeteneği + büyü | Katana ZERO: zaman yavaşlatma |
| Dövüşte iyileşme | Sınırlı şişe | Vurarak dolan ruhla | Safra şişeleri | İksirler | Eşyalardan | Odalardan | — |
| Yapı kurma | Mutasyonlar, 3 renk | Tılsımlar ve yuva bütçesi | Tespih taneleri | Muskalar | Eşya yazıtları | Mirasçılar, kalıntılar | — |

### Oyuncuların sevdikleri (kaynaklı)

- **Vuruş hissi:** Dead Cells tasarımcısı vuruş geri bildiriminin dövüş oyunlarından geldiğini söylüyor; parçacık, vuruş donması ve yavaşlatma kullanıyorlar ([PC Gamer](https://pcgamer.com/dead-cells-combat-evolved-from-tower-defense-games-and-team-fortress-2)). PC Gamer incelemesi 90 verip savaşı "excellent" buluyor ([PC Gamer inceleme](https://pcgamer.com/dead-cells-review)). Sarsıntı ve geri tepme "Juice it or lose it" konuşmasının listesinde ([Vikipedi: Game feel](https://www.wikipedia.org/wiki/Game_feel)).
- **Silah çeşitliliği:** Dead Cells'te her silahın bir öncekinden belirgin biçimde farklı hissettirmesi hedeflenmiş ([Game Developer](https://www.gamedeveloper.com/design/designing-each-of-the-50-weapons-in-i-dead-cells-i-to-feel-distinctive)). İncelemeler çeşitliliği övüyor ([Impulse Gamer](https://impulsegamer.com/dead-cells-review)).
- **Tek silahın bedeli:** Blasphemous eleştirilerinde en sık şikâyet, alternatif saldırı olmadığı için savaşın tekrara düşmesi ([Gamereactor](https://msn.gamereactor.eu/blasphemous-review/), [TechRaptor](https://techraptor.net/gaming/reviews/blasphemous-review)). Bitirici (infaz) animasyonları ise "hiç eskimiyor" diye övülüyor ([Kotaku, Blasphemous 2](https://kotaku.com/blasphemous-2-review-metroidvania-soulslike-platformer-1850767035)).
- **Özel hamle:** Prince of Persia'daki Athra Hamleleri karşılaşmanın dengesini bir anda değiştiren saldırılar olarak öne çıkıyor ([Game Informer](https://gameinformer.com/review/prince-of-persia-the-lost-crown/a-royal-resurgence), [Empire](https://empireonline.com/gaming/reviews/prince-of-persia-the-lost-crown)). Savaş en güçlü yanı sayılıyor ([Shacknews](https://shacknews.com/article/138257/prince-of-persia-the-lost-crown-review-score)).
- **İyileşmenin savaşa bağlanması:** Hollow Knight'ta iyileşme kaynağı vurarak doluyor, iyileşirken oyuncu savunmasız kalıyor; saldırgan oyun ödüllendiriliyor ([çözümleme](https://saschb2b.github.io/game-mechanics/games/hollow-knight/soul-and-focus), [Hollow Knight wiki](https://hollowknight.fandom.com/wiki/Soul)).
- **Yapı kurmak:** Hollow Knight tılsımları yuva bütçesiyle sınırlı; kullanıcı incelemeleri oyun tarzına göre uyarlamayı övüyor ([GameSpot kullanıcı incelemesi](https://www.gamespot.com/hollow-knight/user-reviews/2200-12769072/)). Skul'da eşya yazıtları birleşince ek güç veriyor ([Twinfinite](https://twinfinite.net/guides/skul-hero-slayer-tips-tricks-beginners/4/)).
- **Karşılama ve boss'lar:** Nine Sols'un karşılama savaşı ve boss'ları en güçlü yanı sayılıyor; zorluk sıçramaları ve vuruş kutuları eleştiriliyor ([PC Gamer](https://www.pcgamer.com/games/adventure/nine-sols-review), [GamesRadar](https://gamesradar.com/games/action/nine-sols-review)).
- **Hızlı yeniden deneme:** Katana ZERO'nun tek vuruşta ölüp hemen dönme döngüsü övülüyor ([GameSpot](https://www.gamespot.com/reviews/katana-zero-review-slow-motion-for-me/1900-6417126/)).

Bunlar eleştirmen ve tek tük oyuncu görüşleri. Steam incelemelerinin toplu çözümlemesini yapmadım.

## 2. Kut'ta savaşın durumu

| Alan | Durum | Kanıt | Önceki listede |
|---|---|---|---|
| Blok / karşılama | Hiç düşünülmemiş | Kodda yok; Notion savunmayı "kaçınma" diye tanımlıyor (Stil, Motor ve MVP) | — |
| Atılma | Var | `scripts/player/player_dash.gd:11-15`, `player.gd:178-179` | — |
| Silah | Tek eğri bıçak, tek kombo | `data/player_combo.tres` | B8 |
| Aşağı vuruş | Yok | Yön tuşu yalnız sağ/sol bakışı seçiyor (`player.gd:126-128`) | B8 |
| Havada vuruş | Yarım | Yerdeki kombo havada da çalışıyor, ayrı hamle yok (`player.gd:139-147`) | B8 |
| Ağır vuruş | Yarım | 3. vuruş bitirici (`data/player_combo.tres:40`); şarjlı vuruş yok | B8 |
| Uzak saldırı / özel hamle | Tasarımda yarım | Notion'da "Kut hamlesi" yalnız boss arındırma anı (Mekanikler ve Totemler); kodda E + 3 kıvılcım etkileşimi | B8 |
| Bitirici | Yalnız boss | Boss arındırma var; sıradan düşmanda yok | — |
| Vuruş hissi | Var, yarım | Donma, sarsıntı, geri tepme (`player_fx.gd:10-12, 33-35`, `data/player_combo.tres:15,27,39`); parçacık ve hasar sayısı yok | B6 |
| Dövüşte iyileşme | Yok | Yalnız Ocak'ta dinlenme (`player.gd:272-279`) ve Küçük İye (`lesser_spirit.gd:50-54`) | C2 |
| Yapı kurma | Var, dar | 6 Totem, 3 rezonans; Totemler sayı değiştiriyor (`totem_catalog.tres:28-68`) | B9 |
| Düşman ve boss çeşitliliği | Dar | 2 düşman + 1 boss (`data/enemies/`, `data/bosses/`); seçkin düşman yok; boss'un 2 saldırısı var | B1, B7, D1 |

## 3. Kalkan: Türk kültüründe yeri

Kaynaklı bilgi ile benim önerimi ayırdım. Türkçe akademik kaynakların çoğunu (TDV İslâm Ansiklopedisi, DergiPark makaleleri) doğrudan açamadım; o bilgiler arama özetlerinden, öyle işaretli.

### Kaynaklı bilgi

| Konu | Bilgi | Kaynak ve güven |
|---|---|---|
| Sözcük | *Kalkan* Ana Türkçede yeniden kurulmuş bir sözcük; Eski Uygurcada *qalqan* biçimi var. Kökeni tartışmalı: bir görüşe göre Moğolcadan alıntı, Clauson'a göre tersi, bir görüşe göre "kalk-" kökünden | [Wiktionary](https://www.wiktionary.com/wiki/Reconstruction:Proto-Turkic/kalkan) (ikincil). Orhun yazıtlarında geçtiğini doğrulayamadım |
| Göktürk dönemi | Savunma silahları kalkan, tolga (miğfer) ve zırh. Kalkanda tunç ağırlıklı; demir, ahşap ve deri yardımcı. Ortası konik göbekli, kenarları dışa açılan biçim. Ahşap kalıntı ulaşmamış; dış yüzün deriyle kaplandığı ileri sürülmüş | DergiPark makaleleri ([1](https://dergipark.org.tr/en/download/article-file/29057), [2](https://dergipark.org.tr/tr/download/article-file/810705)). Yalnız arama özeti; PDF metni okunamadı, iddianın hangi makaleden geldiği kesin değil |
| Deri kalkan | Deri kalkanlar yuvarlak ya da elips; ortada sivri uç, arkada tutma çubuğu. Sepet örgü üstüne deri geçirilen türler de var | [TDV İslâm Ansiklopedisi: Kalkan](https://islamansiklopedisi.org.tr/kalkan). Arama özeti; sayfa erişime kapalıydı (403) |
| Bozkır kalkanı | Moğol atlılarının kalkanı küçük, yuvarlak; ahşap, söğüt ya da örgü. Bir Kazak uzmana göre göçebe kalkanları hafif, 60-70 cm, darbeyi karşılamaktan çok saptırmak için | [warhistory.org](https://warhistory.org/article/mongol-weapons?amp=1), [Astana Times](https://astanatimes.com/?p=107783). Arama özeti; ikisi de Türk değil, komşu bozkır kültürü |
| Altay'da en eski örnek | Pazırık kurganlarından deri levhaya geçirilmiş çubuklarla yapılmış bir kalkan | [Book and Sword](https://www.bookandsword.com/2015/09/26/the-pazyryk-shield/). Türk öncesi (İskit/Saka) dönem |
| Osmanlı *kalkan*ı | Kamış örgü, renkli ipekle sarılı, kubbe biçimli, ortada süslü demir göbek, 17. yüzyıl. Kılıç ve oku saptırabildiği yazılı | [Royal Armouries](https://royalarmouries.org/objects-and-stories/up-close-online-exhibition/shield-kalkan) (okundu). Benzerleri: [Worcester](https://worcester.emuseum.com/objects/47985/kalkan-shield), [Sotheby's](https://sothebys.com/en/auctions/ecatalogue/2012/an-eye-for-opulence-art-of-the-ottoman-empire/lot.119.html) (hafif süvari kalkanı türü; arama özeti), [Met: göbek](https://www.metmuseum.org/art/collection/search/27336) (sayfa açılamadı) |
| Damga | Damga (tamga), Avrasya göçebelerinin soyut mührü; Göktürk ve Eski Kırgız mezar taşlarında görülür. Sonradan geometrik süslemeye dönüşmüş | [Wikipedia: Tamga](https://en.wikipedia.com/wiki/Tamga), [DergiPark](https://dergipark.org.tr/en/download/article-file/810719) (arama özeti). Kalkan üstünde damga kullanıldığına dair kaynak bulamadım |
| Destanlarda | Destanlarda en sık geçen "yedi silah": ok, yay, kılıç, kalkan, mızrak, gürz, balta. Destan silahları çoğu kez olağanüstü süslerle anlatılır | [DergiPark](https://dergipark.org.tr/en/download/article-file/1640678) (arama özeti). Dede Korkut ya da Manas'ta belirli bir kalkan anlatısı bulamadım |
| Kam geleneği | Kam giysisindeki figürlerin koruyucu anlam taşıdığına inanılır; giysi ve davuldaki metal parçalar yoğun sembol taşır. Tuva'da ayna, kamın koruyucu ruhu sayılır | [Ankara Üniv. ders notu](https://acikders.ankara.edu.tr/mod/resource/view.php?id=172987), [DergiPark](https://dergipark.org.tr/en/download/article-file/388917), [Rus Etnografya Müzesi](https://catalog.ethnomuseum.ru/entity/OBJECT/217822) (arama özetleri). Kamın kalkan taşıdığına dair kaynak bulamadım |

**Bulamadıklarım:** kalkanın sırtta taşındığına dair kaynak; Göktürk kalkanının boyu; kalkan üstünde damga ya da güneş/ay motifi; destanlarda adı geçen belirli bir kalkan; kam geleneğinde kalkan.

### Genç çırağa 3 kalkan önerisi (benim önerim, tarihsel kayıt değil)

| | 1. Söğüt örgü kalkan (önerim) | 2. Göbekli deri kalkan | 3. Kam kalkanı |
|---|---|---|---|
| Biçim | Küçük, hafif kubbeli, yuvarlak; yaklaşık 45-50 cm (147 px'lik karakterde 90-100 px) | Yuvarlak, ortası konik göbekli, kenarı hafif dışa açık; 50-55 cm | Yuvarlak, düz; davul çerçevesi gibi ince ahşap çember |
| Malzeme | Söğüt dalı örgü, üstü ham deri; kenarı renkli iple sarılı; ortada küçük demir göbek | Ahşap gövde, deri kaplama, demir göbek | Çembere gerili deri, kenarında küçük demir pullar ve çıngıraklar |
| Motif | Göbeğin çevresinde tek bir damga; deriye yakılarak işlenmiş | Göbekten yayılan çizgiler, kenarda geometrik süs | Deri üstünde gök, yer ve yeraltının basit çizimleri |
| Dayanak | Bozkırın hafif örgü kalkanı + Osmanlı kamış kalkanı + deri kaplama | Göktürk dönemine atfedilen konik göbekli biçim | Kam giysisi ve davulundaki koruyucu semboller. Tarihsel bir kalkan değil, tasarım yorumu |
| Çırağa uyumu | En iyi: hafif, köylü elinden çıkmış gibi; sıcak renkli iple Ocak'a bağlanır | İyi ama daha "asker" görünür | Temaya en yakın ama davul ile karışabilir; kullanıcı davulu savunmadan çıkardı |
| Çizim zorluğu | Orta (örgü dokusu küçük boyda nokta deseni olur) | Kolay | Orta |

**Tavsiyem 1. söğüt örgü kalkan.** Kalkanın gerisi sıcak kahve, göbeği soğuk demir olursa, karşılama anındaki parlama göbekte toplanabilir. Bu da "sıcak = karşıla" renk diline bağlanır.

## 4. Savunma: kalkanla

### Bugün Kut'ta

Kodda ve Notion'da blok ya da karşılama yok. Savunma: atılmada 0,16 sn dokunulmazlık (`player_dash.gd:11-15`), hasar sonrası 0,8 sn (`player.gd:14`), vuruşu yalnız toparlanmada kesmek (`player.gd:105-110`), zıplama (`player_movement.gd:14`; kök 14 px, `boss_stats.gd:23`). Düşmanlar oyuncuya her karede hasar gönderiyor (`enemy.gd:42-47`, `forest_spirit.gd:218-222`); oyuncu bunu `player.gd:184-186` satırlarında alıyor. Kalkan buraya eklenir.

Kut'ta her vuruş 1 hasar. "Hasarı %50 azaltan" bir blok bu yüzden çalışmaz: blok ya hasarı tamamen keser ya da hiç kesmez. Bloğun bedeli başka yoldan gelmeli (geri itilme, sarsılma, Kara İz'i geçirme).

### Saldırıların uyarı süreleri

| Saldırı | Uyarı | Kalkanla | Kanıt |
|---|---|---|---|
| Sis Kurdu ısırığı | 0,45 sn (siner, morarır) | Bloklanır ve karşılanır | `mist_wolf.gd:9-14`, `:91-97` |
| Gölge dokunuşu | yok, sürekli | Kara İz kalkanı geçer | `corruption_shade.gd:35` |
| Kara İz birikintisi | 0,6 + 0,35 sn | Alan saldırısı; kalkan işe yaramaz | `corruption_shade.gd:11`, `corruption_pool.gd:6-9` |
| Kök Süpürme | 0,7 sn | Bloklanır; karşılamak zor (varış anı uzaklığa göre değişir) | `boss_stats.gd:20-26`, `forest_spirit.gd:86-96` |
| Yere Vuruş ve şok dalgaları | 0,9 sn | Mor saldırı: kalkanı geçer, atlanmalı | `boss_stats.gd:29-35`, `shock_wave.gd:33-46` |
| Boss gövde teması | yok | Bloklanmaz | `forest_spirit.gd:214-215` |

Süreler yetiyor; okunurluk eksik (B7).

### Diğer oyunlarda kalkan ve karşılama

| Oyun | Ne var | Kime açık | Başarınca | Kaynak |
|---|---|---|---|---|
| Dead Cells | Kalkan basılı tutulunca blok; kaldırmanın ilk anı karşılama. Pencerede saldırı gelmezse kısa süre yeniden kaldırılamaz | Kalkan taşıyana | Blok önden gelen hasarı çoğu kalkanda %75 azaltır; karşılama hasarı keser, kritik hasar verir; bazı kalkanlar sersemletir ya da mermiyi geri yollar | [Shields](https://deadcells.gamepedia.com/Shields), [Cudgel](https://deadcells.wiki.gg/wiki/Cudgel) (arama özeti; sayfalar açılamadı) |
| Salt and Sanctuary | Basılı blok ve karşılama | Kalkanla daha iyi | Blok dayanıklılık harcar, biterse oyuncu sendeler; karşılama penceresi kalkana göre 0,2-0,3 sn | [Fextralife: Shields](https://saltandsanctuary.wiki.fextralife.com/Shields) (arama özeti) |
| Rogue Legacy 2 | Şövalye'de kalkan bloğu; tam anında olanı daha güçlü | Yalnız bir sınıf | %50 azaltma, mermi yok eder; bekleme süresi | [Prima Games](https://primagames.com/gaming/rogue-legacy-2-knight-class-guide) |
| Hollow Knight | Düz vuruşla karşılama | Herkese | Tam hasar ve 0,25 sn dokunulmazlık | [Fextralife](https://hollowknight.wiki.fextralife.com/Combat) |
| Prince of Persia: TLC | Karşılama; sarı karşılanır, kırmızıdan kaçılır | Herkese | Ağır karşılık vuruşu; mermi geri döner | [Ubisoft](https://www.ubisoft.com/en-us/game/prince-of-persia/the-lost-crown/news-updates/6cuK4uHyLd5H4mhMl5yKnE/the-first-hours) |
| Nine Sols | Karşılama merkezde | Herkese | Tılsım enerjisi; kaçınma enerji vermez | [Switchblade Gaming](https://www.switchbladegaming.com/action-rpg/vs-sekiro-2/) |
| Blasphemous | Karşılama | Doğrulanamadı | Güçlü karşılık vuruşu | [Fextralife](https://blasphemous.wiki.fextralife.com/Combat) |

Desen: basılı blok yalnız kalkan taşınan oyunlarda var (Dead Cells, Salt and Sanctuary, Rogue Legacy 2). Bu üçünde de blok ile karşılama aynı tuşta birleşiyor. Kalkanı olmayan oyunlarda yalnız karşılama var.

### Seçenekler

| | A. Yalnız tam anında karşılama | B. Basılı blok + ilk anda karşılama (öneri) | C. Yalnız basılı blok |
|---|---|---|---|
| Nasıl | Tuşa basınca kalkan kısa süre kalkar; ~0,15 sn pencerede gelen vuruş geri çevrilir | Basılı tutunca kalkan kalkık kalır, önden gelen vuruşu keser. Kaldırmanın ilk ~0,15 sn'si karşılamadır | Basılı tutunca önden gelen vuruş kesilir |
| His | Hızlı, ustalık ister; yeni başlayana sert | Yeni başlayan bloklayarak hayatta kalır, usta karşılamayla ödül alır | Güvenli, ağır; tempo düşer |
| Blok bedeli | — | Oyuncu geri itilir, kalkan kalkıkken saldıramaz ve yavaş yürür. 2 sn içinde 3 vuruş bloklarsa kalkan düşer: 0,8 sn savunmasız (dayanıklılık çubuğu yerine; gösterge gerekmez, kalkanın sarsılması görünür) | B'deki gibi; ayrıca dayanıklılık ya da Kut bedeli gerekebilir |
| Karşılama ödülü | Hasar yok, düşman sendeler, karşılık penceresi | Aynı + 1 Kut Kıvılcımı. Boşa basılırsa Dead Cells gibi kısa süre kalkan yeniden kalkmaz | — |
| Kalkanı geçen | Mor uyarılı Kara Sis saldırıları, alan saldırıları, uyarısız temas | Aynı | Aynı |
| Animasyon (oyuncu) | Kalkan kaldırma (3), karşılama parlaması (efekt) | Kalkan kaldırma (2-3), kalkan duruşu (1-2, döngü), kalkanla yürüme (4), blokta vurulma (2), kalkan düşmesi (3-4), karşılama (3) | Duruş, yürüme, blokta vurulma, kalkan düşmesi |
| Animasyon (düşman) | Kurtta sendeleme, kökün geri çekilmesi | Aynı | Gerekmez |
| Değişecek yer | `player.gd` + yeni kalkan bileşeni, `hit_data.gd`'ye "kalkanı geçer mi", `enemy.gd`, `mist_wolf.gd`, `forest_spirit.gd`, `shock_wave.gd`, `corruption_shade.gd`; yeni tuş | Aynı + blok durumu ve sarsılma sayacı | Aynı + bedel ve gösterge (`hud.gd`) |
| İş | Orta | Orta (A'dan biraz büyük) | Orta |
| Risk | Yeni oyuncu için zor; kalkan taşıyıp hep kaldırmamak garip görünür | Kalkanın arkasına saklanma; sarsılma sayısı ve itilme oynanarak ayarlanmalı | En yüksek: tempo düşer; Notion'daki zıplama ve kaçma tasarımı anlamsızlaşır |

**Önerim: B.** Kalkan taşıyan oyunların üçü de bu modeli kullanıyor. Yeni oyuncuya güvenli bir yol, ustaya ödül veriyor. Kut'un tamsayı hasarına "kalkan düşmesi" kuralı, dayanıklılık çubuğundan daha basit oturuyor.

**Sıcak/mor kuralı kalıyor:** sıcak uyarılı beden saldırıları bloklanır ve karşılanır; mor uyarılı Kara Sis saldırıları kalkanı geçer, onlardan atılmayla ya da zıplayarak kaçılır. Böylece Notion'daki boss tasarımı (kökten sıyrıl, dalgaların üstünden zıpla) geçerli kalıyor.

**Şartlar:** Önce uyarılar okunur olmalı (B7). Sonra yalnız Sis Kurdu'yla, kutu görsellerle denenmeli. Ekran ölçeği işiyle (A6) aynı anda yürümemeli. Yeni tuş A3 ve A5'e dokunuyor.

## 5. Temaya uyan silahlar

| Silah | Kaynaklı bilgi | Genç çırağa uyumu | Oyunda nasıl |
|---|---|---|---|
| Eğri bıçak / eğri kılıç | Göktürk silahları arasında eğri kılıç, kama, bıçak sayılıyor; eğri kılıç meçten yaygın ([DergiPark, Çerezci](https://dergipark.org.tr/tr/download/article-file/810705), arama özeti; [Wikipedia: Turko-Mongol sabre](https://wikipedia.com/wiki/Turko-Mongol_sabre)) | Tam uyumlu; zaten elinde | Ana silah, kalkanla birlikte |
| Yay ve ok | Bozkır atlı okçusunun temel silahı bileşik yay; Hun tipi yay İskit tipinin yerini almış ([Rumschlag, Silk Road](https://edspace.american.edu/silkroadjournal/v16_2018_rumschlag/), [Wikipedia: Turkish archery](https://en.wikipedia.com/wiki/Turkish_bow)) | İyi: kısa, hafif av yayı bir çırağa yakışır | İkincil, uzak saldırı (madde 5) |
| Topuz / gürz | Göktürk yakın mesafe vurucu silahları arasında; ağır topuz kaldırmak yiğitlik göstergesi; hafif ve kısa saplısına topuz denir. Bir türünün başı yırtıcı kuşa benzediği için "bozdoğan" ([TDV: Gürz](https://islamansiklopedisi.org.tr/gurz), arama özeti) | Orta: ağır gürz uymaz; hafif topuz ya da bozdoğan uyabilir | Sonra: yavaş, Kara İz katmanını hızlı kıran ikinci silah |
| Mızrak / kargı | Göktürk yakın mesafe delici silahı; boyuna göre kargı ya da harbe ([TDV: Mızrak](https://islamansiklopedisi.org.tr/mizrak), arama özeti) | Orta: uzun mızrak atlı savaşçının; kısa kargı olabilir | Sonra: uzun menzilli, yavaş |
| Balta | Göktürk savaş baltası ve keser ([DergiPark](https://dergipark.org.tr/tr/download/article-file/810705), arama özeti) | Elendi: kullanıcı baltalı yetişkin karakter yönünü reddetmişti | — |
| Kement | Savaşta kullanıldığına dair güvenilir kaynak bulamadım. Avda atlıların hayvan boynuna kement atıp yakaladığı yazılı ([TTK, İlhami Durmuş](https://www.ttk.gov.tr/wp-content/uploads/2022/03/11-IlhamiDurmus.pdf), arama özeti) | Tema olarak çekici, tarihsel dayanağı zayıf | Belki sonra bir Totem: düşmanı çekip yaklaştırma. Silah değil |

**Sonuç:** Eğri bıçak + kalkan ana takım. İkincil olarak kısa yay. Topuz ve kısa kargı ancak koşu içinde silah seçimi istenirse ve animasyon bütçesi varsa.

## 6. Savaş odaklı 8 özellik (önem sırasıyla)

### Önce bu üçü
1. **Kalkanla savunma:** Kullanıcının istediği. Karakter çizimini de etkilediği için önce karar verilmesi gereken iş.
2. **Vuruş hissi ve düşman tepkisi:** Eleştirilerin en çok övdüğü şey. Çoğu kod işi, yeni oyuncu animasyonu istemiyor.
3. **Kut Hamlesi:** Savaşa ikinci fiil katıyor; tek silahlı oyunlarda en sık şikâyet edilen eksiği kapatıyor.

### 1. Kalkanla savunma
4. bölümde. Animasyon: 6. bölümdeki tabloya bakın. İş orta.

### 2. Vuruş hissi ve düşmanın vurulma tepkisi (B6'nın genişletmesi)
- **Ne:** Vurulan düşman sarsılır, kısa süre duraklar, vuruş yerinde kıvılcım çıkar. Ağır vuruş ve karşılama daha uzun donma verir.
- **Oyuncuya katkısı:** Vuruşun "değdiğini" hissettirir. Kalkan geldikten sonra blok ve karşılama da aynı dili kullanır.
- **Kut'taki hâli:** İsabette sıcak kıvılcım; Kara İz katmanına vurunca mor kıvılcım (B6'daki seken vuruş).
- **İşe yaradığı yer:** Dead Cells ([PC Gamer](https://pcgamer.com/dead-cells-combat-evolved-from-tower-defense-games-and-team-fortress-2)).
- **Animasyon:** Oyuncuda yok. Her düşmana "vurulma" klibi (2 kare); var olan kliplerde yoksa eklenmeli. Efekt: isabet kıvılcımı.
- **İş:** Küçük-orta. **Risk:** Abartılırsa okunurluğu bozar; sarsıntı ayarı zaten var (`player_fx.gd:49-50`).

### 3. Kut Hamlesi (özel saldırı)
- **Ne:** Vuruşlar ve karşılamalar bir Kut çubuğunu doldurur. Dolunca güçlü bir hamle yapılır, ör. kalkanla ileri hamle ve ardından dönerek bıçak darbesi.
- **Oyuncuya katkısı:** Kuşatılınca ya da boss'un açık penceresinde kullanılacak ikinci seçenek. Vurdukça dolduğu için saldırgan oyunu ödüllendirir.
- **Kut'taki hâli:** Notion'daki "Kut hamlesi" adı burada savaş hamlesine dönüşür. Boss arındırması da bu çubukla bağlanabilir.
- **İşe yaradığı yer:** Prince of Persia Athra Hamleleri ([Game Informer](https://gameinformer.com/review/prince-of-persia-the-lost-crown/a-royal-resurgence)); Blasphemous'ta yokluğu eleştirilmiş ([Gamereactor](https://msn.gamereactor.eu/blasphemous-review/)).
- **Animasyon:** 1 klip, yaklaşık 6 kare.
- **İş:** Orta (yeni tuş, durum, gösterge `hud.gd`).
- **Risk:** Çok güçlü olursa kombonun yerini alır; dolma hızı oynanarak ayarlanmalı.

### 4. Vuruş çeşitleri: aşağı vuruş, havada vuruş, şarjlı vuruş (B8)
- **Ne:** Havada aşağı vurunca seker; havada ayrı bir yatay kesme; vuruş tuşu basılı tutulunca ağır, şarjlı darbe.
- **Oyuncuya katkısı:** Aynı silahla birden çok seçenek. Hollow Knight ve Blasphemous tek silahla bunu yapıyor.
- **Kut'taki hâli:** Şarjlı darbe Kara İz katmanını daha hızlı kırar (Çatlak Kıran Totemi ile birleşir). Aşağı vuruşla şok dalgasının üstünden sekilir.
- **İşe yaradığı yer:** Hollow Knight sekme ([wiki](https://hollowknight.wiki/w/Old_Nail)).
- **Animasyon:** Aşağı vuruş (3-4), havada vuruş (3-4), şarj toplama ve darbe (2 + 4).
- **İş:** Orta. **Risk:** A6 ölçek işinden sonra yapılmalı.

### 5. Kısa yay (uzak saldırı)
- **Ne:** İkinci tuşla ok atılır. Ok sınırlı, ya da Kut Kıvılcımı harcar.
- **Oyuncuya katkısı:** Uzaktan Gölge'ye (dokunması tehlikeli) ve boss'un açık penceresine erişim. Kıvılcım harcarsa B12'deki "harcayacak yer az" sorununu da çözer.
- **Kut'taki hâli:** Türk kültürünün simge silahı; çırağın av yayı. Totemler oku değiştirebilir (ateşli ok, arındıran ok).
- **İşe yaradığı yer:** Prince of Persia'da yay ikincil silah (yalnız arama özetleri; ayrıca doğrulanmadı).
- **Animasyon:** Yay çekme ve bırakma (4-5); havada atış (3).
- **İş:** Orta. **Risk:** Kalkan, bıçak ve yay aynı anda çizimde: karakterin üstü kalabalık olur. Yay sırtta mı taşınacak, kalkan nerede durur, birlikte düşünülmeli.

### 6. Düşman ve boss dövüşü çeşitliliği (B1, B7)
- **Ne:**
  - Kara İz'le güçlenmiş seçkin düşmanlar: daha dayanıklı, daha sık saldırır. Sersemleyince öldürülmez, yatıştırılarak arındırılır ve daha iyi ödül bırakır.
  - Kalkanı sınayan bir düşman türü: art arda vuran ya da mor saldırı karıştıran.
  - Orman İyesi'ne karşılanabilir üçüncü bir saldırı.
- **Oyuncuya katkısı:** Kalkanın ve karşılamanın kullanılacağı durumları çoğaltır; aynı odada yeni tehdit.
- **Kut'taki hâli:** Boss'taki katman ve arındırma fikrinin küçük hâli; kam öldürmez, yatıştırır.
- **İşe yaradığı yer:** Blasphemous bitiricileri ([Kotaku](https://kotaku.com/blasphemous-2-review-metroidvania-soulslike-platformer-1850767035)); Dead Cells seçkin düşmanları ([wiki](https://deadcells.wiki.gg/wiki/Runes), arama özeti).
- **Animasyon:** Seçkin düşmanda yeni klip yok (renk, aura). Ortak "arınıp dağılma" efekti (3-4). Yeni düşman türü tam set ister (yaklaşık 5-6 klip). Boss'un yeni saldırısı 2 klip.
- **İş:** Orta (seçkin) ile büyük (yeni tür). **Risk:** Ödül dengesi B2 ve B12 ile birlikte düşünülmeli.

### 7. Savaş biçimini değiştiren Totemler (B9)
- **Ne:** Sayı yerine hamlenin şeklini değiştiren Totemler. Örnek: karşılama yakındaki düşmanları da iter; 3. vuruş kıvılcım fırlatır; blok yerine kalkan darbesi.
- **Oyuncuya katkısı:** "Bu koşuda farklı dövüşüyorum" hissi.
- **İşe yaradığı yer:** Hollow Knight tılsımları ([GameSpot kullanıcı](https://www.gamespot.com/hollow-knight/user-reviews/2200-12769072/)), Skul yazıtları ([Twinfinite](https://twinfinite.net/guides/skul-hero-slayer-tips-tricks-beginners/4/)).
- **Animasyon:** Karakterde yok; efekt.
- **İş:** Orta. **Risk:** A1 (3. ve 4. yuva dolmuyor) çözülmeden fazla Totem eklemek yarım kalır.

### 8. Dövüşte iyileşme: Şifa Muskası (C2 ile ilgili)
- **Ne:** Koşu boyunca birkaç kez kullanılan, Ocak'ta dolan muska. Kullanırken kısa süre durulur, vurulursa yarıda kalır.
- **Oyuncuya katkısı:** Dövüşün ortasında "şimdi mi iyileşeyim" kararı.
- **İşe yaradığı yer:** Dead Cells şişesi ([GamesRadar](https://www.gamesradar.com/dead-cells-tips)), Hollow Knight iyileşmesi ([çözümleme](https://saschb2b.github.io/game-mechanics/games/hollow-knight/soul-and-focus)).
- **Animasyon:** Var olan "Yatıştırma" klibi kullanılabilir.
- **İş:** Küçük. **Risk:** Ocak ve Küçük İye'nin önemini azaltır; hak sayısı düşük tutulmalı (ör. 2).

## 7. Geri planda kalanlar

| Öneri | Neden geride | Not |
|---|---|---|
| Kara İz'in cazibesi (Kara İz yükseldikçe güç) | Dövüşe dolaylı hizmet; hikâyeyle çelişebilir | Küçük iş, animasyon yok. Örnek: Hollow Knight'ta fazla tılsımın bedeli ([çözümleme](https://saschb2b.github.io/game-mechanics/games/hollow-knight/charms-and-notches)) |
| Çift zıplama, duvar tutunma | Hareket; odalar yeniden çizilmezse boşa gider (B4, A6) | 3 klip, büyük iş |
| Koşu içinde ikinci yakın dövüş silahı (topuz, kargı) | Her silah tam vuruş seti ister (yaklaşık 3 klip, 14 kare) | Yay ve kalkan oturduktan sonra |
| Davul | Kullanıcı savunmadan çıkardı | Karakterde kalırsa hikâye ve ses öğesi olabilir; ya da Kut Hamlesi'nin görüntüsü |
| Elenenler | Silah havuzu (Dead Cells ölçeği), karakter değiştirme (Skul), mirasçılar (Rogue Legacy 2), dayanıklılık çubuğu, tek vuruşta ölüm | Çok animasyon istiyor ya da tek kahramanlı hikâyeye uymuyor |

## 8. Toplu animasyon listesi

Bugünkü plan: oyuncuda 12 klip / 50 kare.

**Önce bunu çözün:** Kalkan sol kolda taşınırsa var olan 12 klibin hepsinde görünür. Karakter çizimi sürüyorsa kalkan şimdi eklenmeli, yoksa biten kareler yeniden çizilir. Kalkansızken sırtta taşınacaksa, kalkanı alma anı da çizilmeli. Sırtta zaten davul var; kalkan, davul ve (seçilirse) yay aynı yere sığmaz. Davulun karakterde kalıp kalmayacağı kararı da buna bağlı.

Eklenecek klipler, önerilen üretim sırasıyla:

| Sıra | Kimde | Klip | Kare | Özellik | Not |
|---|---|---|---|---|---|
| 0 | Oyuncu | Var olan 12 klibe kalkan eklemek | 50 karenin hepsine dokunur | Kalkan | Kalkan kolda taşınırsa. Çizim sürerken yapılırsa ucuz |
| 1 | Oyuncu | Kalkan kaldırma (karşılama penceresi) | 2-3 | Kalkan | |
| 2 | Oyuncu | Kalkan duruşu | 1-2 (döngü) | Kalkan | |
| 3 | Oyuncu | Kalkanla yürüme | 4 | Kalkan | İstenirse duruş kaydırılarak geçilir |
| 4 | Oyuncu | Blokta vurulma | 2 | Kalkan | |
| 5 | Oyuncu | Kalkan düşmesi (sarsılma) | 3-4 | Kalkan | |
| 6 | Oyuncu | Karşılama başarılı | 2-3 | Kalkan | Efektle de çözülebilir |
| 7 | Sis Kurdu | Sendeleme | 2-3 | Karşılama | Toparlanma klibi uzatılabilir |
| 8 | Orman İyesi | Kökün geri çekilmesi | 2-3 | Karşılama | |
| 9 | Tüm düşmanlar | Vurulma | 2 her biri | Vuruş hissi | Var olan listede yoksa |
| 10 | Oyuncu | Kut Hamlesi | ~6 | Kut Hamlesi | |
| 11 | Oyuncu | Aşağı vuruş | 3-4 | Vuruş çeşitleri | |
| 12 | Oyuncu | Havada vuruş | 3-4 | Vuruş çeşitleri | İsteğe bağlı |
| 13 | Oyuncu | Şarj toplama + şarjlı darbe | 2 + 4 | Vuruş çeşitleri | |
| 14 | Oyuncu | Yay çekme ve bırakma, havada atış | 4-5 + 3 | Kısa yay | Yay seçilirse |
| 15 | Ortak | Arınıp dağılma | 3-4 | Seçkin düşman | Efekt |

Animasyon istemeyenler: savaş biçimini değiştiren Totemler (efekt), Şifa Muskası (yatıştırma klibi).

Toplam yeni kare: kalkan seti (1-8) yaklaşık 20-25; 9-15 ile yaklaşık 40 kare daha. Bunlara 0. sıradaki kalkan eklemesi dahil değil.

## 9. Kullanıcıya sorular

1. Kalkan nerede taşınsın: hep sol kolda mı (12 klibin hepsine girer), yoksa sırtta durup gerekince mi alınsın?
2. Davul karakterde kalsın mı? Kalacaksa ne işe yarasın (hikâye, ses, Kut Hamlesi'nin görüntüsü)?
3. Savunma B olsun mu (basılı blok + ilk anda karşılama)?
4. Hangi kalkan: söğüt örgü (öneri), göbekli deri ya da kam kalkanı?
5. İkincil silah yay olsun mu? Ok sınırlı mı olsun, kıvılcım mı harcasın?
6. Kut Hamlesi eklensin mi?
7. Boss'un kökünü karşılamak ne kazandırsın: katmana hasar mı, açık pencere mi, yalnız korunma mı?

## 10. Doğrulanamayanlar

- **Türk kalkanı:**
  - TDV İslâm Ansiklopedisi'nin "Kalkan" maddesi açılamadı (erişim engeli); DergiPark PDF'i metin olarak okunamadı. Göktürk kalkanı, deri kalkan ve "yedi silah" bilgileri yalnız arama özetlerinden.
  - Kalkanın sırtta taşınması, Göktürk kalkanının boyu, kalkan üstündeki motifler, destanlarda belirli bir kalkan ve kam geleneğinde kalkan için kaynak bulamadım.
  - Bozkır kalkanının ölçüsü (60-70 cm) Moğol ve Kazak kaynaklı, Türk değil.
  - Üç kalkan önerisi benim tasarım yorumum, tarihsel kayıt değil.
- **Silahlar:** Kementin savaşta kullanıldığına dair güvenilir kaynak yok. Gürz, mızrak ve Göktürk silah sınıflaması arama özetlerinden.
- **Oyunlar:**
  - Hiçbiri oynanarak denenmedi.
  - Dead Cells wiki sayfaları açılamadı; kalkan ve seçkin düşman bilgileri arama özetlerinden.
  - Blasphemous'ta karşılamanın baştan açık olup olmadığı doğrulanamadı.
  - Prince of Persia'daki yay ve Skul'daki karşılama doğrulanamadı.
  - Steam incelemelerinin toplu çözümlemesi yapılmadı.
- **Kut:** Koddan okundu, oyun çalıştırılmadı. Düşmanların var olan kliplerinde "vurulma" olup olmadığına bakmadım. Kare sayıları tahmin.
