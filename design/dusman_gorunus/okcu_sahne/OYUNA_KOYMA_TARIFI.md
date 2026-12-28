# İş tarifi: yeni okçu test odasına (27 Aralık 2026, Şef → Kodlama)

**Kullanıcının sözü:** "Koy test et, alt sohbetlerden birine ver bunu. Ben en son halini görmek istiyorum." Onay TEST ODASI içindir; ana oyuna girmez. Ara hâl gösterilmez, kullanıcıya soru sorulmaz: soru ve rapor Şef'e.

## Sonuç ne olacak
Ayrı bir deneme sahnesinde oyuncu yeni okçuyla dövüşür. Okçu gezer (28), durur bakar, seni görünce koşar (60), atar (düz, yukarı, aşağı), vurulunca savrulur, ölür. Davranış ve sayılar eski Okçu ile AYNI; değişen yalnız görünüş ve klip seçimi.

## Seçilmiş hareketler (kullanıcı onayladı, değişmez)
Kare sırası, süre, ölçek ve kök için tek kaynak `yeni_okcu_film.py`; onaylanan film `yeni_okcu_butun_hareketler.gif`. Hepsi sağa bakar (eski kareler sola bakıyordu).
| Hareket | Kare | Not |
|---|---|---|
| Devriye yürüyüşü, 28 | `yeni_okcu_yuruyus_renkli/075-106.png` | döngü 0,947 sn |
| Koşu, 60 | `yeni_okcu_kosu_tam/085-105.png` | döngü 1,01 sn |
| Atış | `kaynak/yeni_okcu_atis_v1.gif`, diziliş `yeni_okcu_film.py` içindeki `GER` ve `SON` (seçilen 1. dizilişin köprülü, son hâli) | germe 0,80, bırakış 0,06, toparlanma 0,64; bırakış karesi 14→15 |
| Bekleme | `kaynak/yeni_okcu_bekleme_v1.gif`, kare 0,1,2,3,3,2,1,0, her biri 180 ms | atıştan önce atışın 1. karesi köprü |
| Vuruş yeme | `kaynak/yeni_okcu_vurus_yeme_v1.gif`, 4 (30), 7 (90), 10 (50), 13 (50), 16 (40), atıştaki 1 (40) ms | toplam 0,30 sn |

Notlar: `yuruyus_v3_not.md` ve `yeni_okcu_*_not.md`.

## Adım 1: kareleri hazırla
1. Boy ekranda ~170 px. GIF kareleri küçük (~311 px), 8 px/birime BÜYÜTÜLMEZ; onaylanan GIF'lerdeki boya indirilip ona göre `Figure` ölçeği verilmesi önerilir (170 px = 4 px/birim).
2. Atış, bekleme ve vuruş yürüyüş ve koşudan biraz koyu: tonu yürüyüşe eşitle.
3. Kirişi karelerden sil, ayrı ince çizgi olarak çiz (boşta iki yay ucu arası düz; gerilirken elden geçer). Yay ucu kalıntılarını sil (vuruşun 16. karesi).
4. Karedeki ok ile uçan ok aynı anda görünmesin.
5. Turkuaz göz: eski Okçu'nun gerilirkenki göz ışığını yüzlüğün göz yarığında ayrı katman olarak koru; uyarı işini görüyor.

## Adım 2: nişan (en riskli yer)
Bugünkü `AimFigure` / `AimPose` düzeni (bacak, karın, kol ayrı; yarısı belden, yarısı omuzdan döner) yeni atışa kurulur. Açılar oyunun kendi sınırlarından. 0°'de birleşik kare onaylanan kareyle birebir aynı olmalı. En dik yukarı, 45°, 0°, 45° aşağı ve en dik aşağı yan yana dizilip elle bakılır: omuzda delik, belde kırık, pelerinde kesik olmaz. Kapanan yer elde boyanır, üretim yapılmaz. Düzelmiyorsa zorla teslim etme; dizilişi Şef'e gönder.

## Adım 3: oyuna koy
1. YENİ dosyalar: ayrı okçu sahnesi, `assets/character/` altında ayrı klasör, ayrı klip verileri, ayrı paketleyici. Eski `kormos_archer` sahnesi, resimleri ve verileri DEĞİŞMEZ; ana oyun, `steppe.tscn` ve yol odaları eski okçuyla kalır.
2. Kodda bugün tek yürüyüş klibi var. Devriyede yürüyüş, kovalarken koşu klibi oynasın; ek, eski okçuyu etkilemeyecek biçimde isteğe bağlı olsun. Klip yola göre ilerler, ayak kaymaz. Koşudan duruşa ve yürüyüşten duruşa geçiş sıçramasın (`halt_frames` yeni yürüyüşe göre yeniden seçilir).
3. `rise` (gökten iniş) ve ölüm (`corpse`, kül) yeni karelerle de çalışsın. Hasar kutusu ve okun çıkış yeri yeni resme göre denetlensin.
4. Deneme sahnesi `chief_trial` / `aldaci_trial` gibi ayrı: düz zemin, bir yüksek, bir alçak yer; önce tek okçu, sonra okçu ile bir sıradan Körmös. Ölünce baştan başlar.

## Adım 4: kendin dene, sonra teslim et
- `.claude/skills/kut-oyun-yonetmeni` tablosu okçu için doldurulur: uzakta, arkada, üstte, altta, duvar ardında, görüşten çıkınca.
- Özellikle bak: hafif kombo sırasında her vuruşta büyük savrulma fazla mı duruyor; koşu 60'ta ağır mı; sola dönünce yay ve sadak doğru mu; dönüş sıçrıyor mu; ok yaydan mı çıkıyor.
- Eski okçunun denetimleri (`check_archer_aim`, `check_awareness`, `check_steppe`, `check_steppe_fight`, `check_feel`) aynen geçmeli. Yeni okçu için nişan ve klip denetimi eklenir.
- Teslim: oyundan çekilmiş film, oyun hızında ve oyunun kendi uzaklığında (gezer, görür, koşar, düz/yukarı/aşağı atar, kombo yer, ölür), bir de telefonda açılacak GIF (birkaç MB); nişan dizilişi; sahneyi açma komutu; en zayıf yan ilk cümlede. Doğrulanmayan ayrı yazılır.

## Sınırlar
Kredi harcayan üretim YOK. Commit ve push YOK. Hiçbir dosya silinmez. Kullanıcının ekranında pencere açılmaz (başsız denetim, film `tools/film_gizli.ps1`), gerçek kayda yazılmaz. Bu klasördeki kaynaklar yalnız okunur; hazırlanan kareler `art_src/enemies/kul_bozkiri/okcu_yeni/` altına yazılır (bu iş için izin verildi). Ortak dosyaya değmeden önce Şef'e adıyla yaz. Sonunda `design/kod/DEVIR.md` güncellenir.

## Ek (27 Aralık, Şef): nişanın yolu ve sabit ölçek
- Nişan kredisiz çıkıyor: `nisan_sinama.py`, `nisan_sinama.png` (+60…−60). Uzak kol ve yay, ok ve yakın kol omuzdan tam; baş boyundan ~%60; gövde dönmez, kemerden yukarısı satır kaydırarak ~%22 eğilir. Sınır 60°, 90° denenmez.
- Ölçek klip başına SABİT (`yeni_okcu_film.py` değerleri); kare kare ortak yüksekliğe çekilmez, yoksa karakter büyüyüp küçülür.
