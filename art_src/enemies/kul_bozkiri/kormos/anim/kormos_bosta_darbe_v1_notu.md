# Körmös: boşta durma ve darbe kareleri v1 (20 Aralık, kredisiz)

**Durum (20 Aralık 2026): kullanıcı kabul etti, oyunda (test odası).** Darbe "geriye itilme" olarak kaldı ("bence de bu yakışıyor"). Üreten betik: `tools/kormos_bosta_darbe.py kare gif sayfa fark`. Onaylı dosyalara dokunmaz.

Biçim `gecis_v2.json` ile aynı: tuval 539×411, ayak `zemin_y` 371 (duruşun çizgisi; yürüyüşte 383, vuruşta 617). `bas` ve `gozler` da aynı anlamda. Göz ışığı `*_goz_isik_v1/`; ikisi de saldırı olmadığı için **oyunda yakılmaz.**

## Boşta durma: `bosta_v1.json`, `bosta_kare_v1/`

- 8 kare, 1.800 ms, döngü. 0 ve 7 bugünkü duruşla piksel piksel aynı; dönüşte art arda 400 ms dinlenir.
- Omuzlar 4 px (ekranda 2), balta başı toplam 9 px'e kadar çöker. Baş yalnız 2 px (ekranda 1) iner, yana oynamaz. Ayaklar sabit.

## Darbe: `darbe_v1.json`, `darbe_kare_v1/`

| Kare | Süre | Ne |
|---|---|---|
| 0 | 60 ms | Hafif geri irkilme. Hamle yokken 120 ms tek başına |
| 1 | 120 ms | En açık: gövde geride, balta düşmüş. Parry'de bu kare bekletilir |
| 2 | 60 ms | Toparlanma |
| 3 | 60 ms | Duruşa 4 px kala; ardından duruş |

Kareler bağlanırken koddaki eski yatırma kaldırıldı. Oyundaki kullanım: `design/kod/DEVIR.md`.

## Yöntem

Figür parça parça değil, tek parça hâlinde yumuşak eğildi; altta boşluk açılmıyor. 0 ve 3 v6 katmanlarından, 1 ve 2 onaylı vuruşun 13. karesinden. Baş her karede v6'nın aynı başı, dönmez.

## Bilinen kusurlar

- Darbede 1 ve 2, video kaynaklı olduğu için v6'dan biraz yumuşak ve zinciri daha ince. Vuruşta da aynı fark var.
- Kollar gövdeden bağımsız açılmıyor, iki el de sapta kalıyor: "savrulma" değil "geriye itilme" okunur. Böyle kabul edildi; daha büyük savrulma video ister.
- Yüz ifadesi ve başın açısı değişmez.
