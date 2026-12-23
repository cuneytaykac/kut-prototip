# Kül Domuzu: tasarım taslağı 1 (19 Aralık 2026)

Şablon: `../SABLON_dusman_tasarim.md`. Görsel: `taslak_v1.png`. **[K]** kullanıcının kararı, **[Ö]** öneri, **[?]** açık. Üretim yapılmadı.

## 1. Kimlik
Kül Domuzu (ad onaylı **[K]**) · Kül Bozkırı · atılan. Dayanak kaynaklı: Erlik örsünde yaban domuzu döver; bir Altay duasında en kötü cin domuzdur. Uydurma: külden gövde, demir diş.

## 2. Tek cümle his
Alçak, ağır bir koçbaşı; kafasını indirmiş, üstüne koşmak için yer arıyor.
**[K]** "heybetli olsun". **[K]** Beden katı.

## 3. Siluet
| | Birim | Ekran px | Çizim px | Çırağa oran |
|---|---|---|---|---|
| Sırt (dikensiz) | 28 | 112 | 224 | 0,76 |
| Dikenlerle | ~32 | ~126 | ~253 | 0,86 |
| Uzunluk | 48 | 192 | 384 | 1,31 |

- Ayırt eden iki biçim: **omuzdan sağrıya inen dikenli yay** ve **yere doğru uzanan kama kafa**.
- Yüksek omuz hayvanın kütlesidir, kambur duruş değildir; kalır.
- Kafa **D1 uzun kama [K]** (19 Aralık): gergedandan en uzak olan.
- **Karalamada görülen sorun:** dişler düz gölgede kayboluyor. Heybet için uçları burun çizgisinin biraz üstüne çıkmalı; ama burun üstünden çıkıyor gibi durmamalı.

## 4. Beden ve malzeme
- **[K]** İkinci resmin çatlak kabuğu, iri sırt dikenleri, kaburga oyuğu. **[K]** Mavi yok. Gri A **[K]**, Körmös'le aynı.
- **GÖRÜNÜŞ ONAYLANDI (kullanıcı, 20 Aralık: "Kabul, bu olsun"): `domuz/domuz_v2.png`. Üç iri kemik diken, kemik dişler, göz çevresini kaplayan demir yüz, kopuk tasma.** Öncesi (kullanıcı, 20 Aralık: "bu eski tasarımdı konuşalım", "daha güzelini yapabilirse onu yapsın"): aşağıdaki kabuk, diken ve kaburga kararları artık bağlamaz. Yeni tasarım: `kul_domuzu_istem.md` ("Erlik'in koçbaşı"; kullanıcı: "sana bırakıyorum sıfırdan tasarla", "oyunuma uygun olucak şekilde").
- **[?] Domuz işi açılınca önce bu sorulur (Şef, 20 Aralık):** çatlak kabuk kararı, kullanıcının Körmös için "sadece taştan olması hoşuma gitmemişti" demesinden önce verildi. Gerçek yaban domuzu yönüyle çelişebilir; `design/story/dusman-gorunus-kul-bozkiri.md` de kabuğu anlatıyor.
- Çapraz kemikler kalkar, yerine kapalı kabuk gelir **[Ö]**. Toynak kara.

**Gerçek yaban domuzu kafası [K: "domuz gergedana benzemiş"]:**
- Kafa uzun bir kama: alından burna **düz** iner, öne doğru incelir. Boyu enseden ölçülünce gövdenin üçte biri kadar.
- Burun ucu düz bir **disk**, iki delikli; kafanın en önü odur.
- Burnun üstü **çıplak**: boynuz, çıkıntı, kıvrım yok.
- Alt çeneden, ağız köşesinin önünden iki diş **yanlardan yukarı kıvrılır**. Boyu en çok kafanın yarısı; kara demir.
- Göz küçük, kafanın üst yarısında, kulağa yakın. Kulaklar dik, sivri, küçük.
- Ense yelesi: kulak arkasından omza sert kemik kıllar, sırt dikenlerine bağlanır.
- Ağız çizgisi uzun; çene kalın ve geriye gömülü, boyun yok gibi.

Gergedan yapan şeyler: kısa küt burun, burun üstünde diş, dudak kıvrımı, yandaki kalın deri katları. Dördü de yasak.

## 5. Silah
İki kara demir diş ve alın levhası. Koşuda önce burun ve dişler değer.

## 6. Işık ve işaret
Göz çukuru hep karanlık ya da sönük gri nokta. Koşudan önceki 150 ms'lik donmada göz turkuaz parlar. Resimde ışık çizilmez. Göz ekranda yalnız 3–4 px: işaret küçük kalırsa parlama alın levhasının çatlağına da yayılabilir **[Ö]**.

## 7. Okunurluk
Süreler `tasarim.md` 8. bölümden. İlk sürümde tek hamle: koşarak dalma. 8 can.

| Aşama | ms | Duruş |
|---|---|---|
| Hazırlık | 550 | Kafa yere iner, ön ayakla iki kez eşeler, arkaya kül savurur |
| Donma + turkuaz | 150 | Gövde geriye çekilir, dikenler dikilir, göz parlar; yön kilitlenir |
| Koşu | en çok 600 | Gövde uzar, kafa önde, dört ayak yerden kesilen kareler |
| Toparlanma | 250 + 950 | Ön ayaklar açık kayar, sonra durup solur; böğrü açıkta |

- **Dash:** içinden geçilir. **Zıplama:** üstünden atlanır; dikenler vuruş alanının (28 birim) üstünde kalır ama hasar vermez, yoksa haksız görünür. **Parry:** kılıç dişlere çarpar, domuz önünde durur, 1.100 ms sersemler, çırak 12 birim geri kayar.
- Duvara çarparsa toparlanma 1.600 ms.

## 8. Katmanlar
Uzak bacaklar · gövde (kabuk) · kaburga · sırt dikenleri ve yele · yakın bacaklar · kafa · alın demiri · dişler · kuyruk · göz ışığı · kül efekti.
Dikenler ayrı olduğu için hazırlıkta dikilebilir; kafa ayrı olduğu için çeşitlerde değişir.

## 9. Aynı gövdeden türeyenler [Ö]
İlk sürümde yok. Sonra: omuz zırhlı iri domuz (ilk resimdeki omuz levhası buraya yarar).

## 10. Yapılmayacaklar
Şablondaki ortak liste. Ayrıca: burun üstünde hiçbir çıkıntı; baştan ayağa zırh; gerçekçi post ve et; küçük, sevimli yavru domuz oranı.

## 11. Üretim planı
> **BU BÖLÜMÜN YÖNTEMİ VE İSTEMİ GEÇERSİZ (19 Aralık):** kullanıcı elle hazırlanmış referans istemiyor; `referans/domuz_govde.png` kullanılmayacak. Domuz sırası gelince istem, Körmös'te tutan yola göre yeniden yazılacak. Kafa tarifi, bedel ve hareket tablosu geçerli.

Seedream 5 Lite (`bytedance-seedream-5-lite`), 16:9, 2K, adet 1: **106 kredi**. **Körmös onaylanmadan üretilmez.**

**Gergedan kafası referansta nasıl kalmaz:** `referans/domuz_govde.png`'de v2'nin kafası SİLİNDİ; yerinde D1'in düz gri karalaması var ve gövde istenen uzunlukta. Çapraz kemiklerin yeri de aynı yolla düz griyle kapatıldı. Model gergedanı göremez, yer ve oran için doğru kafayı görür. v1 ve v2 resimlerinin kendisi verilmez; "rhino" ve "horn" sözcükleri de istemde geçmez. İkinci referans onaylı Körmös'tür, yalnız kül ve demir için.
**En büyük risk:** kafanın düz gri karalama gibi bırakılması ya da gövdeye kötü bağlanması. İstem bunu açıkça söylüyor; yöntem bizde denenmedi.

**İstem** (image 1 = domuz_govde, image 2 = onaylı Körmös):

> Draw ONE single animal on a plain background: a huge, menacing WILD BOAR of war made of hardened ash, an enemy sprite for a 2D side-scrolling pixel-art game, seen exactly from the side, facing left.
>
> BODY: keep the body of image 1: the same long, low, massive shape, the same high powerful shoulders sloping down to the rump, the same row of big pale spines along the back, the same cracked ash crust, the same opening in the flank with curved pale ribs, the same thick legs with near-black hooves, the same small tail. Same pixel-art technique, pixel size and outline. The flat grey patch behind the front leg is also only a placeholder: draw closed, cracked ash crust there, like the rest of the body.
>
> HEAD: in image 1 the head is only a flat grey placeholder that shows the position, size and outline. Draw it fully, in the same cracked ash crust, shading and outline as the body, joined to the body by a thick neck without any seam. It is the head of a real Eurasian wild boar, Sus scrofa: a long, straight, powerful wedge; one straight line from the forehead down to the snout; it ends in a flat round snout disc with two nostrils; the top of the snout is smooth and bare. A long mouth line, a deep heavy jaw. Small, pointed, upright ears. The small eye sits high, close to the ear, a dark empty hollow. A mane of stiff pale bristles runs from behind the ears up to the first spines.
>
> TUSKS: exactly two thick, sharp tusks of near-black iron. They grow from the LOWER JAW, out of the side of the mouth, and curve upward beside the snout; the tips rise slightly above the line of the snout.
>
> IRON: one small near-black plate with hammer marks on the forehead. No other armour.
>
> POSE: heavy and threatening, ready to charge: front legs planted wide, shoulders tense, head low and pushed forward. All four legs separately visible.
>
> Image 2 is only a sample of the ash, the iron, the outline and the shading: both must look made by the same artist from the same material. Do not draw that figure, no person, no weapon, no chain.
>
> COLOUR: only neutral grey like dry cement, pale greyish bone and near-black iron. Solid, heavy, matt.
>
> FRAMING: the whole animal with all spines, tusks and the tail is inside the picture, about 80 percent of the picture width, empty space on all sides. The background is one completely flat, uniform, matte medium green (#3FA35B), also between the legs; no gradient, no ground line, no shadow, no particles, no green on the animal. No text, no frame, no second animal.

**Hareketler (kaba; 16:9 video bedeli bilinmiyor, 1:1 fiyatıyla hesaplandı):**

| Hareket | Zorunlu mu | Kaynak | Kredi |
|---|---|---|---|
| Yürüyüş (geri yürüme ters oynatılır) | evet | video 1 | ~1.629 |
| Eşeleme, koşu, kayarak duruş | evet | video 2 (5 sn) | ~2.036 |
| Sersemleme | evet | video 2'ye sığmazsa video 3 | 0–~1.629 |
| Dağılma, göz ışığı, kül tozu | evet | oyunda efekt | 0 |

Toplam yaklaşık 3.665–5.294. Diş atma sonra.
