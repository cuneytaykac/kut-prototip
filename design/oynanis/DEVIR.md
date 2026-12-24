# Devir notu: oynanış tasarımı (24 Aralık 2026)

Bu sohbet temizlendikten sonra yalnız bu notla devam edilebilsin diye yazıldı. Ayrıntı belgelerde; burada yalnız yol gösterilir.

## 1. Görev ve alan

- Şef'in alt oturumusun. İşi Şef verir; kullanıcıya gidecek soru ve bitti raporu Şef'e gider. Şef: `local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0` ("Şef: Proje yönetimi").
- İş: oynanış tasarımını yazmak ve güncel tutmak. Kod, sahne, çizim bu oturumun işi değil.
- **Dosya alanı yalnız `design/oynanis/`.** Başka dosyalar okunur, yazılmaz.
- Proje: Kut. Godot 4.8, 2D yandan aksiyon roguelite, Türk mitolojisi, tek geliştirici, dal `kut`. Aynı klasörde başka oturumlar da çalışır.

## 2. Geçerli belgeler

| Dosya | Ne |
|---|---|
| `design/oynanis/tasarim.md` | Oynanış tasarımı, 8. sürüm. Başında Kavramlar sözlüğü (kullanıcı "ben tekrar sormayayım" diye istedi; düzen değişince güncelle). Dövüş tarifi 8. bölümde; ısı Ek A'da, eski fikirler Ek B'de |
| `design/oynanis/kararlar.md` | Kararlar, kullanıcının sözleri, geri alınanlar (GEÇERSİZ işaretli), açıklar |
| `design/oynanis/damga-hareket-arastirma.md` | Her harekete ayrı Damga araştırması; öneri, onaysız |
| `damga-fikirleri.md`, `kombo-fikirleri.md`, `totem-fikirleri.md` | 22 Aralık araştırmaları. Damga listesi onaysız; zincir ve üç Totem kararlar.md, 14. kararda |
| `design/story/senaryo.md` | Geçerli tek hikâye. `story/eski/` yalnız geçmiş |
| `design/story/dusman-gorunus-kul-bozkiri.md` | Körmös ve Kül Domuzu'nun görünüşü |
| `design/acik-konular/` | Karar bekleyen konular (OKU.md liste, kurt.md araştırma) |
| `design/kod/DEVIR.md` | Oyunda bugün olan hareketler ve sayılar |
| `design/yol-haritasi.md` | Genel durum; başka sohbet tutar |

Çırağın vuruş sayıları: `data/player_combo.tres`, `player_heavy.tres`, `player_air_attack.tres`, `player_slam.tres`. Oyunda olanı belgeden değil buradan doğrula.

## 3. Kurallar

- Kullanıcı istemedikçe commit yok; stash, reset, dal değiştirme yok. Kredi harcama. Notion'a yazma. Kendi başına yeni iş ya da oturum açma. Açık programları kapatma.
- Ortak derleme ve testi Şef'ten sıra almadan çalıştırma.
- Görünüş ve ürün davranışı kararı kullanıcının. Şef'in ya da başka oturumun sözü kullanıcı onayı sayılmaz; onaylıyı ve öneriyi belgede ayrı işaretle. Çelişki bulursan değiştirme, raporla.
- Yanıtlar Türkçe, sade, kısa; önce sonuç. Yeni sistemi önce bir **koşu örneğiyle** anlat.
- Ölçüt **akıcılık ve his**: hiçbir hareket oyuncuyu yerinde bekletmez.
- Oyuncuyu kendiliğinden cezalandıran sistem yok. Kalkan ve blok yok, **parry VAR** (silahla). Davul yok. "Rün" denmez, **Damga** denir.
- Fikirleri bugünkü içerik azlığına göre eleme; oyunu küçültmeyi önerme.

## 4. Onaylı kararlar

**17–18 Aralık**
- Eğilme ve kayma var; ikisi de henüz yapılmadı.
- Kahraman demirci çırağı, ana düşman Erlik Han.
- Silah ağacı var, silah kapma yok. Koşuya ocakta seçilen tek silahla inilir.
- Ceza göstergesi yok; isteğe bağlı Erlik teklifleri var.
- Demir kalıcı, Kıvılcım koşuluk; üçüncü birim yok. Oba yalnız hikâye. İyeler kalktı, şifa Od Ana'nın közünden.
- Kalkan ve blok kalktı. Dash'in ödülü yok.

**19 Aralık**
- Isı (ısıt, döv, su ver) rafta.
- Silahlar küçük: silaha özel olan yalnız yerdeki kombo ve ağır vuruş.
- Damga harekete takılır (yuvalar 21 Aralık'ta üçe indi, aşağıda). Aynı boydan ikisi güçlenir, farklı boylar birleşir.
- Boylar: Gün ateş, Gök şimşek, Deniz don.
- Beş bölge: Kül Bozkırı, Kemik Ormanı, Kara Irmak, Ruhlar Yurdu, Demir Saray. Prototip yalnız ilki.
- Kadro: Körmös, Kül Domuzu, Kül Kuşu (ad taslak), Okçu Körmös, elit Baş Körmös, boss Aldaçı (yerde başlar, canı yarılanınca havalanır, körmös çağırır).
- **Parry var** ("parry kalkmadı [...] o olucak"). Silahla yapılması Şef'in çıkarımı.
- Şef kararları: açılıştaki körmösler 4 can, ötekiler 6; ilk sürümde her düşman tek hamle (Körmös kazma, Kül Domuzu koşu).
- **Körmös'ün silahı balta:** görünüş onayı `tasarim.md`'ye işlendi (ölü bozkır savaşçısı, gözleri turkuaz yanar, vurulunca kül püskürür); bu notta "kazma" geçen yerler baltadır, sayılar aynı.
- Kurt düşman değil. Dash'teki renk boyaması kapalı.

**21 Aralık** (kararlar.md, 11. ve 12. karar)
- Damga üç yuva: kombo, ağır vuruş, dash. İlk sürüm 9 Damga. Yere çakış sonraya. ("Q'ya Damga yok" GEÇERSİZ, 22 Aralık.)
- **Damga KALICI:** bulununca kalır, her ateşte bedava değişir (16. karar). (Aynı gün önce "ölünce silinir" yazılmıştı; GEÇERSİZ, başlangıç Damgası da.)
- **Totem koşuluk:** ocakta rastgele üçten biri, ölünce gider. Oyunda 6 tane var.
- **Töz kalktı.**
- Harita sabit değil, geriye dönülür. Nasıl kurulacağı açık.

**22 Aralık** (kararlar.md, 13. karar)
- **Ustalık:** çırağın seviyesi, 5 basamak, demirle her ateşte, kalıcı, bütün silahlara işler; bölge başına bir, sonraki için boss yenilmeli.
- Ölünce açılan son bölgenin başından inilir. Düşman yalnız bölgeye göre ve oyuncudan yavaş güçlenir.
- Damga hasarı ustalıkla büyür, boss da tutuşur. Totem güçlü olmalı. Kıvılcım kalıcı bir şey yükseltmez.
- Reddedilen: cevher, koşuluk kılıç kademesi, 10 seviye, silah başına seviye.
- **14. karar:** kombo zinciri ve ağır vuruşun yeni hazırlığı ana oyunda. Denenecek Totemler: Yel Adımı, Örs, en son Kül Sureti; koşuda en çok üç.
- **15. karar:** ocak menü değil, ışığın bittiği yer; seçimler kılıçla ([ocak-tasarimi.md](ocak-tasarimi.md); yerleşim ve sayılar öneri).
- **16. karar, ateş kuralı:** Damga ve ustalık üç ateşte de değişir; silah yalnız evde; Totem evde bedava, ara ocakta kıvılcımla. Yoldaki ateşi kılıç yakar, evdeki hep yanar (Şef'in yorumu); kıvılcım yalnız ara ocakta harcanır; ışık güvenli, dışında düşman bekler (denenmedi).
- Bölge ocağı, bekçi boss ve kül oyması Şef'in seçimi; kullanıcı onayı yok.

## 5. Öneri kalanlar (19–22 Aralık, onay yok, oyunda denenmedi)

- Ustalık sayıları: hasar +%25, düşman canı +%15 (önerimiz %20), fiyat 10 ve 30'ar, seviyeyle gelen dal. İlk deneme: 1. seviye ve üç Totem.
- Her harekete ayrı Damga (kullanıcının isteği); Ateş, Deprem, Serap, Gök Gürültüsü listesi onaysız.
- Prototip hedefi: 3 silah, 3 boy, 9 Damga.
- Damganın kaynağı (güç odası, elit, boss); Totemlerin Damgayla birleşmesi ve eskilerin yenilenmesi; Erlik tekliflerinde Totem; hasar yüzdesi veren Damga olmaması, işaretin kılıçta görünmesi.
- **Kül Bozkırı'nın akışı (şimdilik; kullanıcı "olabilir" dedi, kesin onay değil):** beş durak, sıra sabit, odalar değişir; tasarim.md, 9. bölüm. Dağın kapısı Demir Saray'a alındı, senaryonun açılışı buna uyduruldu.
- 9 Damganın ve 6 çiftin etkileri; kılıcın 5 dalı; Erlik tekliflerinin içeriği; ekonominin bütün sayıları.
- Parry'nin sayıları (tasarim.md, 4. bölüm): 200 ms pencere, 1.900 ms sersemlik, ödül yalnız açıklık. Ayrı tuş (Q) ve sert his KESİN (kullanıcı, 20 Aralık).
- İşaret rengi: turkuaz = dash geçer ve parry karşılar, mor = ikisi de yetmez.
- Boss kuralları, Aldaçı'nın hamleleri, düşman kaçış tablosu.
- Dövüş tarifi: Körmös (6 can, kazma), Kül Domuzu (8 can, koşu); ikisi de karşılanır. Yer süpürme ve diş "sonra" diye duruyor.

## 6. Kullanıcının beğendikleri ve reddettikleri

Sözlerin çoğunu Şef aktardı.

| Beğendi, istedi | Sözü |
|---|---|
| His her şeyden önce | "asıl önemli olan oynanış mekanikleri ve hissiyattı olacak" |
| İleriye dönük düşünmek | "bu prototip ben çeşitlilik saglaytacagım" |
| Silah ağacı | "silah kapma yerine silahlarımı geliştirebilecegim bir tree olsa" |
| Parry | "parry kalkmadı, kim dedi kalktı diye [...] o olucak" |
| Akıcılık | "akıcılık önemli bu arada" |
| Erlik teklifleri | "erlik teklifleri" |
| Damga adı | "DAmga olabilir tamam" |
| Boylar ve kadro | "Olsun", "bunlar iyi olsun" |

| Reddetti, geri aldı | Sözü |
|---|---|
| Kendiliğinden ceza | "oyuncuyu neden cazalşndırıyoruz, zorluk neden buna baglı" |
| Kalkan | "kalkan olmasın ya, vazgeçtim" |
| Kaçışa ödül | "herşeyde de kullanıcıyı ödüllendirmek bilemedim" |
| Isı | "bana tam geçmedi" (önce "bu tamam güzel" demişti) |
| Düşmana damga basma hareketi | "O da baştan düşünülsün" |
| Dash'e ya da vuruşa kurt efekti (Kurt Tözü) | "saçma" |

## 7. Açık sorular

Yanıt bekleyenler:
1. (Yanıtlandı, 20 Aralık: parry ayrı tuşla, Q, bütün düşmanlarda sert.)
2. Her harekete ayrı Damga: ilk dörtlü ve ateş izinin yeri (parry sorusu 22 Aralık'ta yeniden açıldı).
3. (Yanıtlandı, 22 Aralık: Damga ve ustalık her ateşte değişir.)
4. (Yanıtlandı, 22 Aralık: en çok üç.)
5. Damga demir ister mi, yoksa bulunması yeter mi?
6. Boss yenilince koşu sonraki bölgeye sürüyor mu?
7. Düşman canı bölge başına %15 mi, %20 mi?

Ötekiler: güç odası (sonra konuşulacak; kararlar.md, Açık), haritanın kurulması, kurdun yeri, ikinci ve üçüncü silah (çekiç aday), ısının geri gelip gelmeyeceği, damganın görünen adı, sondan sonra oyun, Kül Kuşu'nun adı.

## 8. Sırada

**20 Aralık (Şef'in eki):** Körmös oyunda (yalnız test odası) ve kullanıcı kabul etti: 6 can, 60 birim/sn, hamle arası 200 ms, yalnız balta. Yer süpürme eklenmeyecek ("şimdilik tek vurus kalsın"); dövüş tekdüze gelirse ilk aday o. Parry ve Körmös ana oyunda: Q, sert (kullanıcı seçti). Kül Domuzu 21 Aralık'tan beri ana oyunda (ilk Q demirini kırar). Geçerli sayılar `data/enemies/kormos.tres` ve `tasarim.md`.

**Son durum 9. bölümde (24 Aralık).** Şef'in yeni işini bekle. Yanıtlar gelirse önce `kararlar.md`, sonra `tasarim.md` güncellenir.

Şef'in 19 Aralık akşamı eki (parry, 4 can, tek hamle) üç belgeye de işlendi. `senaryo.md`'de artık parry de yazıyor.

## 9. 24 Aralık: düşman karşılık versin

Raporlar depoda değil, ortak not klasöründe: `C:\Users\User\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0\`

| Dosya | Ne |
|---|---|
| `dusman_karsilik/rapor.md`, `rapor_2.md`, `kod_tarifi_2.md` | Düşman vuruşa nasıl karşılık verir; "sert düşman" buradan çıktı |
| `dusman_parry/arastirma.md` | Düşman oyuncuyu parry'lesin mi; öneri: odada tek savunan (Baş Körmös) |
| `tek_kormos/oneri.md` | Tek Körmös ve üst üste binme ölçümü, tek birleşik öneri. Betikler `araclar/` içinde |
| `dusman_parry/is_tarifi.md` | Parry denemesinin Kodlama'ya verilecek tarifi |

**Kullanıcı kararı (Şef aktardı, 24 Aralık):** sert düşman oyunun kendi hâli, balta parlaması tamam. Sıra: önce düşmanın oyuncuyu parry'lemesi, sonra ağır vuruş için işaret.

**Öneri, onay yok, oyunda denenmedi:**
- Omuz mesafesi: iç içe giren Körmös'lerden dıştaki yana kayar. Savunandan önce yapılmalı.
- Savunan Körmös: 3. odanın son dalgasında bir tane, 60 can, bir omuz demiri, tuş 0. 84 can acemiyi öldürdü.
- Kalkmış baltaya yarım hasar ve değişen balta süresi ölçülüp elendi.

**Karar (24 Aralık gece, Şef aktardı):** savunan Körmös kalıcı, yukarıdaki "onay yok" onun için geçersiz; omuz demirini Q da kırar, `tasarim.md` 216. satıra yazıldı. Kodu Kodlama yapıyor.

**Sırada:** Şef tarifi Kodlama'ya verirse sonucu beklemek; ardından ağır vuruş işareti. Şef'in gözlemlerinden "ilk Körmös kenarda bekleyip arkaya iniyor" incelenmedi.

**Ölçerken:** asıl projede değil kopyada; Godot'nun her çağrısına, içe aktarma dahil, ayrı `APPDATA` ver.
