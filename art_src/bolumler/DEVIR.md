# Bölüm tasarımları (görünüş): devir notu

> Son yazılış: 24 Aralık 2026, 02.31. Sohbetin geçmişi silindi; bu not yeter. Ayrıntı için yazan dosyaya git.

## Görevin
Bölgelerin görünüşünü kurmak: gök, ova, dağ, zemin, sahanlık, eşya, zıplama nesnesi, rüzgâr, kül, köz. Resmi, katmanı ve gölgelendiriciyi sen yaparsın, oyunun **kopyasında** kurup filmini çekersin. Asıl oyun kodunu ve asıl projeye almayı Kodlama yapar; işi ve sırayı Şef verir.

Skill'ler: `kut-bolum-tasarimi` ve `kut-oyun-yonetmeni`. İş tarifi: `N/gorunus/TARIF_2.md`.

`N` = `C:/Users/User/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0`

## Durum
**Kül Bozkırı'nın Akşam altını görünüşü bitti; Şef kabul etti, Kodlama projeye aldı.** Üç oda (`levels/kul_bozkiri.ldtk`) bu görünüşle çalışıyor.

**Son teslim: zıplama nesnesine çeşit** (`parca_4/`, `kodlama_listesi_4.md`, `cesit.png`). Projeye alınmayı bekliyor; alınıp alınmadığını `data/scenery/leap_tree_b.tres` var mı diye bakarak anla.

## Dosya alanın
| Yer | Ne |
|---|---|
| `art_src/bolumler/` | bu not; `kul_bozkiri/` altında eski üretim denemeleri (kullanılmıyor, silme) |
| `design/ui/preview/kul_bozkiri/gorunus_2/1/` | çizimler (`steppe/`, `dag/`, `tas/`) ve `araclar/` |
| `N/gorunus/1/oyun/` | teslim: filmler, `rapor.md`, `kodlama_listesi.md` (dizin), `parca_1..4/` |
| `C:/Users/User/AppData/Local/Temp/kut_ses/gorunus_1/` | oyunun kopyası; denemeler yalnız burada |
| `C:/Users/User/AppData/Local/Temp/kut_gorunus/` | geçici kareler ve filmler; silinebilir |

**Dokunma:** asıl projede `assets`, `data`, `levels`, `scenes`, `scripts`, `tools`; `gorunus_2/ortak/`, `2/`, `3/`; `N/gorunus/tas/` ve `dag/` (UI/UX'in, yalnız kopyalanır); `kut_ses/` içindeki öteki klasörler (başkalarının).

## Kurallar
- **Kredi yok, dış servis yok, commit yok.** Belge, kullanıcı açıkça onaylamadan değişmez; önerini rapora yaz.
- **`check_*` denetimleri Şef'ten sıra almadan çalışmaz**, kopyada bile. Film, kare ve ölçüm serbest: düşük öncelik, gizli pencere, aynı anda en çok iki ağır iş. Kullanıcı oyunda olabilir.
- Oynanış sayılarına, çarpışmaya, düşman yerine dokunma. Kod gerekiyorsa yazma, Şef'e bildir.
- Görünüşte seçenek yazıyla sorulmaz; kredisiz çizilip gösterilir. Seçilmeyeni silmeden önce sorulur.
- **Anlam denetimi (kullanıcının kuralı):** sahnede anlamsız şey olmaz. Her nesne için "burada neden duruyor?" tek satır. Ölçüler:
  - Taşıyan şey, taşıdığından güçlü durur. Kaya sırıkta durmaz.
  - Havadaki her parçanın yere ya da bir taşıyıcıya gözle izlenen bağı olur.
  - Aynı nesne aynı ekranda birebir tekrar etmez ("tek heykel her yerde" reddedildi).
  - Kırılan eşya durduğu yere ait olur, kendi malzemesinden dağılır, kendi sesini çıkarır.
- **Kullanıcının beğenisi.** Beğendi: renkli, ışıklı, akşam altını; gerçek duran gök; hareketli arka plan; toprakta ağaç, tahtada yay; al bez. Reddetti: gri ve karakalem, çok karanlık, neşeli tatil kartı, renk süzgeciyle boyanmış gibi duran sahne, davul.
- Zayıf yan raporun ilk cümlesinde söylenir; film oyundan ve oyunun kendi uzaklığından çekilir.

## UYARILAR
1. **`is_log = true` kalmalı.** `data/scenery/steppe_dusk_look.tres` içinde `kule_duvar` ve `kutuk_duvar` süslerinde bu satır var; kod orada tahtaya değildiğini bundan bilir (`scripts/smash/timber.gd`). Silinirse kütük taş gibi davranır, `check_wall_kick` kalır. `oyuna_al.py` satırı artık kendisi yazıyor; çıktısı projedekiyle aynıydı (24 Aralık'ta karşılaştırıldı); `parca_4` yalnız zıplama nesnesi satırlarını ekler. Eski `parca_2_kod_ister/` içindeki görünüş dosyasında `is_log` yok, oradan alma.
2. **Görünüşü elle düzeltme, araçtan üret.** Projedeki dosya elle değiştiyse önce o değişikliği `oyuna_al.py` içine taşı, sonra üret.
3. **Karakter boyası iki kez uygulanmasın.** `karakter_al.py` ve `okcu_isaret.py` kaynağı asıl projeden okur; orada artık boyanmış kareler var. Yeniden çalışırlarsa renk iki kat koyulur.
4. **`tools/pack_*` çalışırsa boya gider.** `pack_kormos_anim`, `pack_archer_anim`, `pack_domuz_anim` ve çırağın paket betiği boyanmamış kareleri yazar. Ardından boya yeniden geçmeli; o anda kaynak boyanmamış olduğundan 3. madde sorun olmaz. Bu sıra denenmedi.
5. `oyuna_al.py` içindeki `gorunus(yol)` eski "parça 1" sürümünü yazar. Tam sürüm için komut satırından `gorunus` kullan.
6. Kopyada `.git`, `design` ve `tools/tmp` duruyor; silme izni çıkmadı. Silmeyi deneme, kopyada git çalıştırma.

## Çalışma sırası
Hepsi Git Bash'te; `A` = `design/ui/preview/kul_bozkiri/gorunus_2/1/araclar`.

| Adım | Komut |
|---|---|
| Kopyayı projeyle eşitle (hep ilk iş) | `bash A/deneme/esitle.sh` (yaklaşık 1,5 dk; bir şey silmez) |
| Eşya, kütük, iskele çiz | `node ek_esya.js`, `ek_esya_2.js`, `ek_esya_3.js` (`A` içinden) → `../steppe/` |
| Ağacın ve yayın yeni biçimleri | `node sicrama_cesit.js` (`b`, `c` ağaç, `y` yay) → `../tas/` |
| Resimleri kopyaya pişir | `python -B oyuna_al.py resim` (kül `kul.py` ile birlikte) |
| Görünüş dosyasını yaz | `python -B oyuna_al.py gorunus` |
| Süsleri haritaya işle | `python -B oda_esya.py` (projedeki haritadan başlar, tekrar çalışabilir) |
| İçe aktar | `bash deneme/esitle.sh` son adımı bunu yapar |
| Duran kare | `bash deneme/bak.sh "1:440:4:560:208:40"` (oda:kamera x:y:oyuncu x:y:kare) |
| Film | `bash deneme/film.sh kosu "kosu 7 12"`, `bash deneme/film.sh dovus "dovus 7 12"` |
| Robotla odayı bitir | `bash deneme/film.sh yol3 "oyna 3 7" demo_parkur` (sonuna `bacadan` eklenebilir) |
| GIF | `bash deneme/gif.sh kosu <çıktı.gif>` |
| Beş zıplama nesnesi yan yana + tekrar sayımı | `bash deneme/cesit.sh` → `kut_gorunus/bak/cesit_1..3.png` |
| Kopyanın resimleri projedekinden farklı mı | `python -B deneme/fark.py` |
| Kare bedeli | `bash deneme/olcum.sh` |
| Haritaları karşılaştır | `python -B deneme/harita_fark.py <bir> <iki>` |
| Paket | `python -B parca.py 4` (son teslim; 1–3 eski parçalar) |

- **Dikkat:** `esitle.sh` projedeki dosyayı kopyanın üstüne yazar. Kopyada teslim edilmemiş resim, görünüş ya da harita varsa önce paketle, sonra eşitle. `parca_4` projeye alınmadan eşitlersen kopya eski iki biçime döner; `oyuna_al.py gorunus` ve `leap_tree.tres` (pay 2) yeniden gerekir, ikisi de `parca_4/` içinde.
- Kopya kaybolduysa: projenin `assets`, `data`, `levels`, `scenes`, `scripts`, `tools`, `project.godot` parçalarını aynı yere koy, `esitle.sh` çalıştır.
- Çizimlerde 1 birim = 4 piksel. `behind` süsü zeminin arkasına, `buried` zeminin yüzüne koyar.

## Akşam altını'nda bitenler
- **Arka plan:** 26 kat; tek güneş dağın arkasında, tek rüzgâr. Bulut, ışın, duman, ocak, ova gölgesi, kül, ot, bez, köz hareketli.
- **Dağ:** eritilmiş geçit (`dag_1`).
- **Zemin:** kahve toprak, derine indikçe koyulur; tahta sahanlık, kaya sütun.
- **3. oda gözcü kulesi:** ağaçlı tabla dört ayaklı kütük kulede; iki tutunma duvarı kütük, yere iniyor.
- **Zıplama nesnesi:** üç ağaç (eğik, rüzgârın yatırdığı, tepesi kırık) 2'şer pay, iki yay (kıvrık, düz karınlı) 1'er pay. Toprakta ağaç/yay 3'e 1, tahtada yalnız yay; koşu boyunca aynı kalır. Tuval, ayak, bezin ve ipin yeri beşinde de aynıdır; yeni biçim çizersen bunları değiştirme.
- **Karakterler:** koyu gece mavisi düşman, al çırak, kenar ışığı. Okçu'nun börkü ve sadağı kemik; tek ayar `kormos_archer.tscn` `cap_bone` (0 = eski hâl).
- **Bedel (1080p, RX 9070 XT):** ekran kartı en çok 0,37 ms, işlemci yaklaşık 2 ms. Zayıf bilgisayarda ölçülmedi.

Kusurların önce ve sonrası: `N/gorunus/1/oyun/once_sonra.png`. Her nesnenin anlamı: `rapor.md`.

## Kalan zayıflar
- 3. oda kalabalık.
- Yan yana iki zıplama nesnesi hâlâ aynı çıkabiliyor: toprakta yaklaşık yüzde 23, 2. odanın iki tahtasında yüzde 49. Çözüm kod ister; öneri `kodlama_listesi_4.md` içinde, kararı Şef'te.
- Yayın iki biçimi birbirine ağaçlardan daha yakın.
- Al bezlerin kırmızısı çırağın gömleğiyle aynı ailede; küçük ekranda göz bazen önce beze gidiyor.
- Turuncu can kutuları bulutun üstünde kayboluyor (arayüz işi).
- Körmös kırık duvarın önünde koyu koyuya denk geliyor.
- Okçu'nun yay çekişinin 6. karesinde okların ucu koyu; parçalanan Okçu'nun börkü koyu.
- Siperin kendi kırılma sesi yok; şimdilik tekerin sesi. Kullanıcıya Şef soracak.

## Kullanıcının değil, benim yorumum
Senaryoda ya da kararlarda yazmıyor; kesin bilgi gibi kullanma:
- **Yay:** gerili av tuzağı.
- **Al bez:** sıçranacak yeri gösteren adak bezi.
- **Kütük kule, sehpalar, saçak:** obanın gözcü kulesi.

## Öneri (uygulanmadı, kullanıcıya sorulmadı)
**Köz hattı:** ateş Damgası'yla vuruş yerdeki külü ince bir çizgi hâlinde közletir, bir iki saniyede söner. Yeni nesne istemez. Zayıf yanı: turuncu ovada zor seçilir; koyu toprağın üstünde kalmalı.

## Sıradaki olası işler
Hiçbiri başlamadı; Şef söylemeden başlama. Kullanıcı 24 Aralık'tan sonra bu görünüşü yeniden konuşmak istemiyor.
- Kül Bozkırı'nın öteki durakları aynı görünüşle: bozkır, yıkık oba, ara ocak, kurganlar, bozkırın sonu (bugün yalnız üç deneme odası var).
- **Yırtık gök** saklanıyor, yeri sonra konuşulacak: `N/gorunus/3/DEVIR.md`. O klasörde ve `gorunus_2/3/` içinde hiçbir şey silinmez, değiştirilmez.
- Aynı yöntem (anlam, sahnede seçenek, ince çalışma) sonraki düşman tasarımlarında da geçerli.
