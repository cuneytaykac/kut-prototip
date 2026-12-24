# Tek resimden oyun katmanlarına

23 Aralık 2026 · Betik hazır, referansla ve gelen ilk resimle (`katman_v1/`) denendi. Oyunda (Godot) denenmedi.

```
python araclar/katman_ayir.py <gelen resim> katman_v1
python araclar/kiyas.py katman_v1 v1
```

## Ölçü

| | |
|---|---|
| Gelen resim | 2560×1440 (2K, 16:9) |
| Katman boyu | 2133×1200 piksel, yani 533×300 birim (1 birim = 4 piksel) |
| Ufuk ve dağ | Katmanda y 824 ve x 1280. Bütün katmanlar aynı boyda, üst üste konur |
| Oyundaki yeri | Sol üst köşe (−13,5; −56) birim. Ufuk 600. piksele, dağ 1226. piksele gelir; bugünkü deneme odasıyla aynı |
| Doku | 2×2 piksellik kare (0,5 birim), bulanma yok: her kare içinde en çok geçen rengi alır |
| Renk | Gök 90, dağ 24, ova 40 renk; her biri kendi payını alır, yoksa dağın rengi kayboluyor, gök basamaklanıyor |

Katmanın altı ekranda 976. pikselde biter, en alçak zemin 960'ta. Aradaki çukurları bugünkü gibi orta ova ve zemin kapatır.

## Beş parça

| Dosya | Nasıl ayrılır | Kayma |
|---|---|---|
| `gok` | Dağ ve güneşin yeri iki yandaki gökle doldurulur | 0 |
| `gunes` | Güneş ve çevresindeki ışık; kenarı saydamlaşır | 0,03 |
| `dag` | Göğe göre koyu ve gövdeye bağlı kareler; eteği aşağı uzatılır | 0,03 |
| `yarik_isigi` | İki boynuzun arası | 0,03, sönüp yanar |
| `uzak_ova` | Alçak tepelerin üst çizgisinden aşağısı | 0,10 |

- **Yarık ışığı ayrı parça,** çünkü oyunda 7 saniyede bir sönüp yanıyor. Model dağı kaydırmazsa kodun halesi, sönük yarığı ve ova ışığı aynı yere oturur.
- **Ova 0,10'da kalmalı.** İki ekranlık odada bu 192 piksel kayma demek, resmin payı 213. Bugünkü kodda uzak ova 0,15; o hızda resim dönmek zorunda kalır ve iki kenarın tutması gerekir.
- **Kodda kalanlar:** bulut, kül perdesi, orta ova ve otu, ön ot, zemin, eşyalar.
- **Dağın demir ipleri** resimde yok, sonradan kodla konur. Betiği henüz yazılmadı.

## Denendi

- Ayrılan parçalar üst üste konunca referansla aynı görünüyor.
- Dağ 58, ova 192 piksel kaydırıldı: dağın çevresinde boşluk ya da dikiş görünmedi.
- Dağın eteği ilk hâlde dik kesiliyordu; düzeltildi.

## Zayıf yanı

- Ayırma, dağın gökten **koyu** olmasına dayanır. Model dağı çok pusa boğarsa etek yeniden kesilir; eşik elle değişir.
- Model dağı kaydırırsa betiğin başındaki üç sayı (ufuk, eksen, boy) düzeltilir.
- Göğe bulut gelirse doldurma bozulur; o zaman gök koddan alınır.

## Açık karar: piksel iriliği

Önerim 2×2 piksel. Karakter bundan bir tık ince kaldığı için öne çıkıyor. 1×1 fotoğrafa yaklaşıyor, 3×3 ve üstü dağı kaba gösteriyor. Koddaki bugünkü resimler karışık: dağ ve uzak ova çoğunlukla 1×1, orta ova çoğunlukla 2×2. Bu karar onları da bağlar.
