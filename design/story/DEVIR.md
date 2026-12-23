# Devir notu: senaryo alt oturumu

Son güncelleme: 22 Aralık 2026. Önce bunu, sonra [senaryo.md](senaryo.md) dosyasını oku.

## 1. Görev ve dosya alanı

- **Görev:** Oyunun hikâye metni, mitoloji okuması ve düşmanların yazılı görünüş tarifi.
- **Yazdığım tek yer:** `design/story/`. Kod, sahne, `art_src/`, `design/oynanis/`, `design/gap/`, `design/yol-haritasi.md`, Notion ve hafıza dosyaları benim değil; oralarda düzeltilecek bir şey görürsem Şef'e yol ve satır numarasıyla bildiririm.
- **İş veren:** "Şef: Proje yönetimi" oturumu (`local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0`). Rapor ve kullanıcıya gidecek soru `SendMessage` ile ona gider.

## 2. Geçerli dosyalar

| Dosya | Ne |
|---|---|
| [senaryo.md](senaryo.md) | Geçerli tek hikâye metni (eski adı hikaye-demirci.md) |
| [dusman-gorunus-kul-bozkiri.md](dusman-gorunus-kul-bozkiri.md) | Kül Domuzu ve Körmös'ün görünüşü, ortak renk ve malzeme dili, kara ve aru körmös kaynakları, dört hayvanın mitolojideki yeri |
| [dusman-kadrosu-bolgeler.md](dusman-kadrosu-bolgeler.md) | Öteki dört bölgenin kadrosu (22 Aralık, öneri): bölge başına görünüş dili, 3 sıradan + 1 elit, elenenler |
| [dusman-kaynak-kormos-cesitleri.md](dusman-kaynak-kormos-cesitleri.md) | Körmös çeşitleri ve akraba ruhlar (Altay, Teleüt, Yakut, Hakas, Şor, Tuva): kaynak durumu, beş bölgeye 24 düşmanlık öneri havuzu, kaynakta körmösün görünüşü ve katı savaşçı bedene uyan ayrıntılar |
| [eski/](eski/OKU.md) | Geçersiz yedi eski sürüm; içerikleri değiştirilmez, silinmez |

## 3. Çalışma kuralları

- Alt oturumum: yalnız verilen işi yaparım, rapor kısa, sonra dururum. Commit, görsel üretim, kredi harcama yok. Ortak derleme ve test Şef'ten sıra almadan çalışmaz. Dal değiştirme, stash, reset yok.
- Her mitoloji iddiası **kaynaklı**, **genel bilgi** ya da **uydurma** diye ayrılır. Uyarlama da açıkça yazılır. Ezbere kaynak yok; ulaşamadığımı yazarım.
- Web aramasına proje ya da kullanıcı bilgisi girmez.
- Önce koşu örneği: yeni fikir, oyunda nasıl yaşanacağını gösteren kısa bir koşuyla anlatılır. Oynanış önce, hikâye kısa.
- Türkçe, sade, sonuç başta.
- **Kullanılmayanlar:** davul (hiçbir biçimde), kalkan ve blok (PARRY KULLANILIR: kullanıcı 19 Aralık "parry kalkmadı, o olacak"), Töz (21 Aralık'ta kalktı), "rün" sözcüğü (Damga denir), Ergenekon adı (Türk mü Moğol mu tartışmalı), yeraltında iye, silah kapma.
- Yeni tasarım modüler olur ve altı tasarım kuralına uyar (hafızada: `tasarim-kurallari.md`).

## 4. Kararlar

**Onaylı, 18 Aralık:**
- Demirci çırağı hikâyesi oyunun temeli; ana düşman doğrudan Erlik Han. Erlik düz kötü değil, alacaklı yargıç; öldürülmez.
- Yükseltme cezalandırmaz; borç yalnız Erlik teklifleriyle. Kazanç Demir (kalıcı) ve Kıvılcım (koşuluk). Koşuya tek silah. Oba yalnız hikâye. Savunma dash, zıplama ve parry (19 Aralık düzeltmesi).

**Onaylı, 19 Aralık:**
- Beş bölge ve adları; harekete takılan Damgalar; Gün, Gök ve Deniz boyları; 2. ve 4. bölgenin boss rolleri; Kül Bozkırı'nın düşman listesi; elit basamağı. "Isıt, döv, su ver" rafta.
- "Kül Domuzu" adı. Ayı listeden çıktı. Kurt düşman değil, bizim tarafta.
- **Akşam, kullanıcı:** düşmanlar ezik değil, **heybetli savaşçı ruhlar**; `sahne_deneme_v2.png` ayrıntıları (çatlak kabuk, dolgun beden, omuz demiri, sırt dikenleri) beğenildi; renk mavi değil, soğuk gri. "Kambur kül işçisi" okuması REDDEDİLDİ. Acınası tip önerme.
- Düşman = kara körmös. (Töz = aru körmös eşlemesi 21 Aralık'ta Töz'le birlikte düştü.)
- **Akşam, kullanıcı:** "ruh olmasın o zaman, riskler önemli": bütün düşmanlar **katı bedenli**; saydam, dumanlı, hayalet beden yok. Önerme.
- **Gece, kullanıcı (son söz, üstteki iki akşam satırının Körmös ayrıntılarını geçersiz kılar):** Körmös = **ölü bozkır savaşçısı**; ruh ya da taş golem değil. Çatlaksız kül teni, sivri miğfer, yarım ay balta; tam tarif görünüş dosyasının 2. bölümünde, resim `kormos_v6_*`.

**Onaylı, 21 Aralık (Şef aktardı):**
- Töz kalktı: "Tözü kaldırabiliriz çok benzer aynen". Yerine yeni sistem uydurulmaz.
- Damga üç harekete takılır: kombo, ağır vuruş, dash. Yere çakış şimdilik yok. **Kalıcıdır:** ölünce silinmez, istenirse yalnız ocakta değiştirilir (22 Aralık'ta güncellendi: her ateşte, bedava; `design/oynanis/kararlar.md` 16. karar) ("damgalar kalıcı olabilir ve oyuncu bunu isterse değiştirebilir"; aynı gün önceki "ölünce silinir" geçersiz).
- **Totem kalıyor**, koşuluk: ocakta rastgele üç taneden biri, ölünce gider ("totemler olsun bence, o oynanışa rastgelelik katan güzel bir detay"). Töz'ün geri gelişi değildir.
- Harita her koşuda değişir, geriye dönülebilir. Sabit harita önerme. Varsayım: bölgelerin sırası sabit, yalnız bölge içindeki yollar değişir.
- Damganın, kurtarılan canın kendi boyunun işareti oluşu aynen geçerli.

**Onaylı, 22 Aralık (kullanıcı: "bu güzel", Şef aktardı):**
- Ustalık: çırağın 5 seviyesi, demirle ocakta alınır (16. karar: her ateşte), kalıcı, bütün silahlara işler. Her bölge bir seviye açar; boss yenilmeden sonraki alınamaz.
- Ölünce açılan son bölgenin başından inilir; istenirse eski bölgeye dönülür. Kalır: ustalık, demir, silah ve vuruşlar, Damgalar, açılan bölgeler. Gider: Totem, Kıvılcım, bölgedeki yol, yolların dizilişi.
- Demir ustalık, silah ve vuruş açar. Kıvılcım yalnız o koşuda şifa ve Totem alır; **Damga almaz**.
- Oba kişileri hiçbir şey açmaz kuralı geçerli; ustalık onlara bağlanmaz.

**Şef'in seçimi, 22 Aralık (kullanıcı seçimi Şef'e bıraktı; itiraz ederse değişir), "onaylı" yazma:** Ocaktan ocağa. Her bölgede Erlik'in söndürttüğü bir ocak; boss onun bekçisi, canları da o tutar; yenilince ocak Kor'dan yanar. Ustalık yaktığın ocaktan gelir (bilmediğin ateşte çalışmak), seviye yine demirle; boss'lar ustabaşı değil. Ölünce evdeki ocakta uyanıp yaktığın son ocaktan inilir. Totem: Kor'da oymaya dönen kül; evde Od Ana uzatır, yolda kendin yaparsın; ölünce küle döner. Uğur seçeneği kalktı.

**Onaylı, 22 Aralık (kullanıcı: "Evet, kesinleşsin"): ateş kuralı** (`kararlar.md` 16. karar). Damga ve ustalık her ateşte (ev, ara ocak, bölge ocağı) değişir, Damga değişimi bedava. Silah yalnız evde seçilir. Totem evde bedava, ara ocakta Kıvılcımla. Yoldaki ateşler sönüktür, çırak kılıcıyla yakar; bölge ocağı da boss yenilince kılıçla, Kor'dan tutuşur. Evdeki ocak hep yanar. Işığın içi güvenli, dışında çoğu zaman düşman bekler.

**Onaylı, 22 Aralık (kullanıcı: "Evet, bu olsun"): ocağın görünüşü.** Ocak menü değil, ışığın bittiği yer: küllerde uyanış, ışığın kenarında bekleyen körmösler, Od Ana'nın üç kül oyması (biri kırılır), örste ustalık ve Erlik'in "Yazıyorum"u, dikili taşlarda yanan damgalar, her ocakla büyüyen ışık, karanlığa atılınca iniş. Senaryoda 3. bölüm "Ocak" ve "Ölüm" satırları, 5. bölüm, açılış ve "Ocaktan ocağa" buna uyduruldu. Dayanaklar senaryonun kaynak durumu (c) maddesinde.

**Taslak:** oyun adı (önerim DEMİR DAĞ), kişi adları, replikler, sonların ve Erlik tekliflerinin ayrıntısı, avcı ve kara kam boss'larının adları, "Kül Kuşu" adı, son üç boy (Dağ, Yıldız, Ay), tarifteki renk değerleri.

## 5. Kaynaklar

Okunanların bağlantıları üç dosyanın sonunda; hangi iddianın hangisine dayandığı metnin içinde numaralı.

**Okunamayanlar:**
- Asıl kitaplar: Ögel, İnan, Çoruhlu, Yamaeva ve Şincin, Anohin 1924. Hepsi makalelerin aktarımıyla biliniyor. Anohin'den yalnız [Teleüt makalesinin çevirisi](https://dergipark.org.tr/en/download/article-file/500009) okundu.
- Açılmayan siteler: scfh.ru, themathesontrust, turuz.
- Yanıt vermeyen ya da kapalı: Novosibirsk derlemeleri (philology.nsc.ru, 28. ve 30. cilt) ve Yuşa 2018; aynı sitenin `fehu.` adresi açılıyor. Naciye Yıldız'ın kötü ruhlar yazısı bulunamadı.
- Vikipedi "Kormos" maddesinden doğrulanamayan adlar: Kal, Sokor, Alban, Çahık, Ozor.
- Artık bulundu: Erlik'in oğulları (Karaş, Temir Han, Pay Mattır, Padış Biy), Harva s. 285. Bazı boylarda koruyucu da sayılırlar.
- Bulunamayan: ayı ya da domuz kılığına giren kötü ruh anlatısı, Kara Kam için özel ad.

**Yöntem:** DergiPark ve Rusça dergi PDF'leri `web-fetch` ajanına okunmaz görünür, ama ham dosya diske kaydedilir. `pdftotext -enc UTF-8` ile metne çevirip ara. Arama özetine güvenme, metni oku.

## 6. Açık sorular ve olası işler

- Kurt nasıl kullanılacak? Ayrı "acik-konular" oturumu araştırıyor; ben yazmıyorum.
- 8. bölümdeki son ocak önerisi bekliyor: Erlik'in ocağı ışıksız yanar; Öde'de Kor'u atarsın, ocak senin ışığınla yanar; Döv'de Kor'u kara ateşe katarsın.
- Totem yolda da yapılıyor mu (Kıvılcımla külden)? Oynanış belgesiyle karşılaştırılmadı.
- Kaynaktan üç görünür ayrıntı önerildi, onay bekliyor: ateş ruhunun korlardan yastığı ve külden örtüsü (Harva s. 197-198, Yakut); yazın bütün ocaklar söndürülüp yeni ateşten herkesin evine bir parça götürmesi (Harva s. 188); yazısız, yalnız damgalı taş Şiveet-ulaan (Aydın 2013).
- Popov 1933 (Yakut demircisinin adanması, JAF 46: 257-271) açılamadı: Scribd, eHRAF ve openpolar yalnız özet ya da engel verdi; JSTOR ya da kütüphane girişi gerekir.
- Her harekete ayrı Damga, parry dahil: kullanıcının isteği, liste onaylı değil; senaryoda yalnız not var.
- Yeraltının yolları neden değişir? Metinde hâlâ nedeni yok.
- Avcı boss'unun adı "Kara Kız" olsun mu? Kullanıcıya soruldu, yanıt gelmedi.
- Körmös'te açık kalanlar: hareketleri bitti ve oyunda (20 Aralık: yürüme, boşta, tek balta vuruşu, darbe, küle dönerek ölüm); açık olan yalnız taş devin ayrı düşman olması fikri. Baş Körmös sıradan Körmös'ten nasıl ayrılacak (kürk ve balta artık ikisinde de var)?
- `design/oynanis/tasarim.md` yeni Körmös'e göre güncellendi (balta, ölü savaşçı). Kül Domuzu bekliyor: kullanıcı 20 Aralık'ta "Şimdi değil" dedi.
- Öteki dört bölgenin kadrosu öneri olarak yazıldı ([dusman-kadrosu-bolgeler.md](dusman-kadrosu-bolgeler.md)); onay bekliyor. Kül Savuran, Körmös çeşidi üçte kalır kuralına göre çıkmalı; Kül Bozkırı'na dokunmadım.
- Yazılabilecekler: Kül Kuşu, Okçu Körmös, Baş Körmös ve Aldaçı'nın görünüş tarifi; Erlik tekliflerinin ayrıntısı; sondan sonra oyun.

## 7. Kullanıcının beğenileri

**Beğendi:**
- "Evet, demirci olsun" · "Doğrudan Erlik Han" · "erlik teklifleri" · "Tek silah, ocakta seçilir" · "Yaban domuzu olabilir"
- "bizim farkımız 1. türk mitolojisinden gelme, ikinci ve asıl önemli olan oynanış mekanikleri ve hissiyattı olacak" (Hades'e benzemek sorun değil)
- "akıcılık önemli" · "oyun bütünlüğü de önemli, oyun oynarken sırıtmasın"

**Reddetti:**
- "davul istemiyorum" · "kalkan olmasın ya, vazgeçtim" · "İyeler kalksın"
- "Usta fikri sarmadı" (Damga ve Usta hikâyesi) · "oyuncuyu neden cezalandırıyoruz" (yükseltmenin bedeli)
- "silah kapma yerine silahlarımı geliştirebilecegim bir tree olsa" · ısı sistemi için "bana tam geçmedi"
- KARA İZ taslağı: fazla sinematik bulundu.
