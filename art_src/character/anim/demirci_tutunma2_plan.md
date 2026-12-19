> Kredisiz deneme yapıldı, klip pakette: `demirci_tutunma2_kod_notu.md`. Aşağıdaki video önerisi yalnız o beğenilmezse geçerli.

# Tutunma 2: eller baş üstünde asılıp çıkma (19 Aralık 2026)

**Sonuç: eldeki videolarda YOK. Klip hazırlanmadı, `ledge_climb` ve paket değişmedi, üretim yapılmadı.** Kanıt: `demirci_tutunma2_eksik.png` (`tools/demirci_tutunma2_eksik.py`).

## Neye bakıldı
- `demirci_tutunma_v1.mp4`, 97 kare: 14–21 tek el havada, açık parmaklı uzanış (öteki elde kılıç). 22'de gövde zaten köşenin üstünde. 23 bulanık ve çift kılıçlı. İlk temas 24–26: göğüs kenarda, baş köşenin üstünde. Elle asılma ve çekiliş hiç yok. Nedeni: blok çıraktan alçaktı, istemde de "hiç asılı kalmasın" yazıyordu.
- Uzanış karesi bütün hâlinde köşeye indirilse el kenarı kavramıyor; 26'ya geçişte gövde 18 birim (ekranda 70 px) karesiz atlıyor. Arayı kaydırarak doldurmak yasak listesinde.
- `demirci_jump_v1`, `_hava_v1`, `_kombo_v1`, `_darbe_olum_v1`: 4–6 karede bir örneklenerek bakıldı. Eller baş üstünde olan kareler kılıç kaldırma ya da zıplama savruluşu; asılma ve çekiliş yok.

## Önce netleşmesi gereken ölçü
Bir karakter boyu 60–75 değil, **37 birim** (294 / 8; ekranda 147 px, 1 birim = 4 px). Uzanan elin ucu ayağın **44 birim** üstünde. Köşe 60–75 birim yukarıdayken eller 16–31 birim boşta kalır.
- **Önerim: köşe ayağın 36–46 birim üstündeyken tutunsun.** Zıplama 48 birim olduğundan yerden çıkılabilen yükseklik bugünkü 70'ten kâğıt üstünde yaklaşık 94'e çıkar (oyunda denenmedi).
- Gerçekten 60–75 isteniyorsa bu çizimle değil, daha yüksek zıplamayla ya da duvardan sıçramayla olur; ayrı karardır.
- Kod için uyarı: bugünkü `max_rise_speed` (60) hızlı yükselirken tutunmayı engelliyor; yeni aralıkta bunun da denenmesi gerekir.

## Adım 1 yapıldı (19 Aralık): asılı duruş resmi
106 kredi, kalan 6.422. Dosyalar `demirci_tutunma2_asili_v1.png` (ham), `demirci_tutunma2_asili_kare.png` (oyun boyu), `demirci_tutunma2_resim_onizleme.png` (karşılaştırma), `tools/demirci_tutunma2_resim.py`.
- Duruş ve kimlik uygun: iki elle asılı, baş kenarın altında, kılıç kında. Siluet okunuyor.
- Resim ham hâliyle başlangıç karesi OLMAZ: blok üç boyutlu çizilmiş, üstte çıkış için yer yok, renkler canlı. Figür temiz ayrılıyor; düz mavi bloklu kareye bütün hâlinde yerleştirilirse kullanılabilir (adım 2).
- Taşınan kusur: iki elin tepesi 14 px farklı; düz köşede uzak el kenarın biraz üstünde, yakın el biraz altında kalıyor. Yakın kol ve diz bloğun ön yüzünün önünde. Baş eni +%8, önlük boyu −%9, gölge az, çizgi kalın.
- Köşe, ayakta olsa ayağının geleceği yerin 46 birim üstünde: 36–46 aralığının üst ucu.
- Risk: başlangıç karesi bu canlı renklerle, bitiş karesi oyunun soluk renkleriyle olursa video arada renk değiştirebilir.

## Üretim önerisi (adım 2 ve 3 onay bekler)
| Adım | Araç | Kredi |
|---|---|---|
| 1. Asılı duruş (başlangıç karesi) | Seedream 5 Lite `bytedance-seedream-5-lite`, 2K, 1 görsel, referans `AVcDRqHf4trrXFqzpkwT` | 106 (indirimli; liste 212) |
| 2. Mavi bloklu başlangıç ve bitiş kareleri | ElevenLabs sandbox, 2 çalıştırma | ~4 |
| 3. Asılıdan çıkış videosu | Seedance 2.0 Mini `bytedance-seedance-v2-mini`, 480p, 9:16, 4 sn, sessiz, başlangıç + bitiş karesi | 1.706 |
| **Toplam** | | **~1.816** |

- Bedeller önceki aynı ayarlı üretimlerden; üretimden önce `estimate_only` ile yeniden alınır. Son bilinen kalan 6.528; sonrası ~4.712.
- Önerilen üst sınır **1.950**: resim tutmazsa bir kez daha denenebilsin (+106). Resim beğenilmeden video üretilmez.
- Yalnız video (~1.710) da olur, ama model önceki videoda asılmayı kendiliğinden yapmadı; başlangıç karesi asılı olursa bu risk çok azalır.
- **Kılıç kında olacak.** İki el boş kalır, zıplama ve beklemede de kılıç kında olduğundan geçişler tutar; namlunun uzaması ve kılıç sıçraması sorunu kalkar.
- Kadraj 1080×1920, ölçek önceki videoyla aynı (birim başına 20,2 px): asılı 49 + ayakta 37 = 86 birim ≈ 1.740 px, sığar. Köşe üstten ~840 px; blok oradan karenin altına kadar iner, yer görünmez.
- Beklenen klip: 9–11 kare, 400 ms civarı: kavrama 60, gerilme 40, çekiliş 110, dirsek ve göğüs üstte 70, diz 50, doğrulma 70. Süreler kareler gelince kesinleşir. Asılı bekleme yok.

### İstem taslağı 1, asılı duruş (Seedream)
> Exactly the same young blacksmith's apprentice as in the reference image, same pixel-art style, colours, thin dark outline, face and slim body with narrow shoulders. ONE single figure, exactly side view, facing right. He HANGS from the upper left corner of a tall solid plain blue block: both arms stretched straight up above his head, both bare hands firmly gripping the top edge of the block, fingers bent over the edge and lying on its flat top. His whole head is clearly BELOW the edge. The body hangs long and heavy straight down just left of the block's vertical side, chest facing the block, hips slightly back, one knee a little bent with the toe against the side of the block, the other leg hanging free. Eyes look up at the edge.
> The sword is in its scabbard at the waist, only the hilt shows; no sword in the hands. Clothes exactly as in the reference: short closed orange headband without any ribbon or tail, messy black hair, brown shirt with rolled sleeves, dark leather bracers, dark grey leather apron in front of the legs, red sash with one short hanging end, dark brown trousers, brown boots, one small glowing ember on the chest.
> The block is a flat uniform blue rectangle with a razor-sharp corner, no texture, no shading. The background is flat uniform matte green. No ground, no shadow, no text, no second figure, no hammer, no shield.

### İstem taslağı 2, çıkış (Seedance)
> The pixel-art blacksmith's apprentice from the start frame hangs by both hands from the edge of the solid blue block, then PULLS HIMSELF UP and CLIMBS ON TOP in one fast, powerful, flowing movement. Every key pose is athletic, full of weight and instantly readable as a black silhouette.
> 0 to 0.4 seconds, THE HANG: both hands grip the top edge, arms straight, the body hangs with its full weight and sinks slightly, the knees draw up a little.
> 0.4 to 1.2 seconds, THE PULL: the hands stay fixed on the edge, the elbows bend, the body rises straight up along the side of the block; first the eyes, then the chin, then the chest come above the edge; the toes push against the side of the block.
> 1.2 to 1.7 seconds, THE PUSH: the hands press down on the flat top, the elbows turn up and straighten, the torso leans forward over the block, the hips reach the edge.
> 1.7 to 2.2 seconds, THE KNEE: he throws one knee up onto the top, the other leg trails below the edge.
> 2.2 to 2.8 seconds: the second foot comes up, he rises from a low crouch to standing.
> 2.8 to 4 seconds: he stands on top exactly in the pose of the end frame, almost motionless.
> The hands never let go of the edge and never slide before the chest is above it. No jump, no swing, no spin, no somersault. Always in side view, the face looks right.
> THE BLOCK is a perfectly flat, uniform blue rectangle with a sharp corner; it never moves or changes, has no texture, shading, shadow or cracks. The character is always beside it or on top of it and is never hidden by it. No blue light on the character.
> THE SWORD stays in the scabbard at the waist the whole time, only one hilt visible; it is never drawn, never touched; no second hilt; both hands are always empty.
> CLOTHES exactly those of the start frame in every frame: a short closed orange headband without any ribbon, tail or loose end; messy black hair; brown shirt with sleeves rolled above the elbow; dark leather bracers, bare fingers; dark grey leather apron with bib and straps, always in front of the legs, never a cape; red sash with one short hanging end; dark brown trousers; brown boots; a small round glowing ember at the same spot on the chest. Same slim body, same head size, same face, mouth closed, determined. No hammer, no shield.
> Camera exactly side-on and completely static: no zoom, rotation, panning, shake or following. The character keeps the same scale and always stays inside the frame. Flat, uniform matte green background, the same in every frame; no ground line, shadow, dust, speed lines, motion blur, afterimage or text. Crisp pixel-art style of the start frame, no deformation or drift.

## Sonra (kredisiz)
Her zamanki yol: kareler → 13 katman → eski klip `_v1` → paket → `demirci_tutunma2_onizleme.png`, GIF'ler, `demirci_tutunma2_kod_notu.md`. Bunlar kareler olmadığı için yazılmadı.
