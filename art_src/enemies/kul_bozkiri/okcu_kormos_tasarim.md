# Okçu Körmös: tasarım taslağı 2, ayakta duruş v3 (22 Aralık 2026, kredisiz)

Şablon: `../SABLON_dusman_tasarim.md`. **[K]** kullanıcının kararı, **[Ş]** Şef'in aktardığı karar, **[Ö]** öneri, **[?]** açık. Üretim yapılmadı.
- **Ayakta duruş v3 (geçerli, üretim referansı):**
  - önizleme: `okcu_kormos/okcu_kormos_v3_onizleme.png`;
  - resim: `okcu_v3_hazir.png`;
  - katmanlar: `katman_v3_hazir/`;
  - referans: `uretim_ref_v3_hazir.png`;
  - betikler: `tools/okcu_kormos_v3.py`, `tools/okcu_kormos_sayfa_v3.py`.

  Kullanıcı v2'yi gördü ve üç düzeltmeyi onayladı. Beden Körmös'ten kopyalanmadı, elle kuruldu: oran ve gölge doğru, ayrıntı sade.
- v2 önizleme (ok çekme ve diz çökme kaba pozları hâlâ buradan): `okcu_kormos/okcu_kormos_v2_onizleme.png`.
- Üretim hazırlığı: `okcu_kormos/okcu_kormos_uretim_hazirligi.md`.
- Katmanlar: `okcu_kormos/katman_v2_{1_hazir,2_ok_cekme,3_diz_gerili}/`.
- Betikler: `tools/okcu_kormos_v2.py`, `tools/okcu_kormos_sayfa_v2.py`.
- Taslak 1 (kaftan, sadak, A/B başlar) ve eski not `okcu_kormos/v1/` altında, `_v1` adıyla saklı.

## 1. Kimlik
Okçu Körmös · Kül Bozkırı · sıradan düşman, atan **[K]**. Körmös'le aynı ordunun ölü askeri **[K]**: baltalının yanında "ne alaka" dedirtmemeli. Rol (`design/oynanis/tasarim.md` §7): uzaktan bel hizasında tek ok atar, arası uzun, yanına girilince zayıf.
- Ters kıvrımlı kısa yay, keçe börk: bozkır giyimi, genel bilgi, kaynak açılmadı.
- Sırta saplı oklar: uydurma; okçunun ok taşıdığı yer kendi yaraları.

## 2. Tek cümle his
Sırtı eski oklarla dolu, ince ve dimdik bir ölü okçu; okunu kendi yarasından çekip diz çöker ve gerer.

## 3. Siluet
| | Birim | Ekran px | Çizim px | Çırağa oran |
|---|---|---|---|---|
| Boy, ayakta (börkün ucuna) | 42 | 170 | 339 | 1,15 |
| En, ayakta (yaydan oka) | 25 | 100 | 199 | – |
| Boy, diz çökmüş | 32 | 130 | 259 | 0,88 |
| Ok yüksekliği, diz çökmüş | 19,6 | 78 | 157 | çırağın beli **[K]** |

**Gölgede ayırt edenler:**
- sivri börk (Körmös'te yuvarlak miğfer);
- dik ters kıvrımlı yay (Körmös'te yatay balta);
- omuzdan ve sırttan üç ayrı yöne çıkan ok;
- daha dar omuz.

**Aynı kalanlar (aynı ordu) [K]:**
- kül grisi ten;
- yüz ve sarkık bıyık;
- mavi kuşak ve peştamal;
- sargılı bacaklar;
- kelepçe ve kopuk zincir;
- çapraz kayış (artık omzun üstünden arkaya geçiyor).

## 4. Beden ve malzeme
**Beden (v3) [K]:**
- belirgin ince ve uzun: omuz eni 80 px, baltalının (113) %71'i;
- küçük göğüs kası, kaburga ve köprücük kemiği görünür;
- ince, sert kol ve bacak;
- ayaklar yakın, bacaklar neredeyse düz, gövde dik;
- yay eli önde aşağıda, boştaki el açık ve gevşek;
- kuru, sert, dimdik bir savaşçı; hastalıklı ya da acınası değil.

Kaftan yok, göğüs ve omuzlar çıplak **[K]**. Bacakta açık renk şalvar, dizden aşağısı sargılı.

v2'nin bedeni baltalının daraltılmış hâliydi; reddedildi.

**Börk (v3) [K]:** kenar yumuşak kıvrık keçe, alnın üstünde; iki göz çukuru tam açık (turkuaz göz saldırı uyarısıdır). Ucu hafif arkaya kıvrık, kulaklık enseye iner. Büyücü ya da kovboy şapkası gibi okunmamalı. Renk: koyu keçe, `#23 26 2C` → `#5A 5F 67` (5 ton). Üstüne iri taneli leke dokusu, bir dikiş, kıvrık keçe kenar, enseyi örten keçe kulaklık. Kürk yok; kürk Baş Körmös'e saklı.

**Oklar:**
- gövde soluk gri (100, 104, 108), tüy kemik grisi;
- ucu etin içinde, saplandığı yerde kuru çatlak;
- kan yok **[K]**;
- ok çekilince kül dökülür; efekt ayrı, resme konmaz **[K]**.

## 5. Silah
Kısa ters kıvrımlı bozkır yayı **[K]**:
- uçtan uca 200 px çizim (25 birim);
- kara boynuz gövde, öne kıvrık kemik uçlar, açık gri kiriş.

Sadak yok **[K]**. Oklar omuz başında ve sırtta saplı: üç tane, seyrek, ayrı yönlere (26°, 70°, 100°), domuzun dikenleri gibi yelpaze değil. Atacağı oku oradan çeker.

## 6. Işık ve işaret
Göz, Körmös'le aynı yer ve aynı ayrı katman (`goz_isik`). Ayakta sönük, diz çöküp gerince turkuaz **[K]**. Börk gözü örtmez.

**Ses [K]:** ok ıslık çalarak gelir. Bu yalnız sestir: resimde iz, çizgi ya da parıltı yok.

## 7. Okunurluk
Süreler `design/oynanis/tasarim.md`'den gelecek.

| Aşama | Duruş |
|---|---|
| Bekleme | 1: ayakta, yay aşağıda dik |
| Hazırlık | 2: elini omzuna atar, oku çeker (kül efekti) |
| İşaret | 3: diz çöker, yay gerili, göz turkuaz. Gölgesi ayakta duruştan apayrı (alçak ve yatay) |
| Atış | Kiriş düzelir, ok ayrı parça olarak bel hizasında uçar; ok ıslık çalar (yalnız ses) |
| Toparlanma (ceza anı) | Diz çökük kalır, sonra kalkar: yanına girilirse açık |

## 8. Katmanlar
Arkadan öne. Hepsinde tuval ve zemin Körmös v6 ile aynı: 539×411, ayak 371. satırda.
- **Ayakta v3 (geçerli):** `oklar_arka`, `uzak_kol`, `beden`, `giyim`, `oklar_on`, `bas`, `yay`, `yakin_kol`, `eller`, `goz_isik`.
- **1 hazır (v2, eski):** `oklar_arka`, `beden`, `giyim`, `oklar_on`, `bas`, `yay`, `eller`, `goz_isik`.
- **2 ok çekme:** `oklar_arka`, `uzak_kol`, `beden`, `giyim`, `bas`, `yay`, `eller`, `cekilen_ok`, `uzak_yumruk`, `goz_isik`.
- **3 diz gerili:** `oklar_arka`, `arka_bacak`, `cekme_kolu`, `govde`, `on_bacak`, `oklar_on`, `bas`, `yay`, `ok`, `yay_kolu`, `eller`, `goz_isik`.

Katmanlar üst üste gelince birleşik resimle birebir aynı (betik denetledi).

## 9. Türeyenler
Baş Körmös: daha iri gövde, ağır zırh, pul zırh, kürk pelerin, boynuz. Hiçbiri okçuda yok.

## 10. Yapılmayacaklar
Ortak listeye ek:
- kaftan (v1'de yarı saydam, boyalı ten gibi durdu);
- sadak;
- kürk;
- kanlı ok;
- dikenli yelpaze gibi dizilmiş ok;
- yürüme ([Ö] okçu yürümez).

## 11. Üretim planı ve inandırıcı durmayan yerler

**Yerelde inandırıcı durmayanlar (gizlenmedi):**
- **2 ve 3 kaba poz taslağı.** Kollar ve diz çöken bacaklar elle çizilmiş düz silindirler. Önizlemede dört düz tonla gösterildi, bitmiş resim sanılmasın diye. Oyuna girmez; yalnız duruşu ve ok yüksekliğini sınar.
- **3'te gövde kenarı:** kollar kesilince göğsün sol kenarı ve sağ omuzun altında kırık kalıntı var.
- **v3 ayakta:**
  - kollar ve bacaklar düz boru gibi, kas hacmi yok;
  - gövde dört düz tonla gölgeli;
  - eller ve çizmeler kaba;
  - beden tahta kukla gibi sert duruyor.

  Oran, en ve duruş doğru; yüzeyi üretim düzeltir. Baltalıya artık benzemiyor (gölge satırında ayrı bir biçim).
- **v2 ayakta (eski):** baltalının bedeni sütun atlatılarak daraltıldı; bacaklar baltalıyla aynı. Bu yüzden v3 yapıldı.

**Üretim:** önerim 3 Seedream 5 Lite resmi (318 kredi), en az 2 (212). Referanslar, istemler, kabul ve ret ölçütleri, hangi hareketin hangi resimden kredisiz çıktığı `okcu_kormos/okcu_kormos_uretim_hazirligi.md`'de.
