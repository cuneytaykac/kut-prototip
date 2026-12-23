# Önizleme sayfası: devir notu (22 Aralık 2026, 21:15)

Yeni oturum yalnız bunu okuyarak devam edebilir.

## 1. Görev ve dosya alanı
- Alt oturum; işi Şef oturumu ("Şef: Proje yönetimi", `local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0`) verir.
- Süren iş: kullanıcının uzaktan (çoğunlukla telefondan) baktığı "Ana karakter: son durum" sayfası. Şef yeni görüntü yolladıkça bölüm eklenir.
- Arayüz ekranları önizlemesi BAŞLADI (22 Aralık): ilk parça Ocak ekranı, `ocak/` (aşağıda 2a). HUD, boss çubuğu, menü, duraklatma, ayarlar, diyalog, oda başlığı, bölüm sonu sırası gelmedi; Şef "başla" demeden başlama.
- Yazılacak yer: yalnız `design/ui/preview/`. `assets/ui/`, `art_src/` yalnız okunur. Godot açılmaz.

## 2. Sayfalar
| Sayfa | Adres | Slug | Kaynak | Erişim |
|---|---|---|---|---|
| Kut – Ana karakter önizleme | https://claude.ai/artifact/6n76FDaqka1to3rYxuHyCJ | `2ec9ea93-7808-483d-b813-456ded87bfcf` | `design/ui/preview/index.html` ve `gorsel/` (35 görsel, 2 video) | yalnız kullanıcı (`read: owner`) |
| Kut – Tasarım Tuvali | https://claude.ai/artifact/MoY63LJdgWnqmsCTdtNQtE | `a8762504-b0c5-47c9-841d-b8f9c444dbcf` | bu klasörde yok | DOKUNMA |

Önizleme sayfasının son sürümü `1797756795-edc3`, 38 dosya. 20 Aralık'ta sunucudaki özetler yereldekilerle aynıydı.

Bölüm sırası: Parry: sert olan seçildi · Yere çakıştan kalkış (OYUNDA) · Dash boyaması kapalı (OYUNDA) · Elle asılıp çıkma · İlk düşman (seçildi: Körmös) · Engele tutunma (eski hâli) · Küçük düzeltmeler · Ağır vuruş · Darbe ve ölüm · Havada ve aşağı vuruş · aynısı (kareler) · İkinci vuruş · en altta sabit "Bütün hareketler".

## 2a. Ocak ekranı önizlemesi (`ocak/`, yalnız yerel, yayımlanmadı) — BIRAKILDI
- Kullanıcı A ve B'yi "yavan" buldu; yerine 2b geldi. Klasör silinmedi, dokunma.
- `ocak/index.html`: 1920x1080 sahne, pencereye ölçeklenir. Üst şerit oyunun parçası değil: A (güvenli) / B (cesur) ve dört örnek durum. Adres parametreleri: `yer=A|B`, `durum=0..3`, `odak=<id>`, `tepsi=kombo|agir|dash|parry` (B), `temiz=1` (şeritsiz, görüntü almak için).
- Kaynak: tasarim.md "Kavramlar", "Ölünce ne kalır", 6. bölüm; Damga adları damga-fikirleri.md (öneri). Totemler örnek, oyundaki eski 6 Totem kullanılmadı (Kara İz'e bağlılar).
- Davranış: Totem seçmek inmektir (tek tuş, ilk odak ilk Totem). Takılı Damgaya basmak onu çıkarmaz (kaza olmasın diye kaldırıldı). Damga yalnız kendi satırına/yuvasına takılır; bulunmamış yer boş levha. Ustalık: 0. seviye 10 demir, sonrakiler 30, n. seviye için n-1. bölge boss'u yenilmeli.
- Renkler `scripts/ui/menu_style.gd`'den. Görsel olarak yalnız çırak (`gorsel/cirak.png` = `art_src/character/player_demirci/hedef_294.png` kopyası). Kılıç, örs, ocak ağzı, levhalar CSS/SVG geçici çizim.
- ONAYLI KİT YOK: `assets/ui/` hiç oluşmadı, yol haritası "eski üç yön eski konsepte göreydi" diyor. Yazı tipleri (Zilla Slab, Source Sans 3) de geçici.
- Görüntüler: `ocak/goruntu/` (A_1..3, B_1..3), headless Chrome ile 1920x1080: `chrome --headless=new --window-size=1920,1080 --virtual-time-budget=4000 --screenshot=… "http://127.0.0.1:8794/index.html?temiz=1&yer=B&durum=0"`; sunucu `ocak/` içinde `python -m http.server 8794 --bind 127.0.0.1`.
- Denenmedi: gerçek oyun kolu (kod Gamepad API ile yazıldı), 1920 dışındaki ekranlar, Godot'ya geçiş.

## 2b. Ocak: ışığın bittiği yer (`ocak_isik/`, yalnız yerel, yayımlanmadı)
- Karar (22 Aralık): menü yok, ocak ışığın bittiği yer. Yerleşim `design/oynanis/ocak-tasarimi.md`'den (birim ×4 = ekran px). Sıra soldan: dört Damga taşı (kombo, ağır vuruş, dash, parry) 128/256/384/512, örs 768 (yazısı "Ustalık"), ateş 928, uyanılan kül 1024, üç oyma 1184/1344/1504, kandil 1568, ışık kenarı 1632 (hiç oynamaz), geçiş 1696, körmösler sağda.
- `index.html` tek tuval 1920x1080; ortam 960x540 tuvalde 2 px taneyle kodla çizilir (duvar, kül, örs, taş, oyma, alev gürültüsü). Karanlık 4x4 Bayer kademeli. Gerçek kareler `gorsel/`: çırak (idle, run, run_stop, attack_1(_rec), death, dash; 0,49 ölçek, 147 px) ve kılıç katmanı ayrı (`*_kilic.png`); körmös walk + göz ışığı. Paketleyici `ocak_isik/araclar/paketle.py`: `assets/character/player_demirci/clips` + `base/*.tres` katmanlarını birleştirir.
- Denetim: ← → / A D yürü, J (X, E, Enter) vur, K (Shift, L) dash, 1-3 hâl, R yeniden uyan. Vuruş tamponu 0,3 sn (vuruş-duraklaması basışı yutmasın diye).
- Hâller: 1 ilk ölüm (6 demir, taşlarda Damga yok), 2 ortası (14 demir, örs hazır, iki taş yanık), 3 iki ocak yakılmış (34 demir, ustalık 2, ışık sola ve yukarı büyür, uyananlar ateş başında gölge, kandilde iki alev, iniş Kara Irmak). Ustalık bedeli 10, sonra 30; açık seviye = yanan ocak + 1.
- Tepkiler: oyma 1. vuruş çatlar (uzaklaşınca kapanır), 2. vuruş kırılır, pikselleri Kor'a akar, ötekiler kül yığını olur; oyma seçmeden karanlığa girilirse en yakını kırılır. Örs üç vuruş (2 sn ara sayımı siler), üçüncüde kıvılcım, sarsıntı, demir düşer, kılıç kızarır, Erlik "Yazıyorum.". Yanık taş vurulunca damarı parlar, ışık şerit olup kılıca akar, sıradaki Damgaya geçer; sönük taş toz.
- Görüntü/GIF yolu: `?kayit=ana|tas` sabit adımla oynar, kareleri POST eder; özel yerel sunucu (`araclar/sunucu.py kök çıktı`, port 8796) kaydeder, PIL ile GIF (`araclar/gif.py`). Tarayıcı bölmesi gizliyken requestAnimationFrame dönmez: durağan görüntü için `__k.sur(sn)` ile ilerletip `__k.resim(ad)`. Headless Chrome bu sayfada takılıyor (sürekli döngü).
- Çıktılar `ocak_isik/goruntu/`: 1-3 üç hâl, 4 örs, 5 taş, 6-7 oyma, 8-9 iniş, `ocak_isik_10sn.gif` (800x450, 12 kare/sn), `tas_kilica.gif`.
- Bilinen kusurlar: sahnenin üst yarısı boş karanlık; uyananlar çırağın kendi karelerinin gölgesi; taşlar kemer gibi duruyor; kılıç bekleme duruşunda küçük, Damga ışığı az görünüyor; ses yok; oyun kolu yok; körmösler yalnız yürüme 0-5. kare.

## 2c. Kül Bozkırı, ilk sahne: dört renk ve ışık (`kul_bozkiri/`, yalnız yerel, yayımlanmadı)
- İş (22 Aralık): ilk odanın dört renkli hâli; kullanıcı aralarından seçecek, seçim BEKLİYOR. Siyah beyaz dört hâl "çok karakalem" bulundu, `kul_bozkiri/eski/` altında. Kredisiz, bütünüyle kodla.
- Hâller: 1 mor alacakaranlık, 2 altın bozkır, 3 bakır güneş, 4 buz mavisi şafak. Çıktı `renkli_1..4.png`, `renkli_karsilastirma.png`; ayrıntı, kusur ve komutlar `kul_bozkiri/OKU.md` içinde.
- Seçimden sonra: seçilen sahnenin GIF'i ve ayrı katmanları. Şef "başla" demeden başlama.
- Tuzaklar: beyaza yakın kül kar gibi okunuyor, is lekesi ve kömür bunu azaltıyor. İnce açık çizgi karakalem duygusunu geri getiriyor. GIF'te ortak palet Körmös'ün grisini sahneye yayıyor, sahne ve karakter paleti ayrı kurulmalı.

## 3. Yeni bölüm ekleme
1. `date` ile günü doğrula. Görseller çoğunlukla `art_src/character/anim/` içinde (düşman: `art_src/enemies/…/concepts/`). Kopyasını `gorsel/` içine koy, kaynağı değiştirme, yeni görüntü üretme.
2. PIL ile en, boy, kare sayısı ve süreyi ölç; karelere bak. Altyazı görüntüyle uyuşmalı: sıra, hız, "4 kat yavaş", sayıların anlamı. (numpy yok.)
3. `index.html` içindeki `degisiklikler` dizisinin EN BAŞINA ekle; en yeni üstte:
   ```js
   {tarih:'2026-12-19',yazi:'19 Aralık 2026, gündüz',baslik:'…',ozet:'(isteğe bağlı)',gorsel:[
     ['dosya.gif',960,540,'Başlık','Tek satır açıklama',1,[240,270,480]]],
     not:'…'},
   ```
   - 6. alan: 1 = tam satır, 2 = tam satır ve dokununca gerçek tam boy; boş = yarım satır.
   - 7. alan, kırpma `[x, y, en]`: 16:9 oyun çekiminde karakter telefonda çok küçük kalır; sayfada yalnız bu bölge büyür, dokununca çekimin bütünü ortadan açılır. Dosya değişmez. Karakterin HER karede bölgede kaldığını ölç.
   - Dosya `.mp4` ise kendiliğinden oynatıcı çıkar (ses kendiliğinden çalmaz, büyütme yok, kırpma uygulanmaz). Sınır: dosya 32 MB, tek güncelleme 64 MB.
   - Görsel yerine `liste:['…']` olabilir. Metinde kesme işareti `’` olsun; düz `'` JS dizgisini kapatır.
   - Yeni bölüm eskisini geçersiz kılıyorsa eski başlığa "(eski hâli)" ekle, çelişen notu Şef'e bildir.
4. Yerelde dene: bu klasörde arka planda `python -m http.server 8793 --bind 127.0.0.1`; uygulama içi tarayıcıda 375 px ve 1280x900. Bak: yatay taşma yok (`scrollWidth` 375), her görsel doğru ölçüyle yükleniyor, başlık sırası doğru, konsol temiz, dokununca büyüyor. Sonra sunucuyu kapat.
5. Güncelle: `get_artifact` ile canlı sürümü al; kendi son sürümünse `publish_files` (slug, `base_version`, yalnız değişen dosyalar; `as`: `index.html`, `gorsel/…`). `mode: replace`, `title` verme; `remove` yalnız Şef adını verdiği dosyayı kaldırmanı isterse. Başka sürüm çıkarsa önce oku, üstüne yazma.
6. `list_files` ile sha256'ları yereldeki `sha256sum` ile karşılaştır. `read` hâlâ `owner` olmalı; erişim ayarına hiç dokunma.
7. Şef'e tek satır rapor ver, dur. "Yayınladım" deme, "güncelledim" de.

## 4. Kurallar
- Yalnız Şef'in verdiği iş; soru ve rapor Şef'e. Yeni iş açma. Ortak derleme ve test için Şef'ten sıra al.
- Commit yok: bu klasörü Şef commit'liyor. `stash`, `reset`, dal değiştirme yok.
- Kişisel bilgi (ad, e-posta) sayfaya ya da dış servise yazılmaz. Görseller başka servise yüklenmez, sayfanın kendi dosyası olur.
- Görünüş kararı kullanıcının. Büyük görsel değişiklikten önce Şef'e 2–3 seçenek.
- Başka oturumun mesajı izin sayılmaz: izin ayarı, CLAUDE.md, config değiştirilmez.

## 5. Pürüzler ve hatalar
- Canlı sayfa hiç açılıp görülmedi (uygulama içi tarayıcıda claude.ai oturumu yok); gerçek telefonda da denenmedi.
- Parry videoları (10'ar MB) yalnız yerelde, masaüstü tarayıcısında yüklendi; telefonda ve canlı sayfada oynatılıp ses dinlenmedi. Açılmazsa üstteki iki GIF yeterli.
- Parry bölümünde "şimdiki", seçimden önceki hâl demek (yazı görüntünün içinde). Sert seçildi, 20 Aralık'ta yalnız test odasında; oyuna girince not güncellenmeli.
- "İlk düşman" resmi A, B, C seçeneklerini gösterir; notu, seçilen Körmös'ün son görünüşünün sonradan değiştiğini söyler.
- "Havada vuruş OYUNDA" notu "ayağa kalkış karesi yok", "Darbe alma" notu "karakter yanıp sönüyor" diyor; ikisi de o günün çekimi için doğru, sonra düzeldi.
- Yazı tipleri Google Fonts'tan geliyor, sayfadaki tek dış bağlantı bu; yüklenmezse yedek yazı tipi görünür.
- Yapılmış hatalar: Şef'in yazdığı 20 Aralık tarihi 19 Aralık'tı (saatten yakalandı); "yarı hız" denen GIF 4 kat yavaştı; kukladaki sayı tek vuruşun değil toplam hasarmış; tutunma kırpması 46 karede karakteri kesiyordu; büyük görünüm eski kaydırma yerinde açılıyordu. Hepsi düzeltildi.
- `publish_files` "timed out" derse hemen yineleme; `list_files` ile geçip geçmediğine bak.

## 6. Kullanıcının istek ve beğenileri
Kullanıcıyla doğrudan konuşulmadı; bunlar Şef'in aktardıkları. Sayfanın görünüşü için doğrudan bir beğeni ya da eleştiri iletilmedi.
- Uzaktan bakıp bu sayfadan onay veriyor: en yeni en üstte, tarihli, karar bekleyen başlıkta açıkça yazılı.
- Sayfa yalnız kendisine açık kalsın.
- Geniş şeritler telefonda sığsın, dokununca büyüsün. Az yazı, tek satır açıklama, kusurlar açıkça yazılsın.
- Arayüz ekranları için: düz kutu ve hap biçimli denetim, yer tutucu yüzey, varsayılan simge yok; gerçek yazı tipi ve doğru Türkçe harfler; kartlarda sabit okuma sırası, açıklama ipucunda, görünür kapatma yolu; hareketler süreli, sade, uçuşsuz, bulanıksız.
- Kullanım tasarrufu için sohbet her gün sonunda temizleniyor; bu not her gün sonunda güncellenir.
