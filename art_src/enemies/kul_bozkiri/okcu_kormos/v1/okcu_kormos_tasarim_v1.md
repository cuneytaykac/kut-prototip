# Okçu Körmös: tasarım taslağı 1 (22 Aralık 2026, kredisiz)

Şablon: `../SABLON_dusman_tasarim.md`. **[K]** kullanıcının kararı, **[Ş]** Şef'in aktardığı karar, **[Ö]** öneri, **[?]** açık. Üretim yapılmadı, kullanıcı görmedi.
Önizleme: `okcu_kormos/okcu_kormos_onizleme.png`. Katmanlar: `okcu_kormos/katman_{A,A_ger,B,B_ger}/`. Betikler: `tools/okcu_kormos.py hepsi`, `tools/okcu_kormos_sayfa.py`.

## 1. Kimlik
Okçu Körmös · Kül Bozkırı · atan **[Ş]**. Körmös'le aynı ordudan ölü bozkır savaşçısı. Aynı gövdeye yay takılınca Okçu Körmös olur (`design/story/dusman-gorunus-kul-bozkiri.md`, 101. satır).
- Ölülerin huzursuz ruhu ve Erlik'e bağlılık: kaynaklı (Körmös'le aynı).
- Ters kıvrımlı kısa yay, keçe börk, kaftan, belde okluk: bozkır giyimi, genel bilgi, kaynak açılmadı.

## 2. Tek cümle his
Dimdik duran, kaftanlı bir ölü okçu; geride bekliyor, seni gözüyle izliyor, yaklaşmazsan vuracak.

## 3. Siluet
| | Birim | Ekran px | Çizim px | Çırağa oran |
|---|---|---|---|---|
| Boy (börkün ucuna) | 43 | 172 | 344 | 1,17 |
| En, hazır duruş (yaydan okluğa) | 26 | 106 | 212 | – |
| En, gerili duruş (ok ucundan okluğa) | 40 | 161 | 322 | – |

- Gölgede ayırt eden iki biçim: **sivri börk** (Körmös'te kubbe ve tepe demiri) ve **ters kıvrımlı yay**. Üçüncüsü belin arkasından çıkan **ok tüyleri**.
- Körmös'ten farkı: balta yok, omuzluk ve kürk yaka yok, gövde kaftanla koyu. Körmös açık tenli ve geniş omuzlu; Okçu daha koyu ve daha dar okunur.
- **Zayıf yan:** bacaklar ve duruş Körmös'le aynı gövde. Bu yüzden "daha dik ve hafif" ancak üst gövdede okunuyor, ayaklar aynı genişlikte açık.

## 4. Beden ve malzeme
- Ten: Körmös v6'nın kül grisi teni, dokunulmadı (kollar ve bacaklar).
- Kaftan: soğuk koyu gri keçe, `#28 2C 33` → `#6E 74 7C` (6 ton). Zeminden (41, 46, 61) ayrılsın diye Körmös'ün kumaşından bir basamak açık. Sağa kavuşan yakası açık gri kenarlı. Etek dizin üstünde, yırtık uçlu.
- Kuşak, peştamal, bacak sargısı, çizme, kelepçe: Körmös'ten aynen.
- Yay: kara boynuz gövde, kemik uçlar, açık gri kiriş. Kahve yok.

## 5. Silah
Kısa, ters kıvrımlı bozkır yayı **[Ş]**: uçtan uca 200 px çizim (25 birim), boyunun yaklaşık %60'ı. Tutan el kabzada, kiriş arkada (okçuya dönük), uçlardaki kemik kulaklar öne açık.
- Hazır duruşta: yay ön elde dik, kiriş gevşek; ok okluğunda.
- Gerili duruşta: ön kol omuz hizasında öne uzanır, kiriş çene altına çekilir, ok bel değil göğüs hizasında.
- **[?] Bel hizası:** tarif "bel hizasında tek ok" diyor. Okun yerden yüksekliği gerili duruşta 30 birim; çırağın beli ~18 birim. Ok oyunda ayrı parça olduğu için yayın ucundan çıkıp aşağı eğik uçabilir, ya da gerili duruş bir basamak çömelmiş çizilir. Karar Şef'in.

## 6. Işık ve işaret
Göz, Körmös'le aynı yer ve aynı katman (`goz_isik`). Durağanda sönük, gerilirken turkuaz. Okun ucuna ayrıca turkuaz parıltı oyunda eklenebilir **[Ö]**; çizime konmadı.

## 7. Okunurluk
Süreler `design/oynanis/tasarim.md`'den gelecek; henüz yazılmadı.

| Aşama | Duruş |
|---|---|
| Bekleme | Hazır: yay aşağıda, dik |
| Hazırlık + işaret | Gerili: kol öne uzanır, kiriş çenede, göz turkuaz. Bekleme duruşundan gölgede açıkça farklı (yatay kol ve yay) |
| Atış | Kiriş öne döner, ok ayrı parça olarak çıkar |
| Toparlanma (ceza anı) | Yay iner, el okluğa gider: yanına girilirse açık |

## 8. Katmanlar
Arkadan öne. Hazır duruş: `ok` (okluktaki oklar), `sadak`, `beden`, `kaftan`, `giyim`, `bas`, `yay`, `eller`, `goz_isik`.
Gerili duruş: `sadak`, `beden`, `yay`, `yay_kolu`, `kaftan`, `giyim`, `bas`, `ok`, `ceken_kol`, `eller`, `goz_isik`.
Katmanlar üst üste gelince birleşik resimle birebir aynı (betik denetledi). Tuval ve zemin Körmös v6 ile aynı: 539×411, ayak 371. satırda.

## 9. Seçenekler
- **A (önerim):** sivri keçe börk, arkasında enseyi örten kulaklık. Gölgede Körmös'ün kubbe miğferinden en çok ayrılan baş. Bozkır okçusu olarak okunuyor.
- **B:** bütünü kürk, yuvarlak kalpak. Daha yumuşak; gölgede yuvarlak kalıyor, Körmös'e yakın. Kürk Baş Körmös'e saklandığı için de A daha uygun.
- Gövde, kaftan, yay ve okluk ikisinde aynı.

## 10. Yapılmayacaklar
Ortak listeye ek:
- Okluğu sırta koymak: tahta gibi kare kaldı. Belde, arkaya yatık okluk daha iyi okundu.
- Yayı ince çizgi çizmek: 147 px'de kayboldu. Kol 5–7 px çizimde kalın olmalı.
- Sivri börkün ucunu bükmek: cüce şapkası gibi durdu.

## 11. Üretim planı ve inandırıcı durmayan yerler

**Yerelde yapıştırma gibi duranlar (gizlenmedi):**
- **Gerili duruşun kolları:** yay kolu, Körmös'ün sarkan kolu döndürülerek konuldu. Dokusu döndürmeden ötürü kırık ve lekeli, omuza bağlandığı yer kaftanın kenarıyla örtülü. Çeken kol, Körmös'ün bükük ön kolu; dirsek omzun arkasına giriyor, üst kol görünmüyor. Ekran boyunda okunuyor, yakından el yapımı belli.
- **Kaftan:** gövdenin kas gölgesi kumaşa geçti, yakından boyalı ten gibi duruyor.
- **Bacaklar ve duruş:** Körmös'le aynı. Daha hafif bir okçu ayrı gövde ister.
- **Ok yüksekliği:** bkz. 5. bölüm.

**Hareketler:**

| Hareket | Zorunlu mu | Kaynak | Kredi |
|---|---|---|---|
| Boşta durma | Evet | Hazır duruş, Körmös'teki gibi yumuşak eğme | 0 |
| Darbe, sersemleme | Evet | Hazır duruş, geriye eğme | 0 |
| Ölüm | Evet | Darbe karesi + kodla küle dönüş (`AshDissolve`) | 0 |
| Atış: hazır → gerili → bırakış | Evet | İki anahtar duruş yerelde var; ara kareler yerelde kolu döndürerek kurulursa kâğıt bebek gibi durur. **Temiz gerili duruş için tek resim önerim:** Seedream 5 Lite, bu taslaktan yazılmış istemle | 106 |
| Atışın akan hâli | Hayır | Video; kalan kredinin hemen hepsi | ~1.631 |
| Yürüyüş | **[?]** | Körmös'ün yürüyüş kareleri baltalı, kullanılamaz. Ya okçu yürümez (yerinde durur, geri sekme ya da uzak yerleşim), ya da video ister | 0 ya da ~1.631 |

**Öneri:** okçu yürümesin; rolü "arkada duran". Atışı iki yerel duruşla ve ayrı ok parçasıyla kur; görünüş onaylanırsa temiz gerili duruş için tek Seedream resmi iste. Video, kredi yenilenince (17 Ocak 2027) düşünülsün.
