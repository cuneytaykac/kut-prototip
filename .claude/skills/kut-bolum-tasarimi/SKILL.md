---
name: kut-bolum-tasarimi
description: "Kut'ta bölge, durak, oda ya da arka plan tasarlarken, bölgeye renk seçerken, sahne çizdirirken, arka planı hareketlendirirken ya da oda dizerken kullan."
---

# Kut: bölüm tasarımı

> Kullanıcı onaylı on bir kural (22 Aralık 2026). Kaynaklar ve ölçüler: [kaynaklar.md](kaynaklar.md).
> Ayrıntı için: hikâye `design/story/senaryo.md`, oynanış `design/oynanis/tasarim.md`.

Sıra: senaryoyu oku → bölgeyi anlat → odayı boş kutularla dene → beş bölgeyi yan yana boya → sahneyi çiz → hareket ver → denetle → kullanıcıya göster.

## 1. Önce senaryo ve beş bölge
- İşe başlamadan `senaryo.md` (açılış, beş bölge, boss'lar) ve `kararlar.md` okunur. Öneri beş bölgenin tamamıyla karşılaştırılır.
- Çelişki belgeye not düşülmez, kullanıcıya söylenir.
- **Kullanıcı açıkça onaylamadan belge değişmez.** "Olabilir" onay değildir.

## 2. Bölge önce anlatılır, sonra boyanır
Çizimden önce bölge kartı doldurulur, renk yazılmaz:

| Alan | Soru |
|---|---|
| Hikâye | Burası kimindi, ne oldu? |
| Duygu | Oyuncu ne hissetsin? |
| Malzeme | Taş, keçe, kemik, demir? |
| Oda biçimi | Açık mı, dar mı, yukarı mı, aşağı mı? |
| Dövüş farkı | Bu bölgede oyuncu neyi farklı yapar? |
| Büyük işaret | Ufukta göze çarpan tek şey ne? |

Bölge yalnız renkle ayrılmaz: en az bir **oynanış farkı** getirir. Arayüz ve karakter olmadan, tek görüntüden tanınmalıdır.

## 3. Renk tek başına seçilmez
- Beş bölgenin küçük kareleri yan yana boyanır, seçim o şeride bakılarak yapılır.
- Komşu iki bölge en az iki şeyde ayrılır: ton, açıklık, sıcaklık, doygunluk.
- Renk ucuza değişebilmeli: gök, dağ, uzak, orta ve zemin ayrı katman olur.

## 4. Renk tek bir özelliğe bağlanmaz
- Bölge rengi bugün oyunda olan tek bir Damgaya, düşmana ya da efekte göre seçilmez. Yeni Damgalar gelecek.
- Her Damganın bölgelerden bağımsız kendi rengi ve biçimi olur. Hepsi her bölgede denenir: ovanın, ufkun ve koyu zeminin önünde.

## 5. Dövüşte öncelik sırası
1. Saldırı uyarısı, düşman, karakter, efekt: en net, en doygun.
2. Basılan zemin ve duvar: arka plandan belirgin ayrılır, üst kenarı açık.
3. Tutunulan, basılan eşyalar: ikisinin arası.
4. Arka plan: tonlar birbirine yakın, sakin.

Ayrım önce **açıklık ve koyulukla** kurulur, renk sonra gelir. Süs ile basılan yer karışmamalı.

## 6. Uyarı her bölgede aynı
Saldırı uyarısının rengi bütün bölgelerde aynı anlama gelir, süste kullanılmaz. Yalnız renge dayanmaz: duruş ve ses de uyarır.

## 7. Her odanın tek cümlelik amacı var
- Çizmeden önce yazılır: "Bu oda ... öğretir / ... cezalandırır." Yazılamıyorsa oda yapılmaz.
- Sıra: öğret → geliştir → şaşırt → ustalığını göster. Yeni düşman önce tek başına tanıtılır.

## 8. Oda önce boş kutularla oynanır
- Beğenilmeden çizime geçilmez.
- Boşluk ve basamak, gerçek oyuncuyla ölçülür. Zorunlu atlayış ölçülenin 0,7'sini geçmez; isteğe bağlı olan 0,95'e kadar çıkar. Dash ayrıca ölçülür.
- Dash ve parry için hazır oda kalıbı bulunamadı; kalıpları denedikçe buraya ekle.

## 9. Zor odadan sonra nefes
- Bölge, oda + tür + zorluk (1–5) listesi olarak yazılır. Art arda ikiden fazla zor oda olmaz; boss'tan önce dinlenme gelir.
- Koşular benzeşmesin: durak sırası sabit kalır, içindeki odalar ve düşmanlar değişir.

## 10. Arka plan yaşar, ama dövüşün önüne geçmez
Kullanıcı isteği: arka plan hareketli olacak.

| Kat | Ne | Nasıl |
|---|---|---|
| Sürekli, yavaş | Bulut, kül, ot, keçe | Gölgelendirici ve parçacık |
| Arada bir | Dağın yarığı nefes alır, kuş sürüsü geçer | Seyrek zamanlayıcı |
| Oyuncuya tepki | Dash'te ot yatar, çakışta kül kalkar | Oyuncunun sinyaline bağlı |

- Dövüşün tam arkası en sakin yerdir. Uzak yavaş, yakın biraz hızlı hareket eder.
- Hiçbir arka plan hareketi saldırı uyarısına benzemez.
- Rüzgâr dağa doğru eser, oyuncuyu itmez (Şef'in fikri; ilk hareketli denemede bakılacak).
- Kodla yapılır, video üretilmez. Zayıf bilgisayarda kare hızı ölçülür.

## 11. Göstermeden önce denetim
- [ ] Griye çevir: karakter, düşman ve zemin hemen seçiliyor mu?
- [ ] 480 piksele küçült, bir saniye bak: göz önce nereye gidiyor?
- [ ] Karakteri siyaha boya: kim olduğu ve ne yaptığı belli mi?
- [ ] Bütün Damga renkleri ova, ufuk ve koyu zemin önünde görünüyor mu?
- [ ] En kalabalık dövüşte uyarı görünüyor mu?
- [ ] Ön plandaki ot ya da sis ayağı ve çukuru kapatıyor mu?
- [ ] Beş bölge yan yana karışıyor mu?
- [ ] Kare tatil kartı gibi neşeli, karakalem gibi renksiz ya da çok karanlık mı? Üçü de reddedildi.
- [ ] Aynı yer on koşu üst üste oynanınca sıkıyor mu?

## Çalışma düzeni
- Görünüş yazıyla sorulmaz: tek sahnenin birkaç hâli **kredisiz, kodla** çizilir, kullanıcı seçer. Çizim takımı `design/ui/preview/kul_bozkiri/araclar/`.
- Kötü ya da yarım çıktı gösterilmez. Önce Şef bakar.
- Seçilen sahne asıl üretim için referanstır. Model referansı neredeyse aynen kopyalar; silüet, yerleşim ve ışık yönü önceden doğru olmalı.
- Üretim (Seedream 5 Lite) model adı ve bedeliyle onaya sunulur. Bkz. `kut-karakter-hareketi`, "Kredi kuralları".
- Oyuna bağlamayı Kodlama sohbeti yapar.
