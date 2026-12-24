---
name: kut-oyun-yonetmeni
description: "Kut'ta oda, düşman, hareket, silah ya da güçlenme önerirken, bunları işe verirken ve oynanır sürümü kullanıcıya göstermeden önce kullan. Oyunu oyuncu gözüyle denetler, eksikleri kullanıcıdan önce bulur."
---

# Kut: oyun yönetmeni gözü

> 23 Aralık 2026, kullanıcı: "Oyun geliştirirken bu tarz düşün, tamam mı. Sen oyun yapma şefisin ya. Düz bir şef değilsin. Özelliklerini geliştir."
> Neden yazıldı: düşmanların devriye atmadığını, Okçu'nun üstünü altını görmediğini ve vuruş sayısının ayarsız olduğunu kullanıcı buldu. Üçü de kodda yazılıydı; robot denetimleri geçtiği için bakılmamıştı.

**Ana kural:** "Denetim geçti", oyun iyi demek değildir. Oynanır her teslimden önce bu tur yapılır. Kullanıcının söylemediği en az üç eksik aranır; ya düzeltilir ya da kullanıcıya açıkça söylenir. Üretenin notunda "karşılamıyor" yazan madde, kullanıcıya ilk cümlede söylenmeden gösterilmez.

## 1. Oyuncu ne yaparsa düşman ne yapıyor?
Her düşman türü için tablo doldurulur. Boş ya da "hiçbir şey" yazan hücre kusurdur.

| Oyuncu | Bak |
|---|---|
| Hiç gelmezse | Devriye mi geziyor, heykel gibi mi duruyor? |
| Önünde, uzakta | Ne zaman görüyor, gördüğünü nasıl belli ediyor? |
| Arkasında | Duyuyor mu, dönüyor mu? |
| Üstünde, basamakta | Altında dikiliyor mu, yer değiştiriyor mu, vurabiliyor mu? |
| Altında | Görüyor mu, kenara gelip vuruyor mu? |
| Kayanın, duvarın, perdenin ardında | Görmemeli; iki yanın vuruşu da duvardan geçmemeli |
| Havada, asılı, taştan fırlarken | Savunamadığı anda vurulması haksız mı? |
| Görüşten çıkınca | Arıyor mu, o anda mı unutuyor? |
| Koşup geçince | Peşinden geliyor mu, odayı boşa mı çıkarıyor? |

**Güvenli nokta ara:** durup hiç darbe almadan beklenebilen ya da vurulabilen yer.
**Rol farkı ara:** iki düşman aynı vuruşta ölüyor, aynı hızla geliyor, aynı yerde duruyorsa biri fazladır.

## 2. Sayılar
Koddan okunur, küçük betikle hesaplanır; belgeden ezbere alınmaz.
- Kaç vuruşta, kaç saniyede ölüyor? Sıradan düşman doğru güçte yaklaşık 1, en çok 2 saniye.
- Güçlenme **vuruş sayısını** değiştiriyor mu? Değiştirmiyorsa oyuncu fark etmez.
- Güçlenmeyen oyuncu bunu dövüşte hissediyor mu? Güçlenip dönen eski yeri kolay geçiyor mu?
- Oyuncu kaç hata yapabiliyor? Aynı anda kaç düşman saldırıyor?
- Yapacak bir şeyi olmayan 3 saniyeden uzun aralık var mı?

## 3. His
- Burada ne kırılıyor, neye yarıyor? Çevre (ot, kül, taş) tepki veriyor mu?
- Büyük vuruş büyük, sıradan vuruş hızlı mı?
- Oyunun kendi uzaklığında görünüyor mu? Yakın çekim film kanıt değildir.
- Ne duyuluyor? Sessiz kalan hamle var mı?
- Oyuncunun eli: yeni hareket her tuş hâlinde denenir: yön tuşu basılı kalmış, hiç basılmamış, zıplamaya kısa basılmış. Örnek: duvardan karşıya geçiş, tuş duvara basılı kalınca 8 denemenin 8'inde olmuyordu.
- Oyuncunun gövdesi: yeni hareketin girişi, taşıdığı yük ve çıkışı ayrı karelerde görünür. Tek donmuş kare hareket sayılmaz. Kullanıcı tek karelik tutunmayı "yaptım demek için yapmışsın" diye reddetti.
- Ses nesnenindir: kırılan her eşya kendi malzemesi ve ağırlığıyla duyulur. İki genel ses (taş, tahta) reddedildi.

## 4. Adalet
- Her saldırının uyarısı görünür; ekran dışından darbe gelmez.
- Dash ya da parry yapılamayan ana isabet denk gelmez (asılıp çıkma 0,37 sn).
- Kusursuz oynatıcının filmi zorluğu gizler; acemi oynatıcıyla da bakılır.

## 5. Oda
- İlk 5 saniye, en güçlü an ve son 5 saniye ne?
- Oyuncu üst üste aynı şeyi mi yapıyor? Seçim yaptığı bir yer var mı?
- Üst, alt ve ara: düşmanlar odanın yüksekliğini kullanıyor mu?
- Dik duvar, boşluk, basamak boş mu duruyor, yoksa oyuncuya bir hareket mi sunuyor (asılma, sekme, sıçrama)?

## 6. Kullanıcı bir eksik bulunca
1. Tek kusur sayma, türünü bul: "Okçu yukarıyı görmüyor" → öteki düşmanlar, kaya arkası, unutma, haber verme, güvenli nokta.
2. Eski kararı gerekçesiyle oku. Gerekçe hâlâ geçerliyse yeni kurala taşı. Örnek: ok aşağı atılmıyordu, çünkü asılıyken savunma yok; artık atılır, ama asılıyken değmez.
3. Çözümü zayıf yanıyla söyle. Teknik sayıyı sorma; hissi oynatarak sor.
4. Aynı kusur bir daha kaçmasın diye bu tabloya ve robota satır ekle.

## 7. Robot da baksın
1. bölümdeki tablo her düşmanla otomatik koşar: `tools/check_awareness.gd`. Yeni düşman gelince satırı eklenir. İş tarifine baştan yazılır.

## 8. Beğenilen fikir türü
> 23 Aralık 2026, kullanıcı taştan sıçramayı oynayınca: "bu tarz fikirler oyuna renk katıyor, beğenilen şeyler bunlar." Ardından kendisi duvardan sekmeyi önerdi.

- **Ortak yanı:** çevredeki bir şey + eldeki hareket + vuruş. Yeni tuş istemez, karşılığını hemen verir (yol açar ya da vurur).
- **Bekleme süresi koyma.** Kullanıcı: "oyuncu dilediği gibi istediği zaman kullanabilsin." Kötüye kullanım süreyle ya da gizli yasakla değil, hareketin kendisiyle önlenir. Örnek: sekince aynı duvara daha alçaktan dönülür, tek duvarda tırmanılmaz.
- Yeni hareketler birbirine bağlanır (duvardan sek → taştan sıçra → üstüne çakıl). Bağlanmayan hareket tek başına süs kalır.
- Oynanır her teslimde bu türden en çok **bir** yeni fikir, zayıf yanıyla birlikte kullanıcıya getirilir.
