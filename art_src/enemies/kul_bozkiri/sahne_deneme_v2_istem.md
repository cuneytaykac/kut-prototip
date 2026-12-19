# Kül Bozkırı sahne denemesi: sahne_deneme_v2 (19 Aralık 2026)

- Onay Şef üzerinden ("Üret"; tek resim, 106 kredi). `bytedance-seedream-5-lite`, 16:9, 2K, adet 1, tek çağrı; akış ZwoizbQzxbh4fjS8MdzR, düğüm owPmWvgnxBwJwIfCJl83, üretim cdLkxiw2EMYmqroQ0y2R.
- Referans: yalnız düğüm vv68b5pCfEo6L1MIcDyi (onaylı `hedef_294.png`, 3 kat). v1 bilerek verilmedi: model referans figürü kopyalıyor, iskelet Körmös geri gelirdi.
- Tahmin 212,1 (liste); ödenen 106 (%50 indirim).

İstem:

> One single wide side-view scene from a 2D side-scrolling pixel-art action game: exactly THREE figures stand apart on one flat horizontal ground line, in a row, all at the same distance from the viewer, seen exactly from the side, not touching or overlapping, with clear empty space between them. All three are drawn by the same artist at the same pixel size: fine pixel art with the pixel density of the reference image, the same thin near-black outline, the same soft 3 to 4 tone shading, the same light direction, a similar small number of muted colours.
> 
> LEFT: THE BLACKSMITH'S APPRENTICE, exactly the person in the reference image, unchanged: same face, same slim body, same size of head, same standing pose, facing right. Messy black hair, short closed orange headband, brown shirt with rolled sleeves, dark leather bracers, long dark grey leather apron, red sash, dark trousers, brown boots, the sword sheathed at the waist with only its dark hilt showing, one small round orange ember on the chest. Empty hands. He is the ONLY warm coloured thing in the whole picture.
> 
> MIDDLE: THE ASH WORKER, a strong labourer whose whole body is sculpted from packed, hardened ASH, like a grey clay statue of a working man covered in cracks. He is NOT a skeleton. He has a FULL, SOLID, MUSCULAR body: thick rounded upper arms, thick forearms, big heavy hands, broad shoulders, thick thighs and calves, heavy feet, all covered by a closed, cracked crust of cold grey ash. No bare bones on the arms, legs, neck or head. His head is a smooth, rounded, completely blank shell of ash, without eyes, nose, mouth or hair. Only in one place is the crust broken open: a large hole in the middle of the chest, with a few crooked, dirty-white ribs at its edge, and deep INSIDE this hole a clearly visible, round, soft, pale ICE-GREY light, like a cold dying lamp. Below the chest the waist is eaten away to a narrow, dark, hollow gap, where a thick column of ash joins chest and hips.
> His back is bent only a little, the head slightly forward. He is TALL: the top of his head is at the SAME HEIGHT as the top of the apprentice's head. He faces left. On his near shoulder sits one large, heavy, rounded shoulder plate of black iron with hammer marks. A short broken black iron chain hangs from his wrist. Around his hips a torn, ragged, cold grey felt cloth. With both hands he holds a big miner's pickaxe that rests on his shoulder: a pointed black iron head with two curved points, and a handle of cold dark GREY wood.
> 
> RIGHT: THE ASH BOAR, a huge wild boar made of the same packed ash, standing calmly on four short, thick legs, in strict side profile, facing left, only one side of the head visible. It is LONG AND LOW, stretched like a battering ram: from snout to tail it is almost TWICE as long as it is high. Its back reaches only to the chest of the apprentice, and its length is one and a third times the full height of the apprentice. It is the widest figure and takes up the whole right half of the picture. Heavy front, thin rear: a high hump over the shoulders, the back slopes down to a low rump, the head hangs low near the ground.
> The whole body, also the shoulder and the hump, is a cracked crust of cold grey ash plates, with a few bone-white ribs visible through a break in the flank. A ridge of pointed bone-white spines runs along the hump and back. ONE single small plate of black iron with hammer marks covers only the forehead; there is no other armour, the shoulder and the back are bare ash. Two short, thick tusks of BLACK IRON grow out of the LOWER JAW beside the snout and curve upward, dark as coal, each no longer than half of the head. The eye is only an empty dark hollow with a tiny dull grey dot, lifeless and matt. Dark grey hooves, dark grey far legs.
> 
> BACKGROUND: the Ash Steppe, a wide, empty, quiet plain covered in dark ash, a flat dark ground strip under the feet, very simple distant low hills and one or two small, cold, dead stone furnaces far away, pale cold hazy sky, low contrast, few details, drawn in the same pixel art, clearly quieter than the figures. All three silhouettes stand out cleanly.
> 
> COLOUR OF BOTH MONSTERS: strictly cold and almost colourless. The ash is neutral cold grey with a slight blue tint (#A3A5AB, #6E7078, #3F4148), like cement or cold fireplace ash; the bone is pale greyish white; the iron is near-black (#23262D) with a dull steel edge (#5A606B). NO beige, NO pink, NO brown, NO tan, NO red, NO navy blue, NO turquoise and NO orange anywhere on the monsters, their pickaxe or their hooves. Nothing on the boar shines. No fire, no lava, no sparks.
> 
> FRAMING: wide picture, the three figures together fill the width from left to right, everything fully inside the frame, feet on the same ground line. No text, no letters, no frame, no border, no interface, no health bars, no other characters.

## Sonuç (gözle bakıldı; ölçüler kabaca resimden)

| | v1 | v2 | İstenen |
|---|---|---|---|
| Körmös'ün boyu (çırağa göre) | %85 | %106 | %100 |
| Domuzun sırtı (dikensiz) | %71 | %74 | %76 |
| Domuzun uzunluğu (çırağın boyuna göre) | %81 | %103 | %131 |

- **Düzelen, Körmös:** dolgun, çatlak kabuklu beden; göğüste soğuk ışık; omuzda kara demir; kopuk zincir ve yırtık keçe duruyor; kazma omuzda.
- **Düzelen, domuz:** daha uzun ve alçak, bacaklar kısa; zırh yalnız alında ve siyaha yakın; turkuaz göz parıltısı gitti; kambur, çatlak kabuk, dikenler duruyor.
- **Tutmayan, ikisi:** kül gri değil açıkça MAVİ (domuzun omzunda yaklaşık #69808D; hedef #6E7078). "Slight blue tint" sözü ve mavi sözcükleri buna yol açmış olabilir. Taş dev ya da buz yaratığı gibi okunuyor, külden değil.
- **Tutmayan, Körmös:** ışık sönük değil, büyük ve parlak bir küre; saldırı işaretiyle karışır. Göğüs oyuğu ve içindeki kaburga yok, ışık kapalı göğsün üstünde duruyor. Yüz boş değil: siyah göz çukuru ve ağız izi var. Çok kaslı ve dimdik, yorgun işçiden çok dövüşçü; kambur kayboldu. Kazmanın sapı yer yer kızıl, iki ucu topuzlu, tek ağızlı. Bel boşluğu yerine karın kemik gibi beyaz.
- **Tutmayan, domuz:** dişler yine kemik rengi, demir değil. Gözde parlak beyaz nokta var. Uzunluk hâlâ kısa. Kafa gergedana benziyor. Böğürde çapraz kemikler tuhaf. Kemikler hafif pembe.
- **Çırak:** v1'deki gibi korundu. Arka plan sade ve uyumlu; figürlerin altında yumuşak gölge var.
- **Tarz:** çizgi ve piksel iriliği tutuyor, ama mavi düz yüzeyler çıraktan daha temiz ve parlak; v1'e göre biraz daha çizgi film gibi.
- **Ekran boyunda:** üç gölge v1'den iyi ayrılıyor; Körmös'te ilk göze çarpan göğüs ışığı.
- **Ders:** Seedream renk kodunu tutmuyor, sıfatı büyütüyor ("slight blue tint" → mavi, "light" → parlak küre). Kül için yalnız "neutral grey, like cement", ışık için "small faint grey-white spot" denmeli. v2'nin bedeni ile v1'in kambur duruşu ve kül dokusu birleştirilmeli. Domuzun dişi ve uzunluğu iki istemde de tutmadı; bunlar resimden sonra yerelde düzeltilebilir ya da yalnız domuzla üretilmeli.
