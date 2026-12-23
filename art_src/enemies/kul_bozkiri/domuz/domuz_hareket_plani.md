# Kül Domuzu: hareket planı (20 Aralık 2026)

Görünüş onaylandı (kullanıcı, 20 Aralık: "Kabul, bu olsun"). Kaynak: `domuz_v2.png` (384×271), katmanlar `katman/`.

## Kredisiz olanlar (yapıldı, `tools/domuz_yerel.py`)

| Klip | Kare | Süre | Not |
|---|---|---|---|
| `bosta` | 8 | 1.800 ms, döngü | nefes |
| `soluk` | 6 | 480 ms, döngü | koşudan sonra; oyundaki nefes aralığıyla aynı |
| `darbe` | 4 | 300 ms | baş geriye, gövde çöker |
| `sersem` | 8 | 696 ms, döngü | parry ve duvardan sonra; kafa sallanır |

Her klip dokuz katman hâlinde: `<klip>_katman/<katman>/NN.png`, `klip.json`. Tuval 432×312, kök (214, 311). Sola bakar.
Ölüm kodda (`AshDissolve`), göz ışığı ve toz oyunda efekt. Koşu öncesi donma ve kayarak duruş, videonun ilk ve son koşu karesi eğilerek denenecek.

## Video isteyenler: yürüme, eşeleme, koşu

Bacaklar gerçekten çalışmalı; duruş eğilerek olmuyor. Kredi bir videoya yetiyor, o yüzden üç hareket TEK videoda istenir.

Seedance 2.0 Mini (`bytedance-seedance-v2-mini`), 480p, 1:1, 4 sn, sessiz, adet 1; başlangıç karesi `domuz_hareket_bas.png` (bitiş karesi yok: koşunun sonunda duruşa dönmek koşu karelerini yer). Figür 640 px karede yaklaşık 427 px gelir, bize 384 gerekiyor.

**Risk:** üç hareket sınırda; arttıkça bozulma artıyor. Koşu bozulursa ikinci video gerekir ve kredi ona yetmez. Öncelik koşu, sonra eşeleme, sonra yürüme.

### İstem

> The pixel-art dead wild boar from the start frame, a huge, heavy war beast, moves IN PLACE towards the LEFT, like on an invisible treadmill. Exactly from the side the whole time. Every key pose is strong and instantly readable as a black silhouette. Three movements, one after the other:
> 0 to 1.3 seconds, HEAVY WALK: one full, slow, even walking cycle of a real four-legged animal; the hooves are lifted low and set down one after the other, the massive shoulder sinks onto each front leg, the head nods a little.
> 1.3 to 2 seconds, PAWING: it stops, lowers the head until the snout is close to the ground, leans back, and the near front hoof scrapes the ground hard backwards two times, like a bull before a charge. The other three hooves stay planted.
> 2 to 4 seconds, FULL CHARGE: it bursts into a fast, powerful gallop in place, about five identical gallop cycles in the same even rhythm. In each cycle the body first stretches long with the front legs reaching far forward and the hind legs far back, then gathers with all four legs under the belly. The head stays low like a battering ram, the iron face and the tusks point forward to the left. The charge continues until the last frame, it does not slow down and does not stop.
> LEGS: exactly four legs in every frame, two near legs in front, two darker far legs behind them, each with a near-black hoof. No extra leg, no missing leg, no merged legs, no motion blur, no smear.
> BODY exactly that of the start frame and unchanged in every frame: ash-grey hide, tall ragged black mane, exactly three pale bone spikes above the shoulder, riveted dark iron plate over the forehead and the eye, empty black eye socket without light, two pale tusks from the lower jaw, one upright ear, iron collar with the short hanging chain, thin tail with a black tuft. The mane, the chain and the tail swing a little later than the body and keep their length. Nothing falls off, nothing is added.
> Camera exactly side-on and completely static: no zoom, no rotation, no panning, no shake. The animal keeps the same scale the whole time and stays in the middle of the frame, the ground height stays where the hooves stand in the start frame. The whole animal always stays inside the frame. The background is one flat, uniform, matte green, the same green as in the start frame, unchanged in every frame; no ground line, no shadow, no dust, no speed lines, no text. Keep the look of the start frame exactly: same cold grey colours, thin dark outline and crisp pixel-art style.

### Bedel

`estimate_only` (20 Aralık): **1.628,9 → 1.629 kredi**, indirimli video hakkı yok. Kalan 1.768; sonrası yaklaşık 135. Akış `ZwoizbQzxbh4fjS8MdzR`, boş video düğümü `VhuskADKOB26Hy0CQxki`: istem ve başlangıç karesi onaydan sonra bağlanacak. ÜRETİLMEDİ.

## Sonuç (20 Aralık 2026)

Üretim `sMJ5idDTryy6t2WCafFF` (düğüm `VhuskADKOB26Hy0CQxki`), tek çağrı, 1.629 + 5 kredi (kare kurma). 640×640, 97 kare, 24 kare/sn. Kalan kredi 134. Başlangıç karesi sandbox'ta aynı betikle kuruldu, yereldekiyle birebir aynı (`sy8oE2DTypN3BQVj71q0`).

| İstenen | Çıkan |
|---|---|
| Yürüme | Döngünün büyük bölümü (kare 2–24). Son parça yok, domuz çöküyor; 4 ara kare onaylı duruşun katmanlarından kuruldu |
| Eşeleme | **Ayakla kazıma YOK.** Domuz yere çöküp geriliyor, burnu yerde. Hazırlık olarak okunuyor |
| Koşu | Çok iyi: 72–79 tam döngü, dört bacak da belli |
| Görünüş | Her karede aynı domuz. Post hafif kahverengiye kaymıştı, ilk karenin tonuna çekildi |
| Temizlik | Yer gölgesi ve arka ayağın tozu silindi (istemde "yok" dendiği hâlde geldi) |

**Klipler** `domuz/klip/<ad>/NN.png`, süreler `klip/klip.json`. Tuval 560×368, kök (278, 359), sola bakar, 8 kaynak px = 1 birim.
`bosta` 8, `yurume` 16 (yolla oynar, döngü 16 birim; ayak 13'te hiç kaymaz), `hazirlik` 8 (550 ms), `bekle` 1 (150 ms), `firlama` 3 (105 ms), `kosu` 8 (yolla oynar, döngü 96 birim), `durus` 2 (250 ms), `soluk` 6, `darbe` 4, `sersem` 8.
Geri çekilirken `yurume` tersten oynar. Videodan gelen kareler tek parçadır; katmanlı olanlar `bosta`, `soluk`, `darbe`, `sersem`.
Betikler: `tools/domuz_video_kare.py` → `domuz_yurume.py` → `domuz_klip.py`. Deneme: `domuz_hareket_sahne.gif`.

**Şahlanma (`sahlan`, 3 kare, 90 + 70 + 70 ms; Şef, 20 Aralık):** parry anında domuz başı aşağıda duruyor, parıltı boşlukta çakıyordu. Koşunun ön ayakları havada olan karesi (78) arka toynağın çevresinde tek parça 25, 15, 6 derece döndürüldü; demir yüz kılıcın ucuna kalkıyor. Kredisiz. Sonrasında `sersem`.

**Devrilme denemesi (20 Aralık; kullanıcı: "bu düşmanın parry'si farklı mı olsa", "Deneyelim"):** tuş ve zamanlama aynı, sonuç düşmana göre. Parry'de domuz geriye takla atar, sırtüstü kalır, kalkar. Kareler KABA ve kredisiz: `klip_devril/`, `tools/domuz_devril.py` (78. kare tek parça döner). Test odasında bağlı, `boar.tres` içinde `topples` ile kapanır; can 8 yerine 12, sırtüstüyken ezici vuruş 2 kat.
Bilinen: yalnız ağır vuran tek açıkta öldürebiliyor (15 hasar); kalkarken dibindeki çırağın üstüne biniyor (araları 17 birim). **SONUÇ: kullanıcı istemedi ("Eski hâline dönsün").** Kod ve veri geri alındı; kareler yalnız kayıt için duruyor.

**Domuza özel parry, ikinci deneme (20 Aralık; kullanıcı: "domuzun demirini kullanıp güzel bir animasyonlu dash", "uça kaçma", "Deneyelim"):** Q ile karşılayınca çırak demir yüze basıp taklayla domuzun üstünden aşar; domuz kontrolsüz koşup duvara ya da başka düşmana çarparsa uzun, çarpmazsa kısa süre açık kalır. Kullanıcının getirdiği listeden elenenler: uzun diş kilidi, yük biriktirme, sırt zırhı, koşarken dokunulmazlık. Elit domuza saklanan: kırılan diş ve öfke vuruşu. Çırağın uçuşu kaba (zıplama kareleri); beğenilirse video ayrıca sorulur.

**Üçüncü hâl (20 Aralık):** kullanıcı tek Q'lu uçuşa "fena değil" dedi; beklemesiz, arkaya doğru ve iki Q ile istedi, sonra "domuzun zincirini kullanarak arkaya atlama" önerdi. İlk Q parry, ikinci Q zincire asılıp arkaya atlama (alçak, uzun). Deneniyor; zinciri kod çizer, çırak eldeki karelerle.

**Zincirle atlama sonucu (21 Aralık):** test odasında çalıştı, denetimler geçti; kullanıcı "Değişsin… illaki bu olmasına gerek yok, bana farklı hissiyatı çok iyi bir fikirle gel" dedi. Kod henüz test odasında duruyor.

**Dördüncü fikir, "demir tavında dövülür" (öneri, karar bekliyor):** Q ile karşılanan domuz durmaz, kılıca yüklenip çırağı iter; sürtünen demir yüz kızarır. Akkorken vuruş tuşu demir yüzü parçalar. Erken ya da geç kalırsa bugünkü sersemleme, ceza yok. Canlandırma: `domuz_tav.gif` (`tools/domuz_tav.py`, kredisiz, oyunda yok). Eksik kare: demiri kırılmış yüz.

**21 Aralık, üç parry yan yana:** kullanıcı itmeli hâli oyun için yavaş buldu ("bizim oyun hızlı olması lazım"). Üç hızlı his test odasında F4 ile değişecek, kullanıcı elde deneyip seçecek: kırmak (demir akkor olur, ilk vuruş kırar), savurmak (domuz durmadan yanından geçip arkadakine çarpar), sekmek (sırtından yukarı). Demir katmanı `klip_demir/`, kırık yüz `klip_ciplak/` (`tools/domuz_demir.py`, kredisiz; kırık yüz deneme için, yakından kaba).

**21 Aralık, yeni yön (kullanıcının fikri):** "q ya bastığında domuzun kalkanı kırılır"; ilk Q demir yüzü anında kırar, ayrı vuruş yok. Domuz ölmezse sonraki Q'lar (Şef'e bırakıldı) normal parry; demiri kırık domuz her vuruştan 1 fazla hasar alır. Test odasında deneniyor. Savurmak, sekmek ve süreli kırmak bırakıldı; zırhı kızdırıp parça parça sökmek Baş Körmös'e saklı.

**ONAYLI (21 Aralık, "Kalsın"):** ilk Q demiri kırar, sonraki Q'lar normal parry, kırık domuz vuruş başına +1 hasar alır. Denetimler: 93/190/57/129/150/95 geçti. Kalan: kırık yüzün düzeltilmesi, ana oyuna koyma (kullanıcıya sorulacak).

**Kırık yüz v2 (21 Aralık):** doku domuzun kendi sırt derisinden, alın çizgisi, kırışık, göz gölgesi eklendi (`tools/domuz_demir.py`, kredisiz); `domuz_kirik_yuz_yan_yana.png` (demirli, eski kırık, yeni kırık). Kareler `klip_ciplak/` içinde, oyuna henüz PAKETLENMEDİ.

**Ana oyunda ONAYLI (21 Aralık, "Böyle iyi"):** 2. odada tek başına, 3. odada bir Körmös'le; kırık yüz v2 paketlendi.
