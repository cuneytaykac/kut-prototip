# Duvara tutunma, üç klip: video planı (23 Aralık 2026)

> Durum: B ÜRETİLDİ (23 Aralık, kullanıcı onayı "Evet, üretilsin"; 1.633 kredi, sınırın kendisi) ve üç klip bundan çıktı. A üretilmedi, gerek kalmadı. Kod notu: `demirci_tutunma3_kod_notu.md`.

## Seçilen yol
**Önce B (asılı durma → kopuş), başlangıç karesi temizlenen taslak. A (havadan yakalama) ancak B'nin kareleri temiz çıkar ve gerekirse.**

| | Taslaktan başlamak (seçilen) | İki elli resimden başlamak (`demirci_tutunma2_asili_v1`) |
|---|---|---|
| Videonun işi | nefes, sıkışma, itiş, dönüş | önce el bırakma, baş çevirme, boştaki ayağı duvara koyma; sonra aynı işler |
| 4 saniyede döngüye kalan | yaklaşık 2,2 sn | yaklaşık 1 sn |
| Bilinen risk | parçaların birleştiği yer ilk karelerde görünebilir | model hangi elin bırakacağını istemden almıyor (Okçu'da oldu) |
| Piksel, çizgi, renk | bizim karelerimizin aynısı | iri piksel, kalın çizgi, baş %8–15 büyük; yakın el ve diz duvarın 5 birim içinde |
| Bedel | 1.629 | 1.629 |

Kullanıcının onayladığı duruş, videonun ilk karesinin ta kendisi olur.
**A gerekmedi:** B'nin sıkışma kareleri (dizler kırık, kalça duvara yakın) yakalamanın çarpma anı olarak denendi ve tuttu. Önüne, eldeki eski videodan (`demirci_tutunma_v1.mp4`, 16. kare) kredisiz bir uzanma çizimi kondu.

## Bedel (`estimate_only`, 23 Aralık, sayaç 8017'de değişmedi)
| İş | Kredi |
|---|---|
| B: `bytedance-seedance-v2-mini`, 480p, 1:1, 4 sn, sessiz | 1.629 (1.628,77) |
| A: aynı ayar | 1.629 (1.628,77) |
| Kareleri yükleme | video başına 2–4 |
| **Yalnız B / ikisi birden, en çok** | **1.633 / 3.266** |

Videoda indirim hakkı kalmadı; tahmin ile gerçek bedel bugüne kadar aynı çıktı.

## Taslak duruş
`demirci_tutunma3_taslak_v1.png` (8 piksel = 1 birim), ölçüler `demirci_tutunma3_taslak_v1.json`, sayfa `demirci_tutunma3_taslak_onizleme.png`. Betik: `tools/demirci_tutunma3_taslak.py`.
Köke göre birim (x artı duvara doğru, duvar yüzü 7): avuç (8,0; 44,0), üst ayağın ucu (8,7; 20,9), alt ayağın ucu (8,5; 6,7), baş (0,0; 35,7). Kol yataydan 62° dik.
Parça birleştirme ve uzak uyluğun tonu yalnız taslakta; oyuna giren her kare videodan bütün hâlinde gelir.

## Kareler (yerelde hazır, 960 x 960, 1 birim = 16 piksel)
`demirci_tutunma3_B_bas.png` (taslak), `demirci_tutunma3_B_son.png` (aynalı `jump_rise` 00), `demirci_tutunma3_A_bas.png` (`jump_fall` 00). A'nın bitiş karesi B'den alınır. Betik: `tools/demirci_tutunma3_video_uclari.py`.

## B videosu: düğüm `tg0x72bpp7MsvN7jc27U`, akış `ZwoizbQzxbh4fjS8MdzR`
Üretilen istem, aynen. Kareler: 28–48 → `wall_hold` (yarım nefes ileri geri, uçlarda kısa duraklama); 53–66 ters sırayla → `wall_catch`; 72–80 → `wall_kick`.

> The pixel-art blacksmith's apprentice from the start frame hangs by ONE HAND on a sheer wall (the straight left edge of the solid blue block on the right), rests there and breathes, then KICKS OFF the wall with both feet and leaps away to the LEFT. Every key pose is heavy, athletic and instantly readable as a black silhouette.
>
> 0 to 0.4 seconds, THE SETTLING: he stays in the pose of the start frame; only the free arm on the left relaxes and sinks until it hangs loose, almost straight down, a little away from the body. It stays there for the whole hang.
>
> 0.4 to 2.2 seconds, THE HANG: ONE slow, deep breath, calm but clearly visible even when the picture is small. 0.4 to 1.3 seconds, breathing out: the chest sinks and the whole hanging body sinks by about the width of a hand, the knees bend a little more, his weight stretches the gripping arm and drags its shoulder up towards the ear. 1.3 to 2.2 seconds, breathing in: the chest fills and rises and the body comes back up to where it was. The hand on the wall and the toes of both boots stay fixed on exactly the same spots of the blue edge; they never slide, lift or change. The head stays turned to the left, the eyes stay fixed on a target far on the left. No other movement at all: no nodding, no looking around, no swinging, no twitching.
>
> 2.2 to 2.6 seconds, THE SQUEEZE: both knees bend deeply, the hips sink low and come close to the wall, the whole body coils like a spring. The toes stay planted on the wall, the hand still holds, the face still looks to the left.
>
> 2.6 to 3.0 seconds, THE KICK: both legs straighten explosively at the same time and push against the wall, the hand opens and lets go. At the end of the push both legs are fully stretched and the body is one long diagonal line: the toes of both boots still on the wall, the head far to the left. Only then the boots leave the wall and the body shoots off to the left and slightly upwards.
>
> 3.0 to 3.5 seconds, THE TURN: in the air his chest turns past the camera to face the left, away from the wall, the knees draw up, both closed fists come up in front of the chest.
>
> 3.5 to 4 seconds: he is in the air exactly in the pose of the end frame, facing left, almost motionless.
>
> Only ONE hand ever touches the wall: the hand of the raised arm on the right side of the picture. The other hand never touches the wall. He never climbs, never slides down, never turns his back to the camera, never stands on the ground. No spin, no somersault.
>
> THE BLOCK is a perfectly flat, uniform blue rectangle with one straight vertical edge; it never moves or changes, has no top surface, texture, shading, shadow, crack or outline. The character is always in front of it or beside it and is never hidden by it. No blue light on the character.
>
> THE SWORD stays in its scabbard at the waist the whole time, only the one small hilt is visible; it is never drawn and never touched; no second hilt, no blade. Both hands are always empty.
>
> CLOTHES exactly those of the start frame in every frame: a short closed orange headband without any ribbon, tail or loose end; messy black hair; brown shirt with sleeves rolled above the elbow; dark brown leather bracers, bare fingers; dark grey leather apron with bib and straps, always in front of the legs, never a cape; red sash with one short hanging end; dark brown trousers; brown boots; one small round glowing ember at the same spot on the chest. Same slim body, same head size, same face, mouth closed, determined. No hammer, no shield.
>
> Camera exactly side-on and completely static: no zoom, rotation, panning, shake or following. The character keeps the same scale and always stays inside the frame. Flat, uniform matte green background, the same in every frame; no ground line, shadow, dust, sparks, speed lines, motion blur, afterimage or text. Crisp, detailed pixel-art style of the start frame, thin dark outlines, no deformation or drift.

**B temiz sayılır, ancak:** el ve iki ayak ucu tutunma boyunca en çok 2 piksel oynar; duvardaki el hep aynı el; kılıç kında, ikinci kabza ve namlu yok; kurdele yok; itişte ayak hâlâ duvardayken bacakları açılmış en az bir kare var; dönüşte yüz bozulmuyor. Biri tutmazsa A üretilmez, önce Şef'e yazılır.
**Sonuç:** el, ayaklar, tek el, kın ve açılan bacaklar tuttu. Tutmayan iki şey: kurdele çıktı (karelerden temizlendi, sayılar kod notunda); kopuşta 73, 74, 77 ve 79 bulanık ya da bozuk (kullanılmadı).

## A videosu: düğüm `ZJiCULghBq6L67ITkMoM`, aynı akış (üretilmedi, onayı yok)

> The pixel-art blacksmith's apprentice from the start frame is in the air, flying to the right towards a sheer wall (the straight left edge of the solid blue block on the right). He CATCHES the wall with ONE HAND, slams against it, his bent legs take the impact and his whole weight comes to hang on that one arm. Every key pose is heavy, athletic and instantly readable as a black silhouette.
>
> 0 to 0.3 seconds, THE REACH: he drifts to the right. The arm on the side of the wall shoots up to the right towards the blue edge, fingers open; the other arm swings back to the left for balance.
>
> 0.3 to 0.5 seconds, THE GRIP: the hand hits the blue edge, the bent fingers close hard and hook into it. From this moment on this hand never moves, slides or opens again.
>
> 0.5 to 0.9 seconds, THE IMPACT: the body swings into the wall. The toes of both boots hit the blue edge, one boot high, the other one low; both knees bend deeply and absorb the weight, the hips sink low, the gripping arm is pulled completely straight and the shoulder is dragged up to the ear. The hair, the apron and the end of the red sash arrive later: they swing on towards the wall and then fall back.
>
> 0.9 to 1.5 seconds, THE SETTLE: the body springs back a little and comes to rest; the head turns away from the wall and looks over the free shoulder to the left.
>
> 1.5 to 4 seconds: he hangs exactly in the pose of the end frame, only calm breathing, otherwise motionless.
>
> Only ONE hand ever touches the wall. The other hand is always empty and never touches the wall. He never climbs, never slides down, never stands on the ground. No spin, no somersault.
>
> THE BLOCK is a perfectly flat, uniform blue rectangle with one straight vertical edge; it never moves or changes, has no top surface, texture, shading, shadow, crack or outline. The character is always in front of it or beside it and is never hidden by it. No blue light on the character.
>
> THE SWORD stays in its scabbard at the waist the whole time, only the one small hilt is visible; it is never drawn and never touched; no second hilt, no blade. Both hands are always empty.
>
> CLOTHES exactly those of the start frame in every frame: a short closed orange headband without any ribbon, tail or loose end; messy black hair; brown shirt with sleeves rolled above the elbow; dark brown leather bracers, bare fingers; dark grey leather apron with bib and straps, always in front of the legs, never a cape; red sash with one short hanging end; dark brown trousers; brown boots; one small round glowing ember at the same spot on the chest. Same slim body, same head size, same face, mouth closed, determined. No hammer, no shield.
>
> Camera exactly side-on and completely static: no zoom, rotation, panning, shake or following. The character keeps the same scale and always stays inside the frame. Flat, uniform matte green background, the same in every frame; no ground line, shadow, dust, sparks, speed lines, motion blur, afterimage or text. Crisp, detailed pixel-art style of the start frame, thin dark outlines, no deformation or drift.
