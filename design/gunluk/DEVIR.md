# Yapım günlüğü: devir notu

Son güncelleme: 28 Aralık 2026 (Şef'in 26–28 Aralık iletimi işlendi: Gün 10'a öğleden sonra, Gün 11'e akşam, yeni Gün 12. Sonra aynı gün Gün 12'ye "Ana oyun" parçası eklendi: baltalı Körmös ana oyunda, can 42 → 65, beş commit). Oturum temizlendiyse önce bu notu oku, sonra `gunluk.md` başındaki okuma notlarını.

## Görevin
Kut oyununun yapım günlüğünü tutmak. Oyunun sahibi Instagram'da "oyun yapıyorum, gün 1, gün 2…" kısa video serisi açacak; her güne konu ve görüntü bu klasörden çıkar. İşi Şef verir, sonucu Şef kullanıcıya gösterir.

## Dosya alanın
Yalnız `design/gunluk/`:

| Dosya | Ne |
|---|---|
| `gunluk.md` | Gün gün günlük. Şu an 12 gün: 17–28 Aralık 2026. |
| `konular.md` | Günlerden bağımsız 28 seri konusu, dayandığı günlerle. |
| `yol_denetle.py` | Günlükteki "Eldeki görüntüler" yollarını diske karşı denetler. Hiçbir dosyayı değiştirmez. |
| `malzeme/` | Başka yerde kaybolacak görüntülerin kopyası (geçici klasörlerden). Şu an iki dosya: `okcu_nisan_deneme.png` (Gün 11, belden kopan ilk nişan denemesi), `kormos_yeni_3.mp4` (Gün 12, baltalının deneme odası filmi; oyunun sahibinin onay verdiği film), `kormos_yeni_anaoyun.mp4` (Gün 12, ana oyun filmi, 74 sn). `.mp4` dosyaları git'e girmez, yalnız diskte; toplam üç dosya var. Buradan hiçbir şey silinmez. |
| `DEVIR.md` | Bu not. |

## Kurallar (değişmez)
- Hiçbir şey silinmez, silme önerilmez. Eski hâller, reddedilenler, filmler seri için malzemedir.
- Kredi harcayan üretim yok. Commit ve push yok. Dış servise hiçbir şey gönderilmez; Instagram'a yazılmaz, yüklenmez.
- Kullanıcının ve testçilerin adı, e-postası, kişisel bilgisi günlüğe yazılmaz ("oyunun sahibi", "iki arkadaş").
- Başka alt sohbetlerin dosyalarına dokunulmaz. Şef'in hafıza klasörü ve notlar klasörü salt okunur.
- Dal değiştirme, stash, reset yok; klasör ortak.
- Türkçe, sade, kısa; önce sonuç. Dosya adı, fonksiyon adı, iç kısaltma "O gün ne yapıldı" ve "Günün hikâyesi" içinde geçmez (yalnız "Eldeki görüntüler"de yol olarak).
- Uydurma yok. Emin olunmayan şey "kesin değil" diye işaretlenir.
- Engel çıkarsa Şef'e tek kısa soru; ilerleme için mesaj atılmaz.

## Günlük kalıbı (her gün aynı)
`## Gün N · tarih` altında sırayla: **Başlık**, **O gün ne yapıldı** (3–6 madde), **Günün hikâyesi** (2–3 cümle, ters giden öne), **Video fikri** (15–40 sn; açılış cümlesi + 2–4 görüntü), **Eldeki görüntüler** (gerçek yollar; yoksa "Görüntü yok, çekilmesi gerek: …"), **Sayılar**.

Yollar proje köküne göre yazılır. `N/` = Şef'in notlar klasörü:
`C:/Users/User/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0/`

Gün sayımı: Gün 1 = 17 Aralık 2026 (depodaki ilk çalışma günü). Çalışılmayan gün numara almaz ama tarihi yazılır. Gece yarısını geçen iş, başladığı günün işi sayılır; karar saati gece yarısından sonraysa karar ertesi güne yazılır (örnek: arka plan kararı 24 Aralık 00:46, Gün 8).

## Bitenler
- `gunluk.md`: 10 gün (17–26 Aralık), her biri kalıpla; sonda toplam bölümü. Gün 9 (25 Aralık) ve Gün 10 (26 Aralık) Şef'in 26 Aralık 03:00 iletimiyle yazıldı. Gün 8 üç parça: gündüz, sonra Şef'in iki gün sonu iletimiyle eklenen akşam ve gece (her bölümde "Akşam" ve "Gece" diye ayrı duruyor; gece 25 Aralık 00:26'da bitti, Şef'in sözüyle Gün 8'e yazıldı; "O gün ne yapıldı" bu yüzden 6 maddeyi aşıyor).
- `konular.md`: 25 konu (22–25 arası 26 Aralık'ta eklendi: kuş, sekiz oda iki dakika, baştan sona denetim, düşman tasarım sırası) + seriyi açma önerisi + konu bazında eksik görüntüler. 20. konu (adım sesi) 24 Aralık akşamı, 21. konu ("çalışıyor ama çirkin") gecesi eklendi; tabloda en altta ama güçleri üst sıralarda.
- `yol_denetle.py`: 26 Aralık 03:10'da koşuldu, "Toplam 336 yol, eksik 0". `konular.md` içindeki yollar da ayrıca diske karşı denetlendi, eksik yok.
- Bu klasör 24 Aralık akşamı Depo sohbetinin commit'ine girdi. Commit'i bu sohbet atmaz; 25 Aralık 00:58'de bir kez daha girdi; Gün 9 ve Gün 10 henüz commit'te değil.
- 27 Aralık (Şef'in okçu iletimi): Gün 11 açıldı, şimdilik YALNIZ okçu bölümü (yeni okçunun bir öğleden sonrada doğuşu). `konular.md`'ye 26. konu eklendi. Kopuk gövdeli nişan denemesi Şef'in geçici klasöründen `design/gunluk/malzeme/` altına kopyalandı (md5 aynı). `yol_denetle.py`: "Toplam 368 yol, eksik 0". Toplam bölümü 17–27 Aralık oldu.
- 27 Aralık: Gün 10'un sayılarına "sonradan not" eklendi (26 Aralık tarihli 1.882 kredilik elit yürüyüş videosu harcama kaydında var; ilk yazımda yoktu). Toplam kredi buna göre düzeltildi.
- 28 Aralık (Şef'in 26–28 Aralık iletimi): Gün 10'a "Öğleden sonra" parçası (1.882 kredilik elit yürüyüş videosu ve dersi), Gün 11'e "Akşam" parçası (okçu ana oyunda, tepki süresi, dönüş, can denemesi), yeni Gün 12 (baltalı Körmös). `konular.md`'ye 27 ve 28. konular eklendi; 4, 9, 18, 26. konular güncellendi. Oynanış filmi Şef'in geçici klasöründen `malzeme/kormos_yeni_3.mp4` olarak kopyalandı (md5 aynı). `yol_denetle.py`: "Toplam 416 yol, eksik 0"; `konular.md` yolları da tam. Toplam bölümü 17–28 Aralık: 12 gün, 48 commit, kayıtlı ≈59.000 kredi, 27 kredili video.
- 28 Aralık, ikinci iletim: Gün 12'ye "Ana oyun" parçası (onay cümlesi, bütün baltalılar değişti, can 42 → 65 hikâyesi, beş commit). Ana oyun filmi Şef'in geçici klasöründen `malzeme/kormos_yeni_anaoyun.mp4` olarak kopyalandı (md5 aynı, aslı duruyor). 28. ve 4. konular güncellendi. `yol_denetle.py`: "Toplam 417 yol, eksik 0". Toplam: 53 commit (10:52'deki sayı). Şef: Depo bu belgeleri commit'e alacak, o bitene kadar dosyalara DOKUNMA.
- Kökteki `CLAUDE.md` tablosunda bu alanın satırı var (Şef eklemiş).

## Yarım kalanlar
- Görüntülerin içine tek tek bakılmadı. Varlıkları doğrulandı; ne gösterdikleri dosya adı, tarih ve kayıtlardan çıkarıldı. Video hazırlanmadan önce seçilen görüntü açılıp bakılmalı.
- Görüntüsü eksik günler (çekilmesi gerekenler günlükte ilgili günün altında yazılı):
  - Gün 1: kodla yapılan ilk kutu oyun; reddedilen ilk karakter resimleri (Geri Dönüşüm Kutusu'nda olabilir, kesin değil).
  - Gün 2: ısı denemesinin oynanışı.
  - Gün 3: bölge adı ve Damga kararları yalnız yazı.
  - Gün 5: demir yüzün kırılması, domuzlu ana oyun odası, bırakılan parry denemeleri (elde 7 yol var: üçü görüntü, dördü bırakılan denemelerin kod yedeği; yedekler açılıp film çekilebilir).
  - Gün 7: külden kalkan ve taştan uyanan düşman denemeleri.
  - Gün 8: eski bej ve yeni al gömlek aynı sahnede.
  - Gün 9: oyunun sahibinin elinde oynanmış koşu yok; bütün filmleri robot oynadı.
  - Gün 10: elitin üçüncü turu (kaftan üstüne zırh, can barı) ve denetim bulguları için oyundan görüntü yok; elit videoları oyundan çekim değil, kurulmuş deneme.
  - Gün 11: okçu ana oyunda değil, yalnız test odasında; boyu kareden kareye değişen hâlin kaydı yok; oyundaki GIF'te kimin oynadığı kesin değil.
  - Gün 12: baltalı ana oyunda değil (geçiş sürüyor); reddedilen koşu uyarlaması Geri Dönüşüm Kutusu'nda ve bir daha gösterilmeyecek; `malzeme/kormos_yeni_3.mp4` içine bakılmadı.
  - Gün 11 akşam: hızın öncesi ve sonrası yan yana yok; eski can ve yeni can aynı odada yok.
- Kesin olmayanlar:
  - 17 Aralık öncesi iş: depoda iz yok. İlk commit "Adım 4" diye başlıyor; önceki adımlar depo dışında yapılmış olabilir.
  - 19 Aralık 00:57–01:45 commit'leri 18 Aralık'ın gece işi sayıldı.
  - 22 Aralık'ta kredi sayacında kayıtta olmayan yaklaşık 2.370 kredilik fark var; günün harcaması "kayıtlı ≈235, kesin değil" yazıldı.
  - Okçu'nun bir sürümünün dosya saati 23 Aralık 00:00, harcama kaydı 22 Aralık diyor; Gün 6'ya yazıldı.
  - Toplam kredi: kayıtlı ≈57.100, farkla ≈59.500. 25 ve 26 Aralık'ta kredi kaydı yok. (ESKİDİ; 27 Aralık'ta düzeltildi: kayıtlı ≈59.000, farkla ≈61.400; 26 Aralık'ta 1.882 kredi kayıtlı, 25 Aralık'ta kayıt yok.)
  - GÜN 10'UN DEVAMI YAZILMADI: 26 Aralık 03:00'ten sonrası (elitin üçüncü turu ve sonrası, 1.882 kredilik yürüyüş videosu) Şef'ten gelecek. Gelince Gün 10'a ayrı parça olarak eklenir; "0 kredi" yazan sayılar satırı silinmez, altındaki sonradan not genişletilir.
  - GÜN 11 YARIM: yalnız okçu yazıldı. 27 Aralık'ın öteki işleri (Şef'in hafızasına göre elitin saldırıları ve hareket raporu konuşuluyordu; kesin değil) Şef'ten gelecek; Gün 11'e ayrı parça olarak eklenir, başındaki italik not kaldırılmaz, güncellenir.
  - 28 Aralık DURUMU (yukarıdaki iki "YAZILMADI / YARIM" satırının güncel hâli): Gün 10'un 1.882 kredilik videosu ve dersi yazıldı; ama 26 Aralık'ın öteki işleri (elitin üçüncü ve dördüncü turu, can barı, engelleme ve itme denemeleri, tanıtım sırası) HÂLÂ İLETİLMEDİ, yalnız dosya adları "diskte duranlar" diye listelendi. Gün 11'in akşamı yazıldı; sabahı (elitin saldırıları konuşması, hareket raporu, elit kılavuz videoları) HÂLÂ İLETİLMEDİ.
  - (Aşağıdaki satır ESKİDİ: geçiş 28 Aralık'ta bitti ve yazıldı.) Gün 12'nin commit sayısı kesin değil: yazıldığında beş commit vardı (10:41–10:51), Depo sürdürüyor olabilir; sonraki iletimde `git log --since=2026-12-28` ile sayıyı ve Toplam'ı yeniden denetle.
  - GÜN 12 SÜRÜYOR: yazıldığında baltalının ana oyuna geçişi bitmemişti. Devamı gelince Gün 12'ye ayrı parça olarak eklenir; başındaki italik not güncellenir.
  - Gün ataması (Gün 12): baltalı Körmös 27 Aralık gecesi başladı (ilk hareket videosu 23:30), kararların çoğu 28 Aralık 00:00–01:30 arasında çıktı. Hikâye bölünmesin diye hepsi Gün 12'ye yazıldı; Gün 11 okçunun günü kaldı.
  - Gün 12'de "izlenen sesli film"in hangi dosya olduğu kesin değil (`kormos_sesli_v1.mp4` mi, kopyalanan oynanış filmi mi).
  - Gün 11'de dış aracın adı yazılmadı ("kendi kullandığı başka bir yapay zekâ aracı"): Şef iletimde ad vermedi.
  - Gün 10 YARIM OLABİLİR: 26 Aralık 00:00–03:00 arasını kapsıyor; yazıldığında elitin üçüncü turu sürüyordu. Şef günün devamını iletirse Gün 10'a "Akşam" gibi ayrı parça olarak eklenir.
  - Gün 9'un commit'i: iletimde "gece commit turu" yazıyor, depoda 25 Aralık tarihli yalnız 00:58–01:00 arasındaki beş commit var (bir önceki gecenin işleri). Günlüğe böyle yazıldı.
  - Gün ataması: 26 Aralık 00:00–03:00 işleri kendi kuralıma göre 25 Aralık gecesinin devamı sayılabilirdi; Şef Gün 10 dediği için öyle yazıldı.
  - Gün 8'in iki açık sorusu (savunan Körmös kalıcı mı, omuz demirini karşılama kırsın mı) aynı gece karara bağlandı ve günlüğe yazıldı.
  - Gün 8'de iki denetim sayımı tutmuyor (akşam 26 denetim 2.892 madde, gece 25 denetim 2.872 madde); ayrı sohbetlerin sayımı, farkın sebebi bilinmiyor.
  - Kredi kaydında 24 Aralık'ta bulunan, 22 Aralık tarihli bir resim daha var (106 ya da 212 kredi); hiçbir toplama katılmadı.

## Sıradaki adım
Her gün sonunda Şef o günü yazıp gönderir. Geldiğinde:
1. Günü `gunluk.md` sonuna, "Toplam" bölümünün üstüne aynı kalıpla ekle; toplam bölümünü güncelle.
2. Şef'in verdiği her görüntü yolunu diskte doğrula. Proje kökünden:
   `PYTHONIOENCODING=utf-8 python design/gunluk/yol_denetle.py` (eksik varsa listeler ve 1 ile çıkar).
3. Yeni gün bir konuyu güçlendiriyorsa `konular.md` içinde o konunun "Dayandığı günler" sütununa ekle; yeni güçlü konu çıktıysa satır ekle.
4. Bu notun "Bitenler" ve tarih satırını güncelle.

## Hangi kaynaktan ne çıkarıldı
| Kaynak | Çıkarılan |
|---|---|
| `git log --all` (28 Aralık 10:52'de 53 commit, 17–28 Aralık) | Günlerin omurgası, commit sayıları, işlerin sırası |
| `art_src/harcama.md` | Günlük kredi, video ve resim sayıları, boşa giden üretimler, sayaç farkları |
| Şef'in hafıza klasörü (`sef-devir.md`, `yarim-kalan-isler.md` ve tarihli karar dosyaları) | Kararlar, retler, oyunun sahibinin sözleri, karar tarihleri |
| Alan devir notları (`design/kod/`, `design/oynanis/`, `design/story/`, `design/ui/preview/`, `art_src/character/anim/`) | Tarihli satırlardan o gün ne yapıldığı. Bu notlar tam okunmadı, tarih aramasıyla tarandı. |
| `design/gap/oyun-eksikleri.md`, `design/oynanis/kararlar.md`, `design/yol-haritasi.md` | Eksik listesi, karar başlıkları |
| Notlar klasörü (`N/`) dosya listesi ve tarihleri | Film, GIF ve görüntülerin hangi güne ait olduğu |
| `N/bolum_bitirme/`, `N/kul_kusu/`, `N/bastan_sona/` içindeki raporların başı | Gün 9 ve 10'un sayıları, zayıf yanlar, hangi görüntünün ne olduğu |
| `design/dusman_gorunus/okcu_sahne/` içindeki `*_not.md` dosyaları, `OYUNA_KOYMA_TARIFI.md`, dosya saatleri; `design/kod/DEVIR.md` "Yeni Okçu" bölümü | Gün 11: hangi hareket kaçıncı denemede seçildi, oyunun sahibinin sözleri, kare sayıları, nişanın nasıl çözüldüğü |
| `design/dusman_gorunus/kormos_sahne/` içindeki `*_not.md`, `ses/OKU.md`, `oyuna_koyma_tarifi.md`; `design/kod/DEVIR.md` "Yeni Okçu", "Düşman canı denemesi", "Yeni baltalı Körmös" bölümleri | Gün 11 akşam ve Gün 12: seçilen ve seçilmeyen hareketler, oyunun sahibinin sözleri, sayılar |
| Şef'in hafızasında `kredi-durdurma-dersi.md` ve `sef-devir.md` 2. bölüm | Gün 10 öğleden sonra: 1.882 kredinin sırası, saatleri, sözler, kalan kredi |
| `art_src/` ve `design/ui/preview/` dosya tarihleri | Commit'siz günlerin (21 ve 22 Aralık) çalışma günü olduğu; eldeki görüntüler |

## Yöntem notları
- `.mp4` dosyaları `.gitignore` yüzünden git'te yok, yalnız diskte. Yedeklenmezlerse kaybolurlar; bunu Şef biliyor.
- Tırnak içindeki sözler oyunun sahibinin sözleridir; yazım düzeltildi, kısaltma "…" ile işaretlendi.
- Şef'in gün sonu iletimini kredi kaydıyla karşılaştır: 24 Aralık'ta sıçrayış videosunun 2.465 kredisi iletimde yoktu, `art_src/harcama.md` içinde vardı.
- Şef "geçici klasörde, kaybolmasın" dediği dosyayı `design/gunluk/malzeme/` altına kopyala (`cp -n`, üstüne yazmaz), md5'ini karşılaştır, günlükte yeni yolunu ver.
- Dosyalar CRLF satır sonlu; betikle düzenlerken `newline=""` ile oku ve yaz, eklenen metni aynı satır sonuna çevir.
- Sayı yazarken kaynağa bak: ilk yazımda birkaç sayı yanlış çıkmış ve düzeltilmişti (resim sayısı, ses kaydı sayısı, hareket sayısı).
