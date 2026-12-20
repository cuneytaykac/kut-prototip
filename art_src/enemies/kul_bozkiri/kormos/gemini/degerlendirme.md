# Körmös: Gemini duruşları (19 Aralık 2026 gecesi, kredisiz)

> **BIRAKILDI:** Körmös bu duruşlarla değil, v6 ile yapıldı ve oyunda. Aşağısı kayıttır.

**Karar (kullanıcı):** "benimkiyle devam". Seedream denemeleri (taş dev, `olu_savasci_v1`) bırakıldı. Görsel: `gemini_degerlendirme.png`, hareket: `gif_*.gif`.
Asıl dosyalar duruyor; `kormos_g_*.jpg` adlı kopyaları, `kormos_g_*.png` saydam ve piksele indirilmiş hâlleri (520×440, ayak çizgisi y 356). 02 ve 03 yürüme için boş. Betikler: `tools/gemini_kes.py`, `gemini_kare.py`, `gemini_sayfa.py`.

## Tutarlılık (kaynakta, elle işaretlenen noktalardan; ±5 px)
| Duruş | Kubbe–ayak | Alın demiri eni | Balta ağzı, uçtan uca | Balta boyu |
|---|---|---|---|---|
| Boşta | 1.661 | 268 | 475 | 1.572 |
| Hazırlık | 1.659 | 267 | 446 | 1.495 |
| İsabet | 1.624 | 277 | 522 | 1.778 |
| Toparlanma | 1.646 | 270 | 498 | ölçülemez, ucu örtülü |
| Darbe | eğik | 316 (başka açı) | 471 | **928** |
| Sersemleme | 1.623 | 268 | 473 | ölçülemez, ucu örtülü |
| Çöküş | diz çökük | 264 | 476 | 1.152 |
| Yerde | yatık | 244 | 412 | 952 |

- **Beden tutarlı:** ayaktaki beş duruşta boy farkı en çok %2,3, baş %4.
- **Balta tutarsız:** ağız −%6 ile +%10 arasında; sap isabette %13 uzun, darbede %41 kısa, çöküşte %27 kısa.
- **Yerde** duruşu %9–13 küçük çizilmiş; ×1,10 büyütüldü. Balta bedenin önünde, daha aşağıda: yandan oyunda zeminin içine giriyor.
- **Darbe öteki yöne bakıyor;** aynalandı, bu yüzden balta bir anda arkaya geçiyor.
- **Küçük farklar:** boştada ensede zincir örgü, ötekilerde levha. Hazırlık önden, ötekiler yarı dönük.

## Pikselleştirme
| Yöntem | Renk | Komşu piksel farkı | Sonuç |
|---|---|---|---|
| Çırak (hedef) | 57 | 16,5 | |
| A. En yakın komşu | 6.960 | 17,0 | Çizgiler tırtıklı ve kopuk; harekette titrer |
| B. Alan ortalaması | 11.398 | 12,8 | Temiz ama bulanık, küçültülmüş resim gibi |
| **C. Alan + hafif kontrast + 56 renk, tek palet** | 56 | 14,9 | **En iyisi.** Çizgi koyu, renk basamaklı |

**Çırakla uyum (C):** oyun boyunda iyi, aynı oyundan duruyor. İki kat büyütünce fark görünür: Körmös daha ince ayrıntılı ve pürüzsüz (pul, kürk, perçin), çırağın yüzeyi daha iri lekeli. Gerçek el işi piksel değil, piksele indirilmiş çizimdir. Koyu zeminde gövde ve bacaklar sönük kalıyor.

## Hareket (GIF)
Art arda iki karenin siluet örtüşmesi; düşük sayı büyük sıçrama demek.

| Geçiş | Örtüşme | Okunuyor mu |
|---|---|---|
| Boşta → hazırlık | %65 | Evet; ama beden bir anda önden görünüşe dönüyor |
| Hazırlık → isabet | %38 | Evet; vuruşta sıçrama normal, balta izi efektiyle daha iyi olur |
| İsabet → toparlanma | %50 | Evet; ağız neredeyse aynı yerde, arka ayak sabitken ön ayak geri kayıyor |
| Toparlanma → boşta | %56 | Balta yerden göğse ışınlanıyor; ara kare ister |
| Boşta ↔ darbe | %37 | Kısa (120 ms) olduğu için okunuyor; balta el ve yön değiştiriyor |
| Darbe → çöküş, çöküş → yerde | %20, %33 | Kopuk; en zayıf yer |

**Şimdi oyuna girebilir (deneme olarak):** boşta (tek kare, nefes yok), hazırlık, isabet, toparlanma, sersemleme.
**Düzeltme ister:** darbe (doğru yönde yeniden), yerde (baltasız ya da aynı zemin çizgisinde).
**Eksik:** yürüme. İki kare yetmez; ağır bir yürüyüş için en az 4, iyisi 6–8 kare gerekir. Tek resimlerle bacak ve pul zırh tutmayabilir; en güvenli yol tek video (yaklaşık 1.700 kredi; onaylı değil).

## Miğfer
Boştada boynuz ve tuğ yerelde temiz silindi (`migfer_deneme_bosta.png`). Yeni çizilen yer yalnız sağ boynuzun dibi ve kubbenin kenarı; iki kat büyütmede iz görünmüyor.
Öteki yedide denenmedi. Baş benzer açıda olan hazırlık, isabet, toparlanma ve sersemlemede aynı yöntem büyük olasılıkla tutar; darbe, çöküş ve yerdede baş eğik ve boynuz yüze yakın, her biri ayrı iş. Kürk ve pul zırh yerelde kalkmaz.
**Önerim:** kullanıcı zaten yeniden isteyecekse miğferi Gemini'de düzelttirsin. Yalnız miğfer değişecekse yerelde yapılsın.

## Gemini'den istenecekler
Hepsinde referans olarak **boşta** resmi verilsin; "aynı karakter, aynı ölçek, aynı balta boyu, kamera tam yandan, sola bakıyor, ayaklar aynı düz çizgide, düz yeşil zemin, gölge ve toz yok" densin.
1. **Yürüyüş:** 4 kare (sol ayak önde, geçiş, sağ ayak önde, geçiş).
2. **Darbe:** sola bakarken geriye, sağa savrulma; balta aynı elde ve aynı boyda.
3. **Hazırlık:** önden değil, yandan; balta başın arkasında.
4. **Yerde:** tam yandan, balta bedenle aynı zemin çizgisinde.
5. **Ara kareler:** toparlanma → boşta ve dizden yere düşüş için birer kare.
6. Miğfer sade olacaksa bütün karelerde: boynuz ve tuğ yerine tek kısa sivri uç.
