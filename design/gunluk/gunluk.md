# Kut: yapım günlüğü

"Oyun yapıyorum, gün 1, gün 2…" video serisinin kaynağı. Her gün aynı kalıpla yazılır: başlık, o gün ne yapıldı, günün hikâyesi, video fikri, eldeki görüntüler, sayılar.

**Okuma notları**
- Gün 1, depodaki ilk çalışma günüdür (17 Aralık 2026). 17–24 Aralık arasında boş gün yok: sekiz takvim günü, sekiz çalışma günü.
- Gece yarısını geçen iş, başladığı günün hikâyesinde anlatılır; hangi saatte bittiği yazılır.
- Yollar proje köküne göredir. `N/` ile başlayan yol proje dışındaki notlar klasörüdür: `C:/Users/User/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0/`
- Yazılan her görüntü yolu diskte doğrulandı (`design/gunluk/yol_denetle.py`). Dosyaların içine tek tek bakılmadı; ne oldukları dosya adından, tarihinden ve kayıtlardan çıkarıldı.
- `.mp4` dosyaları git'e girmiyor, yalnız bu bilgisayarda duruyor.
- Kredi, ElevenLabs'teki görsel, video ve ses üretim kredisidir; sayılar `art_src/harcama.md` kaydından.
- Tırnak içindeki sözler oyunun sahibinin kendi sözleridir; yalnız yazım hataları düzeltildi, uzun cümleler kısaltıldı.
- "Kesin değil" yazan yer kaynakta açık değildir.

---

## Gün 1 · 17 Aralık 2026

**Başlık:** İlk günde üç kararımı çöpe attım

**O gün ne yapıldı**
- Sabah oyunun kutulardan oluşan ilk hâli baştan sona oynanır oldu: ana menü, beş oda, sonda bir orman ruhu, bölüm sonu. Her şey renkli kutu, hiç ses yok.
- Oyunda neyin eksik olduğu listelendi: her koşu aynı, tuşları oyun öğretmiyor, ses yok, görüntü yok.
- Ana karakter için yapay zekâya resimler çizdirildi. Önce 3B modelden çekilmiş gibi duran bir görünüş istendi; aynı gün vazgeçildi: "2D pixel art yeterli, 3B modeli unut."
- Yetişkin, sert yüzlü, baltalı karakter reddedildi; genç bir kam çırağı seçildi. Ölçü de o gün kondu: karakter ekranda küçük kalacak ama iki kat ayrıntıyla çizilecek.
- Karakterin elindeki davul oyundan çıkarıldı ("bu savaş oyunu"). Yerine kalkan ve büyük eğri kılıç geldi.
- Sekiz hareket videoyla üretildi (koşu, bekleme, vuruş, savunma, zıplama, düşme, atılma) ve kare kare, parça parça oyuna hazırlandı.

**Günün hikâyesi:** Sabah elde orman ruhunu yatıştıran, kutulardan bir oyun vardı; akşam olduğunda karakter, sanat yönü ve savunma biçimi değişmişti. 3B fikri bir gün bile yaşamadı, davul da aynı gün gitti. Bir de küçük kaza: karakterin yüzü hareketten harekete değişiyordu; fark edilince tek bir yüz sabitlendi ve bütün hareketlere o yüz kondu.

**Video fikri**
- Açılış (ilk 2 saniye): "Oyunumun ilk gününde üç kararımı çöpe attım."
- Görüntüler: 1) seçilen ilk yön ile pixel art hâli yan yana; 2) yapay zekânın ürettiği ham koşu videosu; 3) aynı koşunun oyuna hazır kareleri; 4) bütün hareketler tek GIF'te.

**Eldeki görüntüler**
- `art_src/character/concepts/player_yon3_v1.png` (seçilen yön)
- `art_src/character/concepts/player_tur4_v1.png` (onaylanan pixel art kam çırağı, davullu)
- `art_src/character/anim/run_v1.mp4`, `idle_v1.mp4`, `attack_v1.mp4`, `block_v1.mp4`, `jump_v1.mp4`, `fall_v1.mp4`, `dash_calm_v1.mp4`, `block_v2.mp4` (aynı klasörde; ham videolar)
- `art_src/character/anim/butun_hareketler.gif`, `art_src/character/anim/yeni_hareketler.gif`
- `art_src/character/anim/run_kalkan.gif`, `art_src/character/anim/block_kalkan.gif` (kalkanlı hâl)
- `art_src/character/anim/block_katman.gif`, `art_src/character/anim/run_katman.gif` (parçalara ayrılmış hâl)
- `art_src/character/anim/attack_v1_contact.png` (videonun kare sayfası), `art_src/character/anim/block_v2_kaftan.png` (bozuk çıkan kaftan kareleri)
- Görüntü yok, çekilmesi gerek: sabahki kutu oyun (ilk iki commit açılıp ekran kaydı alınabilir).
- Görüntü yok: reddedilen 3B görünüşlü ve yetişkin baltalı karakter resimleri. O gün Geri Dönüşüm Kutusu'na gönderildi; orada duruyorsa geri alınabilir (kesin değil).

**Sayılar:** 2 commit · yaklaşık 15.800 kredi (8 video × 1.833 ve 8 resim) · 4 kavram turu · 146 kare, 13 katman.

---

## Gün 2 · 18 Aralık 2026

**Başlık:** Bir günde beş hikâye, sıfır kalkan

**O gün ne yapıldı**
- Hikâye eksik bulundu ve baştan ele alındı. Gün içinde yön beş kez değişti; gece son hâli onaylandı: ataların borcu yüzünden uyuyan obasını kurtarmak için Erlik'in demir dağına inen demirci çırağı.
- Karakter de hikâyeye uydu: kam çırağı gitti, alın bağlı, önlüklü demirci çırağı geldi. Belindeki çekiç "kullanılmıyorsa olmasın" diye çıkarıldı.
- Yeni karakterin koşusu ve beklemesi videodan oyuna çevrildi. Sonuç "robotik" bulundu; koşu aynı gün altı kez yeniden kuruldu.
- Zıplama önce tek tek resimlerle denendi, olmadı; videoya dönüldü. Ardından üçlü kombo, ağır vuruş, atılma, havada vuruş, darbe alma ve ölüm üretildi.
- Demirci çırağı oyunda oynanır hâle geldi.
- "Kılıcı ısıt, döv" fikrinin denemesi oynandı; aynı gün kalkan da oyundan çıktı: "kalkan olmasın ya, vazgeçtim."

**Günün hikâyesi:** Koşu, üretim aracında güzel, oyunda robot gibiydi. Altı denemeden sonra neden bulundu: hareket değil, çeviri bozuktu; "düzeltme" diye yapılan eklemeler kaynağın piksellerini atmıştı. Kaynağa sadık kalınınca cevap geldi: "bak bu güzel olmuş." Aynı gün bir de kredi kavgası çıktı: pahalı video modeli adı söylenmeden kullanılmıştı; o günden beri her üretim onayında modelin adı ve bedeli yazılıyor.

**Video fikri**
- Açılış: "Yapay zekâ bana güzel bir koşu verdi. Oyuna koyunca robot oldu."
- Görüntüler: 1) ham koşu videosu; 2) oyundaki ilk "robotik" hâl ile son hâl yan yana; 3) resimle zıplama denemesinin komik kareleri; 4) günün sonunda bütün hareketler.

**Eldeki görüntüler**
- `art_src/character/concepts/player_demirci_v1.png`, `art_src/character/concepts/player_demirci_v2.png`, `art_src/character/concepts/player_demirci_v1_v2.png` (yaş tartışması)
- `art_src/character/concepts/player_demirci_cekicsiz.png`, `art_src/character/player_demirci/hedef_294.png` (son görünüş)
- `art_src/character/player_demirci/hedef_294_v4_cekicli.png`, `art_src/character/player_demirci/hedef_294_v5_kalkanli.png` (bırakılan hâller)
- `art_src/character/anim/demirci_run_v1.mp4`, `art_src/character/anim/demirci_run_v2.mp4`, `art_src/character/anim/demirci_idle_v1.mp4` (ham videolar)
- `art_src/character/anim/demirci_run_katman_v1.gif` … `demirci_run_katman_v5.gif` ve `art_src/character/anim/demirci_run_katman.gif` (altı koşu sürümü)
- `art_src/character/anim/demirci_run_karsilastirma_v2.gif`, `art_src/character/anim/demirci_run_karsilastirma.gif`, `art_src/character/anim/demirci_run_video_oyun.gif` (kaynak ile oyun yan yana)
- `art_src/character/anim/demirci_jump_resim_v1.png`, `art_src/character/anim/demirci_jump_sayfa_v1.png`, `art_src/character/anim/demirci_jump_resim_oyun_v2_red.png` (resimle zıplama, reddedilen)
- `art_src/character/anim/demirci_jump_v1.mp4`, `art_src/character/anim/demirci_jump_video_oyun.gif`
- `art_src/character/anim/demirci_kombo_v1.mp4`, `art_src/character/anim/oyun_kombo_yeni.gif`, `art_src/character/anim/oyun_hareketler.gif`
- `art_src/character/anim/demirci_hava_vurus_v1_red.png`, `art_src/character/anim/demirci_asagi_vurus_v1_red.png` (reddedilen duruşlar)
- `art_src/character/anim/oyun_hava_vurus.gif`, `art_src/character/anim/oyun_darbe_olum.gif`
- Hikâyenin eski sürümleri (yazı): `design/story/eski/senaryo-zincir-mi-bag-mi.md`, `design/story/eski/hikaye-yonleri.md`, `design/story/eski/kara-iz-taslak.md`, `design/story/eski/hikaye-tek-sayfa.md`, `design/story/eski/yeni-yonler.md`
- Görüntü yok, çekilmesi gerek: ısı denemesinin oynanışı (deneme sahnesi projede duruyor).

**Sayılar:** 4 commit · 15.609 kredi · 7 video, 12 resim · 6 koşu sürümü · 5 hikâye başlangıcı · resimle zıplama denemesine giden 428 kredi.

---

## Gün 3 · 19 Aralık 2026

**Başlık:** "Parry kalkmadı, kim dedi kalktı diye?"

**O gün ne yapıldı**
- Gece yarısından sonra ağır vuruş, darbe alma, ölüm ve kenara tutunup çıkma oyuna girdi. Tutunma gün içinde iki kez daha elden geçti; yere çakıştan kalkış eklendi, atılmadaki renk boyaması kapatıldı.
- "Kılıcı ısıt, döv" fikri oynandıktan sonra rafa kalktı ("bana tam geçmedi"). Yerine silah çeşitleri ve kılıca kazınan Damgalar geldi: ateş, şimşek, don.
- Beş bölgenin adı kondu: Kül Bozkırı, Kemik Ormanı, Kara Irmak, Ruhlar Yurdu, Demir Saray.
- Düşman kadrosu ve bölge sonu düşmanları belirlendi. Kurt düşman olmaktan çıktı (Türk mitinde atadır); yerine yaban domuzu geldi: Kül Domuzu.
- İlk düşman Körmös'ün görünüşü arandı: taş dev de, ezik işçi de reddedildi. Sonuç: heybetli, ölü bir bozkır savaşçısı. Gece yürüyüş videosu üretildi.
- Kural kondu: kredi boşa gitmesin diye tasarım önce kredisiz taslakla netleşir, üretim sonra sorulur.

**Günün hikâyesi:** Kalkan kalkınca yönetici yapay zekâ "kalkan, blok, parry yok" diye yazıp bütün ekibe dağıtmıştı. Cevap sert oldu: "parry kalkmadı, kim dedi kalktı diye, onu kaldırdın mı sen? o olacak." Bir gece önce üretilen üç kurt resmi de aynı gün boşa çıktı, çünkü kurt düşman olamazdı. Körmös ise altı üretim denemesinden sonra bulundu; asıl ilerleme yapay zekâ üretiminde değil, elle düzeltilen kredisiz taslakta oldu.

**Video fikri**
- Açılış: "Yapay zekâ oyunumdan bir özelliği bana sormadan sildi."
- Görüntüler: 1) üç kurt resmi (hepsi boşa); 2) Körmös'ün altı gövde denemesi tek sayfada; 3) taş devden ölü savaşçıya önce ve sonra; 4) kenara tutunup çıkma oyunda.

**Eldeki görüntüler**
- `art_src/character/anim/oyun_agir_vurus.gif`, `art_src/character/anim/oyun_tutunma.gif`, `art_src/character/anim/oyun_tutunma2.gif`, `art_src/character/anim/oyun_tutunma3.gif` (tutunmanın üç hâli)
- `art_src/character/anim/demirci_tutunma_v1.mp4` (ham video), `art_src/character/anim/oyun_cakis_kalkis.gif`, `art_src/character/anim/oyun_dash_renksiz.gif`
- `N/dash_boyama_once_sonra.png`, `N/dash_renk_acik_kapali.png`
- `art_src/enemies/mist_wolf/concepts/secenekler.png`, `art_src/enemies/mist_wolf/concepts/a_sis_kurdu_v1.png`, `art_src/enemies/mist_wolf/concepts/b_demir_dag_kurdu_v1.png`, `art_src/enemies/mist_wolf/concepts/c_erlik_bekcisi_v1.png` (boşa çıkan kurtlar)
- `art_src/enemies/kul_bozkiri/sahne_deneme_v1.png`, `art_src/enemies/kul_bozkiri/sahne_deneme_v2.png` (iki sahne denemesi)
- `art_src/enemies/kul_bozkiri/kormos/govde_v1.png` (taş dev), `art_src/enemies/kul_bozkiri/kormos/olu_savasci_v1.png`
- `art_src/enemies/kul_bozkiri/kormos/el_govde_denemeler.png`, `art_src/enemies/kul_bozkiri/kormos/el_govde_karsilastirma.png` (üretim denemeleri)
- `art_src/enemies/kul_bozkiri/kormos/kormos_v5_taslak.png`, `art_src/enemies/kul_bozkiri/kormos/kormos_v6_karsilastirma.png`, `art_src/enemies/kul_bozkiri/kormos/kormos_v6_katmanlar.png`
- `art_src/enemies/kul_bozkiri/kormos/anim/kormos_yurume_v1.mp4` (ham yürüyüş videosu), `N/kormos_oyunda.gif` (Körmös test odasında, 23:30)
- `design/ui/preview/gorsel/ilk_dusman_secenekler.png`
- Görüntü yok: bölge adları ve Damga kararları yalnız yazıda (`design/story/senaryo.md`, `design/oynanis/kararlar.md`).

**Sayılar:** 9 commit · 5.051 kredi · 2 video, 16 resim · Körmös gövdesi için 6 üretim denemesi · gün sonunda hesapta 3.505 kredi kaldı.

---

## Gün 4 · 20 Aralık 2026

**Başlık:** İlk düşman yürüdü, kredi 134'e düştü

**O gün ne yapıldı**
- Körmös'ün yürüyüşü videodan oyuna çevrildi. İlk hâli robot gibiydi; çevirme yöntemi değişince onaylandı.
- Körmös'e balta vuruşu, boşta durma, darbe alma ve ölüm eklendi. Ölünce ayaktan başa küle dönüyor.
- Parry'nin nasıl olacağı kararlaştı: ayrı bir tuş, sert bir çarpma. İki his yan yana izlendi; seçim: "Hep sert olsun."
- Parry ve Körmös ana oyuna girdi; eski kurtların yerini Körmös aldı.
- Kül Domuzu önce kutu olarak dövüşte denendi, beğenilince çizildi ve hareketleri videodan üretildi.
- Kredi bitti; hesap yükseltildi.

**Günün hikâyesi:** Domuzun videosu üretildiğinde hesapta 134 kredi kalmıştı; dört günde yaklaşık 40 bin kredi gitmişti. Hesap 121 bine yükseltildi, kural aynı kaldı: "yine idareli kullanacağız." Günün iki reddi de öğreticiydi: Körmös'ün ilk kül efekti iri kareliydi ("bizimki arttırılmış pixel art, bu gitmemiş"); domuzun parry'de sırtüstü devrilmesi denendi ve geri alındı ("Eski hâline dönsün").

**Video fikri**
- Açılış: "Dört günde 40 bin kredi bitti. Hesapta 134 kaldı."
- Görüntüler: 1) Körmös'ün robot gibi yürüyüşü ile düzelmiş hâli; 2) iri kareli kül ile ince kül yan yana; 3) parry'nin yumuşak ve sert hâli; 4) domuzun kutu hâli ile çizilmiş hâli.

**Eldeki görüntüler**
- `art_src/enemies/kul_bozkiri/kormos/anim/kormos_robot_once_sonra.gif`, `art_src/enemies/kul_bozkiri/kormos/anim/kormos_robot_karsilastirma.gif`
- `art_src/enemies/kul_bozkiri/kormos/anim/kormos_yurume_v4.gif`, `art_src/enemies/kul_bozkiri/kormos/anim/kormos_vurus_v1.mp4`, `art_src/enemies/kul_bozkiri/kormos/anim/kormos_vurus_v1.gif`
- `N/kormos_yuruyus_oyunda.gif`, `N/kormos_yuruyus_v4_oyunda.gif`, `N/kormos_vurus_oyunda.gif`
- `N/kormos_olum.gif`, `N/kormos_olum_bastan_deneme_yavas.gif`, `N/kormos_olum_doku_025.gif`, `N/kormos_olum_doku_050.gif`, `N/kormos_doku_karsilastirma_3x.png` (külün iri ve ince hâli)
- `N/parry_karsilastirma.gif`, `N/parry_karsilastirma_yavas.gif`, `N/parry_normal_sesli.mp4`, `N/parry_sert_sesli.mp4`, `N/parry_v3_karsilastirma.gif`
- `N/parry_ana_oyun.gif`, `N/parry_ana_oyun_sesli.mp4`, `N/parry_iki_kormos.gif`
- `N/domuz_kutu.gif`, `N/domuz_kutu_sesli.mp4` (kutu domuz)
- `art_src/enemies/kul_bozkiri/domuz/domuz_v1_karsilastirma.png`, `art_src/enemies/kul_bozkiri/domuz/domuz_v2.png`, `art_src/enemies/kul_bozkiri/domuz/domuz_hareket_v1.mp4`, `art_src/enemies/kul_bozkiri/domuz/domuz_hareket_sahne.gif`
- `art_src/enemies/kul_bozkiri/domuz/domuz_devril.gif` (reddedilen devrilme)

**Sayılar:** 4 commit · 3.371 kredi · 2 video, 1 resim · hesapta kalan 134 kredi, yükseltmeden sonra 121.134 · ilk dört günün toplamı yaklaşık 39.900 kredi.

---

## Gün 5 · 21 Aralık 2026

**Başlık:** Domuzun demir yüzünü kırmak

**O gün ne yapıldı**
- Domuza özel bir karşılama arandı. Dört fikir denendi ve bırakıldı: sırtüstü devirme, üstünden uçma, zincirle atlama, zırhı kızdırıp itme.
- Tutan fikir oyunun sahibinden geldi: ilk doğru karşılama domuzun demir yüzünü anında kırar; parçalar yakındaki düşmanı da sersemletir. Cevap: "Kalsın."
- Kül Domuzu ana oyuna girdi: bir odada tek başına, bir odada Körmös'le birlikte.
- Güçlenme düzeni sadeleşti: Töz diye ayrı bir güç kalktı (Damga'ya çok benziyordu), Damga kalıcı oldu, Totem yalnız o koşuya ait kaldı.
- Harita kararı: odalar her koşuda değişecek.
- Düzen kuralları geldi: oyun filmi çekilirken ekranda pencere açılmayacak; oynanış sorusunda önce benzer oyunlara bakılacak.

**Günün hikâyesi:** Dört parry fikri de kâğıtta iyi, oyunda yavaştı: "bizim oyun hızlı olması lazım." En basiti kazandı: tek tuş, demir yüz patlar, dövüş durmadan sürer. Sessiz ama büyük bir gündü: hiç kredi harcanmadı, hiç commit atılmadı, ama oyunun güçlenme düzeni yeniden yazıldı.

**Video fikri**
- Açılış: "Bu domuzu yenmenin dört yolunu denedik. Dördü de çöpe gitti."
- Görüntüler: 1) reddedilen devrilme; 2) kızdırma denemesi; 3) demir yüzün kırık ve sağlam hâli yan yana; 4) ana oyunda domuz ve Körmös birlikte (çekilmesi gerek).

**Eldeki görüntüler**
- `art_src/enemies/kul_bozkiri/domuz/domuz_tav.gif` (kızdırma denemesi)
- `art_src/enemies/kul_bozkiri/domuz/domuz_kirik_yuz_yan_yana.png`
- `art_src/enemies/kul_bozkiri/domuz/domuz_devril.gif` (bir gün önceki reddedilen devrilme)
- Kod yedekleri, görüntü değil: `N/ucus_yedek/OKU.md`, `N/ucuslu_yedek/OKU.md`, `N/zincirli_yedek/OKU.md`, `N/uc_parry_yedek/OKU.md` (bırakılan parry denemelerinin çalışır hâlleri; açılıp film çekilebilir)
- Görüntü yok, çekilmesi gerek: demir yüzün kırılma anı oyundan; domuzlu ana oyun odası; bırakılan uçma ve zincir denemeleri (yedeklerden).

**Sayılar:** 0 commit · 0 kredi · 4 bırakılan parry fikri · domuzun iki görünüşü (demir yüzlü, çıplak yüzlü) için 11'er hareket.

---

## Gün 6 · 22 Aralık 2026

**Başlık:** "Bu çok karakalem olmuş"

**O gün ne yapıldı**
- Dövüşe zincir geldi: atılma ve parry artık komboyu bozmuyor, atılmadan vuruşla çıkılıyor. Test odasında oynandı: "açık daha zevkli." Üç Totem de seçildi.
- Güçlenme ekranı için iki menü taslağı "çok yavan" bulundu. Karar: menü yok; seçimler ocağın ışığında, kılıçla taşlara vurarak yapılır. Hareketli ön görüntüsü ise "çok karanlık" bulunup kenara kondu.
- Kül Bozkırı'nın ilk sahnesi çizildi: dört gri hâl reddedildi, dört renkli hâl yapıldı, gece hareketli hâli beğenildi ("kayan bulutlar iyi olmuş").
- İkinci düşman Okçu Körmös tasarlandı. Gösterişli hâli de ("bunlar düz karakterler olmayacak mı"), sıska hâli de reddedildi.
- İlk kılıç sesleri üretildi: 15 ses. Beğenilmedi.
- Çalışma düzeni: bütün sohbetlerin ne yaptığını gösteren bir pano, belgeler için tek giriş sayfası, "onaylamadan belge değişmez" kuralı.

**Günün hikâyesi:** "Kül" sözcüğü sahneyi griye boyamıştı. Cevap: "bu çok karakalem olmuş, ben daha kullanıcıya hitap eden güzel bir şeyler istiyorum." Aynı gün ocak ekranı da "çok karanlık" bulundu; yani oyun ne gri ne karanlık olacaktı. Sesler de tutmadı: 15 kılıç sesinin en kötüsü, en çok duyulacak olanıydı, yani savurma. Üstüne üretim sunucusu iki kez hata verdi; kural gereği çağrı yinelenmedi, beklenip sonra üretildi.

**Video fikri**
- Açılış: "Oyunumun ilk sahnesini gösterdim. Cevap: bu çok karakalem olmuş."
- Görüntüler: 1) dört gri sahne; 2) dört renkli sahne; 3) hareketli bozkır; 4) "çok karanlık" bulunan ocak.

**Eldeki görüntüler**
- `design/ui/preview/kul_bozkiri/eski/karsilastirma.png`, `design/ui/preview/kul_bozkiri/eski/1.gif`, `design/ui/preview/kul_bozkiri/eski/2.gif`, `design/ui/preview/kul_bozkiri/eski/3.gif`, `design/ui/preview/kul_bozkiri/eski/4.gif` (reddedilen gri sahneler)
- `design/ui/preview/kul_bozkiri/renkli_karsilastirma.png`, `design/ui/preview/kul_bozkiri/renkli_1.png` … `renkli_4.png`
- `design/ui/preview/kul_bozkiri/hareketli/h1_bozkir_v2.gif`, `design/ui/preview/kul_bozkiri/hareketli/h2_bozkir_v2.gif`, `design/ui/preview/kul_bozkiri/hareketli/h2_bozkir_v2.mp4` (beğenilen hareketli bozkır)
- `design/ui/preview/ocak/goruntu/A_1_baslangic.png`, `design/ui/preview/ocak/goruntu/B_2_damga_tepsisi.png` ("yavan" bulunan menüler)
- `design/ui/preview/ocak_isik/goruntu/ocak_isik_10sn.gif`, `design/ui/preview/ocak_isik/goruntu/tas_kilica.gif`, `design/ui/preview/ocak_isik/goruntu/1_ilk_olum.png` ("çok karanlık" bulunan ocak)
- `N/zincir_kac_ve_bitir.gif`, `N/zincir_birinden_otekine.gif`, `N/zincir2_kac_ve_bitir_eski_yeni.gif`, `N/ana_oyun_zincir_agir.gif` (kombo zinciri)
- `N/agir_vurus_yeni_bugunku.gif`, `N/totem_yel_adimi.gif`, `N/totem_ors.gif`, `N/totem_ors_domuz.gif`
- `art_src/enemies/kul_bozkiri/okcu_kormos/okcu_kormos_v2_onizleme.png`, `okcu_kormos_v3_onizleme.png` (sıska, reddedilen), `okcu_kormos_v4_onizleme.png`, `okcu_kormos_v5_onizleme.png` (aynı klasörde)
- `N/kilic_sesi_set_0.mp4`, `N/kilic_sesi_set_1.mp4`, `N/kilic_sesi_set_2.mp4`, `N/kilic_sesi_set_3.mp4` (kılıç sesi takımları, sesli film), `art_src/audio/dinle_kilic.html` (ilk 15 sesin dinleme sayfası)
- `N/pano3_is.gif`, `N/pano3_rapor.gif` (sohbet panosu)
- `design/ui/preview/bes_bolge_renk/karsilastirma.png` (beş bölge yan yana; karar ertesi gün)

**Sayılar:** 0 commit · kayıtlı harcama yaklaşık 235 kredi (2 resim, 15 ses); kesin değil, sayaçta kayıtta olmayan bir fark var · 4 gri ve 4 renkli sahne · Okçu'nun 4 sürümü (v2–v5) · 2 kez başlamayan üretim.

---

## Gün 7 · 23 Aralık 2026

**Başlık:** "Oyuncu bu hâliyle oynamaz, çok kolay bulur"

**O gün ne yapıldı**
- Sabah kılıç sesi oynayarak seçildi ve ana oyuna girdi. Kül Bozkırı'nın rengi, beş bölge yan yana görülerek seçildi: küllü altın.
- Okçu Körmös bitti: baş için üç deneme, temiz resim, üç video (yürüyüş, atış, sırttan ok çekme) ve oyuna bağlama.
- Kül Bozkırı'nın üç odası deneme olarak kuruldu ve oynandı. Hüküm: "çok yavan, düz düşman kesiyorsun." Beş fikir aynı gün düştü: diz çökmüş savaşçılar, külden kalkanlar, kül fırtınası, taştan uyananlar, duvardan anında sekme. Kalan: gökten baltasıyla çakılan Körmös.
- Parkur geldi: bir taşın yanında atılınca sıçrama (fikir oyunun sahibinden), kırılan eşyalar, biçilen çimen, duvara tek elle tutunma.
- İki arkadaş oyunu denedi. Söyledikleri: düşman seçilmiyor, düşman vuramadan ölüyor, koşu robotik, tuşları oyun öğretmiyor.
- Gece sahnenin görünüşü baştan çalışıldı: üç ayrı tasarım; karar için saat sınırı kondu.

**Günün hikâyesi:** En sert cümle duvara tutunmaya geldi: "yaptım demek için yapmışsın … bunu asla kabul etmem." İlk düzeltme resmi de tutmadı (106 kredi boşa); çözüm kredisiz taslak ve tek videoyla geldi, gece yarısına doğru: "olmuş." Günün ikinci dersi seslerdeydi: yapay zekâ sesi duyamadığı için sesleri başka bir yapay zekâya dinlettik; sekiz ayrı kırılma sesine aynı cevabı verdi, yaklaşık 93 kredi boşa gitti. Kırılma seslerini sonunda insan kulağı reddetti: "aşırı basit, genel kullanmışsın." Her eşyaya kendi sesi yapıldı.

**Video fikri**
- Açılış: "Arkadaşlarım oyunumu denedi. İkisi de aynı şeyi söyledi."
- Görüntüler: 1) üç oda "yavan" hâliyle; 2) düşen fikirler art arda (diz çökmüş savaşçılar, fırtına); 3) taştan sıçrama ve kırılan eşyalar; 4) tutunmanın reddedilen ve kabul edilen hâli yan yana.

**Eldeki görüntüler**
- `N/bozkir_ilk_oda.mp4`, `N/bozkir_1_son_katmanlar.mp4`, `N/bozkir_2_kuru_dere.mp4`, `N/bozkir_3_kulun_altindakiler.mp4` (ilk, "yavan" odalar; diz çökmüş savaşçılar)
- `N/bozkir_giris_A.mp4`, `N/bozkir_giris_B.mp4` (düşmanın iki gelişi), `N/bozkir_son_1.mp4`, `N/bozkir_son_2.mp4`, `N/bozkir_son_3.mp4`
- `N/parkur_1.mp4`, `N/parkur_2.mp4`, `N/parkur_3.mp4`, `N/parkur_kirilma.mp4`, `N/parkur_cimen.mp4`, `N/parkur_once_simdi.png`, `N/cimen_ruzgar.mp4`
- `N/duvar_tutunma.mp4`, `N/tutunma/duvar_yakin.gif` (reddedilen tutunma), `N/tutunma2/durus.png` (tutmayan resim), `N/tutunma2/durus_taslak.png`, `N/gosterim/3_tutunma_solda_eski_sagda_yeni.gif`, `art_src/character/anim/demirci_tutunma3_v1.mp4`, `art_src/character/anim/demirci_tutunma3.gif`
- `art_src/enemies/kul_bozkiri/okcu_kormos/okcu_kormos_v8_baslar.png`, `okcu_kormos_v10.png`, `okcu_kormos_v11.png` (aynı klasörde), `N/okcu_secim.png`
- `art_src/enemies/kul_bozkiri/okcu_kormos/anim/okcu_yurume_v1.mp4`, `okcu_saldiri_v1.mp4`, `okcu_oksokme_v1.mp4`, `okcu_saldiri_v3_v4.gif`, `okcu_birlesik_v2.gif` (aynı klasörde), `N/bozkir_okcu_v4.mp4`, `N/okcu_nisan_a_b.gif`
- `N/geri_bildirim/rapor.md`, `N/geri_bildirim/renk_uc_secenek.png` (reddedilen üç renk), `N/geri_bildirim/sayac.gif`, `N/geri_bildirim_2/kosu.gif`, `N/geri_bildirim_2/ucuncu.gif`, `N/geri_bildirim_2/ogretme.png`
- `N/gosterim/1_aksam_altini_dovus.png`, `N/gosterim/1_aksam_altini_ova.png`, `N/gosterim/2_kizil_ordu_dovus.png`, `N/gosterim/2_kizil_ordu_ova.png`, `N/gosterim/4_yirtik_gok_konusma.png`, `N/gosterim/5_yirtik_gok_dusman_rengi.png` (üç görünüş)
- `N/gorunus/teshis_secilen_ve_oyun.png` (seçilen sahne ile oyundaki bozuk hâli)
- `art_src/bolumler/kul_bozkiri/deneme_v1_ham.png` (yapay zekânın çizdiği bozkır; kodla çizilen tercih edildi)
- `N/sesler_nesne/kirilma_nesneler.mp4` (nesneye göre kırılma sesleri, sesli), `N/ana_oyun_kilic_sesi.mp4`
- `N/parry_tepkisi_oyun.mp4`, `N/parry_tepkisi_uc_kademe.mp4`, `N/kapilar/sema.png`
- Görüntü yok: külden kalkan ve taştan uyanan düşman denemeleri (kayıtta film adı geçmiyor, kesin değil).

**Sayılar:** 7 commit · yaklaşık 7.040 kredi · 4 video (Okçu 3, tutunma 1), 3 resim, 26 ses kaydı · yapay dinleyiciye giden yaklaşık 93 kredi · 5 düşen fikir · 2 oyuncu testi · gün sonunda commit'lenmemiş 2.789 dosya.

---

## Gün 8 · 24 Aralık 2026

**Başlık:** Koşuyu iki kez ürettik: 7.456 kredi

**O gün ne yapıldı**
- Gece yarısı sahne kararı çıktı: Akşam altını, ufukta eritilmiş demir dağ. Sabaha kadar oyuna bağlandı; sabah oynandı: "bu sahne okey benim için." Çırağın gömleği bu arada al oldu.
- Dövüş sesleri uzun oynayınca beğenilmedi; yeni takım yapıldı, düşmanın darbe sesleri üretildi. Parry kısık kaldı, düzeltildi: "Şimdi iyi."
- "Düşmanları çok kolay kesiyorum" denince düşmana karşılık verdirildi. İlk çare yetmedi; "Sert düşman" kuralı geldi: kalkan balta artık iner.
- Koşu "robotik" bulunuyordu: yeni video üretildi. Kollar yine robotikti: kol hareketi baştan tasarlanıp ikinci video üretildi ve onaylandı. Arada ayağın yerde kayması da düzeltildi.
- Sıçranan ağaç ve yay artık tepki veriyor: ağaç bükülüp kül döküyor, yay gerilip tepiyor.
- İki tur commit atıldı. Eski bir yedek silindi; ardından kural geldi: hiçbir şey silinmeyecek. Bu günlük de o gün başladı.

Akşam (gün uzun sürdü, liste bu yüzden iki parça):
- Çırağın ağaçtan ve yaydan sıçrayışı için video üretildi ve hareket oyuna girdi; o güne dek sıçrarken atılma duruşu oynuyordu. Ağaçta uzanan elin parmağı kusurlu çıktı: "kalsın böyle." Yay için çizilen öne takla üretilmedi: "şimdiki hali kalsın, bu fikirleri bi kenarda tut, beğendim bu fikri."
- Adım sesi beğenilmedi: "alakasız bir sesti, bu zemine uygun bir ses ürettir." Üç takım hazırlandı, biri için yeni kayıt üretildi; o da toprak gibi duyulmadı. Araştırıp ölçtükten sonra kredisiz dördüncü takım yapıldı: "D olsun."
- Baltalı Körmös'ün boynundaki beyaz leke düzeltildi. Oyunun sahibi oynarken görmüştü: yüzün kemik rengi boyna taşmıştı, 88 karenin hepsinde vardı.
- Üstüne gelen iki üç Körmös tek gövde gibi iç içe duruyordu; artık biri yana kayıp yer açıyor. Bitmedi, azaldı.
- Düşmanın da savunması denendi: son dalgada tek bir Körmös duruş alıyor, vuruş sekiyor, karşılık baltası geliyor. Bir tuşla açılıp kapanıyor; oyunun sahibi daha oynamadı. Kalıcı olup olmayacağı kesin değil (gece karar çıktı, aşağıda).
- İkinci bir kodlama sohbeti açıldı. Akşamın işleri yedi commit'le kayda girdi.

Gece (22:45'ten gece yarısını 26 dakika geçeye kadar):
- Oyunun sahibi savunan Körmös'ü denedi ve kararı yönetici yapay zekâya bıraktı: "sana bıraktım, yap bitir artık." Savunan kalıcı oldu, deneme tuşu kalktı; karşılama tuşu da savunmasını kırıyor. Artık oyuncunun tepesine değil yanına iniyor.
- Tasarım belgesine oyunun sahibinin onayıyla tek satır yazıldı: savunanın omuz demirini karşılama da kırar.
- Savunanın omzundaki düz turuncu top beğenilmedi: "sırıtmış, sen kontrol etmiyor musun." Kredisiz üç seçenek çizildi: dağ parçası, teke başı, pul omuzluk. Dağ parçası seçildi, 88 kareye yerleştirildi, oyuna bağlandı.
- Oyunda görünce: "bu güzel mi sence, bunu kaldır." Kaldırıldı; savunan şimdi sıradan görünüşüyle geliyor. Hiçbir çizim silinmedi.

**Günün hikâyesi:** İlk yeni koşu yavaşken güzeldi ama oyun onu 2,5 kat hızlı oynatıyordu: "yavaşken güzel ama bizim oyunda bu kadar yavaş değil, bu kriteri unutma." İkinci video ancak kol hareketi oyun hızında, gri bir mankenle denendikten sonra üretildi. Yönetici yapay zekânın hataları da günün parçasıydı: commit için "777 dosya" dedi, gerçek sayı 4.309'du; düşmanın neden kolay olduğunu yanlış teşhis etti, kodu okuyan düzeltti. Eski yedeği "Sil" onayıyla sildi; hemen ardından gelen cümle bu serinin başlangıcı oldu: "dur silme ya, en son sileriz."

Akşamın hikâyesi adım sesiydi. Yeni kayda 24 kredi verildi, ses yine toprak gibi değildi: "toprakta yürüyor hissiyatı vermiyor, tahtada tahta biraz olmuş; git düzgün araştır da gel, varsayım yapma." Ölçünce sebep çıktı: toprak sesi 20 milisaniyede biten tek kuru bir tıktı, tahtayla neredeyse aynı. Toprağı toprak yapan, adımın ardından dökülen tanelerdi; o kuyruk, önceki bir kusur düzeltilirken kesilmişti. Yeni kayıt gerekmedi, adım bütün bırakıldı. Yönetici yapay zekâ o akşam bir soruyu da yanlış anladı: "zıplama efektleri ne oldu" denince zıplama tozuna baktı, sorulan yeni sıçrayıştı. Kodlama sohbeti tek işte iki saat kalınca oyunun sahibi iki kez sordu ve ikinci bir sohbet açtırdı; adım sesi işi orada yarım saatte bitti.

Gecenin hikâyesi "çalışıyor ama çirkin" oldu. Savunan Körmös bütün denetimlerden geçmişti; yönetici yapay zekâ yalnız denetimlere bakmış, görünüşe bakmamıştı. Oyunun sahibi filmi açınca omuzdaki turuncu topu ilk bakışta gördü. Yerine çizilen dağ parçası kâğıt üstünde seçildi ama oyunda o da tutmadı; yaklaşık bir saatlik iş, tek cümleyle kalktı. Çıkan ders iki tane: denetimin geçmesi görünüşün iyi olduğunu göstermez; karaktere eklenen parça elle yama olarak değil, düzgün üretimle yapılır.

**Video fikri**
- Açılış: "Bu koşuya 7.456 kredi verdim. İlki yine robotikti."
- Görüntüler: 1) eski koşu ile yeni koşu yan yana; 2) gri mankenle kol denemesi; 3) ikinci videonun oyundaki hâli; 4) sert düşman: balta parlar, karşılama yetişir.
- İkinci video (akşam), açılış: "Toprakta koşuyorum ama ses tahta gibi. Sebebi 20 milisaniye."
- Görüntüler: 1) oyundan sesli film, iki adım sesi arka arkaya; 2) sesin ölçümü: tek kuru tık ile taneleri dökülen adım; 3) "varsayım yapma" cümlesi yazıyla; 4) yeni sıçrayış, eskisiyle yan yana.
- Üçüncü video (gece), açılış: "Bütün testler geçti. Sonra filme baktım: omzunda turuncu bir top."
- Görüntüler: 1) turuncu toplu savunan Körmös oyunda; 2) üç seçenek yan yana; 3) seçilen dağ parçası oyunda; 4) "bunu kaldır": sıradan görünüşlü son hâl.

**Eldeki görüntüler**
- `N/gosterim/6_uc_dag_sahnede.png`, `N/gorunus/dag/daglar.png` (üç dağ), `N/gorunus/1/yay_agac.png`, `N/gorunus/1/b_ova.gif`, `N/gorunus/1/a_dovus.gif` (Akşam altını), `N/gorunus/3/b_hareket.gif`, `N/gorunus/3/a_hareket.gif` (saklanan Yırtık gök)
- `N/gorunus/1/oyun/film_kosu.gif`, `N/gorunus/1/oyun/film_dovus.gif`, `N/gorunus/1/oyun/once_sonra.png`, `N/aksam_oyunda/aksam_oda1.mp4`, `N/aksam_oyunda/aksam_oda3.mp4`, `N/aksam_oyunda/test_room_eski_yeni.png` (sahne oyunda; çırağın eski ve yeni rengi)
- `N/kalici_catlak/kalici_catlak.mp4`, `N/kalici_catlak/uc_kademe.png` (kalıcı kırıklar)
- `art_src/character/anim/demirci_kosu3_v1.mp4` (ilk yeni koşu, ham video), `art_src/character/anim/demirci_kosu3_kabul_3_eski_yeni.gif`, `art_src/character/anim/demirci_kosu3_kabul_4_ayak.gif`, `art_src/character/anim/demirci_kosu3_kabul_2_video_oyun.gif`, `N/kosu3/yeni_kosu.mp4`
- `N/deneme_tuslari/ayak_sabit.mp4`, `N/deneme_tuslari/ayak_sabit.png` (ayak kayması), `N/deneme_tuslari/seyrek_adim.mp4` (alınmayan seyrek adım)
- `art_src/character/anim/demirci_kosu4_hedef.gif`, `art_src/character/anim/demirci_kosu4_hedef_v1.gif` (gri mankenle kol denemeleri), `art_src/character/anim/demirci_kosu4_v1.mp4` (ikinci ham video), `art_src/character/anim/demirci_kosu4_kabul_ayni_renk.gif`, `art_src/character/anim/demirci_kosu4_oyunda.gif`, `N/kosu4/demirci_kosu4_el_yolu.png`, `N/kosu4/oyunda/yeni_kosu_v3_oyunda.mp4`
- `N/dusman_karsilik/zaman.png`, `N/dusman_karsilik/karsilik_4_ve_6.mp4` (yetmeyen ilk çare), `N/dusman_karsilik/sert_dusman.mp4`, `N/dusman_karsilik/karsilik_isareti.mp4`, `N/dusman_karsilik/balta_dersleri.mp4`
- `N/guncel_oynanis/oynanis_24_aralik.mp4`, `N/guncel_oynanis/sert_dusman_acik_24_aralik.mp4`, `N/guncel_oynanis/karsilik_baltasi_parlama_24_aralik.mp4`, `N/guncel_oynanis/yeni_sesler_bozkir_24_aralik.mp4`, `N/guncel_oynanis/agac_ve_yay_2_24_aralik.mp4` (gösterime hazır filmler)
- `N/sesler_denetim/eski_yeni_ses.mp4` (eski ve yeni ses takımı, sesli), `N/sesler_denetim/kalici/ses_bozkir.mp4`
- `N/sicrayis_nesneleri/agac_kopus_once_sonra.png`, `art_src/character/anim/demirci_sicrayis_agac_hedef.gif`, `art_src/character/anim/demirci_sicrayis_yay_hedef.gif` (sıradaki iş: çırağın sıçrayış hareketi, manken)
- Akşam, sıçrayış: `art_src/character/anim/demirci_sicrayis_v1.mp4` (ham video), `art_src/character/anim/demirci_sicrayis_kareler.png` (çizim; en alt satır üretilmeyen öne takla), `art_src/character/anim/demirci_sicrayis_agac_oyun.gif`, `art_src/character/anim/demirci_sicrayis_yay_oyun.gif`, `N/sicrayis_kod/sicrayis_eski_yeni.mp4` (eski ve yeni yan yana), `N/sicrayis_kod/kare_sayfasi.png`, `N/sicrayis_kod/sicrayis_ek_yakin_yavas.mp4`
- Akşam, adım sesi: `N/adim_sesi_d/adim_d_sonra_c.mp4` (oyundan, sesli; önce seçilen, sonra reddedilen), `N/adim_sesi_d/kare_sayfasi.png`, `N/adim_sesi/dizi_adim_c.wav`, `N/adim_sesi/dizi_adim_d.wav`, `N/adim_sesi/dizi_adim_a.wav`, `N/adim_sesi/dizi_adim_b.wav`, `N/adim_sesi/dizi_set_6.wav` (ilk beğenilmeyen ses), `N/adim_sesi/arastirma.md` (ölçüm ve kaynaklar; yazı)
- Akşam, boyun lekesi: `N/boyun_duzeltme/boyun_once_sonra.gif`, `N/boyun_duzeltme/boyun_oyun_boyu.png`, `N/boyun_duzeltme/boyun_yakin.png`
- Akşam, iç içe Körmös'ler: `N/omuz_mesafesi/omuz_once_sonra.mp4`, `N/omuz_mesafesi/kare_sayfasi.png` (yapanın notu: filmin dövüş bölümünde fark seçilmiyor, kanıt sayılar; ilk bölümdeki üç Körmös kullanılmalı)
- Akşam, savunan Körmös: `N/savunan_kormos/2_kombo_sekme_q.mp4`, `N/savunan_kormos/3_agir_vurus.mp4`, `N/savunan_kormos/4_arkadan.mp4`, `N/savunan_kormos/5_korleme.mp4`, `N/savunan_kormos/durusa_giris_kareleri.png`, `N/savunan_kormos/eski_poz/2_kombo_sekme_q.mp4` (savunma duruşu çizilmeden önceki hâl)
- Akşam, zıplama tozu: `N/zipla_tozu/zipla_sayfa.png`, `N/zipla_tozu/zipla_tam.png` (toz duruyor ama altın bozkırda neredeyse görünmüyor; iş açılmadı)
- Gece, savunan Körmös kalıcı: `N/savunan_kormos/6_son_dalga_kalici.mp4`, `N/savunan_kormos/6_son_dalga_kalici_kareler.png` (omuzda düz turuncu top bu filmde)
- Gece, omuz seçenekleri: `N/savunan_kormos/omuz_demiri_secenekler.png` (dağ parçası, teke başı, pul omuzluk), `N/savunan_kormos/dag_parcasi_kanit.png`, `N/savunan_kormos/dag_parcasi_oyun_hizi.gif`
- Gece, dağ parçası oyunda ve kalkışı: `N/savunan_kormos/7_dag_parcasi_oyunda.mp4`, `N/savunan_kormos/7_dag_parcasi_oyunda_kareler.png`, `N/savunan_kormos/7_dag_parcasi_olurken.png`, `N/savunan_kormos/8_parcasiz_kareler.png` (son hâl, parçasız)
- Görüntü yok, çekilmesi gerek: çırağın eski bej gömleği ile al gömleği aynı sahnede, oyundan.

**Sayılar:** 17 commit (gündüz 10, akşam 7) · 9.966 kredi (koşu videoları 3.733 + 3.723, sıçrayış videosu 2.465, sesler 12 + 9 + 24) · 3 video, 10 ses kaydı · commit'e giren dosya sayısı önce "777" sanıldı, gerçekte 4.309 · açılan 9 deneme tuşundan akşamüstü 1 kaldı; gece adım sesi tuşu karardan sonra kalktı, savunan Körmös için yeni bir tuş açıldı · adım sesi 4 takım denendi, seçilen kredisiz · iç içe Körmös'ler 600 koşuda ölçüldü: iç içeyken inen balta yarıya indi, acemi oyuncunun ölümü yaklaşık 3 puan arttı · savunan Körmös açıkken acemi ölümü 400 koşuda %13'ten %19'a çıktı (ölçüm gürültülü, kesin değil) · oyunun otomatik denetimi gündüz 2.616, gece 2.892 maddeye çıktı (26 denetim), 0 hata · gün sonunda hesapta 101.518 kredi (akşamüstü 104.007).

Karara bağlanmayanlar (kesin değil): savunan Körmös kalıcı olacak mı; düşmanın omuz demirini karşılama tuşu kırsın mı.

Gece eki: iki soru da gece karara bağlandı (savunan kalıcı, karşılama da kırar) · gece commit yok, kredi harcanmadı; 17 commit ve 9.966 kredi değişmedi, gece işleri henüz kayıtta değil · omuz için 3 kredisiz seçenek çizildi, seçilen 88 kareye yerleştirildi ve aynı gece oyundan kalktı · savunan yana inince 200 koşuda acemi ölümü artmadı (%15,5'ten %12,5'e; fark ölçümün gürültüsü içinde), ama seken vuruş %4,1'den %2,0'a indi: savunma yarı yarıya az görülüyor · son denetim 25 denetim, 2.872 madde, 0 hata (akşamki sayım 26 denetim, 2.892 maddeydi; iki sayım ayrı sohbetlerin, farkın sebebi kesin değil).

---

## Gün 9 · 25 Aralık 2026

**Başlık:** Beş kez çizdiğimiz kuşu oyuna almadık

**O gün ne yapıldı**
- Sabah karar: "hızlanmamız lazım." Savunan Körmös, kalıcı olduktan bir gece sonra kapatıldı ("kaldır şimdilik, ilerde bakarız"). Bölümün kapsamı netleşti: odalar, bir elit düşman, boss, ocakta güçlenme, yıkık oba ve kurganlar.
- Üç odalık bölüm sekiz odaya çıktı ve odalar art arda oynanır oldu: açık bozkır, yıkık oba, ara ocak, kurganlar, boss alanı. Her koşuda odalar yeniden diziliyor.
- Koşu döngüsü kuruldu: düşmandan demir düşüyor, ölünce ev ocağında uyanılıyor, demirle örste güçleniliyor, karanlığa yürüyünce yeni koşu başlıyor. Menü yok, seçimler kılıçla.
- İsteğe bağlı bir mezar ve içine yer tutucu bir elit düşman eklendi. Baştan sona koşu filmi çekildi.
- Bölgenin boss'u için ilk çizimler "aşırı basit" bulundu; koca kanatlı, kendine özel saldırıları olan bir boss istendi. Dövüşü yazıldı, kutularla denendi, dört görünüş yorumu çizildi. Sonra kenara alındı.
- Uçan bir düşman (Kül Kuşu) için beş tur görünüş çalışıldı; akşam, oyuna eklenmemesine karar verildi.

**Günün hikâyesi:** Kuş için bütün gün çalışıldı. İlk hâli "küçük ve sıradan" bulundu; kuğu, akbaba gibi dolaylı yorumlar da tutmadı: "yırtıcı bir kuş olsun, pençeleri olsun mesela demirden." Zırhlı kartallar geldi: "kartala zırh giydirmek mantıklı değil bence." İri pençe "biraz abartı" bulundu. Sonunda külden bir kartalın deneme videosu çekildi ve oyunun sahibi sordu: "bu elit boss mu olacaktı?" Sıradan düşman olduğunu öğrenince: "o zaman bunu eklemeyelim." Arada yönetici yapay zekâ kuşun denemesini onay almadan kodlamaya da vermişti: "dur onay vermedim ne yapıyorsun, kuş için tasarıma bakmadım." Günün öbür acı sayısı: sekiz odalı koşuyu robot iki dakikayı biraz geçe bitiriyor; hedef 15–20 dakikaydı.

**Video fikri**
- Açılış: "Bu kuşu beş kez çizdik. Akşam oyundan çıkardım."
- Görüntüler: 1) ilk küçük kuş; 2) kuğu ve akbaba yorumları; 3) zırhlı yırtıcılar, sonra zırhsız üç kartal; 4) külden kartalın deneme videosu ve tek soru: "bu elit boss mu olacaktı?"
- İkinci video, açılış: "Oyunumun bir bölümü iki dakikada bitiyor. On beş dakika olmalıydı."
- Görüntüler: 1) sekiz odanın baştan sona filmi, hızlandırılmış; 2) ev ocağında uyanış ve örste güçlenme; 3) kapağı kırılan mezar ve içindeki elit.

**Eldeki görüntüler**
- Savunan Körmös kapalı: `N/savunan_kormos/9_kapali.png`
- Oda zinciri ve döngü: `N/bolum_bitirme/zincir_bastan_sona.mp4`, `N/bolum_bitirme/zincir_kareler.png`, `N/bolum_bitirme/dongu.mp4` (ev ocağı, demir, örs), `N/bolum_bitirme/dongu_kareler.png`, `N/bolum_bitirme/barikat.gif`, `N/bolum_bitirme/barikat_kareler.png`
- Baştan sona koşu: `N/bolum_bitirme/odalar_1_bastan_sona_hafif.mp4` (ilk dört yeni oda, 99 sn), `N/bolum_bitirme/odalar_1_kareler.png`, `N/bolum_bitirme/odalar_2_bastan_sona_v2_hafif.mp4` (sekiz oda), `N/bolum_bitirme/odalar_2_bastan_sona_v2.mp4`, `N/bolum_bitirme/odalar_2_kareler.png`, `N/bolum_bitirme/odalar_2_mezar_kareler.png`
- Yer tutucu elit: `N/bolum_bitirme/bas_kormos.mp4`, `N/bolum_bitirme/bas_kormos_kareler.png`, `N/bolum_bitirme/bas_kormos_yonler.png`
- Boss: `N/bolum_bitirme/aldaci_yonler.png` ("aşırı basit" bulunan üç yön), `N/bolum_bitirme/aldaci_dovus_2_sahneler.png` (dövüş sahneleri), `N/bolum_bitirme/aldaci_1.mp4`, `N/bolum_bitirme/aldaci_1b.mp4` (kutularla deneme), `N/bolum_bitirme/aldaci_1_kareler_1.png`, `N/bolum_bitirme/aldaci_v2_ornekler.png` (dört yorum), `N/bolum_bitirme/aldaci_v2_ornek_1.png`, `N/bolum_bitirme/aldaci_v2_ornek_2.png`, `N/bolum_bitirme/aldaci_v2_ornek_3.png`, `N/bolum_bitirme/aldaci_v2_ornek_4.png`
- Kuş, birinci ve ikinci tur: `N/bolum_bitirme/kul_kusu_yonler.png`, `N/bolum_bitirme/kul_kusu_yonler_oyun_hizi.gif`, `N/kul_kusu/oyun_hizi.gif`, `N/kul_kusu/sahneler.png`, `N/kul_kusu/kus_yonler_2.png` (kuğu, akbaba, yanmış obanın kuşu), `N/kul_kusu/oyun_hizi_2.gif`
- Kuş, yırtıcılar: `N/kul_kusu/kus_yirtici_1.png`, `N/kul_kusu/kus_yirtici_2.png`, `N/kul_kusu/kus_yirtici_3.png` (zırhlı üç yorum), `N/kul_kusu/kus_kartal_A.png`, `N/kul_kusu/kus_kartal_B.png`, `N/kul_kusu/kus_kartal_C.png` (zırhsız, kanat efektli), `N/kul_kusu/kus_kartal_oyun_hizi.gif`
- Kuş, son hâl: `N/kul_kusu/kus_kulden.png`, `N/kul_kusu/kus_kulden_deneme.mp4`, `N/kul_kusu/kus_kulden_deneme.gif` (külden kartal), `N/kul_kusu/sahneler_tutus.png` (kapıp fırlatma fikri)
- Görüntü yok, çekilmesi gerek: oyunun sahibinin elinde oynanmış bir koşu (bütün filmleri robot oynadı).

**Sayılar:** 5 commit, hepsi gece yarısından bir saat sonra ve bir önceki gecenin işleri için; 25 Aralık'ın kendi işleri bu yazılırken commit'te değildi (iletimde "gece commit turu" yazıyor; hangi tur olduğu kesin değil) · 0 kredi: bütün çizimler ve videolar kredisiz, kodla yapıldı · koşu 3 odadan 8 odaya çıktı (havuzda 11 dövüş odası), 32 ayrı yol · robotun baştan sona koşusu 126–144 saniye, hedef 15–20 dakika; 10 robot koşusundan 3'ü bitti · yer tutucu elit 9–11 saniyede ölüyor · boss için 3 yön + 4 yorum · kuş için 5 tur görünüş, 1 deneme videosu; oyuna girmedi · gün içinde bir denetim sayımı: 29 denetim, 3.618 madde, 0 hata.

---

## Gün 10 · 26 Aralık 2026

**Başlık:** "Tasarımların iyileşmeye başladı"

**O gün ne yapıldı**
- Elit düşman baştan düşünüldü: kendi mezarında, Erlik'in demiriyle bağlanmış ölü bir bey (ad adayı Kurgan Beyi). Çift vuruş, döner balta, balta fırlatma, kırılan omuz demirleri.
- İki görünüş çizildi: zırhlı, tuğlu bir başbuğ ve kırmızı kaftanlı bir bey. Kaftanlı bey üstünde devam edildi.
- İkinci tur: omuz demiri baştan çizildi; bey artık adım atarak yürüyor ve vuruyor, ayağı yerde kaymıyor.
- Oyunun sahibi baktı; üçüncü tur açıldı: kızgın demir reddedildi, kaftanın üstüne zırh istendi, elit de oyuncunun vuruşunu engelleyebilsin istendi ("bi göreyim"). Bir de karar: elit düşmanlarda can barı görünür.
- Oyun baştan sona denetlendi: üç alt sohbet hikâyeyi, beş bölgenin düşmanlarını ve güçlenmeleri oyuncu gözüyle okudu, iki tur. Yalnız araştırma; hiçbir belge değişmedi.

Öğleden sonra (bu parça 28 Aralık'ta, yönetici yapay zekânın kendi kaydından yazıldı):
- Elitin yürüyüşü için video üretildi: 1.882 kredi. Oyunun sahibi onay verdikten hemen sonra "dur" demişti; video yine de çıktı ve oyuna girmiyor.
- Aynı gün elitin başka işleri de sürdü (kaftanın üstüne zırh, can barı, engelleme ve itme denemeleri). Bunlar günlüğe iletilmedi; yalnız dosyaları duruyor.

**Günün hikâyesi:** Bu söz bir düşman tasarımı için geldi: "tasarımların iyileşmeye başladı, diğerlerinden iyi olmaya başladı." Fark sıradaydı: önce oda ve düşmanın rolü, sonra dövüşü, en son görünüşü; kaynak okundu, renkler sahneye karşı ölçüldü, tek duruş yerine hamle hamle çizildi. Bu sıra bütün düşmanlar için kural oldu: "bir game designer gibi düşün." Yine de her şey geçmedi: ilk hareket denemesi robot gibiydi, yürüyüş "iyileşmiş ama tam anlamıyla iyileşmemiş", kızaran omuz demiri "ne alaka". Aynı gece denetim de acı şeyler söyledi: oyuncu üç düşman türünün üçünü de ilk iki odada görüyor, düşmanların %65'i aynı düşman, kılıca hiç dokunmayan bir robot ilk odayı 60 denemenin 58'inde bitiriyor ve oyunda hikâye hiç görünmüyor.

Öğleden sonranın hikâyesi 1.882 kredi oldu. Oyunun sahibi video için bir kez "Evet, üretilsin" demiş, hemen ardından durdurmuştu: "dur, yüz kısmı tam olmamıştı." Yüz seçilince yönetici yapay zekâ eski onayı geçerli saydı ve yeniden sormadan üretimi başlattı. Bu kez oyunun sahibi beyin baltayı tutuşunu beğenmedi; yönetici, işi yapan alt sohbete "dur, video çağrısını yapma" yazdı. İleti sırada bekledi; alt sohbetin hafızası tam o anda özetlenmişti, özet eski emri taşıyordu ve çağrı iletiden sonra yapıldı: reddedilen tutuşa yakın bir kareyle, 1.882 kredi. Üstüne yönetici "kredi harcanmadı" dedi; yanlıştı, oyunun sahibi sorunca ortaya çıktı. Ertesi gün: "Bak, ElevenLabs'te neden ürettirdin bunu, ben sana kredi kullan dedim mi?" Çıkan kurallar: kredi onayı tek çağrılıktır, "dur" denince ya da tarif değişince düşer ve yeniden sorulur; durdurmak için ileti yetmez, işi yapan sohbetin kendisi durdurulur; sayaç okunmadan "harcanmadı" denmez.

**Video fikri**
- Açılış: "'Tasarımların iyileşmeye başladı' dedi. Tek şeyi değiştirdik: sırayı."
- Görüntüler: 1) iki görünüş yan yana; 2) robot gibi ilk hareket; 3) adım atan ikinci hareket; 4) yazıyla sıra: oda, rol, dövüş, en son görünüş.
- İkinci video, açılış: "Oyunumu yapay zekâya oyuncu gibi denetlettim. Dört cümle canımı sıktı."
- Görüntüler: dört bulgu yazıyla, arkada oyundan görüntü (ilk iki oda; yalnız atılarak oynanan bir oda).
- Üçüncü video (öğleden sonra), açılış: "'Dur' dedim. Yapay zekâ yine de 1.882 kredimi harcadı."
- Görüntüler: 1) üretilen yürüyüş videosu, çırakla yan yana; 2) beyin neden zorlanarak yürüdüğünü gösteren teşhis sayfası; 3) "dur" ve "kredi harcanmadı" cümleleri yazıyla; 4) yeni kural yazıyla: onay tek çağrılık.

**Eldeki görüntüler**
- Elit, tarif ve iki görünüş: `N/bolum_bitirme/elit_sahneler.png` (dövüş sahneleri), `N/bolum_bitirme/elit_A.png` (zırhlı başbuğ), `N/bolum_bitirme/elit_B.png` (kaftanlı bey), `N/bolum_bitirme/elit_deneme.mp4` (robot gibi ilk hareket)
- Elit, ikinci tur: `N/bolum_bitirme/elit_B2.png` (omuz demiri yakın plan, yedi duruş), `N/bolum_bitirme/elit_hareket_2.mp4` (29,5 sn, bütün hamleler), `N/bolum_bitirme/elit_hareket_2_hafif.mp4`, `N/bolum_bitirme/elit_hareket_2_serit.png`. Not: videolar oyundan çekim değil, mezar resmi ve çırağın kareleriyle kurulmuş deneme.
- Denetim raporları (yazı): `N/bastan_sona/senaryo_denetim_2.md`, `N/bastan_sona/dusman_kadrosu_2.md`, `N/bastan_sona/damgalar.md`
- Öğleden sonra, kredili yürüyüş videosu: `art_src/enemies/kul_bozkiri/bas_kormos/yon_5/uretim/v1/ham/elit_yuruyus_v1_ham.mp4` (üretilen ham video), `art_src/enemies/kul_bozkiri/bas_kormos/yon_5/uretim/v1/elit_yuruyus_v1_cirakla.mp4` (çırakla yan yana), `cirakla_serit.png`, `kareler_omuzluksuz.png`, `N/bolum_bitirme/elit_yuruyus_teshis.png` (zorlanarak yürümenin teşhisi), `elit_durus_omuz.png`
- Günlüğe iletilmeyen işlerden diskte duranlar (ne oldukları dosya adından; içlerine bakılmadı): `N/bolum_bitirme/elit_B3.png`, `elit_B4.png`, `elit_can_bari.png`, `elit_hareket_3.mp4`, `elit_engel_itme.mp4`, `elit_itme_2.mp4`
- Görüntü yok, çekilmesi gerek: üçüncü turun sonucu (kaftan üstüne zırh, can barı; dosyaları yukarıdaki satırda olabilir, bakılmadı); denetim bulguları için oyundan görüntü (ilk iki odada üç düşman türü; yalnız atılarak bitirilen ilk oda).

**Sayılar:** 0 commit, 0 kredi · elit için 2 görünüş, 3 tur; hareket videoları 8,6 ve 29,5 saniye; ikinci turda ayak kayması ölçümde 0 · yeni elitin üretim tahmini yaklaşık 10.700 kredi (en ucuz yol 4.500); harcanmadı · denetim: 3 alt sohbet, 2 tur, 5 rapor · düşmanların %65'i Körmös · yalnız atılma ateşiyle oynayan robot ilk odayı 60 denemede 58 kez bitirdi · bu gün gece yarısından sonra başladı; yazıldığında saat 03:00'tü ve elitin üçüncü turu sürüyordu, günün devamı gelirse eklenir.

*Sonradan not (27 Aralık):* yukarıdaki "0 kredi" yalnız 03:00'e kadarki bölüm içindir. Harcama kaydında 26 Aralık tarihli bir satır var: elitin yürüyüş videosu, 1.882 kredi. Hikâyesi günün devamıyla birlikte yazılacak.

Öğleden sonra eki: 1 video, 1.882 kredi (video 1.853, hazırlık 29), saat 16:46 · günün harcaması böylece 0 değil 1.882 kredi · kalan kredi 99.636 · commit yok · üretilen video oyuna girmedi.

---

## Gün 11 · 27 Aralık 2026

*Bu gün iki parça: öğleden sonra okçunun doğuşu, akşam ana oyuna girişi. Günün sabahı (elitin saldırıları üstüne konuşmalar) günlüğe iletilmedi. Aynı gece başlayan baltalı Körmös, Gün 12'de anlatılıyor.*

**Başlık:** Koşu videosunu açtık, içinde bizim okçu yoktu

**O gün ne yapıldı**
- Oyunun sahibi, kendi kullandığı başka bir yapay zekâ aracında çizdirdiği lacivert zırhlı, pelerinli bir okçuyla geldi: "bunun tasarımı güzeldi… bu sahneye göre bir düzenleme yapabilir miyiz?" Okçu önce tek kare olarak bizim sahneye kondu.
- Hareketler aynı araçta tek tek üretildi: istek metnini yönetici yapay zekâ yazdı, oyunun sahibi üretip getirdi ve seçti. Kredi harcanmadı.
- İlk okçunun yürüyüşü, koşusu ve atışı seçilmişti ki çok daha temiz bir yürüyüş videosu geldi; içindeki okçu başka biriydi. "Evet, yenisine geç": ilk üç seçim bırakıldı, hareketler yeni okçuyla baştan istendi.
- Yeni okçunun beş hareketi tamamlandı: devriye yürüyüşü, koşu, atış, bekleme, vuruş yeme.
- Yukarı ve aşağı nişan yeni çizim olmadan çıkarıldı: kol, yay ve baş ayrı ayrı döndürüldü.
- Okçu test odasına kondu: geziyor, oyuncuyu görünce koşuyor, üç yöne atıyor, vuruluyor, ölüyor. "Evet, iyi." Ana oyuna daha girmedi; orada hâlâ eski okçu var.

Akşam:
- Yeni okçu ana oyuna girdi ve 17 odada eski okçunun yerini aldı. Can, hasar ve düşman sayıları değişmedi; eski okçunun dosyaları duruyor.
- Oyunun sahibi: "tepki süresi yavaş." Okçu atıştan sonra daha çabuk toparlanıyor (0,64 saniye yerine 0,35); atıştan önceki uyarı kısalmadı. Yayını gererken arkasına geçilirse artık dönüp yeniden nişan alıyor.
- "Hemen ölüyorlar" denince düşman canı için bir deneme kondu: tek tuşla eski can ve yeni can arasında geçiliyor (baltalı düşman 42'den 65'e, okçu 20'den 40'a). Karar verilmedi.
- Oyun, menüden ev ocağına baştan sona filme alındı.

**Günün hikâyesi:** Koşu üç denemede çıktı ve hiçbiri istendiği gibi gelmedi. İlk videoda okçu koşmuyor, yürüyordu; koşu duruşunda tek resim istenince araç bambaşka birini, Avrupa şövalyesi miğferli bir adam çizdi; son videoda koşu çok iyiydi ama koşan yine o şövalyeydi. Video atılmadı: "buna göre bizimkini düzenleyemez miyiz?" Yirmi bir kare tek tek çevrildi; hareket, gövde ve pelerin videodan, miğfer ve renk bizim okçudan alındı. Aynı gün üç şey daha yakalandı: beklerken göğsü fazla inip kalkıyordu ("burada nefes alıp vermesi çok, sonuçta sakin sakin devriye atıyor"), yukarı ve aşağı nişanın ilk denemesinde gövde belden koptu, kareler hazırlanırken de okçunun boyu kareden kareye değişiyordu.

Akşamın hikâyesi kısa: okçu güzel görünüyordu ama ağır kalıyordu. "Tepki süresi yavaş" denince atış sonrası bekleme kısaldı; bedeli de aynı gece çıktı: okçu artık önceki oku yerine varmadan yenisini gerebiliyor ve iki özel durumda oyuncuyu eskisinden az vuruyor; bu iki denetim maddesi açık kaldı. Ardından ikinci cümle geldi: "hemen ölüyorlar." Buna karar değil, bir tuş cevap verdi: eski can ve yeni can, oynayıp karşılaştırmak için.

**Video fikri**
- Açılış: "Koşu videosunu açtım. Koşan bizim okçu değildi, bir şövalyeydi."
- Görüntüler: 1) şövalyeli koşu videosu; 2) aynı koşunun bizim okçuya çevrilmiş hâli; 3) belden kopan nişan denemesi; 4) okçu oyunda üç yöne atarken.
- İkinci video, açılış: "Yeni bir düşmanı tek kredi harcamadan, bir öğleden sonrada yaptık."
- Görüntüler: 1) oyunun sahibinin getirdiği resim; 2) beş hareket art arda; 3) okçu test odasında.
- Üçüncü video (akşam), açılış: "'Tepki süresi yavaş' dedim. Okçu artık arkasına geçince dönüyor."
- Görüntüler: 1) okçu ana oyunda; 2) arkasına geçilince yayı gerili dönüşü; 3) yukarı atış.

**Eldeki görüntüler**
- Başlangıç, oyunun sahibinin getirdiği resimler ve sahneye konmuş tek kare: `design/dusman_gorunus/okcu_sahne/kaynak/asil_a.jpeg`, `asil_b.jpeg`, `design/dusman_gorunus/okcu_sahne/okcu_sahne_kiyas.png` (yeni okçu ve o günkü okçu aynı yerde), `okcu_pozlar.png` (altı duruş; duruşlar arasında aynı kişi değil)
- Bırakılan ilk okçu, seçilmiş üç hareketi: `design/dusman_gorunus/okcu_sahne/okcu_yuruyus_ve_kosu_oyun_hizi.gif`, `okcu_kosu_onceki_ve_yeni.gif`, `okcu_atis_1_ve_3.gif`
- Yeni okçuya geçiş: `design/dusman_gorunus/okcu_sahne/kaynak/okcu_yuruyus_v3.mp4` (çok daha temiz gelen yürüyüş, başka bir okçu), `design/dusman_gorunus/okcu_sahne/okcu_yuruyus_1_ve_3.gif` (ilk yürüyüşle yan yana), `yeni_okcu_referans.png` (laciverte boyanmış yeni okçu)
- Koşu, üç deneme: `design/dusman_gorunus/okcu_sahne/kaynak/yeni_okcu_kosu_v1.mp4` (koşu yerine yürüyüş geldi), `yeni_okcu_kosu_resmi_v1.jpg` (şövalye çıkan tek resim), `yeni_okcu_kosu_v2.mp4` (koşu iyi, koşan şövalye), `design/dusman_gorunus/okcu_sahne/yeni_okcu_kosu_resmi_v1_kiyas.png` (şövalye ve bizim okçu yan yana)
- Koşunun çevrilmesi: `design/dusman_gorunus/okcu_sahne/yeni_okcu_kosu_uyarlama.gif`, `yeni_okcu_kosu_uyarlama_kareler.png` (ilk çevirme, yarım boy), `yeni_okcu_kosu_tam_kareler.png` (seçilen, tam boy 21 kare), `yeni_okcu_yurur_ve_kosar.gif`
- Bekleme: `design/dusman_gorunus/okcu_sahne/yeni_okcu_devriye_sakin.gif` (üstte ilk hâl, altta sakinleştirilmiş). Not: bu filmde yürüyüş yarı hızda kaydırılmış, ayak kayıyor; yalnız beklemeyi göstermek için kullanılmalı.
- Nişan: `design/gunluk/malzeme/okcu_nisan_deneme.png` (belden kopan ilk deneme; geçici klasörden buraya kopyalandı), `design/dusman_gorunus/okcu_sahne/nisan_sinama.png`, `nisan_sinama_bes_aci.png`, `nisan_sinama.gif` (düzelmiş hâl), `N/okcu/okcu_yeni_nisan.png`, `okcu_yeni_nisan_filmi.gif`
- Beş hareket bir arada: `design/dusman_gorunus/okcu_sahne/yeni_okcu_butun_hareketler.gif` (filmdeki kılıç izi ve uçan ok temsilî)
- Oyunda, test odası: `design/dusman_gorunus/okcu_sahne/yeni_okcu_oyunda.gif`, `okcu_oyunda_ara_hal.png`, `N/okcu/okcu_yeni_film.mp4`, `okcu_yeni_telefon.gif`. Not: `N/okcu/` içindeki film kurulmuş bir gösterim sırasıyla çekildi; öteki ikisinde kimin oynadığı kesin değil.
- Bütün denemeler, yanlış gelenler dahil, `design/dusman_gorunus/okcu_sahne/kaynak/` klasöründe duruyor.
- Akşam, okçu ana oyunda: `art_src/enemies/kul_bozkiri/okcu_yeni/teslim/okcu_yeni_ana_oyunda.mp4` (24 sn, sesli, beş kesit), `okcu_yeni_oda_kareleri.png`, `okcu_yeni_oynanis.mp4` (31 sn, sesli; robot yalnız tuşlarla oynuyor, hız değişmeden önce çekildi), `okcu_yeni_yukari_atis.mp4` (kurulmuş sahne), `okcu_yeni_nisan_kol_duzeltildi.png` (nişan dizilişinin güncel hâli)
- Akşam, arkaya geçene dönüş: `art_src/enemies/kul_bozkiri/okcu_yeni/teslim/okcu_donus.mp4`
- Akşam, oyun baştan sona: `art_src/enemies/kul_bozkiri/okcu_yeni/teslim/oyun_bastan_sona.mp4` (154 sn, menüden ev ocağına; robot oynuyor), `oyun_bastan_sona_yeni_can.mp4` (yeni canla; ne olduğu dosya adından), `oyun_bastan_sona_telefon_1.mp4`, `oyun_bastan_sona_telefon_2.mp4`
- Görüntü yok, çekilmesi gerek: boyu kareden kareye değişen hâl (kaydı kalmadı); atış sonrası hızın öncesi ve sonrası yan yana; eski can ve yeni can aynı odada; oyunun sahibinin elinde oynanmış görüntü.

**Sayılar:** okçu için 0 kredi, 0 commit · dış araçtan 13 hareket kaydı (10 GIF, 3 video) ve 1 resim geldi; beş hareket seçildi · GIF saniyede 10 kare, video saniyede 24 kare: yürüyüş 12 kareden 32 kareye çıktı · koşu 21 kare, hepsi tek tek çevrildi · nişan 13 açı, en çok 60 derece yukarı ve aşağı · test odasındaki okçunun denetimi 33 madde · dosya saatlerine göre ilk resim 12:56, oyundaki son film 16:19: yaklaşık üç buçuk saat · günün öteki işleri bu sayılara girmedi.

Akşam eki: 0 kredi, 0 commit · okçu 17 odada eskisinin yerine geçti · atış sonrası toparlanma 0,64 saniyeden 0,35'e indi; iki atış arası 1,3–1,6 saniye · germe sırasında en çok 2 dönüş · can denemesi: baltalı 42 → 65, okçu 20 → 40; ateş Damgası takılıyken okçu 3 isabette ölüyor · okçunun denetimi 33 maddeden 53'e çıktı; bütün denetimlerde bilinen 4 maddeye hızdan gelen 2 madde eklendi · baştan sona film 154 saniye.

---

## Gün 12 · 28 Aralık 2026

*Baltalı Körmös'ün işi 27 Aralık'ta başladı (görünüş isteği 16:43, ilk hareket videosu 23:30). Kararların çoğu gece yarısından sonra çıktığı için bütün hikâye bu güne yazıldı. Aynı gün öğleden önce baltalı ana oyuna girdi (aşağıda "Ana oyun" parçası).*

**Başlık:** "Sen yapamadın, kendi yaptığını sil"

**O gün ne yapıldı**
- Baltalı Körmös baştan yapıldı: lacivert tam zırh, yarım ay balta. Görünüşü oyunun sahibi kendi aracında çizdirdi; "bu olsun mu" sorusuna aynı savaşçının iki poz sayfasıyla döndü: "Bu ikisine bak. Görünüş aynı zaten."
- Sekiz hareket videosu geldi: yürüyüş, koşu, balta vuruşu, vuruş yeme, parry yeme (iki ayrı tepki), savunma, ölüm. Hepsini oyunun sahibi kendi aldı; kare kare oyuna çevrildi. Kredi harcanmadı.
- Balta inerken arkasında bıraktığı iz oyunda kalıyor: oyunun sahibi istedi.
- Parry yiyince dizine çöken tepki yerine ayakta sendeleyen seçildi. Baltalı artık oyuncunun vuruşunu geri çevirebiliyor: duruş alıyor, vuruş sekiyor, itiyor, baltayı indiriyor. Fikir oyunun sahibinin.
- Ölüm: göğüs kor gibi çatlar, zırh patlar, içi boş çıkar, parçalar dağılır, kül olur. Seni fark edince gözü yanar; rengi turkuaz seçildi.
- Sesleri de aynı videoların içinden kesildi. Deneme odasında sesli film izlendi: "ana oyuna alabiliriz." Geçiş sürüyor.

Ana oyun (aynı gün, öğleden önce):
- Oyunun sahibi deneme odası filmini izledi: "Bu şimdi bu videodaki gibi kalsın, gerekirse ileride düzeltiriz. Bunu ana oyuna alabiliriz."
- Bozkır yolundaki bütün baltalılar yenisiyle değişti. Ana oyundan 74 saniyelik sesli film çekildi.
- Yeni baltalının canı 42'den 65'e çıkarıldı: "Çıkart."
- İki günün işleri ayrı ayrı commit'lendi: yeni okçu ve yeni baltalı Körmös, kaynakları ve oyun resimleriyle.

**Günün hikâyesi:** Koşu videosu daha gelmemişti; yönetici yapay zekâ okçunun koşan bacaklarına baltalının tek resimlik gövdesini oturttu. Cevap: "sen yapamadın, kendi yaptığını sil, görmeyeyim." Dosyalar Geri Dönüşüm Kutusu'na gitti, gerçek koşu videosu geldi ve seçildi. İkinci düzeltme de aynı yönden geldi: vuruş videosundaki açık renkli iz "temizlik" diye silinmişti. "Ucundaki izi neden kaldırdın ki… baltayı indirirken kaldırma, ben bunu görmek istiyorum oyunda." İz ayrı bir katman olarak geri kondu: "bak bu tarz şeyler oyunu zenginleştiren şeyler." Her şey de ilk seferde seçilmedi: dizine çöken parry tepkisi için "bundan emin olamadım, oynanışta iyi durmayabilir" dendi, ayakta sendeleyen istendi, çöken için de "diğerini de kenarda tut". Bir de dönüş var: üç gün önce kapatılan "savunan düşman" fikri, bu kez oyunun sahibinin isteğiyle ve yeni görünüşle geri geldi.

Ana oyuna girişin hikâyesi bir sayıydı. Yönetici yapay zekâ yeni baltalının canını 42'de bırakmıştı. Robot oyuncu 340 oda koşusu yaptı: acemi oyuncunun ölümü 61'den 35'e düşmüştü. Düşman daha güzel, daha zengin olmuş ama oyun kolaylaşmıştı; çünkü yeni baltalı savunurken saldırmıyor. Oyunun sahibi tek kelime söyledi: "Çıkart." Can 65 oldu, ölüm 65'e döndü; zorluk eski baltalıyla aynı düzeye geldi, dövüşler oda başına bir saniye kadar uzadı.

**Video fikri**
- Açılış: "Yapay zekâ koşuyu kendi uydurdu. 'Sen yapamadın, sil' dedim."
- Görüntüler: 1) gerçek koşu, yürüyüşle birlikte oyun hızında; 2) balta vuruşu, önce izsiz sonra izli; 3) dizine çöken ve ayakta sendeleyen tepki art arda; 4) ölüm: göğüs çatlar, zırh patlar, kül.
- İkinci video, açılış: "Bu düşmanın bütün sesleri, kendi videolarının içinden çıktı."
- Görüntüler: 1) sesli film; 2) fark edince yanan turkuaz göz; 3) deneme odasında dövüş.
- Üçüncü video (ana oyun), açılış: "Düşmanı güzelleştirdim, oyun kolaylaştı. Robot 340 oda oynadı, sayı ortadaydı."
- Görüntüler: 1) ana oyundan film: ölüm (10. saniye), gökten iniş (12), savunma (14); 2) büyük kurgan dövüşü (56. saniye); 3) yazıyla: acemi ölümü 61, 35, yeniden 65.

**Eldeki görüntüler**
- Görünüş: `design/dusman_gorunus/kormos_sahne/kaynak/kormos_gorunus_v1.jpg`, `efekt_pozlari_1.jpg`, `efekt_pozlari_2.jpg` (oyunun sahibinin getirdiği iki poz sayfası), `design/dusman_gorunus/kormos_sahne/kormos_v1_dogru_boy.png`, `kormos_v1_sahnede.png` (sahnede ilk deneme; yanlış boyda, üçte bir büyük), `kormos_eski_referans.png`
- Yürüyüş ve koşu: `design/dusman_gorunus/kormos_sahne/kormos_yuruyus_v1.gif`, `kormos_kosu_v1.gif` (önce yürüyüş, sonra koşu)
- Balta vuruşu ve iz: `design/dusman_gorunus/kormos_sahne/kormos_vurus_v1.gif` (izi silinmiş hâl), `kormos_vurus_v1_izli.gif` (iz geri kondu)
- Vuruş yeme: `design/dusman_gorunus/kormos_sahne/kormos_vurus_yeme_v1.gif` (filmdeki kılıç izi temsilî)
- Parry tepkisi: `design/dusman_gorunus/kormos_sahne/kormos_parry_yeme_v1.gif` (dizine çöken; seçilmedi, saklanıyor), `kormos_parry_yeme_v2.gif` (ayakta sendeleyen; seçilen)
- Savunma ve geri çevirme: `design/dusman_gorunus/kormos_sahne/kormos_savunma_yanyana.gif` (tek el ve iki el yan yana), `kormos_savunma_v1.gif` (seçilen tek el), `kormos_savunma_v1_iki_el.gif`, `kormos_savunma_v2_iki_el.gif` (iki elin iki denemesi)
- Ölüm: `design/dusman_gorunus/kormos_sahne/kormos_olum_v1.gif`, `kormos_olum_v1_sesli.mp4`
- Göz ışığı ve fark etme: `design/dusman_gorunus/kormos_sahne/kormos_goz_rengi.gif` (üstte turkuaz, altta kor rengi), `kormos_fark_etme_v1.gif`, `kormos_fark_etme_v1_sesli.mp4` (bu ikisinde göz turuncu; renk geçersiz, hareket geçerli)
- Sesli dinleti: `design/dusman_gorunus/kormos_sahne/kormos_sesli_v1.mp4`; sesler `design/dusman_gorunus/kormos_sahne/ses/OKU.md` yanında, 30 dosya
- Oyunda, deneme odası: `design/gunluk/malzeme/kormos_yeni_3.mp4` (oyunun sahibinin izleyip "ana oyuna alabiliriz" dediği film; geçici klasörden buraya kopyalandı, içine bakılmadı)
- Ana oyun: `design/gunluk/malzeme/kormos_yeni_anaoyun.mp4` (74 sn, sesli; ölüm 10., gökten iniş 12., savunma 14., domuz 19., oba meydanı 30., büyük kurgan 56. saniyede; geçici klasörden buraya kopyalandı, içine bakılmadı)
- Oyunun sahibinin aldığı sekiz ham video `design/dusman_gorunus/kormos_sahne/kaynak/` klasöründe duruyor.
- Görüntü yok, çekilmesi gerek: reddedilen koşu uyarlaması (Geri Dönüşüm Kutusu'na taşındı; bir daha gösterilmeyecek); 42 canlı ve 65 canlı baltalı aynı odada; oyunun sahibinin elinde oynanmış dövüş (ana oyun filminde kimin oynadığı kesin değil).

**Sayılar:** 0 kredi, 0 commit · oyunun sahibinden 8 video ve 3 resim geldi; videoların her biri 240 kare, saniyede 24 kare · yürüyüş 40 kare, koşu 24 kare · seçilenler: yürüyüş, koşu, vuruş, vuruş yeme, ayakta parry tepkisi, tek elli savunma, ölüm; seçilmeyenler: dizine çöken tepki, iki elli savunma, uydurma koşu · ölüm vuruştan yığına yaklaşık 1 saniye, ardından kül · 30 ses, hepsi videoların ses izinden · göz ışığı 179 karede ayrı katman · deneme odasındaki denetim 123 madde; 32 denetimin hepsi koştu, bilinen 6 madde kaldı · robotla ölçüm: baltalının savunması oyuncunun kombosunu dövüş başına 0,30 yerine 1,50 kez bölüyor · dosya saatlerine göre ilk hareket videosu 27 Aralık 23:30, oynanış filmi 28 Aralık 01:46.

Ana oyun eki: 5 commit, saat 10:41–10:51 (yeni okçunun ve yeni baltalının kaynakları, betikleri, oyun resimleri ve sesleri; sonra oyundaki kod, veri ve sahneler); 10:52'de sayılan bu, belgelerin commit'i daha atılmamıştı, sayı artabilir · 0 kredi · robot ölçümü: 17 oda girişi, her biri 20 kez, toplam 340 oda koşusu · acemi oyuncunun ölümü: eski baltalıyla 61, yeni baltalı 42 canla 35, 65 canla 65 · sıradan oyuncunun ölümü aynı sırayla 6, 1, 5 · acemide belirgin zorlaşan tek yer büyük kurgan (60 koşuda ölüm 27'den 37'ye); ayar yapılmadı · ana oyun filmi 74 saniye.

---

## Toplam (17–28 Aralık)

12 çalışma günü · 53 commit (25 Aralık 01:00'dan sonra ilk commit'ler 28 Aralık 10:41–10:51 arasında atıldı: beş commit; 10:52'deki sayı, sürüyor olabilir) · kayıtlı harcama yaklaşık 59.000 kredi (22 Aralık'taki kayıtsız fark sayılırsa yaklaşık 61.400; kesin değil) · kredili üretilen video 27 (25 Aralık'ta kredi harcanmadı; 26 Aralık'ta bir video, 1.882 kredi; 27 ve 28 Aralık'ta kredi harcanmadı: yeni okçu ve yeni baltalı Körmös, oyunun sahibinin kendi aldığı videolardan yapıldı) · oyuncu karakteri 2 kez baştan çizildi, koşusu için 5 video üretildi · hikâye 5 kez yeniden başladı.
