# Körmös parry tepkisi: kredisiz taslak ve video planı

23 Aralık 2026. **Durum: taslak, onay bekliyor. Oyunda değil, kredi harcanmadı.**
Bakılacaklar: `kormos_parry_taslak.gif` (solda bugün, sağda yeni), `kormos_parry_taslak_vurulurken.gif` (dört vuruş yerken), `kormos_parry_sayfa.png` (kareler ve siyah gölgeler).
Betikler: `tools/kormos_parry_taslak.py kare gif sayfa olc`, `kormos_parry_ortak.py`, `kormos_parry_sayfa.py`.

## Ne oynuyor

Çarpma donması (0,18 sn, vuruşun 1. karesi) aynen kalır. Donma bitince sayaç başlar:

| Saniye | Bölüm | Kareler | Ne görünür |
|---|---|---|---|
| 0,00–0,15 | Savrulma | s0 33, s1 33, s2 84 ms | Balta yukarı ve arkaya fırlar, gövde 27 derece geriye açılır, ön ayak yerden kesilir |
| 0,15–0,40 | Tutunma | t0–t6: 33, 33, 50, 33, 33, 33, 34 ms | Ön ayak geri basar, balta ağırlığıyla öne düşer, onu aşağı çeker |
| 0,40–1,60 | Sersemlik | d0–d9, 950 ms döngü | Çökük, balta yerde; bir derin, bir sığ soluk. En uzun duran kare 120 ms |
| 1,60–1,90 | Toparlanma | r0 90, r1–r3 70'er ms | Önce başını kaldırır, baltayı söker, duruşa döner |
| vurulunca | İrkilme | i0 50, i1 60 ms | Omuz ve baş geri sıçrar; balta, eller ve ayak yerinde |

Süre, itilme (22 birim), hasar ve 1,9 sn değişmedi. Göz ışığı hiçbir karede yok. Efekt karelere gömülmedi.

## Nasıl yapıldı

- Kaynak: onaylı vuruş kareleri (1, 2, 3, 4, 10, 11, 12, 13) ve vuruş videosunun kullanılmamış 41. karesi (ön ayağı havada).
- Gövde tek parça bükülür: ayak yerinde, açı dizden göğse doğru büyür, üstü katı döner. Parça kesilip kaydırılmadı.
- Baş her karede v6'nın aynı başı; çökükken 14 dereceye kadar öne düşer, savrulmada gövdeyle birlikte geriye gider.
- 41. karenin kuşağı onaylı laciverde çekildi. Çökük karelerde çene altındaki boşluk düz boyun gölgesiyle doldu.
- Arka ayak bütün karelerde duruştakiyle en çok 4 kaynak pikseli (ekranda 2) farklı.

## Siyah gölge denetimi

- **s2** tek başına "dengesi bozuk" okunuyor ve hazırlıktan ayrılıyor: hazırlığın en benzer karesiyle örtüşmesi %43. Savrulmanın yarısından uzun süre ekranda.
- **s0, s1, t0, t1, t2** tek kare olarak bakılınca hazırlığa benziyor (örtüşme %50–58); balta yukarıda. Toplam 182 ms, en uzunu 50 ms. Ayıran şeyler: gövdenin eğimi, geriye kayma, gözün sönük olması. Oyunda bakılmadan kesin denemez.
- **t6 ve döngü** saplı baltayla neredeyse aynı (%84–88). İkisi de "açık, vur" demek; bilerek böyle.

## "Güzel his" listesi

| Madde | Sonuç |
|---|---|
| a. Siluet | **Kısmen.** Doruk kare ve çökük duruş net; balta tepeden geçerken 5 kare hazırlığa benziyor |
| b. Üç aşama | **Karşılıyor.** Çarpma donması, savrulma, 84 ms tutulan doruk |
| c. Ağırlık | **Karşılıyor.** Baş ve gövde geriye gider, ön ayak kesilir, dizler çöküşte kırılır |
| d. Zamanlama | Oyunda bakılmadı. Süreler değişmediği için oyuncunun vuruş penceresi aynı |
| e. Oyunun desteği | Oyunda bakılmadı. Sarsıntı, toz ve parlama bugünküyle aynı kalır |
| f. Tutarlılık | **Karşılıyor.** Baş ve balta onaylı karelerden; 41. karenin ön çizmesi biraz yumuşak |

## Kaba yerler

1. İki el hep sapta. Balta "yana atılmıyor", kollarla birlikte geriye gidiyor.
2. Gerçek bir geri adım yok: ön ayak havalanıp geri basıyor, arka ayak oyunun itmesiyle kayıyor (bugünkü gibi, tozla).
3. Balta öne düşerken kaldırışın yolunu tersten geçiyor.
4. Çökük duruş, baltayı baston gibi kullanmak değil; vuruştan sonraki saplı duruşun daha çökük ve soluyan hâli.
5. En hızlı yer t3–t6: baş kare başına 22–27 ekran pikseli iniyor (33 ms'de). Düşüş olduğu için sert, ama kesik değil.
6. t3 (33 ms) tek başına sakin duruyor. Yüz ifadesi değişmiyor.

Yamalı ya da kukla gibi duran kare görmedim; yine de hareketi yalnız GIF'te ve durağan karelerde inceledim, oyunda değil.

## Kodlama'ya not (yalnız A onaylanırsa)

1. Bugünkü `hurt.png` kalır: kısa sersemlik (0,3 sn), hafif irkilme ve ölüm onu kullanıyor. Parry tepkisi ayrı klip olur, yalnız `clash()` başlatır.
2. Görünen kare **kalan süreden** seçilir: ilk 0,40 sn savrulma ve tutunma bir kez; kalan 0,30 sn'ye inince toparlanma; arası döngü. Döngünün her karesinden r0'a baş en çok 15 ekran pikseli atlar, yani nereden kesilirse kesilsin olur. 0,70 sn'den kısa sersemlikte bu klip kullanılmaz.
3. `take_hit` bugün her vuruşta `visual.stagger()` ile klibi baştan başlatıyor. Yeni klipte başlatmamalı: ilk 0,40 sn'de ve toparlanmada yalnız parlama; döngüde i0, i1, ardından döngü d5'ten sürer.
4. Sersemken ölürse `dissolve()` onu ayakta duran darbe karesine sıçratır. Çökükten sıçrama görünür; küle dönüş i0 karesinden başlamalı.
5. Tuval 800×640, kök (382, 617), sol yöne bakar. Balta arkada 37 birim, önde 38 birim, tepede 61 birim uzanır: vuruş sayfasının hücresi (552×528) sağdan dar gelir. Önerilen hücre 616×528, kök (314, 509); 26 kare, 5 sütun = 3080×3168. Balta ağzı vuruştaki gibi zemin çizgisinde kesilir.

---

# Video planı (ÜRETİLMEDİ, onay ister)

| | |
|---|---|
| Model | Seedance 2.0 Mini (`bytedance-seedance-v2-mini`) |
| Ayar | 480p, 1:1, 4 sn (97 kare), sessiz, adet 1 |
| Bedel | Son aynı ayarlı çağrı **1.629 kredi**. Güncel fiyat sorulmadı; resim yükleme ayrıca 2–4 kredi |
| Başlangıç karesi | Çarpma karesi: `vurus_kare/01.png`, yüzü `kormos_vurus_bas.png`'deki gibi etli tona çekilmiş |
| Bitiş karesi | Onaylı v6 duruşu, aynı yüzle, aynı yerde |
| Kadraj | 1280×1280, zemin #038435, figür 2 kat. Kök yatayda ortada (640), ayak 1200. Balta iki yana 300 kaynak pikseli açılır, her yanda yaklaşık 20 piksel pay kalır: dar |

Çarpma karesi seçildi, çünkü oyunda donan kare o; video oradan sürerse geçişte atlama olmaz.

## Saniye saniye

| Video (sn) | Oyunda | Duruş |
|---|---|---|
| 0,0–0,2 | donma | Çarpma karesi, kıpırtısız |
| 0,2–0,6 | savrulma, 0,15 sn | Öndeki el saptan kopar. Balta tek elle geriye ve yana savrulur, omuz hizasında arkada kalır; göğüs açık, baş geride, ön ayak havada |
| 0,6–1,2 | tutunma, 0,25 sn | Arka ayakla bir adım geri, diz kırık, balta arkadan aşağı düşer, ağzı yere değer |
| 1,2–1,6 | geçiş | Baltayı önüne çeker, başı yerde, sapı dik; iki eliyle üstüne yaslanır |
| 1,6–3,2 | sersemlik döngüsü | Çökük, baltaya baston gibi yaslanmış; iki ağır, dağınık soluk |
| 3,2–3,8 | toparlanma, 0,3 sn | Başını kaldırır, baltayı çeker, doğrulur |
| 3,8–4,0 | duruş | Bitiş karesi |

Vurulunca irkilme videodan istenmez; A'daki yöntemle yerelde yapılır.

## İstem

> The pixel-art steppe warrior from the start frame, a huge, broad, heavy fighter with a long two-handed axe, has just had his strongest blow knocked back. He is thrown off balance, staggers one step backwards to the RIGHT, slumps exhausted over his axe, and finally recovers his stance. He faces LEFT the whole time. Every key pose is strong and instantly readable as a black silhouette.
> 0 to 0.2 seconds: he is frozen in the pose of the start frame.
> 0.2 to 0.6 seconds, THE RECOIL: violently fast, the axe is flung backwards. The hand on the left lets go of the shaft and is thrown open into the air; the other hand keeps its grip and is dragged back by the axe, so that the axe head ends far behind him on the right, at shoulder height, NOT above his head. The whole torso arches backwards to the right, the chest is wide open, the head is thrown back, and the front foot on the left leaves the ground.
> 0.6 to 1.2 seconds, THE STAGGER: he catches himself with one heavy step backwards to the right. The weight lands on the bent back leg, the axe drops behind him and its blade hits the ground.
> 1.2 to 1.6 seconds: he drags the axe in front of him, plants the axe head on the ground close to his front foot with the shaft upright, and grabs the shaft with both hands.
> 1.6 to 3.2 seconds, DAZED: he hangs slumped over the upright axe like a man leaning on a post, knees bent, back round, head hanging low. He breathes heavily and unevenly: one deep breath with the shoulders rising high, then a smaller one. The feet and the axe head do not move at all.
> 3.2 to 3.8 seconds, THE RECOVERY: first he lifts his head and looks to the left, then he pulls the axe up with both hands and straightens his back.
> 3.8 to 4 seconds: he stands still, exactly in the pose of the end frame.
> He never falls down, never kneels, never sits, never jumps and never attacks. The axe never swings forward like a blow.
> FACE AND HEAD: the same weathered, gaunt old man's face as in the start frame in every frame: full ash-grey skin over the cheeks, nose and chin, a thick black drooping moustache, a closed mouth, the eyes hidden in deep black shadow under the helmet rim. The face stays visible and turned to the left; arms and axe never pass in front of it.
> VIEW: the body keeps the same three-quarter turn towards the viewer as in the start frame: the chest stays visible, the spiked shoulder plate stays on the right side of the picture. He never turns into a full profile and never turns his back.
> THE AXE: exactly one axe, rigid, with exactly the same length, shape and size in every frame: one half-moon blade with a short spike, a long dark shaft with a round iron knob at the end. The blade never flips to the other side of the shaft and never bends. At least one hand always holds the shaft. No second blade, no smear, no white arc, no motion blur: every frame is crisp, also during the recoil.
> LOOSE PARTS: the short chain loop under the left wrist cuff, the short piece of chain at the other cuff, the two ends of the blue sash and the torn dark loincloth swing a little later than the body and keep their length. Nothing falls off, nothing is added.
> CLOTHES AND BODY exactly those of the start frame and unchanged in every frame: a plain dark iron helmet with one single short spike on top; pale ash-grey skin; a dark fur collar and one spiked iron shoulder plate on one shoulder only; one dark leather strap across the bare chest; a dark navy-blue sash; a torn black loincloth hanging only in front; dark wrappings around the forearms and the shins; iron wrist cuffs; dark boots. No cape, no shield, no braids, no horns, no glow, no blood.
> Camera exactly static: no zoom, no rotation, no panning, no shake, no following. The character keeps the same scale the whole time and the ground height stays exactly where the boots stand in the start frame. The whole body and the complete axe stay inside the frame all the time, also when the axe is farthest behind him. The background is one flat, uniform, matte green, the same green as in the start frame, unchanged in every frame, like a studio key screen; no green light on the figure; no opponent, no ground line, no cracks, no debris, no shadow, no dust, no sparks, no speed lines, no text. Keep the look of the start frame exactly: same cold grey colours, thin dark outline and crisp pixel-art style, no deformation or drift.

## Beklenen kusurlar

| Kusur | Olasılık | Ne yapılır |
|---|---|---|
| Savrulma kareleri bulanık, beyaz izli, çift ağızlı | Yüksek (vuruşta 43 ve 44 böyle çıktı) | 3 temiz kare yeter; çıkmazsa A'nın s1 ve s2'si kullanılır |
| Bırakılan el bozulur ya da sapı yanlış tutar | Yüksek; en zayıf yer | O kareler elenir |
| Balta ters döner ya da boyu değişir (dik durunca) | Yüksek | Boy her karede ölçülür; bozuksa çökük duruş A'dan |
| Baş çok eğilir, v6 başı sırıtır | Orta–yüksek | 15 derecenin üstünde baş döndürülür ve raporlanır |
| Balta arkada kadrajdan çıkar | Orta | Pay dar; taşan kare atılır |
| Geri adım yüzünden kök kayar, bitişte duruşa oturmaz | Orta | Kareler tek kaydırmayla konur; toparlanma A'dan alınabilir |
| Yere düşer ya da diz çöker | Orta | İstem yasaklıyor; olursa ret |
| Yüz kurukafaya döner | Orta | v6 başı oturtulur |

**Kabul:** savrulmada en az 3 temiz kare, balta baş üstünde değil arkada; çökükte balta tek ve doğru boyda; en az 8 karelik kesintisiz soluk. Biri eksikse o bölüm A'dan tamamlanır. Çağrı yinelenmez.

---

# Öneri: önce A

A bugünkü şikâyeti karşılıyor: donuk kare yok, darbe okunuyor, açık olduğu belli, sonu önceden görülüyor. Kareler onaylı çizimden geldiği için çizim farkı küçük. Test odasında oynayınca iki soru cevaplanır: balta tepeden geçerken saldırı sanılıyor mu, çökük duruş yeterince farklı mı?

B'nin A'ya katacağı tam üç şey var: elin saptan kopması, gerçek geri adım, baltayı baston gibi kullanmak. Bunlar oyunda eksik gelirse B istenir. O zaman da A boşa gitmez: irkilme, toparlanma ve bozuk çıkan bölümler ondan tamamlanır.
