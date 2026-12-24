# Okçu: sırtından ok çekme videosu, hazırlık (23 Aralık; üretilmedi, Şef onayı bekleniyor)

Kullanıcı: "sırtından ok çekmeyi de ürettir". Kredi onayını kullanıcıdan Şef alıyor. Bu turda üretim aracı ve tahmin çağrılmadı.

## Ayar

- Model `bytedance-seedance-v2-mini`; 480p, 1:1, 4 sn, sessiz, adet 1.
- Başlangıç ve bitiş karesi bağlı.
- Bedel tahmini alınmadı. Önceki 4 saniyelik videoların tahmini 1.628,77 idi; ayrıca yükleme başına yaklaşık 2 kredi.
- Okçu sınırından 138 kredi kaldı; yeni onay gerekiyor.

## Kareler

Tuval 1152 × 1152, yeşil #038435, saldırı v3 karesi iki kat, kaydırma (272, 260). Bu, eski `video_bas_saldiri.png` yerleşimiyle birebir aynı: v12 aynı yolla kurulunca 0 piksel fark çıktı. Kamera kadrajı eski saldırı videosuyla aynı kalır.

- **Başlangıç:** `video_bas_oksokme.png`, saldırı v3'ün 91. karesi (bekleme 0, yay temizliği yapılmış). Yay soldaki elde, aşağıda.
- **Bitiş:** `video_son_oksokme.png`, saldırı v3'ün 23. karesi.
- Yan yana: `oksokme_bas_son_yan_yana.png`.

### Bitiş karesi neden 23?

- **20:** yayı ortadaki el (kalın koyu bant) kavrıyor; soldaki el okun arkasını tutuyor. Yay soldaki elde değil, el değiştirmenin son karesi. Bitiş olamaz.
- **23:**
  - Yay soldaki elde, orta yerinden, aşağıda yatay.
  - Ok yayın üstünden çapraz yatıyor; ucu sol aşağıda.
  - Kelepçeli el, yay elinin üstünde oku tutuyor.
  - Karede bulanıklık yok.
  - Ayakta duruyor; çömelme henüz başlamadı.
- **26:**
  - Ok kirişe oturmuş ve eller ayrık; yay eli de seçiliyor.
  - Ama yarı çömelik: dizler ve peştamal hareket içinde, uylukta kahverengi bulaşık bir leke var, eller hafif bulanık.
  - Bitiş 26 olursa videoya çömelme de girer; bu, "ayaklar yerinde" isteğine aykırı.

## Çelişkiler (Şef'e soruldu)

1. **Sadaktaki ok sayısı ters.**
   - Başlangıçta (91) sadakta iki tüy görünüyor, bitişte (23) üç.
   - "3'ten 2'ye" yazarsak karelerle çelişir.
   - İstemde önerilen satır: sadak başta başlangıç karesindeki, sonda bitiş karesindeki gibi.
   - Kareye çizim eklenmedi.
2. **Ayaklar tam yerinde kalamaz.**
   - 23'te duruş daha geniş: ön çizme yaklaşık 65 px öne gitmiş (91: x 223–275, 23: x 155–216; 339 ölçeğinde, ~8 birim). Arka çizme 15 px geride.
   - İstemde önerilen: ok öne inerken ön ayak tek küçük adım atar, arka ayak yerinde kalır.

## İstem (öneri)

> The pixel-art steppe archer from the start frame, a tall, broad-shouldered, muscular foot soldier with a recurve bow and a quiver on his back, takes ONE arrow from the quiver on his back and brings it down to his bow. Every key pose is strong and instantly readable as a black silhouette.
> THE BOW HAND NEVER CHANGES: the hand on the left side of the picture, with the dark wrapping on its wrist, holds the bow by its middle during the whole video, low in front of his hips, and never lets go of it. The bow never rises, never changes hands, and stays low as in the start frame.
> 0 to 0.4 seconds: he stands exactly in the pose of the start frame.
> 0.4 to 1.6 seconds, REACHING: ONLY the other hand, the one on the right side of the picture with the plain iron cuff, rises up over that shoulder to the quiver on his back. Its elbow points high up above the shoulder, clearly visible against the background, and the hand closes on the feathered end of one arrow in the quiver. From 1.0 to 1.3 seconds he holds this moment still: elbow up, hand at the quiver.
> 1.6 to 2.4 seconds, PULLING: the same cuff hand pulls exactly ONE arrow out of the quiver by its feathered end, up and forward over the shoulder.
> 2.4 to 3.2 seconds, BRINGING IT DOWN: the cuff hand brings the arrow forward and down in front of his body and lays it across the bow on top of the bow hand, the arrowhead pointing down to the left, exactly as in the end frame. At the same time the front foot (on the left side of the picture) takes one small step forward into the wider stance of the end frame; the back foot does not move.
> 3.2 to 4.0 seconds: he holds exactly the pose of the end frame, completely still.
> VIEW: the body keeps exactly the same three-quarter turn towards the viewer as in the start frame: the chest stays visible, the quiver stays on his back on the right side of the picture. He never turns into a full profile, never turns his back.
> THE BOW AND ARROWS: exactly one bow with exactly one thin string, the same size and shape in every frame. Only one arrow is ever in his hands. The quiver on his back looks exactly like in the start frame at the start and exactly like in the end frame at the end. No second arrow, no extra string, no smear, no motion blur, no white arc, no trail.
> CLOTHES AND BODY exactly those of the start frame in every frame: a tall upright pointed dark felt cap with a thick rolled brim; old dark cloth wrapped around his nose, mouth, chin and neck; his eyes in deep shadow under the brim; pale ash-grey skin; one dark strap across the bare chest; a grey-blue cloth and a torn dark loincloth at the hips; pale wrappings around the shins; dark boots; a dark wrapping on the bow wrist and one plain iron cuff on the other wrist. No helmet, no chains, no fur, no cape, no glow, no blood.
> Camera exactly static: no zoom, no rotation, no panning, no shake. Same scale the whole time; the ground stays exactly where the boots stand in the start frame. The whole body and the complete bow always stay inside the frame. The background is one flat, uniform, matte green, the same green as in the start frame, unchanged in every frame; no green light on the figure; no ground line, no shadow, no dust, no speed lines, no text. Keep the look of the start frame exactly: same cold grey colours, thin dark outline and crisp pixel-art style.

Kamera, zemin ve giysi satırları önceki saldırı isteminden aynen alındı. "undead", "skull", "socket" geçmez; göz ışığı istenmez.

## Çeviri (saldırı v3 ile aynı)

- Saldırı klibinin sabit oranı: k = 0,906 (`okcu_cevir_olcu.json`, `k_saldiri`).
- Renk eğrisi: aynı parlaklık eşlemesi (`egri`, saldırı v1 kareleri), sonra v12'nin 48 rengi.
- Yatay kayma: eski saldırının 0. karesindeki kalça yeri (`x0`). Alt kenar zemine.
- Dikiş denetimi:
  - videonun ilk karesi saldırı v3 91 ile, son karesi saldırı v3 23 ile piksel farkı ve gölge örtüşmesiyle karşılaştırılır;
  - oyunda bağlanan kare v3 23'ün kendisidir.

## Klip planı: saldırı v4 (hazırlık yine 800 ms)

| Aşama | Kareler | Süre |
|---|---|---|
| Ok çekme | Yeni videodan 4 kare (el kalkar; dirsek yukarıda, el sadakta; ok çekilir; ok öne iner) ve son olarak v3 23 | ~300 ms: 50, 80, 60, 50, 60. Sadak anı 80 ms tutulur |
| Diz çökme ve germe | 26, 29, 32, 35 | 4 × 75 = 300 ms |
| Gerili bekleyiş | 40 | 200 ms |
| Atış, ceza, kalkış | v3 ile aynı (66; 68, 70, 72, 76; 79, 81, 87, 89, 91) | 700 ms |

Toplam 1.500 ms.

- Düşen: **20.** 23 kalır: videonun son karesi onunla birleşir.
- Göz ışığı atıştan 450 ms önce, 350. ms'de yanar; 26'nın içine düşer (300–375 ms). 26, 29 ve 32'de göz yeri henüz ölçülmedi; v4 kurulurken ölçülür.
- v3 oyunda kalır; v4 gelince klip değişir.

## Sonuç (23 Aralık): üretildi, KÖTÜ

- Ayrıntı: `okcu_kormos_uretim_hazirligi.md`, "sırtından ok çekme videosu" bölümü.
- İnceleme: `anim/okcu_oksokme_v1_inceleme.png`.
- Yay iki kez el değiştirdi ve video bitiş karesine (v3 23) bağlanmadı.
- Klip planı uygulanmadı; saldırı v4 yok.

## Şef kararı (23 Aralık): KULLANILABİLİR, saldırı v4 kuruldu (kredisiz)

Yukarıdaki "KÖTÜ" yargısı geçersiz. Şef 97 kareyi inceledi: 7–10'daki el değişimi gerçek bir okçu hareketi, kusur sayılmaz.
- Bitiş karesi (23) tutmadı, kullanılmadı. Bağlantı 64 → v3 26 → 29: 62–64'te ve v3 26–32'de yay aynı (kelepçeli) elde.
- Klip, süreler ve göz yeri: `anim/okcu_kod_notu_v4.md`. Betikler `tools/okcu_oksokme_cevir.py` ve `tools/okcu_saldiri_v4.py`.
- Plan B (ayakta atış, video 68–80) kurulmadı: A'nın bağlantısı ölçüde ve karelerde kabul edilebilir.
