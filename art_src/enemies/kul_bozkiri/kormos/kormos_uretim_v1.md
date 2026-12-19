# Körmös üretimi v1: C yolu, her parça ayrı (19 Aralık 2026)

> **BIRAKILDI (19 Aralık 2026 gecesi):** Körmös artık taş dev değil, ölü bozkır savaşçısı. Geçerli belge: `../kormos_tasarim.md`.

Onay Şef üzerinden; kullanıcı: "C deneyelim [...] modüler, her parça ayrı ayrı üretiliyor". Seedream 5 Lite (`bytedance-seedream-5-lite`), 1:1, 2K, adet 1. **3 resim, 318 kredi** (sayaç 33154 → 33472; kalan **5.892**, indirimli hak 24). Çağrı yinelenmedi. Akış ZwoizbQzxbh4fjS8MdzR.

| Parça | Düğüm · üretim | Referans |
|---|---|---|
| Gövde | HGYYRSTBZ3nc6YLT03Zf · Gckbx1CtuAaD9IZXlZX5 | onaylı çırak (vv68b5pCfEo6L1MIcDyi) |
| Silah | yRssD3YVBk3iFJaswqmB · VTA1Ot8PQueCtZR1O4Rq | üretilen gövde |
| Zırh | IGvFosqYA2n7mFv1CUwZ · ywvkppf27676zILzvtwn | üretilen gövde |

## Sonuç (gözle bakıldı)
**Gövde: kısmen tuttu, kullanılabilir.**
- Tutan: dik ve heybetli duruş, geniş omuz, iri önkol, kapalı göğüs, çatlak kabuk, sıkılı diş, sönük göz, keçe, zincir, sargı; renk neredeyse gri A. **Omuz çıplak ve tam çizili.**
- Tutmayan: ayaklar çıplak değil, çıraktan kopyalanmış **kahve çizme** var (sağdakinin burnu taş). Zırhın altında çıplak ayak yok.
- Baş büyük: boyun yaklaşık 5,5'te biri (istenen 7). Figür tıknaz ve iri duruyor.
- Yakın yumruk gövdenin yanında; istenen duruştan farklı, ama sap iki yumruktan düzgün geçiyor. Silah K1'den daha yatık (yaklaşık 27°).
- Bel kemiği taş yığını gibi; dizlerde istenmemiş iki kırık daha var. Zincir yakın bilekte değil, uzak bilekte.
- Piksel iriliği çıraktan kaba: kaynakta figür boyu kabaca 195 piksel, çırakta 294. Oyun boyunda göze az batıyor.

**Silah: biçimi tutmadı, parça olarak kullanılabilir.** Balta ağzı yok; iki ucu da sivri, yani kazma. Çizgi, ışık, sap kalınlığı ve temizlik iyi.

**Zırh: yarısı tuttu.**
- Omuz demiri iki parça çıktı (bilezik ve kubbe). Yalnız kubbe kesildi; omza oturuyor.
- **Çizmeler tutmadı:** model gövdedeki kahve deri çizmeyi kopyaladı, yalnız ağzına demir halka koydu. Griye dönünce koyu deri çizme gibi duruyor, demir değil; sağdakinin burnu hâlâ taş.

## Yerelde ne yapıldı (kredisiz; `tools/kormos_parca.py`, `tools/kormos_birlesik.py`)
Parçalar yeniden çizilmedi, boyanmadı.
- Yeşil zemin kesildi. Her şey gövde 312 px olacak ölçüde indirildi (ekranda 156 px).
- Renk gri A'ya çekildi, parlaklık aynı kaldı; kahve çizme böyle griye döndü, kemik soluk kaldı.
- Silah %85'e küçültüldü, yaklaşık 16° döndürüldü, iki yumruğun ortasından geçirildi.
- Omuz demiri %80; çizmeler %66 ve %68, yakındaki 9° döndürüldü. Çizme ağzının koyu boşluğu kesildi ki bacak içine girsin.
- Yumruklar gövdenin kendi pikselinden ayrı katman yapıldı; sap avucun arkasından geçiyor.

`govde_v1.png`, `silah_v1.png`, `zirh_v1.png` aynı tuvalde, üst üste konunca hizalı. `katman/`: altı katman ve sıra (`katman.json`). `*_ham.png`: gelen resimler. Önizleme: `kormos_birlesik_onizleme.png`.
Keçe, zincir, sargı ve bel kemiği hâlâ gövdenin içinde; ayrı katman yapılmadı.

## C yolu işe yarıyor mu?
- **Evet, silah ve omuz demiri için:** ikisi de gerçekten ayrı, altlarındaki gövde çizili, biri değişince yalnız o 106 kredi.
- **Ayak için henüz hayır:** gövdenin ayağı çizmeli geldi.
- Gövdeyi referans vermek ışık ve çizgiyi tutturdu, ama gövdedeki kusuru da (kahve çizme) taşıdı.
- **Açık kalan:** bu kazanç durağan resimde geçerli. Hareket videosu tek, birleşik figürden çıkar; parça değişirse ya video yeniden üretilir ya da parça her kareye ayrıca oturtulur. Bu denenmedi.

## İstemler
### Gövde
> One single full figure on one flat, uniform, matte medium green background (#3FA35B): an ancient ash warrior, an enemy sprite for a 2D side-scrolling pixel-art game, in strict side view, facing left. He fills three quarters of the picture height, with empty green on every side and between the arms and legs.
>
> STYLE: the reference image is a sample of drawing style only: copy its fine pixel size, thin near-black outline, soft 3 to 4 tone shading and light direction. The figure in this picture is a new character with his own body, face, clothes and colours.
>
> POSE: he stands upright and proud, chest out, head high, looking to the left, ready for a duel. His feet are wide apart and his weight is low in the legs. Both fists are closed in front of his body, as if around a diagonal pole: the near fist at the hip, the far fist higher and further left at chest height. Both fists are empty.
>
> BODY: a tall, imposing, broad-shouldered champion, seven heads tall, with a strong neck, a narrow waist and very big, heavy forearms and fists. His whole body is solid, hardened ash: a thick grey crust in large plates with three or four wide cracks. Solid, closed plates cover the whole chest. At the waist the crust is broken and a little pale bone shows.
>
> HEAD: bald, covered by the same ash crust, with a heavy brow, a nose and broad cheeks. Small matt grey eyes lie deep in dark hollows. The lips are parted over one narrow row of clenched teeth.
>
> Shoulders, shins and feet are bare ash crust. He wears a dark grey cloth strip wrapped around the near forearm, a short broken chain hanging from the near wrist, a ragged dark grey felt cloth around the hips.
>
> COLOURS: neutral cement grey for the ash, pale greyish white for the bone and teeth, near-black for the iron. Everything is matt and opaque.

### Silah
> One single object alone on one flat, uniform, matte medium green background: the weapon of the warrior in the reference image, a separate item sprite for a 2D side-scrolling pixel-art game. The picture contains only this weapon and empty green.
>
> WEAPON: one long, heavy two-handed war pick-axe. Its head is one solid block of hammered black iron with a broad axe blade on one side and one thick curved spike on the opposite side. Its shaft is long, perfectly straight, plain and dark grey, as thick as fits into the warrior's fists, with a small black iron cap at the lower end.
>
> PLACEMENT: strict side view, the flat side of the head faces the viewer. The weapon lies diagonally across the picture: the head at the upper left, the end of the shaft at the lower right, the shaft rising towards the left at about 30 degrees. The axe blade points down, the curved spike points up. The weapon is as long as the warrior in the reference image is tall, drawn at the same scale.
>
> STYLE: the same artist as the reference image: the same pixel size, the same thin black outline, the same soft 3 to 4 tone shading, the same light direction from above.
>
> COLOURS: near-black hammered iron with a dull grey edge, dark neutral grey shaft. Everything is matt and opaque.

### Zırh
> Exactly three separate, empty pieces of armour on one flat, uniform, matte medium green background: one shoulder plate and one pair of boots, made for the warrior in the reference image, separate item sprites for a 2D side-scrolling pixel-art game. The picture contains only these three pieces and empty green.
>
> SHOULDER PLATE: one large, rounded plate of hammered black iron with a thick plain rim. It is drawn in the upper right part of the picture, at the same place and angle as the warrior's near shoulder, the right one in the reference image, and slightly larger than that shoulder, so that it covers it completely.
>
> BOOTS: two heavy, thick, plain boots of hammered black iron that reach almost to the knee, with a solid iron toe and a wide iron rim at the top. The left boot and the right boot are drawn at the same places, with the same angles and the same toe directions as the warrior's two lower legs in the reference image, each slightly wider and taller than that lower leg and foot, so that it covers them completely.
>
> SCALE AND STYLE: same scale and same framing as the reference image, drawn by the same artist: the same pixel size, the same thin black outline, the same soft 3 to 4 tone shading, the same light direction from above.
>
> COLOURS: near-black hammered iron with a dull grey edge. Everything is matt and opaque.
