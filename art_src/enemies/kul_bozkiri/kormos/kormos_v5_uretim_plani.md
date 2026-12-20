# Körmös v5: üretim planı (kayıt)

> **Durum (20 Aralık 2026):** yalnız Adım 1 (silahsız gövde) üretildi ve v6 olarak kabul edildi. Adım 2 ve 3 gerekmedi. Geçerli görünüş: `kormos_v6_birlesik.png`.

Görünüş kararı: v4 onaylı (19 Aralık 2026). v5 onun toparlanmış hâli. **Her çağrı için kullanıcı onayı gerekir.**

Ortak ayar: Seedream 5 Lite (`bytedance-seedream-5-lite`), 1:1, 2K, adet 1. Resim başı 106 kredi (indirim sürerse; indirimsiz yaklaşık 212). Önce `estimate_only`. Çağrı yinelenmez. Referansı yüklemek daha önce resim başına 2-4 kredi tuttu.

| Adım | Ne | Referans | Kredi |
|---|---|---|---|
| 1 | Beden + baş + giyim, silahsız | `kormos_v5_ref_silahsiz.png` | 106 |
| 2 | Balta | `kormos_v5_ref_balta.png` | 106 |
| 3 | Giyim ayrı (yalnız gerekirse) | Adım 1'in beğenilen resmi | 106 |

Toplam 212, üçüncü adımla 318; yükleme ayrıca en çok 12. Her adımdan sonra durulur, sonuç gösterilir.

## Adım 1 istemi

> Redraw this exact character as clean, finished pixel art for a 2D side-view action game. Keep the reference's pose, proportions, camera angle and silhouette exactly: wide low stance, head turned to the left, the raised fist on the left and the lowered fist on the right both closed as if gripping a long pole, with only empty green background between and around them.
> He is a long-dead steppe warrior, a tall and heavily muscled human body with dry, ash-grey skin. The skin is one smooth continuous surface over clear muscles, ribs and collarbones, with three short old scars: chest, upper arm, thigh.
> Head: a plain rounded iron helmet with one short spike on top, a riveted brow band, a nose guard and cheek guards, a small flap of mail at the back of the neck. Gaunt face, two empty dark eye sockets, a drooping moustache, a bare clean-shaven grey chin and a bare neck.
> Clothing: a dark fur collar over the shoulder on the right that tucks under a curved leather strap crossing the chest; a spiked iron shoulder guard on the same shoulder; a wide slate-grey cloth sash knotted at the hip on the left; a torn black loincloth; cloth wraps from knee to ankle; plain dark boots.
> Each wrist wears a round iron shackle that wraps fully around it. A loop of broken chain hangs from the shackle on the left, two short links hang from the shackle on the right.
> Colours: cold only. Ash grey skin, blue-black iron, slate-grey cloth, charcoal leather. Soft light from the upper left.
> Pixel art: large, even, square pixels of one size over the whole figure, the same size as in the reference; a dark one-pixel outline; few flat tones per material; the helmet as simply shaded as the body.
> Full figure, centred, feet visible, flat uniform bright green background (#28BE50).

**Kabul:** duruş, oran ve iki yumruğun yeri referansla aynı (üst üste konunca balta sapı iki yumruktan geçer); ten pürüzsüz ve tek parça; çene ve boyun çıplak; miğferde tek sivri uç; göz çukurları boş; iki kelepçe halka; bütün renkler soğuk; piksel iriliği baş, gövde ve demirde aynı; zemin düz yeşil, eller boş.
**Ret:** duruş kayarsa, yüz değişirse ya da figür silah tutarsa.

## Adım 2 istemi

> Redraw this exact weapon as clean, finished pixel art for a 2D side-view action game. One long-shafted battle axe, alone, at the same angle and with the same proportions as the reference: a single wide half-moon blade, a short curved hook on the opposite side, a small spike at the tip, a riveted iron socket, a long straight plain dark shaft along its whole length, a round iron pommel at the end.
> Colours: cold blue-black iron, charcoal shaft. The cutting edge of the blade is a clear pale steel line, the lightest part of the image.
> Large, even, square pixels of one size, the same size as in the reference; a dark one-pixel outline; few flat tones; soft light from the upper left.
> Centred, the whole weapon visible, flat uniform bright green background (#28BE50).

**Kabul:** açı ve boy referansla aynı; sap düz ve kesintisiz; ağzın kenarı açık; piksel iriliği Adım 1 ile aynı; resimde el ya da figür yok.

## Adım 3 (yalnız gerekirse)

Gerek: giyim, Adım 1'in resminden temiz ayrılamıyorsa ya da altındaki ten hareket için lazımsa. Adım 1'in beğenilen resmi referans verilir; kürk, omuzluk, kayış ve kuşak çıkarılmış beden istenir. Giyim Adım 1'den kesilir, altı bu resimden gelir.

> Redraw this exact character with the same pose, proportions, head, shackles, loincloth, leg wraps and boots. His chest, both shoulders and waist are bare: the same dry ash-grey skin, muscles, ribs and collarbones continue over the whole upper body down to the top of the black loincloth.
> Same pixel size, same cold colours, same light, flat uniform bright green background (#28BE50).

**Kabul:** Adım 1 ile üst üste konunca baş, kollar ve bacaklar çakışır.

## Üretimden sonra

Ayırma `kes_yesil`, 312 px boya indirme, katman sırası: beden, giyim, baş, silah, eller, göz ışığı. Göz ışığı üretilmez, kodla yanan ayrı katmandır (`kormos_v5_goz_isik.png`, turkuaz tonu geçici).

**Bilinen riskler:** model referansın duruşunu iyi kopyalıyor, ama eğreti yerleri de kopyalayabilir. Piksel iriliği önceki denemelerde tam tutmadı; küçültürken eşitlenecek. Silahsız istenen figüre kendiliğinden silah koyabilir; bu yüzden balta ayrı.
