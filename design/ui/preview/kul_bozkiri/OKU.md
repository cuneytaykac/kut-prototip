# Kül Bozkırı, ilk sahne: dört renk ve ışık

Seçim BEKLİYOR. Kredisiz, bütünüyle kodla çizildi; yalnız yerelde duruyor. Hepsi 1920×1080 durağan görüntü.
Karşılaştırma: `renkli_karsilastirma.png` (2×2, köşede numara).

| No | Dosya | Işık | Ana renk + ikinci renk | Güçlü yanı | Zayıf yanı |
|---|---|---|---|---|---|
| 1 | `renkli_1.png` | Güneş ortada, ufukta; ışık arkadan | Mor + şeftali | En çarpıcı gökyüzü, derinlik en açık | Kül açık leylak; bozkırdan çok düş gibi |
| 2 | `renkli_2.png` | Halkalı güneş sol üstte | Altın + mavi-yeşil | En çok "bozkır" diyen, karakterler çok net | En sakin olan; ölüm duygusu az |
| 3 | `renkli_3.png` | İri bakır güneş sağ ortada | Bakır + mor | Demir ve ateş duygusu, akılda kalan güneş | Sıcak zemin çırağın turuncusuna yakın |
| 4 | `renkli_4.png` | Güneş sağda, ufukta | Mavi + limon | En ferah olan, turkuaz göz seçiliyor | Mavi yarlar buz gibi okunabilir |

## Değişmeyenler
- Oda ölçüsü dördünde aynı (1 birim = 4 px): zemin y=868, platform 92–408 (y=692), çukur 1420–1606, sağ yar y=568.
- Karakterler onaylı karelerdir (`araclar/kare/`), boyları değişmedi. Üstlerine sahnenin ortam rengi ve ışığa bakan kenarda ince parlak hat eklendi. Oyunda aynı görünüş için küçük bir gölgelendirici (shader) gerekir.

## Bilinen kusurlar
- Karakterlerin çizimi sahneden daha ayrıntılı ve daha koyu hatlı.
- Yarların ve yer kesitinin dokusu dört sahnede aynı biçimde, yalnız rengi ve ışığı farklı.
- Çukurun dibi puslu renge eriyor; içinde ayrıntı yok.
- Hareket ve ayrı katman yok; seçilen sahne için yapılacak.

## Yeniden üretme (`araclar/` içinde)
```
node sahneler.js 1234
python karsilastir.py
```
`renk.js` renk, bulut, ışık; `nesne.js` ocak, çadır, balbal, örs; `oda.js` oda, ova, karakter; `sahneler.js` dört sahne; `cizim.js` PNG ve temel çizim.

## `eski/`
Siyah beyaz dört hâl, GIF'leri, katmanları ve ilk taslak (`kul_bozkiri_A.png`). Kullanıcı "çok karakalem" dedi, bırakıldı. `eski/araclar/` son çizimden sonra yarım değiştirildi: o görüntüleri birebir üretmez.
