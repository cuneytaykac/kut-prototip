# Okçu Körmös: yukarı ve aşağı nişan, kod notu v5 (23 Aralık, kredisiz; ONAY BEKLİYOR)

**Durum:** A mı B mi, kullanıcı seçecek. Oyunda bakılmadı. Kareler, süreler, tuval, kök ve göz ışığının yanma anı v4 ile aynı (`../okcu_kod_notu_v4.md`); yalnız 07–16. kareler katmanlara ayrıldı.

Sayıların hepsi `okcu_kod_notu_v5.json`'da. Betik: `kul_bozkiri/tools/okcu_nisan_v5.py`; `okcu_kormos` klasöründen çalışır, tek komut her şeyi yeniden üretir. Görmek için: `okcu_nisan_a.gif`, `okcu_nisan_b.gif`, `okcu_nisan_onizleme.png` ve `_3kat.png`.

## Dosyalar

| Kareler | Nereden |
|---|---|
| 00–06, 17–21 | tek parça, `../saldiri_v4_339/NN.png` (kopyalanmadı) |
| 07–16, **A yolu** | `bacak/NN.png` + `A_ust/NN.png` |
| 07–16, **B yolu** | `bacak/NN.png` + `B_govde/NN.png` + `B_kol_bas/NN.png` |

Çizim sırası yazıldığı gibi: `bacak` en altta. Hepsi aynı tuvalde: 595 × 547, kök x 322, zemin satırı 507. 1 birim = 8 px.

- `bacak`: bacaklar, etek, kuşak. Kuşağın üstünde ve dizde, 0°'de görünmeyen dolgu da burada.
- `A_ust`: belden yukarısının tamamı.
- `B_govde`: karın ve bel. `B_kol_bas`: göğüs, omuzlar, baş, kollar, yay, ok ve **sadak**.

0°'de katmanlar üst üste gelince v4'ün karesi birebir çıkıyor (A ve B, on kare, betik denetliyor).

## Dönme

**+ açı yukarı, − açı aşağı.** Resim sola bakıyor; düğümler yön çevirmesinin (`Visual.scale.x`) altında kaldıkça aynı değer iki yönde de doğru. Godot'ta `rotation = +açı` (radyan).

- **A:** `Ust` düğümü bel noktasında, `rotation = açı`. Göz ışığı bunun altında.
- **B:** `Govde` düğümü bel noktasında, `rotation = açı / 2`. Onun altında `KolBas` düğümü omuz noktasında, `rotation = açı / 2`. Göz ışığı `KolBas`'ın altında.

Düğümün yeri karede bir değişir (kaynak px, `Figure` ölçeğinin içinde):

| Kare | Bel, köke göre | Omuz, bele göre (B) |
|---|---|---|
| 07 | 0, −131 | −1, −14 |
| 08 | 0, −106 | 0, −22 |
| 09 | 0, −107 | 0, −24 |
| 10 | 0, −111 | −1, −38 |
| 11 | 0, −112 | 2, −40 |
| 12 | 0, −112 | 6, −40 |
| 13, 14, 15 | 0, −113 | 6, −39 |
| 16 | 0, −112 | 2, −33 |

**Paketleme:** `bacak` bugünkü `attack.png` hücresine sığıyor, 07–16'nın yerine girer. Üst katmanı dönme noktasına göre kes; o zaman `offset` her karede aynı kalır, yalnız düğümün yeri değişir.

| Katman | Neye göre | `offset` (hücrenin köşesi) | Hücre |
|---|---|---|---|
| `A_ust` | bel | −266, −209 | 403 × 318 |
| `B_govde` | bel | −44, −71 | 98 × 76 |
| `B_kol_bas` | omuz | −265, −169 | 396 × 292 |

Göz ışığı da `A_ust` ya da `B_kol_bas` hücresiyle kesilirse aynı `offset`'i kullanır. On karede iki yol da yaklaşık 5 MB ekliyor; B daha pahalı değil.

**Kodda değişecek:** `ArcherVisual._set_frame` yalnız doğrudan çocukları geziyor ve hepsini `Sprite2D` sayıyor; iç içe düğümde bozulur. `ArcherStats.muzzle` (31, −27,5) artık yalnız 0°'nin değeri.

## Açının gidişi

`t`: saldırının başından beri geçen süre (sn). Açı kareye bağlı olmak zorunda değil, her fizik karesinde değişebilir.

```gdscript
const ALT_SINIR := {7: -3.0, 8: -3.0, 9: -14.0, 10: -42.0}   # B; A'da 10. kare -40.0

var pay := smoothstep(0.40, 0.60, t) if t < 1.15 else 0.0     # 07–10 çıkar, 11–16 hedefte, 17'de 0
var aci := maxf(hedef_aci * pay, deg_to_rad(ALT_SINIR.get(kare, -60.0)))
```

**Alt sınır tarifte yoktu, ben ekledim.** 07–09'da yay zaten aşağı bakıyor (ok 08'de yaklaşık 40°, 09'da 23° aşağıda). Sınır olmazsa ok bir an yere dik giriyor. Yukarıda sınır gerekmiyor.

**Öneri, yumuşak dönüş:** tarifte 16'dan 17'ye geçerken açı bir karede 0'a düşüyor; 40–60°'de sıçrama görünüyor. 14. karede başlayıp 17'ye kadar (230 ms) inerse sıçrama kalmıyor ve yay basamağa daha az giriyor (aşağıdaki tablo):

```gdscript
pay *= 1.0 - smoothstep(0.92, 1.15, t)
```

GIF'lerin sonunda önce tarifteki dönüş, sonra bu öneri var.

## Nişan açısı

Açı, okun ucundan oyuncuya bakılarak bulunursa ok hedefi ıskalar, çünkü uç da dönüyor. Aşağıdaki formülle ok çizgisi hedefin tam ortasından geçer.

`hedef`: köke göre (önde, yukarı), birim. Gerili karenin (11) ölçüleri.

```gdscript
# A
func nisan(hedef: Vector2) -> float:
	var d := hedef - Vector2(0.0, 14.0)
	return clampf(d.angle() - asin(minf(13.5 / d.length(), 1.0)), -PI / 3.0, PI / 3.0)

# B: omuz da yarım açıyla yer değiştirir, dört adımda oturur
func omuz(a: float) -> Vector2:
	return Vector2(0.0, 14.0) + Vector2(-0.25, 5.0).rotated(a / 2.0)

func nisan(hedef: Vector2) -> float:
	var a := 0.0
	for i in 4:
		var d := hedef - omuz(a)
		a = d.angle() - asin(minf(8.5 / d.length(), 1.0))
	return clampf(a, -PI / 3.0, PI / 3.0)
```

Burada y yukarı artı. Oyuna çevirirken: `x = kök.x + yön × önde`, `y = kök.y − yukarı`.

## Ok çıkışı ve göz ışığı (11. kare)

- **Okun ucu:** A `Vector2(0, 14) + Vector2(31, 13.5).rotated(a)`; B `omuz(a) + Vector2(31.25, 8.5).rotated(a)`.
- **Okun yönü:** `(yön × cos a, −sin a)`.
- **Göz:** A `Vector2(0, 14) + Vector2(2.125, 12.625).rotated(a)`; B `omuz(a) + Vector2(2.375, 7.625).rotated(a)`. Işık dönen düğümün altındaysa bu hesap gerekmez; 07–10'da da kendiliğinden doğru yerde kalır.

Köke göre (önde, yukarı), birim:

| Açı | A ok ucu | A göz | B ok ucu | B göz |
|---|---|---|---|---|
| −60° | 27,2 / −6,1 | 12,0 / 18,5 | 25,3 / −4,4 | 10,1 / 20,2 |
| −40° | 32,4 / 4,4 | 9,7 / 22,3 | 30,9 / 5,2 | 8,2 / 23,1 |
| −20° | 33,8 / 16,1 | 6,3 / 25,1 | 32,9 / 16,3 | 5,5 / 25,3 |
| 0° | 31,0 / 27,5 | 2,1 / 26,6 | 31,0 / 27,5 | 2,1 / 26,6 |
| +20° | 24,5 / 37,3 | −2,3 / 26,6 | 25,3 / 37,6 | −1,5 / 26,9 |
| +40° | 15,1 / 44,3 | −6,5 / 25,0 | 16,5 / 45,2 | −5,0 / 26,0 |
| +60° | 3,8 / 47,6 | −9,9 / 22,1 | 5,6 / 49,5 | −8,1 / 24,1 |

## Aşağıda nereye kadar temiz

**−60°'de yay ve ok zemine giriyor.** Düz yerde, zemin çizgisini geçmeden son açı:

| Kareler | A | B |
|---|---|---|
| 11 (gerili, atış) | −47° | −49° |
| 12 | −35° | −40° |
| 13 | −39° | −51° |
| 14, 15 | −39° | −56° |
| 16 | −23° | −24° |

Aynı yerde duran oyuncuya açı zaten küçük: 110 birimde −5°, 30 birimde −19°. Orada hepsi temiz.

**Basamağın kenarında** (kenar, kökün en çok 22 birim önünde) ok ucu boşlukta kalıyor. Nişan alırken B −60°'ye, A −54°'ye kadar temiz. Atıştan sonra yay elde devrildiği için alt ucu basamağın üstüne biniyor. En çok kaç kaynak pikseli (ekranda yarısı) ve ne kadar süre:

| Açı | A, tarifteki dönüş | A, yumuşak dönüş | B, tarifteki dönüş | B, yumuşak dönüş |
|---|---|---|---|---|
| −30° | 7 px, 110 ms | temiz | 5 px, 110 ms | temiz |
| −40° | 17 px, 170 ms | 4 px, 60 ms | 12 px, 110 ms | temiz |
| −50° | 24 px, 350 ms | 14 px, 170 ms | 16 px, 170 ms | 5 px, 60 ms |
| −60° | 26 px, 550 ms | 20 px, 410 ms | 15 px, 350 ms | 7 px, 150 ms |

- **Kenardan daha içerideyse** −60°'de ok ucu da basamağa girer: uç, kökün 25–27 birim önünde ve zeminin 4,5 (B) ya da 6 (A) birim altında. O atış zaten basamağa çarpar. **Öneri:** ok ucu zeminin içindeyse ateş etmesin.
- **Diz:** yay A'da −19°'den, B'de −14°'ten sonra ön dizin **önünden** geçiyor. İçine girmiyor; elde tutulan yay gibi önde çiziliyor.

## Örtülen yerler neyle doldu

Yeni çizim yok; hepsi 0°'de üstü kapalı yerler.
- **Bel:** gövdenin o yerdeki kendi pikselleri; kıyısı gövdenin kendi dış çizgi rengi.
- **Ön diz (07–09'da el ve yay örtüyor):** aynı videonun 10. karesindeki aynı bacak. Ön ayak bu karelerde yerinden oynamıyor; 07'de 1 px kaydırıldı.
- **Koltuk altı (B):** karnın kendi teni, komşu piksellerden yayıldı.
- **Elin ve yayın bacağa düşen koyu kenarı** üst katmana geçti (07'de 82, 08'de 247, 09'da 69 piksel); el kalkınca bacakta koyu çizgi kalmıyor.
- **08'de uyluğun üst kenar çizgisi** (3 satır, 10. kareden) kalçaya doğru en çok 6 px aşağı indi, çünkü o karede kalça daha alçak. Çizgi yine kaynağın kendi pikseli.

## Bilinenler

- **B'de sadak ve göğüs omuz katmanında.** Sadağın gövdesi kolun arkasında kaldığından, sadak karınla dönerse okları havada kopuk duruyor.
- **A'da −40°'den sonra** karnın alt kenarı kuşağın üstüne biniyor ve orada dış çizgi yok. B'de gövde yarım açı döndüğü için daha az.
- **08'de yukarı bakarken** yayın alt ucunda kısa bir kiriş parçası görünüyor (50 ms). Kirişin gerisi kaynakta bacağın arkasında çizilmiş; uydurmadım.
- **Dönen kenarlar hafif tırtıklı**, çünkü oyun en yakın pikselle örnekliyor. Önizlemeler de öyle çizildi.
- Her karede, her tam derecede tarandı: dikişlerde boşluk yok. Kol ile uyluk arasındaki doğal aralık kapanırken birkaç açıda 1–7 piksellik nokta kalıyor.
