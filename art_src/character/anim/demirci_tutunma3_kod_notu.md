# Duvara tutunma, üç klip: kod notu (23 Aralık 2026)

`wall_catch`, `wall_hold`, `wall_kick` hazır. Paket ayrı bir klasörde bekliyor, **oyuna girmedi** ("Pakete alırken" bölümü). Godot'da içe aktarma ve oyunda sınama yapılmadı. Aşağıdaki kod örnekleri de denenmedi.
Kaynak: Seedance videosu `demirci_tutunma3_v1.mp4`; yeni çizim yok. Önizleme: `demirci_tutunma3_onizleme.png`, `demirci_tutunma3.gif` (oyun boyu), `_2kat.gif`, `_yavas.gif`.

## Klipler
| Klip | Klasör | Süre | Döngü | Yön |
|---|---|---|---|---|
| `wall_catch` | `demirci_wall_catch_katman` | 7 çizim, 215 ms (60 Hz'de 13 kare) | yok | duvara bakar (duvar +7) |
| `wall_hold` | `demirci_wall_hold_v2_katman` | 10 çizim ileri geri, 2,2 sn | **var** | duvara bakar (duvar +7) |
| `wall_kick` | `demirci_wall_kick_katman` | 6 çizim, 148 ms (9 kare) | yok | **yeni yöne** bakar (duvar −7) |

`facing` bugünkü gibi kalır: tutunurken `side`, kopuşta `-side`. Üçü de her karesinde kesilebilir. Kılıç hep kında; katman gizlemeye gerek yok.

## Bağlarken
1. **`pose_gap = 0`.** Yeni duruşta gövde kökün üstünde; 3,5 kalırsa el kayaya gömülür, kopuşta ayaklar duvardan kayar.
2. **`wall_kick`i sinyalin içinden başlatma, `PlayerAnimator._process`'ten başlat.** Sahnede `Visual`, `Animator`'dan önce işler. Fizik adımında `play()` çağrılırsa ilk çizim hiç görünmez ve ayak duvardan bir adım kayar.
3. Kopuşta gövde hemen uçar; ilk 4 çizimin kökü bu uçuşa göre geri konmuştur, iki taban 4 fizik adımı boyunca duvarda aynı yerde kalır (60, 120 ve 180 Hz'de; 144 Hz'de bir ekran karesi, 7 ms, kayabilir). `speed` 170 ya da `height` 48 değişirse bana yaz, kökler yeniden hesaplanır.
4. Kopuş bitince `jump_rise` **4. çizimden** sürsün (`skip_to(3)`): önlük ve kuşak savrulmuş gelir, tepeye varınca klip de biter.
5. `hand_height` 44 kalabilir (yumruğun ortası 44,3). Hasar kutusunu kaydırmaya gerek yok: gövdenin %61–66'sını örtüyor (eski karede %28).

```gdscript
# WALL durumu
func _show_wall() -> void:
	var shown := visual.clip.clip_name
	if player.velocity.y > 0.0:
		visual.hold(&"wall_catch", 3)          # aşağı kayarken: dizler kırık, kol gergin
	elif shown == &"wall_hold" or shown == &"wall_catch" and visual.is_finished():
		visual.play(&"wall_hold")
	else:
		visual.play(&"wall_catch")             # kayma bitince de buradan toparlanır

# havada, jump_rise/jump_fall satırından önce. _kicked: kicked sinyalinde true olur
elif not on_floor and (_kicked or visual.clip.clip_name == &"wall_kick" and not visual.is_finished()):
	_kicked = false
	visual.play(&"wall_kick")
```

**Aşağı kayma:** bugün tuş aşağı basılıyken gövde 120 hızla iner, ama el ve ayak yerinde duran asılı çizim oynar; heykel kayıyor gibi görünür. `wall_catch` 4. çizimi tutulursa ek çizim istemeden düzelir.

**Tutunmadan ya da geç kopuş:** gövde duvardan en çok 3, geç basışta 14 birim uzakta. O zaman ayaklar havayı iter. Aralık 5 birime kadarsa çizim duvara yanaşsın (`_shift = side * _gap()`; ilk 4 adım tam, sonra 4 adımda sıfır). Daha uzaksa klip 5. çizimden başlasın (`skip_to(4)`).

## El ve tabanlar
Birim, köke göre; x sağa, y **yukarı** artı. Duvar öteki yandaysa x ters çevrilir. Taban: çizmenin duvara değen ucu.

`wall_catch` ve `wall_hold` (duvar +7)
| Çizim | Video karesi | ms | Yumruk | Üst taban | Alt taban | Baş |
|---|---|---|---|---|---|---|
| catch 1 | eski 16 | 31 | +7,6; 46,3 (avuç açık) | boşta | boşta | −1,8; 35,7 |
| catch 2 | 4 | 17 | +7,9; 44,3 | +8,8; 21,3 | +8,6; 6,9 | −0,6; 35,5 |
| catch 3 | 60 | 17 | +7,8; 44,0 | +8,9; 20,8 | +8,6; 6,4 | 0,0; 31,0 |
| catch 4 | 66 | 50 | +7,8; 43,9 | +8,9; 20,6 | +8,6; 6,3 | +0,5; 30,0 |
| catch 5 | 58 | 33 | +7,8; 44,0 | +8,8; 20,8 | +8,6; 6,5 | −0,4; 31,7 |
| catch 6 | 55 | 33 | +7,9; 44,2 | +8,8; 21,2 | +8,6; 6,6 | −1,3; 33,8 |
| catch 7 | 53 | 34 | +7,9; 44,2 | +8,8; 21,3 | +8,6; 6,8 | −1,7; 34,8 |
| hold 1 (nefes verdi) | 48 | 527 | +7,9; 44,3 | +8,8; 21,3 | +8,6; 6,9 | −1,9; 35,1 |
| hold 10 (nefes aldı) | 28 | 424 | +7,9; 44,3 | +8,8; 21,3 | +8,8; 6,9 | −2,6; 36,5 |

`wall_hold`'un aradaki çizimlerinde (39, 37, 36, 35, 34, 33, 32, 30) el ve tabanlar 0,2 birimden az oynar.

`wall_kick` (duvar −7; kök her adımda uçar)
| Çizim | Video karesi | ms | El | Üst taban | Alt taban | Baş |
|---|---|---|---|---|---|---|
| 1 | 72 | 15 | −10,8; 39,7 | −11,9; 16,4 | −11,6; 2,1 | −2,7; 26,1 |
| 2 | 72 | 16 | −13,5; 35,7 | −14,6; 12,4 | −14,4; −1,9 | −5,4; 22,1 |
| 3 | 76 | 17 | −13,4; 30,0 | −17,4; 8,5 | −16,9; −5,7 | +8,0; 24,8 |
| 4 | 76 | 33 | −16,3; 26,3 | −20,2; 4,9 | −19,8; −9,4 | +5,1; 21,2 |
| 5 | 78 | 34 | duvardan ayrıldı | havada | havada | +4,4; 26,2 |
| 6 | 80 | 33 | duvardan ayrıldı | havada | havada | +2,2; 30,8 |

## Kırıntı
- **Tutunma:** yumruk 31. ms'de kapanır. Kırıntı `gripped`'ten 2 adım sonra, yüzde, 44 yüksekte. İki taban da o anda kayaya vurur: 21 ve 7 yüksekte azıcık toz.
- **Kopuş:** bacaklar 31. ms'de açılır. Kırıntı `kicked`'ten 2 adım sonra, sinyal anındaki kökün **21 ve 6,5** birim üstünde, iki ayrı yerden (`sole_height` 3 artık alçak kalır). Yer sinyal anında saklanmalı, gövde uçuyor.

## Geçişler (baş, birim)
| Geçiş | Atlama |
|---|---|
| `jump_rise` 1–6 → `wall_catch` | 1,6–3,0 |
| `jump_fall` 1–6 → `wall_catch` | 2,3–3,0 |
| `wall_catch` içinde, en çok (yük biner) | 4,5 |
| `wall_catch` → `wall_hold` | 0,3 |
| `wall_hold` → `wall_kick` (sıkışma) | 5,0–6,6 |
| `wall_kick` → `jump_rise` | gövdenin kendi hızından 4 birim fazla |

Kayanın çizili kenarı pürüzlü. El her yükseklikte değiyor. Ayaklarda sola bakan yüzde yüksekliklerin üçte birinde, sağa bakanda %7'sinde aralık kalıyor: en çok 0,9 birim (1080p'de 3,5 piksel).

## "Güzel his" listesi
| Madde | `wall_catch` | `wall_hold` | `wall_kick` |
|---|---|---|---|
| a. Siluet | karşılıyor: tek el yukarıda, iki ayak kayada, arada gökyüzü | karşılıyor; kın ucu boştaki elin altında, uzaktan çubuk sanılabilir | karşılıyor: ayaklar kayada, gövde uzun bir çapraz |
| b. Üç aşama | karşılıyor: uzanır, kavrar, dizler kırık 50 ms kalır | uygulanmaz (döngü) | karşılıyor: 2 kare sıkışır, 2 kare bacaklar açık ve ayak kayada, ayrılır |
| c. Ağırlık | kısmen: gövde 5,5 birim çöker, dizler kırılır, kuşak ucu geriden gelir; **saç geriden gelmiyor** | karşılıyor: gövde koldan sarkar, nefesle 1,6 birim (ekranda 6 piksel) iner kalkar | karşılıyor: baş bir karede 17,5 birim fırlar |
| d. Zamanlama | oyunda bakılmadı | oyunda bakılmadı | oyunda bakılmadı |
| e. Oyunun desteği | oyunda bakılmadı | oyunda bakılmadı | oyunda bakılmadı |
| f. Tutarlılık | kısmen: ilk çizim (31 ms) reddedilen karenin kılıçsız hâli; kuşağı biraz daha turuncu, önlük askısı tokalı, kabza yok | karşılıyor | kısmen: son çizimden `jump_rise`'a gövde tek karede açılıyor, kuşağın ucu düz kesik |

Baş boyu üçünde de öteki kliplerin aralığında (saç eni 61–70, ötekilerde 65–75 piksel).

## Zayıf yanlar
1. Aşağı kayarken asılı çizim oynar, ses de yok (düzeltmesi yukarıda).
2. Tutunmadan ya da geç kopuşta ayaklar havayı iter (düzeltmesi yukarıda).
3. Yumruk kayanın önünde duruyor, tutunduğu çatlak görünmüyor. **Öneri:** kod, parmakların önüne küçük bir kaya çıkıntısı çizsin; kopuşta o parça kırılıp düşsün.
4. Baş, 1. çizimde duvara, 2. çizimde karşıya bakar: dönüş tek karede.
5. Kol, tutunma başladıktan sonra uzanıyor. Duvar 1–3 adım önceden bilinirse ilk çizim o anda başlayabilir.

## Pakete alırken (Kodlama)
Paket: `C:/Users/User/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0/tutunma_paket/player_demirci/`. Üreten: `python tools/pack_player_demirci.py --out <klasör>`; `--out` verilmezse doğrudan oyuna yazar.

1. İçindekileri `assets/character/player_demirci/` üstüne kopyala. Artık kullanılmayan `base/blade/wall_hold.png` ve `.import` dosyasını sil (kılıç kında, namlu yok). Sonra `--import`.
2. `python tools/pack_sword_pose.py` çalıştır. Çalışmazsa Damga takılıyken kılıçtaki işaret duvarda söner. Yeni paketle denendi: eski kayıtlar değişmiyor, üç klip ekleniyor.
   Asılı duruşta kabzadan yalnız dik duran topuz görünüyor; betik iki ucunu karıştırıyor ve işaret nefes sırasında 13 piksel zıplıyor. Yalnız `wall_*` kliplerinde kının ağzı olarak **kına yakın uç** alınırsa 2 piksele iner. `run_start`'ta bugünkü kural doğru.
3. `tools/check_wall_kick.gd`, `_check_pose`: tutunmadan 8 kare sonra klip artık `wall_catch` (13 kare sürer), kopuştan 5 kare sonra `wall_kick` (9 kare). Beklenen adlar buna göre değişmeli.

Paket koddan önce girerse oyun bozulmaz: asılı duruş nefesli hâliyle oynar, yakalama ve kopuş görünmez. Karakterin çizildiği alan aynı kalıyor.

## Temizlik (piksel)
| Kare | Ne |
|---|---|
| Asılı ve sıkışma kareleri (15 kare) | kolun üstüne düşen kurdele kolun rengiyle boyandı: 104–159 |
| 4 | kabza yanındaki beyaz leke boyandı: 23 |
| 66, 72 | saçla kol arasındaki gri bulanıklık boyandı: 21, 26 |
| 76, 78, 80 | kurdele silindi, 76'da ayrıca iki kopuk kabza topağı: 302, 278, 261 |
| Eski 16 | kılıç katmanları boşaltıldı, elin altında kalan uçlar silindi: 11 |

13 katman üst üste gelince temizlenmiş kareyle birebir aynı (betik denetler). Giysiler ayrı ayrı başka renge boyanıp bakıldı, sızan piksel yok. Etiket resmi: `demirci_tutunma3_etiket.png`.

## Yeniden üretmek (anim klasöründe, sırayla)
`tools/demirci_tutunma3_kare.py` (video kareleri) → `_katman.py` (13 katman, `klip.json`) → `_olc.py` (ölçüler) → `_onizleme.py gif sayfa`. Kare listesi, süreler ve kökler tek yerde: `_klip.py`. Sınırlar: `_sinir.py`.

## Paketteki dosyalar (`assets/character/player_demirci/` içinde)
- **Değişen (27):** `player_sprites.tres`, `clips/wall_hold.tres`, 13 katmanın `base/<katman>.tres` dosyası, namlu dışındaki 12 katmanın `base/<katman>/wall_hold.png` görseli.
- **Yeni (26):** `clips/wall_catch.tres`, `clips/wall_kick.tres`, aynı 12 katmanın `wall_catch.png` ve `wall_kick.png` görselleri. Öteki 313 dosya oyundakiyle birebir aynı.
