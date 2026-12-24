# Koşu kolları: plan (24 Aralık 2026)

**En zayıf yanı:** kolu düzgün düzeltmenin yolu koşu videosunu baştan ürettirmek (3.705 kredi). Kullanıcının beğendiği bacak, gövde ve yüz de yeniden çizilir; aynı güzellikte çıkacağının güvencesi yok. Yeni video 8. bölümdeki ölçütleri geçmezse bugünkü koşu oyunda kalır.

**Kusur nerede:** videoda değil, benim çizdiğim gri mankende. Video mankenin kolunu birkaç derece farkla izledi. Mankende dirsek neredeyse kilitliydi, iki kol birbirinin aynasıydı ve el aynı ince çizgide gidip geliyordu. İstem de "bent arms" (bükülü kollar) diyordu.

## Karar bekleyen

1. **Önce kullanıcı bakar:** `demirci_kosu4_hedef.gif`. Üstte bugünkü koşu, ortada yeni kol, altta yeni kol + omuz ve göğüs. Üçü de tam oyun hızında. Soru: hangisi; kollar rahat ve canlı mı, yoksa fazla mı savruluyor? **Önerim alttaki.**
2. **Beğenirse tek üretim:** `bytedance-seedance-v2` (büyük model, bugünkü koşuyu üreten), 480p, 4 sn. 3.705 kredi, hazırlık en çok 28. Önerdiğim üst sınır 3.900. Hesapta 107.730 kredi var.

## 1. Ölçüm

Oyun hızında (tur 633 ms), oyunun uzaklığında (çırak ekranda 147 piksel). Üst kolda 0 derece aşağı, artı öne; dirsekte 180 derece dümdüz kol.

| | Bugün, oyunda | Yeni kol (ilk taslak) | Yeni kol + omuz (önerim) |
|---|---|---|---|
| Üst kolun salınımı | −68 … +31 (99°) | −70 … +49 (119°) | aynı |
| Dirsek | 64 … 95 (31°) | 66 … 138 (72°) | aynı |
| Dirseğin 100 dereceden açık olduğu kare (38'de) | 0 | 19 | 19 |
| **Elin bir turda aldığı yol** | 165 piksel | 226 | **229** |
| Elin yayı, en × boy | 56 × 47 piksel | 82 × 54 | 85 × 52 |
| El, ekranın bir karesinde | 0,6–6,4 piksel | 1,1–10,2 | 1,3–10,3 |
| **Omuz ileri geri** | 14–16 piksel | 18 | **22** |
| Omuz yukarı aşağı (mankende) | 0 | 0 | 4 piksel |
| Omuz koldan önce mi dönüyor | hayır, aynı anda | hayır, aynı anda | evet, 25 ms önce |

- **Omuz sabit değil, göğüs bugün de dönüyor.** Çırağın çiziminde kol arkadayken (14–24) göğüslük göğsün yarısını kaplıyor, kor görünüyor; kol öndeyken (33–6) üçte birine iniyor. Gri mankende bu okunmuyordu: gövde düz griydi, omuz düz bir çizgide ve kolla aynı anda kayıyordu. Yani donukluğun asıl nedeni dirsek; omuz ikinci sırada.
- Uzak kol da aynı: üst kol 102°, dirsek 30° (göründüğü 23 karede).
- El ve omzun yolu yan yana: `demirci_kosu4_el_yolu.png`.
- Ham videoyu ayrıca ölçmedim. Oyundaki kareler ondan yalnız küçültüldü, açı değişmez.

## 2. Benzer koşular ve gerçek koşucu

Oyun örnekleri büyütülmüş karelerden gözle ölçüldü, birkaç derece şaşabilir.

| | Üst kol | Dirsek |
|---|---|---|
| SLYNYRD, 8 karelik koşu dersi | −60 … +42 | önde 90–105, arkada 144–147 |
| İlk Prince of Persia (filmden çizilmiş koşu) | geride 20–55 | kapalı 74–80, arkada açık 117–125 |
| Katana ZERO (kılıç kında, eller boş) | geniş kol yeni örtüyor | ölçülemedi, örnek olmaz |
| 200 metre finalistleri | omuz 118–135 derece sallanıyor | 67–84 |

- **Ortak yan:** arkaya giden kolda dirsek 40–55 derece açılıyor. Bizde hiç açılmıyor.
- **Göğüs dönüşü, gerçekte:** uzun koşuda toplam 23–35 derece, hızlı koşuda her yana yaklaşık 23 derece. Çırağın boyunda omuz için 7–15 piksel eder. Yeni hedefte 22: yaklaşık 1,5 kat abartı, hızda okunsun diye.

## 3. Yeni hedef

- Bacak, kalça, baş, basışlar (6–14 ve 25–33) ve tur aynı. 86 karenin hepsinde kol ve omuz dışında fark 0; ayak tablosu geçerli kalır.
- **Kol:** arkaya giderken dirsek açılıyor, el kalçanın altından geçiyor. Öne gelirken dirsek kapanıyor, yumruk çenenin önüne çıkıyor.
- **Omuz ve göğüs:** yakın omuz kolla geri gidince göğüs bize dönüyor, öne gidince öteki yana. Dönüş okunsun diye mankene göğüslük çizildi. Omuz koldan 25 ms önce dönüyor: kolu gövde sürüklüyor. Basan ayağın omzu 2 piksel iniyor, öteki kalkıyor; omuz da küçük bir halka çiziyor.
- **Uçlarda takılma yok.** El en önde 36–0. karelerde, en arkada 17–18. karelerde yavaşlıyor ama karede 1,3–1,5 piksel ilerliyor (bugün 0,6–0,7). Duruş gibi okunan süre önde 50, arkada 33 ms. Ben de hareketli izleyemiyorum; bunu kareden ve sayıdan söylüyorum.
- **Zayıf yanı:** gri manken çırağın kendisi değil; kumaş, yüz ve çizgi inceliği bundan anlaşılmaz. Ortadaki ve alttaki taslağın farkı oyun hızında küçük; en çok göğsün dönüşünden belli oluyor.

Dosyalar: `demirci_kosu4_hedef.gif`, `_hedef_yavas.gif` (yalnız inceleme için), `_hedef_kareler.png`. İki satırlı ilk hâli `_hedef_v1*`. Betikler `tools/demirci_kosu4_manken.py`, `_hedef.py`, `_kol_olc.py`, `_el_yolu.py`.

## 4. Kabza, kor, kın ve kuşak

Aynı hesap bugünkü koşuda elin kabzayı örttüğü üç kareyi (13, 14, 27) doğru buldu; o yüzden aşağıdakilere güveniyorum. Kesin kareler videodan sonra yeniden ölçülür.

| | Bugün | Yeni hedef |
|---|---|---|
| Kabzayı yarıya yakın ya da daha çok örten kare | 13, 14, 27 | 9, 10 |
| Koru örten kare | 9 (0–5, 35–37) | 13 (0–5, 31–37) |

- **Damga işareti:** işaret kılıç katmanının kendi piksellerini boyuyor, öndeki kol onu kendiliğinden örtüyor; ek iş çıkmaz. `sword_pose` tablosunda 13, 14, 27 yerine yeni kareler komşularından doldurulur, `tools/check_damga.gd` içindeki `COVERED` listesi de ona göre değişir (Kodlama).
- **Kor** turda 70 ms daha az görünecek. Kolun öne uzamasının bedeli.
- **Bel bugün donuk değil:** kının ucu her adımda bir havalanıp iniyor (7 ve 17 piksel). Ayak basınca en yukarıda, gövde çöktükten 3–4 kare sonra en aşağıda. Kuşak ucu 1–3 kare arkadan geliyor ve 13 × 12 piksel geziyor. Yeni videoda aynısı istenir.
- **Kural:** kın ve kuşak adımla sallanır, kolla değil. El önlerinden geçer, dokunmaz; kının ağzında ya da kabzada durmaz. İstem bunu açıkça söylüyor (9. bölüm).

## 5. Yollar ve bedeller

"Kesin" olanlar bugün gerçek girdilerle `estimate_only` ile alındı; hiçbir şey üretilmedi. Video indirimi bitti, hepsi tam fiyat. Bedel süreye bağlı: omuzlu taslak aynı uzunlukta, fiyatı değişmez.

| Yol | Bedel | Görüşüm |
|---|---|---|
| **a. Koşu videosu yeniden, tek değişen kollar ve omuzlar.** `bytedance-seedance-v2`, 480p, 4 sn | **3.705, kesin** | **Önerim** |
| a. Aynısı, ucuz model `bytedance-seedance-v2-mini` | 1.853, kesin | Manken yöntemi bu modelde denenmedi. Tutmazsa üstüne büyük model gelir: 5.558 |
| a. Bugünkü koşu videosu da ikinci örnek olarak bağlı | 5.680, kesin | Eski kolları da örnek alır. Önermem |
| a. Daha yeni model `bytedance-seedance-v2.6` (en düşük 720p) | 13.937, kesin | Gereksiz pahalı |
| a. Daha ağır çekim (3,5 kat), 5 sn | yaklaşık 4.600, hesapla | Yalnız eller bulanık çıkarsa |
| b. Yalnız kol katmanları yeni videodan | 3.705 (aynı video gerekir) | Önermem, aşağıda |
| c. Kredisiz | 0 | Yok, aşağıda |

**a'da hareketi güvenceye alan ne?**
- **Manken.** Geçen sefer video hareketi sözden değil mankenden aldı: yakın kolda üst kol en çok 11, dirsek en çok 13 derece saptı. Kusur da böyle geçti, düzeltme de böyle geçer.
- **Tek değişken.** Model, resim, süre ve istemin gerisi aynı kalıyor.
- **İlk ve son kare verilemiyor:** bu modelde örnek video ile birlikte kullanılmıyor. Yerini geçen seferki gibi resim tutuyor; istem onu videonun ilk karesi diye tanıtıyor.
- **Yedek:** videoda iki tam tur var, temiz olanı alınır. Hiçbiri geçmezse bugünkü koşu kalır.

**b neden olmaz?** Kol ayrı katman, düzen izin veriyor. Ama:
- Bugünkü kolun altı düz renkle dolu. Kol başka yere gidince gömlekte ve önlükte leke açılır: karede ortalama en az 327, en çok 942 piksel (294 boyda). 38 karenin 10'unda leke 400 pikseli geçiyor.
- Omuz ve göğüs yeni; eski gövdeye uymaz. Kolu kaydırmak ya da gömleği yamamak gerekir, ikisi de yasak.
- Bedeli aynı.

**c neden yok?** Bugünkü 38 karenin hiçbirinde dirsek 100 dereceden açık değil. Kareleri yeniden zamanlamak bunu değiştirmez. Kolu kesip döndürmek yasaklanan yöntem.

## 6. Oyun hızı

- **Hareket hıza göre tasarlandı.** Elin yolu %39 uzadı. Kolun arkada ve önde birer net duruşu var, ara titreme yok.
- **Video gerçek tempoda üretilemez.** Video saniyede 24 kare veriyor; tura 15 çizim düşer, bugün 38. Her çizim ekranda 42 ms durur, basan ayak o sırada 22 piksel kayar (ölçütümüz 2). O yüzden ağır çekim (2,5 kat) kalıyor, onu kolların abartısı karşılıyor.
- **Riski:** el videoda bir karede daha çok yer değiştiriyor, bulanıklaşabilir. İsteme "eller de keskin" diye yazıldı. Yetmezse çare 3,5 kat ağır çekim.

## 7. Koşudan çıkış

Bir karede değişen bacak alanı, yüzde. Benim ölçümüm; Kodlama'nınkinden yüksek çıkıyor, karşılaştırma kendi içinde.

| | Eski koşu | Bugün |
|---|---|---|
| Frene | 64 | 76 |
| Vuruşa | 65 | 71 |
| Zıplamaya | 67 | 81 |
| Dash'e | 75 | 75 |

Koşunun kendi komşu kareleri arasında da 38.

- **Yeni kol videosu bunu değiştirmez**, bacaklar aynı.
- **Fren için kredisiz yarım çare (Kodlama yapar):** tuş bırakılınca gövde yaklaşık 65 ms daha gidiyor. Koşu o iki karede sürsün, en uygun anda iniş klibinin (0–4) en yakın çizimine geçilsin: 76 → 67. Bu çizimlerin bir kısmı derin çömelme; frende ağır durabilir, gözle bakmadım.
- **Vuruş ve zıplama bekletilmez**, tuş gecikir. Onların asıl çaresi kendi geçiş çizimleri.
- **Frenin kendi çizimi:** aynı videonun sonuna eklemek toplamı yaklaşık 4.640 yapar, ayrı video yaklaşık 2.930 (ikisi de hesapla). Şimdi önermiyorum: modelin kılavuzu videoda tek hareket istiyor, kol da tek değişken kalmalı.

## 8. Kabul ölçütleri

Karar oyun hızında, bugünküyle yan yana verilir.

| | Bugün | Hedef | Kabul |
|---|---|---|---|
| Dirseğin en açık hâli | 95° | 138° | en az 125° |
| Dirseğin 100 dereceden açık olduğu kare | 0 | 19 | en az 14 |
| Üst kolun salınımı | 99° | 119° | en az 108° |
| Elin bir turda aldığı yol | 165 piksel | 229 | en az 205 |
| Elin yayının eni | 56 piksel | 85 | en az 74 |
| Yakın omuz ileri geri | 16 piksel | 22 | en az 19 |
| Göğüslüğün göğüste kapladığı pay, kol arkada / önde | yarısı / üçte biri | daha çok / daha az | en az bugünkü kadar değişir |
| Bulanık elli kare | 1 | 0 | en çok 2, art arda değil |
| Kabza | tek | | tek, el tutmuyor |
| Bacak, ayak, uçuş, baş boyu | | | `demirci_kosu3_video_plani.md`, 1. tablodaki sınırlar aynen |

## 9. İstemde değişenler

Tam istem `../concepts/prompts.md`, son bölüm. Yalnız bunlar değişir:

- "the same arm swing" → **"the same wide, loose arm swing, the same turn of the shoulders and chest"**
- "the bent arms driving from the shoulders opposite to the legs" cümleden çıkar.
- "The far arm passes behind the body and is hidden by it" → **"The far arm is clearly visible behind the back when it swings back and in front of the chest when it swings forward; the body hides it only while it passes"**
- MOTION'dan sonra üç yeni paragraf:

> ARMS, exactly as the mannequin's: loose, wide, powerful swings from the shoulders, opposite to the legs, never stiff, never locked at one bend. The elbow works in every stride. Swinging back, the hand drops past the hip and the elbow opens, until the upper arm points back and the forearm hangs almost straight down behind the body. Swinging forward, the elbow folds tightly and the fist comes up in front of the chin. The hand draws a wide loop, low on the way back, high on the way forward; it never rests in front of the chest or at the waist. The far arm does the same half a stride later. Hands and forearms stay as sharp as the rest of the picture.

> SHOULDERS AND CHEST, exactly as the mannequin's: they turn with the arms, a moment before the hands follow. When the near arm is back, the near shoulder is pulled back, the chest opens toward the viewer and the leather bib is fully visible; the darker panel on the mannequin's chest is that bib. When the near arm is forward, the near shoulder leads, the chest turns away and the bib almost disappears. The head stays in strict profile and the hips do not turn.

> WAIST: the scabbard hangs loosely and bounces once with every step, a beat after the hip; the end of the sash follows another beat later. They swing with the steps, not with the arms. The near hand passes in front of the hilt and the sash without touching, holding or resting on them.

## 10. Kurala önerdiğim satırlar

`kut-karakter-hareketi` için; belgeye dokunmadım.

- Hareket tam oyun hızında ve 147 piksel boyda değerlendirilir. Yavaş hâli yalnız inceleme içindir.
- Az sayıda, iri ve net duruş tasarlanır; küçük ara salınım hızda titreme olur.
- Plana sayı yazılır: el, ayak, omuz ve kılıç ucu bir turda kaç piksel yol alıyor, eklem kaç derece açılıp kapanıyor.
- Döngüde el, ayak ve omuz halka çizer, aynı çizgide gidip gelmez. Kolu gövde sürükler: önce omuz, sonra dirsek, en son el.
- Video ağır çekim isteniyorsa manken ve istem o oranda abartılı kurulur.
- Manken videodan önce kullanıcıya gösterilir: mankendeki kusur videoya aynen geçiyor.

## 11. Onaydan sonra

Mankenin videosu yüklenir (renk etiketi BT.601) → bedel yeniden sorulur → tek çağrı → 8. bölümle kabul → çevirme, katman, boya, paket → Kodlama. Klip yine 38 kare, kök aynı; ayak ve kabza tabloları yeniden ölçülür. Harcama aynı gün `art_src/harcama.md`'ye.

## Kaynaklar

- [SLYNYRD, Pixelblog 8: koşu dersi](https://slynyrd.com/blog/2018/8/19/pixelblog-8-intro-to-animation)
- [Animation Obsessive: ilk Prince of Persia'nın filmden çizilen koşusu](https://animationobsessive.substack.com/p/how-the-little-guy-moved)
- [Katana ZERO, Steam sayfası](https://store.steampowered.com/app/460950)
- [SimpliFaster: hızlı koşuda kollar](https://simplifaster.com/articles/great-arms-race-sprinting/)
- [Ford ve arkadaşları, uzun koşuda göğüs dönüşü](https://pubmed.ncbi.nlm.nih.gov/23274608/)
- [Nagahara ve arkadaşları, hızlanan koşuda göğüs dönüşü](https://pubmed.ncbi.nlm.nih.gov/28462572/)
- [Pontzer ve arkadaşları, koşuda kolu gövde sürüklüyor](https://pubmed.ncbi.nlm.nih.gov/19181900/)
