# Körmös yürüyüşü: plan

Durum (20 Aralık 2026): **yürüyüş v4 kabul edildi ve oyunda; geçerli not `kormos_yurume_v3_notu.md`.** Balta vuruşu da oyunda. Aşağısı üretimden önceki plan ve ilk sonuçtur, kayıt.
Önizleme: `kormos_yurume_hazirlik.png`. Betikler: `tools/kormos_yurume.py`, `tools/kormos_yurume_sayfa.py`.

## 1. Ölçüler

1 birim = 8 kaynak pikseli = 1080p'de 4 ekran pikseli. Hız `design/oynanis/tasarim.md`, 8. bölüm: 45 birim/sn.

| | Değer | Nereden |
|---|---|---|
| Hız | 45 birim/sn = 360 kaynak px/sn | tarif |
| Bir adım | 18 birim = 144 px | bacak boyundan seçildi: kalçadan tabana yaklaşık 150 px; duruştaki ayak açıklığı zaten 119 px |
| Döngü (iki adım) | 36 birim = 288 px | 2 × adım |
| Döngü süresi | 288 / 360 = **0,80 sn** | ayak kaymaz |
| Kare | 16 kare, her biri 50 ms | kare başına 18 px yol |

**Hız ile ağırlık çekişiyor.** 0,80 sn dakikada 150 adım demek: çevik. Ağır yürüyüş 1 saniyeye yakındır. 45 birim hızda döngü 1 saniye olsaydı adım 180 px olurdu; bacak buna yetmez. Aynı adımla 1,00 sn için hız **36 birim/sn** olmalı. Hızı bu oturum değiştirmez. Video iki hızda da aynı: kodda `döngü süresi = döngü yolu / hız`. Yavaş Körmös'ten yürüyüp kaçmak kolaylaşır; tarif bunu zaten risk sayıyor.

Adım boyu videodan yeniden ölçülecek: yerdeki ayağın bir karede geriye gidişi toplanır, döngü süresi ona göre düzeltilir.

## 2. Kareler

| Kare | An | Duruş |
|---|---|---|
| 0 | Temas | Öndeki topuk basar, arkadaki ayak parmak ucunda, bacaklar en açık |
| 1–2 | Ağırlık | Ön diz kırılır, gövde en alçakta (geçişten 10 px kadar aşağı), balta bir kare geç iner |
| 3 | Ara | Arka ayak yerden kesilir |
| 4 | Geçiş | Basan bacak düz, öteki yanından geçer; gövde en yüksekte |
| 5–7 | Uzanma | Öteki bacak öne uzanır |
| 8 | Temas | 0'ın öteki ayaklısı |
| 9–11 | Ağırlık, ara | 1–3'ün öteki ayaklısı |
| 12 | Geçiş | 4'ün öteki ayaklısı |
| 13–15 | Uzanma | 5–7'nin öteki ayaklısı, sonra 0 |

Göğüs dik, çene yukarıda, kambur yok. Balta iki elde, boştakiyle aynı eğimde gövdenin önünde. Zincir, kuşak ucu ve peştamal yarım adım geriden, az sallanır.

## 3. Başlangıç karesi ve döngü

- `kormos_yurume_bas.png`: 1152×1152, düz yeşil #038435, v6 birleşik 2 kat büyütülmüş, göz ışığı **kapalı**. 480p çıktı 640×640 olursa figür yaklaşık 364 px gelir; bize 328 px gerekiyor, yani yeter.
- Model bitiş karesi kabul ediyor. Aynı resim **bitiş karesi** de olacak: figürün boyu, dönüklüğü ve giysisi iki uçtan sabitlenir; duruştan yürüyüşe ve yürüyüşten duruşa geçiş kareleri de çıkar.
- Oyundaki döngü videonun uçlarından değil **ortasından** alınır: aynı ayağın iki temas karesi arası. Birbirine en çok benzeyen çift piksel farkıyla seçilir. İstem iki tam döngüden fazlasını ister ki seçenek olsun.
- Videoda döngü 1,2 sn (yaklaşık 29 kare); oradan 16 kare seçilir.

## 4. Üretim (onaylandı: "Üret")

| | |
|---|---|
| Model | Seedance 2.0 Mini (`bytedance-seedance-v2-mini`) |
| Ayar | 480p, 1:1, 4 sn, sessiz, adet 1, başlangıç + bitiş karesi |
| Bedel | **1.629 kredi** (`estimate_only`, 19 Aralık; resimler bağlanmadan ölçüldü, önceki işlerde resim bedeli değiştirmedi) |
| Resmi yükleme | 2–4 kredi (önceki işlerden) |
| Kalan | 5.136; sonrası yaklaşık 3.500. İndirimli video hakkı yok |

Önerilen üst sınır 1.700. Tek çağrı, yinelenmez.

### İstem taslağı

> The pixel-art undead steppe warrior from the start frame, a huge, broad, heavy fighter holding a long axe in both hands, WALKS IN PLACE towards the LEFT, like on an invisible treadmill, with slow, heavy, menacing steps. Every key pose is strong and instantly readable as a black silhouette.
> 0 to 0.4 seconds: he stands in the pose of the start frame, then lifts the front foot.
> 0.4 to 3.4 seconds, THE WALK: five even, identical, heavy steps, left and right foot alternating, exactly 0.6 seconds for each step, the same rhythm the whole time. In each step the front leg reaches far out to the left and lands on the heel; then the knee bends and the whole heavy body sinks a little onto that leg; then the standing leg straightens, the body rises, and the other leg swings past it close to the ground and reaches forward. Long strides, both feet clearly apart at every contact. The foot on the ground slides back smoothly at a constant speed, the body stays in the middle of the frame.
> 3.4 to 4 seconds: he sets the last foot down and stands exactly in the pose of the end frame.
> POSTURE: proud, upright and threatening; the chest is high, the shoulders are wide and pulled back, the head is up and looks to the left. He is never hunched, never bent forward, never limping, never shuffling, never tired. The upper body stays calm and sways only a little with the weight.
> VIEW: the body keeps exactly the same three-quarter turn towards the viewer as in the start frame during the whole walk: the chest stays visible, the spiked shoulder plate stays on the right side of the picture. He never turns into a full profile, never turns to the front, never turns his back. Only the hips turn slightly with each step.
> THE AXE: exactly one axe, always held in both hands in front of the body at the same angle as in the start frame, the half-moon blade on the left side, the end of the shaft on the right side. Both hands never leave the shaft and never slide. The axe keeps exactly the same length, shape and size, rigid and crisp in every frame, and only sinks and rises a little with each step. No swing, no attack, no second blade, no smear, no motion blur.
> LOOSE PARTS: the short chain loop under the left wrist cuff, the short piece of chain at the other cuff, the two ends of the blue sash and the torn dark loincloth swing gently, a little later than the step, and always keep their length and the number of links. Nothing falls off, nothing is added.
> CLOTHES AND BODY exactly those of the start frame and unchanged in every frame: a plain dark iron helmet with one single short spike on top; black empty eye sockets without any light; pale ash-grey skin; a dark fur collar and one spiked iron shoulder plate on one shoulder only; one dark leather strap across the bare chest; a dark navy-blue sash; a torn black loincloth; dark wrappings around the forearms and the shins; iron wrist cuffs; dark boots. No cape, no shield, no braids, no horns, no glow, no blood.
> Camera exactly static: no zoom, no rotation, no panning, no shake, no following. The character keeps the same scale the whole time and the ground height stays exactly where the boots stand in the start frame. The whole body and the complete axe always stay inside the frame. The background is one flat, uniform, matte green, the same green as in the start frame, unchanged in every frame, like a studio key screen; no green light on the figure; no ground line, no shadow, no dust, no speed lines, no text. Keep the look of the start frame exactly: same cold grey colours, thin dark outline and crisp pixel-art style, no deformation or drift.

## 5. Riskler

| Risk | Olasılık | Ne yapacağız |
|---|---|---|
| **Figür tam yana döner.** Duruş yarı dönük; modeller yan yürüyüşte profile kaçar | Yüksek | İstem ve bitiş karesi tutuyor, garanti değil. Dönerse boştaki ve vuruştaki gövdeyle uymaz |
| **İki adım eşit olmaz.** Yarı dönük gövdede kalçalar ekranda yaklaşık 60 px ayrık; sağdaki bacak öne geçerken kalça dönmeden yetişemiyor (kaba çizimde görüldü) | Yüksek | Küçük kalça dönüşü istendi. Olmazsa topallama gibi görünür |
| **Ayak kayar** | Orta | Adım videodan ölçülür, döngü süresi ona göre ayarlanır |
| **İnce ayrıntılar oynar:** zincir halkası sayısı, kürk, omuzluk dikenleri, sargılar | Yüksek | Oyundaki boyda çoğu seçilmez. Bozuk kare yerine yandaki alınır. Zincir çok bozulursa kullanıcıya sorulur; parça yapıştırma yasak |
| **Piksele inince titreme:** gri tonlar kareden kareye oynar | Orta | Yeşil silinir, 328 px boya inilir, bütün kareler v6'nın **ortak** renk paletine çekilir. Koyulaştırma ve doku eklemek yok |
| **Boydan boya fark:** videodaki figür v6'dan az farklı çıkar, duruşa geçişte sıçrar | Orta | Boştaki duruş da aynı videodan alınabilir; yan yana ölçülür |

**Göz ışığı.** Videoda gözler boş. Yürürken ışık zaten yanmaz. Yine de her karede göz çukurunun yeri (x, y) ölçülüp kaydedilir; ışık ayrı katman olarak oraya konur. Vuruşta aynı yol zorunlu.

**Katmanlar.** Video kareleri tek parça gelir; v6'nın altı katmanı bu karelere uymaz. Her kare elle çizilen sınırlarla yeniden altı katmana ayrılır (beden, giyim, baş, silah, eller, göz ışığı); 16 kare için en uzun iş budur. Giysinin altı videoda görünmez, o yüzden giysiyi oyunda çıkarmak bu karelerde mümkün olmaz ya da altı kaba dolar. Birleşim kareyle 0 piksel farklı olmalı.

## 6. Onaydan sonra

Yükle → tek çağrı → kareleri tara → temas çiftini bul → 16 kare → piksele indir → önizleme ve GIF (iki hızda) → kullanıcı onayı → katmanlar → paket. Katmanlama, görünüş beğenilmeden başlamaz.

## 7. Sonuç (19 Aralık)

Üretim `QknX6szua4gjQkOJJhKi`, tek çağrı, 1.629 + 2 kredi. 640×640, 97 kare, 24 kare/sn. İstem 4. bölümdekinin aynısı. Betikler: `tools/kormos_yurume_kare.py`, `tools/kormos_yurume_dongu.py`.

| Ölçüt | Sonuç |
|---|---|
| Yarı dönük kaldı mı | Evet; göğüs ve omuzluk hep görünüyor |
| Döngü | 24 karede bir tur (1 sn). 50 ile 74 arasındaki fark 20, yan yana iki karenin ortalama farkı 46: ek yeri görünmemeli |
| Adımlar | Zaman olarak eşit; boy olarak **değil**: uzak ayak önde 160 px (20 birim), yakın ayak önde 77 px (10 birim) |
| Bir turda yol | Yaklaşık 245 px (30,5 birim); planda 36 idi. 45 birim/sn için tur 0,68 sn, 36 için 0,85 sn. Videonun kendi hızı 30,5 birim/sn |
| Ayak kayması | Yakın ayak karede 11,1, uzak ayak 9,25 px geri gidiyor; tek hızda ikisi de yaklaşık %9 kayar |
| Yüz | **Değişti:** 8. kareden sonra bıyıklı yüz kurukafaya döndü, sonuna kadar öyle kaldı. Yürüyüş içinde tutarlı |
| Boy | Baş boyu aynı. Baştan ayağa 329–344 px (v6 328); yakın ayak 13 px aşağıda basıyor, uzak ayak yukarıda |
| Giysi | Miğfer, sargı, omuzluk tutarlı. Kürk düzleşti. Peştamalın arkasında ikinci bir parça çıktı. Sağ zincir 56–62. karelerde yana uçuyor, boyu oynuyor |
| Gövde | Biraz öne eğik; kambur değil, ama istenen kadar dik de değil |
| Bulanık | 58 (ayak), 69 (ön çizme hafif). 16 karenin içinde yalnız 69 var |

16 kare 24'ten seçildi; aralıkları bir kısa bir uzun (`dongu.json`, `sure_payi`).
