# Körmös: Gemini için istem (19 Aralık 2026)

> **BIRAKILDI:** Gemini yolu kullanılmadı; geçerli görünüş `kormos_v6_birlesik.png`. Kayıt.

Kullanım: önce "1. Karakter" metnini ve beğenilen Körmös resmini (boşta duruş) birlikte ver. Sonra "2. Duruşlar" bölümündeki her satırı AYRI bir istek olarak gönder; her seferinde aynı karakter resmini yeniden ekle. Tek seferde hepsini istemek karakteri bozar.

## 1. Karakter (her istekte başa yapıştır)

```
Ekteki karakter, 2D yandan görünüşlü (side-scroller) bir aksiyon oyununun düşmanı: KÖRMÖS, yeraltı hanı Erlik'in ölü bozkır savaşçısı. Bu karakteri HİÇ DEĞİŞTİRMEDEN, aynı çizim tarzı, aynı oranlar ve aynı piksel iriliğiyle yeniden çiz.

Görünüş (sabit, her resimde aynı):
- Ölü savaşçı: kül grisi, kurumuş ten; çökük yanaklar, oyuk ve sönük gözler, sarkık bıyık, omuza inen iki saç örgüsü.
- Sivri tepeli, boynuzsuz demir miğfer; alnında demir kuşak.
- İki omuzda kat kat demir omuzluk.
- Göğüste çapraz kapanan koyu, yırtık kaftan; belde geniş bez kuşak; dizlere inen yırtık etek; bol şalvar.
- İki bileğinde demir kelepçe ve kopuk, sallanan zincir.
- Silah: uzun saplı savaş baltası; bir yanı orak gibi yarım ay ağız, öteki yanı sivri uç. Tek silah, her zaman iki elle tutulur.
- İri, geniş omuzlu, ağır ve heybetli bir beden.

Renkler (çok önemli): yalnız SOĞUK tonlar. Kül grisi, kemik beyazı, mavimsi kara demir, koyu lacivert-gri kumaş. Çizme, kuşak ve balta sapı dahil hiçbir yerde kahverengi, kırmızı, turuncu ya da sarı YOK. Gözler normalde sönük; yalnız saldırı hazırlığında turkuaz parlar.

Teknik:
- Piksel sanatı (pixel art), net pikseller, yumuşatma ve bulanıklık yok.
- Karakter TAM YANDAN (profilden) görünür ve SOLA bakar; kameraya dönük değil.
- Tek karakter, resmin ortasında, bütün beden ve bütün balta kadrajın içinde.
- Düz, tek renk, parlak yeşil arka plan (#00FF00). Zemin gölgesi, yazı, çerçeve, etiket, başka nesne yok.
- Kare resim. Karakterin boyu her resimde aynı; ayakları her resimde aynı yükseklikte.
```

## 2. Duruşlar (her biri ayrı istek)

Her isteğin sonuna şu cümleyi ekle: `Yalnız bu tek duruşu çiz.`

| No | Ad | İsteme eklenecek tarif |
|---|---|---|
| 1 | Boşta | Ayaklar omuz genişliğinde açık, dizler hafif kırık, ağırlık iki bacakta. Balta iki elde, gövdenin önünde çapraz; balta başı omuz hizasında, önde. Gözler sönük. |
| 2 | Yürüme, adım A | Öndeki bacak ileride ve yerde, arkadaki bacak geride, topuk kalkmış. Gövde hafif öne eğik. Balta iki elde, önde çapraz. Ağır, yavaş bir adım. |
| 3 | Yürüme, adım B | 2. duruşun bacakları yer değiştirmiş hâli; iki bacak gövdenin altında birbirini geçerken. Balta aynı yerde. |
| 4 | Saldırı hazırlığı | Balta iki elle başın üstüne, arkaya doğru kaldırılmış; gövde geriye yaslanmış, öndeki ayak ileri basmış. GÖZLER TURKUAZ PARLIYOR. Zincirler geriye savrulmuş. |
| 5 | Saldırı, isabet | Balta önde, yere kadar inmiş; balta başı karakterin önünde zemine değiyor. Gövde öne eğik, kollar gergin ve uzanmış. Gözler turkuaz. |
| 6 | Toparlanma | Balta başı yere saplı; karakter sapı iki elle çekip kurtarmaya çalışıyor, gövde öne eğik. Gözler sönük. |
| 7 | Darbe alma | Gövde ve baş geriye savrulmuş, bir ayak geri basmış; balta tek elde aşağı sarkmış, öteki kol açılmış. Ağız açık, dişler görünüyor. |
| 8 | Sersemleme | Dizler bükülmüş, gövde öne sarkmış, baş düşmüş. Balta başı yerde, sap bir elde gevşek. Dengesini kaybetmiş gibi. |
| 9 | Ölüm, çöküş | İki dizin üstüne çökmüş, gövde öne düşüyor; balta elden kaymış, yanında yerde. Miğfer öne eğik. |
| 10 | Ölüm, yerde | Yüzüstü yere yığılmış; balta yanında, zincirler yere serilmiş. Bedenin kenarları küle dönüşüp dağılmaya başlamış. |

## 3. Baş Körmös (elit; şimdilik yalnız tek boşta duruşu)

```
Aynı karakterin daha güçlü ve daha iri hâli: Baş Körmös. Aynı çizim tarzı, aynı renk kuralları, tam yandan, sola bakıyor, yeşil arka plan.
Farklar: bir baş daha uzun ve daha geniş. Miğferin tepesinde kara at kılından tuğ ve iki yanında boynuz. Omuzlarda kürk yaka. Göğüste ve etekte küçük demir pullardan zırh. İki omuzda dikenli demir omuzluk. Balta daha büyük.
```

## 4. Bize getirirken

- Her resmi ayrı dosya olarak, sıkıştırmadan (PNG) indir; ekran görüntüsü alma.
- Dosya adına duruş numarasını yaz (ör. `kormos_04_hazirlik.png`).
- Klasör: `art_src/enemies/kul_bozkiri/kormos/gemini/`
- Tutmayanları da getir; neyin tutmadığını bilmek işe yarar.
