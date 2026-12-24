# Okçu Körmös: hareket ve efekt planı

Durum (23 Aralık 2026): **üretim öncesi hazırlık bitti; yükleme, tahmin ve üretim yapılmadı. Kredi onayı yok.**
- Görünüş v12: kullanıcı v11'i seçti ("2, yeni üretilen"), son temizlik yerelde yapıldı.
- KARAR (kullanıcı): "okçu yürüsün bu efectleri de elevanlabs ile üretelim".

Dosyalar:
- Kaba pozlar ve sayfa: `okcu_kormos_v12.png`, `v12_poz/`.
- Ok efekti: `ok_efekt/`.
- Video başlangıç kareleri: `video_bas_yurume.png`, `video_bas_saldiri.png`.

Betikler (`tools/`):
- `okcu_kormos_v12.py`: temizlik.
- `okcu_kormos_v12_pozlar.py`: pozlar.
- `okcu_kormos_sayfa_v12.py`: sayfa.
- `okcu_ok_efekt.py`: ok efekti.

Kural (skill `kut-karakter-hareketi`, 8. bölüm): video kredisi yalnız yürüyüşe ve saldırıya gider, birer video. Efekt resmi kullanıcının kararıyla ayrıca üretilir.

## 1. Ölçüler

1 birim = 8 kaynak pikseli = 1080p'de 4 ekran pikseli. Tuval Körmös v6 ile aynı: 539 × 411, zemin satırı 371, duruş kökü x 266 (bel kuşağının ortası).

| | Kaynak px | Birim | Nereden |
|---|---|---|---|
| Boy, ayakta (börk ucu) | 335 | 41,9 | v12 |
| Boy, diz çökük (börk ucu) | 250 | 31,2 | kaba poz c |
| Ok çıkışı, diz çökük gerili | 156 | 19,5 | kaba poz c; çırağın beli (tasarım 19,6) |
| Kalçanın inişi, diz çökünce | 85 | 10,6 | arka uyluk 50 px, arka diz yerde |
| Ok boyu | 80 | 10 | 1080p'de 40 ekran px |

**Süreler** (`design/oynanis/tasarim.md`, Okçu Körmös; öneri, denenmedi):
- Hazırlık 800 ms: ilk 350 ms ok alır, sonraki 450 ms oku koyar, diz çöker ve gerer.
- Ardından atış.
- 700 ms toparlanma.

**Göz ışığı (değişti):** oku yaya koymaya başlayınca yanar. Bu, oyunda 350. ms'dir, yani atıştan 450 ms önce. Atışta söner. Ayrı katman olarak kalır (`okcu_v12_isik.png`); kaba poz b ve c'de yanık, d'de sönük.

## 2. Hangi iş nasıl çıkar

| İş | Nasıl | Kredi |
|---|---|---|
| **Yürüyüş** | Video 1 (Seedance 2.0 Mini) | 1.629 |
| **Saldırı**: ok alma, koyma, diz çökme, germe, bırakma, ceza kalışı, kalkış | Video 2 (Seedance 2.0 Mini) | 1.629 |
| **Ok efekti**: uçan ok, kırılan okun iki parçası, yere saplı ok | Resim (Seedream 5 Lite), tek resim | 106 (indirimli; indirim biterse 212) |
| Boşta durma | Yerelde. v12 tek parça yumuşak eğilir: 8 kare, 1,8 sn; omuz 4 px, baş 2 px iner; ayak sabit | 0 |
| Darbe | Yerelde. Saldırı videosunun ayakta bir karesi ve v12, geriye eğik: 4 kare, 300 ms | 0 |
| Ölüm | Darbenin en açık karesi + kodda küle dönüş (`AshDissolve`; öteki düşmanlarla aynı) | 0 |
| Göz ışığı | Kodda ve ayrı katmanda (saldırı uyarısı bütün düşmanlarda aynı). Videoda gözler karanlık kalır; yeri her karede ölçülür | 0 |
| Kiriş titremesi | Kodda; resme konmaz | 0 |
| Yürüyüşten duruşa geçiş | Yürüyüş videosunun başı ve sonu (başlangıç ve bitiş karesi aynı) | 0 |

### İki hareket tek videoya sığar mı? Hayır.

1. **Süre:** saldırı oyunda yaklaşık 1,6 sn sürüyor. Körmös'ün vuruşundaki gibi videoda iki kat yavaş istenince (kareleri seçebilmek için) 3,2–3,6 sn tutar. Yürüyüş döngü seçmek için en az 2,4 sn ister. Toplam 5,6 sn; 4 sn'ye de 5 sn'lik ayara da (2.036 kredi) sığmaz.
2. **Bitiş karesi:** iki işte de görünüşü uçlardan sabitleyen şey aynı başlangıç ve bitiş karesi. Tek videoda bir uç boşta kalır.
3. **Bozulma:** bir videoya iki ya da üç hareket sığar, sayı arttıkça bozulma artar. Saldırı tek başına yedi aşama.

## 3. Video 1: yürüyüş

**Başlangıç ve bitiş karesi: `video_bas_yurume.png`.**
- 1152 × 1152, yeşil #038435, v12 iki kat, ortada, göz sönük.
- Figür 430 × 694 px; üstte 308, altta 150 px boşluk.
- 480p kare çıktı 640 × 640 gelirse figür 385 px boy olur; bize 339 gerekiyor.
- Yay v12'deki gibi önde dik durur. Başlangıç karesi aynen v12 olduğu için model daha az bozar.

| Saniye | Hareket |
|---|---|
| 0–0,4 | Başlangıç duruşu, ön ayak kalkar |
| 0,4–3,4 | Yerinde yürüyüş, sola: beş eşit adım, her biri 0,6 sn. Ön ayak topukla basar, diz kırılır, gövde biraz iner; basan bacak düzelir, öteki yanından geçer. Yay önde dik, gövdeyle birlikte azıcık iner kalkar |
| 3,4–4 | Son ayak basar, bitiş duruşu |

Oyundaki döngü videonun ortasından alınır: aynı ayağın iki temas karesi arası. Adım boyu videodan ölçülür; döngü süresi `yol / hız` ile bulunur.

**İstem (son hâli):**

> The pixel-art steppe archer from the start frame, a tall, broad-shouldered, muscular foot soldier holding a recurve bow, WALKS IN PLACE towards the LEFT, like on an invisible treadmill, with calm, steady, heavy steps. Every key pose is instantly readable as a black silhouette.
> 0 to 0.4 seconds: he stands in the pose of the start frame, then lifts the front foot.
> 0.4 to 3.4 seconds, THE WALK: five even, identical steps, left and right foot alternating, exactly 0.6 seconds for each step, the same rhythm the whole time. In each step the front leg reaches out to the left and lands on the heel; the knee bends and the body sinks a little onto that leg; then the standing leg straightens, the body rises, and the other leg swings past it close to the ground. Both feet clearly apart at every contact. The foot on the ground slides back smoothly at a constant speed, the body stays in the middle of the frame.
> 3.4 to 4 seconds: he sets the last foot down and stands exactly in the pose of the end frame.
> POSTURE: upright and watchful, chest high, shoulders wide, head up and looking to the left. Never hunched, never limping, never tired. The upper body sways only a little with the weight.
> VIEW: the body keeps exactly the same three-quarter turn towards the viewer as in the start frame: the chest stays visible, the quiver stays on his back on the right side of the picture. He never turns into a full profile, never turns to the front, never turns his back. Only the hips turn slightly with each step.
> THE BOW: exactly one bow, held UPRIGHT in front of the body by the arm on the left side of the picture, exactly as in the start frame: the forearm points forward, the fist grips the middle of the bow, the bow stands vertical with one tip above the head height and one tip at the hips. One single straight thin string. The bow keeps exactly the same size, shape and upright angle in every frame, rigid and crisp, and only sinks and rises a little with each step. No arrow on the string. The other hand, on the right side of the picture, is a loose fist at his side.
> THE QUIVER: one dark quiver diagonally on his back with exactly three arrows sticking out at the top; it stays fixed to the back and keeps exactly three arrows.
> CLOTHES AND BODY exactly those of the start frame in every frame: a tall upright pointed dark felt cap with a thick rolled brim; old dark cloth wrapped around his nose, mouth, chin and neck; his eyes in deep shadow under the brim; pale ash-grey skin; one dark strap across the bare chest; a grey-blue cloth and a torn dark loincloth at the hips; pale wrappings around the shins; dark boots; a dark wrapping on the bow wrist and one plain iron cuff on the other wrist. No helmet, no chains, no fur, no cape, no glow, no blood.
> Camera exactly static: no zoom, no rotation, no panning, no shake, no following. Same scale the whole time; the ground stays exactly where the boots stand in the start frame. The whole body and the complete bow always stay inside the frame. The background is one flat, uniform, matte green, the same green as in the start frame, unchanged in every frame; no green light on the figure; no ground line, no shadow, no dust, no speed lines, no text. Keep the look of the start frame exactly: same cold grey colours, thin dark outline and crisp pixel-art style, no deformation or drift.

## 4. Video 2: saldırı

**Başlangıç ve bitiş karesi: `video_bas_saldiri.png`.**
- 1152 × 1152, yeşil, v12 iki kat, sağ altta; önde yay ve ok için 550 px boşluk; göz sönük.
- Aynı resim bitiş karesi de olur: kalkış v12 duruşunda biter.

| Saniye | Aşama | Oyunda | Duruş (kaba poz) | Göz |
|---|---|---|---|---|
| 0–0,3 | Duruş | – | v12 | sönük |
| 0,3–0,9 | **Ok alma** | 0–350 ms | Resimde sağdaki el omzun üstünden sadağa uzanır, bir ok çeker (a) | sönük |
| 0,9–1,4 | **Yaya koyma** | 350 ms'den | Yay öne iner, ok kirişe oturur (b) | **yanar** |
| 1,4–2,0 | **Diz çökme ve germe** | 800 ms'ye dek | Arka diz (resimde sağdaki bacak) yere, ön ayak önde basar; yay öne kalkar, kiriş çenenin altına; ok yere paralel, bel hizasında (c) | yanık |
| 2,0–2,3 | **Gerili bekleyiş** | işaret | Kıpırtısız (c) | yanık |
| 2,3–2,4 | **Bırakma** | 800 ms, atış | Kiriş düzelir, ok soldan kadrajdan çıkar | söner |
| 2,4–3,2 | **Ceza kalışı** | 700 ms'nin ilki | **Yay belirgin iner, alt ucu ön ayağın önünde yere yakın; çeken el açık, omzun arkasına savrulmuş; gövde biraz geri teper** (d) | sönük |
| 3,2–4,0 | **Kalkış** | 700 ms'nin sonu | v12 duruşuna döner | sönük |

Oyunda yaklaşık 1,6 sn; videoda yaklaşık iki kat yavaş. Videodaki anlar hedeftir, kareler gözle seçilir.

**Ceza pozu (d) yeniden kuruldu:**
- Kol aşağı-öne indi; yayın alt ucu yerde, ön ayağın önünde.
- Çeken el omzun arkasında.
- Gövde 8 derece geri tepiyor.
- Gölge örtüşmesi (kesişim/birleşim):

  | Karşılaştırma | Önce | Şimdi |
  |---|---|---|
  | d ile gerili c, bütün gölge | %62 | **%54** |
  | d ile gerili c, diz üstü (y < 300) | %54 | **%45** |

  Gövde ve bacaklar iki pozda ortak olduğu için oran %50'nin altına kolay inmez. Ayrım kollarda ve yayda:
  - c'de yay göğüs önünde yukarıda, kol ileri uzanık.
  - d'de yay aşağıda ve gövdeye yakın, el arkada yukarıda.
- **Kaba yer:** parçalarda açık el yok, yumruk yerinde duruyor. Açık eli istem ister.

**İstem (son hâli):**

> The pixel-art steppe archer from the start frame, a tall, broad-shouldered, muscular foot soldier with a recurve bow and a quiver on his back, takes ONE arrow, kneels and shoots ONE single arrow towards the LEFT, then stands up again. Every key pose is strong and instantly readable as a black silhouette.
> 0 to 0.3 seconds: he stands in the pose of the start frame.
> 0.3 to 0.9 seconds, TAKING THE ARROW: the hand on the right side of the picture reaches up over that shoulder to the quiver on his back and pulls out exactly ONE arrow by its end. The bow stays in the other hand, lowered in front of him.
> 0.9 to 1.4 seconds, NOCKING: he brings the arrow forward and lays it on the bow, the back end of the arrow on the middle of the string, the arrow pointing to the left.
> 1.4 to 2.0 seconds, KNEELING AND DRAWING: he drops down on one knee: the back leg (on the right side of the picture) kneels with its knee on the ground and its shin flat on the ground behind him; the front leg (on the left side of the picture) stays with its foot planted forward and its knee up. At the same time he raises the bow in front of him with the bow arm straight out to the left and pulls the string back with the other hand to just below his chin. The arrow is level with the ground, at the height of his own hips when he stands.
> 2.0 to 2.3 seconds, AIM: he holds completely still at full draw, the bow bent, the string in a sharp V from both bow tips to his drawing hand.
> 2.3 to 2.4 seconds, RELEASE: his fingers open, the string snaps straight, the arrow flies straight out of the frame to the left at once.
> 2.4 to 3.2 seconds, AFTER THE SHOT, clearly different from the aiming pose: he stays kneeling, but the bow arm drops down and the bow hangs LOW in front of him, almost upright, its lower tip close to the ground just in front of the front foot, its upper tip only at chest height. The drawing hand is OPEN with the fingers spread, thrown back and up behind his shoulder. The upper body leans back a little from the recoil. He holds this pose still.
> 3.2 to 4.0 seconds: he stands up and returns exactly to the pose of the end frame.
> VIEW: the body keeps exactly the same three-quarter turn towards the viewer as in the start frame: the chest stays visible, the quiver stays on his back on the right side of the picture. He never turns into a full profile, never turns his back. The bow is always held by the arm on the left side of the picture, never by the other hand.
> THE BOW AND ARROWS: exactly one bow with exactly one thin string, the same size and shape in every frame. Only one arrow is ever in his hands. The quiver holds three arrows at the start and two after he takes one. No second arrow, no extra string, no smear, no motion blur, no white arc, no trail.
> CLOTHES AND BODY exactly those of the start frame in every frame: a tall upright pointed dark felt cap with a thick rolled brim; old dark cloth wrapped around his nose, mouth, chin and neck; his eyes in deep shadow under the brim; pale ash-grey skin; one dark strap across the bare chest; a grey-blue cloth and a torn dark loincloth at the hips; pale wrappings around the shins; dark boots; a dark wrapping on the bow wrist and one plain iron cuff on the other wrist. No helmet, no chains, no fur, no cape, no glow, no blood.
> Camera exactly static: no zoom, no rotation, no panning, no shake. Same scale the whole time; the ground stays exactly where the boots stand in the start frame. The whole body and the complete bow always stay inside the frame. The background is one flat, uniform, matte green, the same green as in the start frame, unchanged in every frame; no green light on the figure; no ground line, no shadow, no dust, no speed lines, no text. Keep the look of the start frame exactly: same cold grey colours, thin dark outline and crisp pixel-art style.

İstemde "undead", "skull", "socket" geçmez: Körmös'te yüzü kurukafaya çevirdi (vuruş planı, 2. bölüm). Yüz sargı ve gölgeyle anlatılır. Göz ışığı istenmez ("no glow"); ışık ayrı katmandır.

## 5. Ok efekti resmi

**Referans:** `ok_efekt/ok_referans_2048.png`.
- 2048 × 2048, düz yeşil zemin.
- Dört parça, yerel çizimin 12 kat büyütülmüşü: uçan ok, kırık okun ön ve arka parçası, yere saplı ok.
- Ok v12'nin sadağındaki ok: açık gri yaprak uç (koyu çizgili, iki tonlu), koyu ince gövde. Tüy v12'de görünmüyor; aynı gri aileden eklendi.
- Kut'un soğuk grisi; turkuaz yok.

Yerel çizim kaynak boyunda hazır ve oyuna da girebilir: `ok_ucan.png`, `ok_kirik_on.png`, `ok_kirik_arka.png`, `ok_sapli.png`.

**Model ve ayar:** Seedream 5 Lite (`bytedance-seedream-5-lite`), 1:1, 2K, adet 1, referans bağlı. 106 kredi (indirimli hak 13; indirim biterse 212). Referans yükleme yaklaşık 2 kredi.

**İstem:**

> Pixel-art game effect sheet, four separate pieces lying apart from each other on one flat, uniform, matte green background, exactly arranged like in the reference image, each piece the same size, angle and place as in the reference: (1) top: one flying arrow, horizontal, the head pointing to the left; (2) middle left: the front piece of a broken arrow, the leaf-shaped head and a short piece of shaft ending in a jagged splintered break; (3) middle right: the back piece of the same broken arrow, the fletching and the rest of the shaft, starting with a jagged splintered break; (4) bottom: one arrow stuck in the ground at a slant, only the shaft and the fletching visible, the cut end at the bottom left where it enters the ground, the fletching up and to the right. The SAME arrow in all four: a thin straight dark grey wooden shaft, a pale cold grey leaf-shaped iron head with a thin dark outline and one lighter highlight, short cold grey feather fletching. Only cold greys like in the reference, no brown, no warm colours, no turquoise, no glow. Crisp pixel art with a thin dark outline, hard edges, no anti-aliasing blur, no shadows, no ground, no dust, no motion lines, no smear, no text, no extra arrows, no bow, no hands.

### Küçülünce okunuyor mu? Fark 1080p'de görülür mü?

Sayfa: `ok_efekt/ok_efekt_sayfa.png`.
- **A:** yerel piksel çizim.
- **B:** aynı parçalar 8 kat ince çizilip (ağaç damarı, tüy telleri, uçta orta damar ve parıltı) küçültüldü. Üretimin verebileceği ayrıntının üst sınırı budur.
- **C:** ikisi 1080p'de gerçek boyda, Kül Bozkırı sahnesinin önünde, çırak ve gerili okçuyla.

**Okunurluk:**
- 1080p'de ok 40 px uzunluğunda ve 1 px kalınlığında. Uç 6 × 3 px, tüy 7 × 3 px.
- Altın zeminde koyu bir çubuk ve ucunda açık bir nokta olarak okunuyor.
- Yolun mavi-gri gölgesinde zor seçiliyor; uçarken daha da zor.
- Kırık parçalar 17–20 px: "kırıldı" diye ancak hareket ve ses okutur.
- Yere saplı ok 24 × 20 px; kısa bir çöp gibi okunuyor.

**Fark (dürüst görüş):**
- 1080p'de A ile B neredeyse aynı. İnce ayrıntının hepsi 1 piksellik gövdeye ve 6 piksellik uca sıkışıyor.
- ElevenLabs'in farkı oyun ekranında görülmez. Görülürse bile yalnız uçtaki 2–3 pikselin tonunda olur.
- Üretimin artısı yalnız büyük görünümde (menü, yakın çekim) var; o da oyunda yok.

**Önerim:** efekt resmine kredi harcamamak, yerel çizimi kullanmak. Kullanıcı yine de isterse bedel 106 + 2 kredi. Sonuç 80 px'e indirilir ve yerel çizimle yan yana konur.

Okun okunurluğu için asıl iş kodda (resmi değiştirmeden):
- 2–3 karelik soluk iz;
- yarım saniye önceden ıslık sesi;
- kırılınca kıvılcım.

## 6. Kodda kalacaklar (değişmez)

- Göz ışığı (saldırı uyarısı bütün düşmanlarda aynı; yalnız yanma anı oku koymaya alındı).
- Ölürken küle dönüş (öteki düşmanlarla aynı).
- Kiriş titremesi.
- Uçan okun izi ve ıslığı.

Boşta durma ve darbe yerelde yapılır.

## 7. Beklenen kusurlar

| Kusur | Olasılık | Ne yapacağız |
|---|---|---|
| **Kiriş:** iki kiriş, kaybolan kiriş, gövdenin içinden geçen kiriş; gerili anda V yerine düz çizgi; bırakmada yay ters bükülür | Yüksek | Kiriş her karede yerelde tek çizgi olarak çizilebilir (uçlar ve el bilinir). Bu elle çizim sayılır; kullanıcıya sorulur |
| **Ok sayısı:** elde iki ok, çekilen ok kaybolur; sadaktaki ok sayısı oynar | Yüksek | Sadak her karede sayılır. Karedeki okun yerine yerel ok konabilir (aynı soru) |
| **Ceza pozu gerili duruşa benzer:** yay inmez, el yumruk kalır | Orta | Kabul ölçütü kaba poz d'nin gölgesi; d ile c'nin örtüşmesi ölçülür ve rapor edilir |
| **Sargı:** yüz sargısı kayar, ağız ya da kurukafa belirir; baldır sargısı ve kelepçe yer değiştirir | Orta | v12 başı her karede aynı resim olarak oturtulur; baş eğimi 15 dereceyi aşan kare yeniden değerlendirilir |
| **Börk:** ucu küt ya da eğik olur, miğfere döner, boyu değişir | Orta | Baş oturtulurken börk de v12'den gelir |
| **Diz çökme:** yanlış diz yere iner, iki diz birden iner, gövde öne kapanır | Orta | Kabul ölçütü kaba poz c'nin gölgesi; bozuksa kullanıcıya sorulur |
| **Yay el değiştirir** ya da ters yöne bakar | Orta | İstem eli ve dizi "resmin solundaki/sağındaki" diye yazıyor; yarı dönük figürde sol ve sağ karışır |
| **Profile dönme** (yürüyüşte daha olası) | Yüksek | Bitiş karesi tutuyor, garanti değil |
| **Yürürken yay eğilir ya da sallanır** | Orta | İstem dik yay ister. Bozulursa yay yürüyüş karelerinde v12'den konmaz (yapıştırma yasak); kullanıcıya sorulur |
| **Ok çıkış yüksekliği** 19,5 birimden sapar | Orta | Ok ayrı parça olarak kodda bel hizasından uçar; resimdeki ok yalnız görünüş |
| **Renk:** peştamalın mavisi griye döner | Orta | Kareler v12'nin 48 renkli paletine çekilir; mavi ayrı korunur |
| **Efekt resmi:** sıcak renk, parıltı, fazladan ok, bulanık kenar | Orta | Referans ve istem; sonuç 80 px'e inince çoğu kaybolur, renkler v12 paletine çekilir |

## 8. Üretim sırası (Şef "onaylandı" demeden hiçbir çağrı yok)

Her adımda tek çağrı yapılır, yineleme yok. Her adımdan önce ve sonra hesap sayacı okunur; harcama aynı gün `harcama.md`'ye yazılır.

| Sıra | İş | Çağrılar | Bedel | Adım sınırı |
|---|---|---|---|---|
| 1 | **Yürüyüş videosu** | yükleme → `estimate_only` → üretim | 1.629 + yükleme 2–4 | 1.700 |
| – | **Dur:** kareler seçilir, önizleme ve GIF Şef'e gider. Şef bakmadan 2. adıma geçilmez | | | |
| 2 | **Saldırı videosu** | yükleme → `estimate_only` → üretim | 1.629 + yükleme 2–4 | 1.700 |
| – | **Dur:** Şef bakar | | | |
| 3 | **Ok efekti resmi** (önerim: yapılmasın) | yükleme → `estimate_only` → üretim | 106 (indirim biterse 212) + yükleme 2 | 220 |

**Toplam üst sınır: 3.500 kredi.**
- İndirimli hesap yaklaşık 3.370.
- Efekt resmi 212'den gelirse yaklaşık 3.480.
- Efekt resmi yapılmazsa yaklaşık 3.265; sınır 3.300.
- Bugünkü kalan 118.415.

Tahmin bir adımın sınırını aşarsa üretim yapılmaz, Şef'e sorulur.

**Videodan sonra:** kareleri tara → seç → 339 boya indir, v12 paletine çek → v12 başını oturt → önizleme ve GIF (oyun hızı ve 4 kat yavaş) → kullanıcı onayı → katmanlar → paket.

## 9. Belgeyle çelişen satırlar (öneri; belgeye dokunulmadı)

`okcu_kormos_tasarim.md` ile çelişen satırlar:
- "yürüme ([Ö] okçu yürümez)": kullanıcı yürüyüşe karar verdi.
- "sadak" yapılmayacaklar listesinde: kullanıcı sadağı getirdi.
- 7. bölümdeki "elini omzuna atar": yerine sadaktan alır.
- "göz turkuaz" yalnız işaret aşamasında: göz artık oku koyarken yanıyor.

`design/oynanis/tasarim.md` (411. satır) "Omzundan ok söker" diyor.

Bu satırları belge sahibi güncellemeli.
