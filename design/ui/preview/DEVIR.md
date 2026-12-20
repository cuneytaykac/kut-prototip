# Önizleme sayfası: devir notu (20 Aralık 2026, 11:55)

Yeni oturum yalnız bunu okuyarak devam edebilir.

## 1. Görev ve dosya alanı
- Alt oturum; işi Şef oturumu ("Şef: Proje yönetimi", `local_53d39b3a-674d-41b3-b5b7-0877bd0e38e0`) verir.
- Süren iş: kullanıcının uzaktan (çoğunlukla telefondan) baktığı "Ana karakter: son durum" sayfası. Şef yeni görüntü yolladıkça bölüm eklenir.
- Bekleyen asıl iş, BAŞLAMADI: onaylı kit parçalarıyla arayüz ekranlarının HTML önizlemesi (HUD, boss çubuğu, ana menü, duraklatma, ayarlar, Ocak ağacı, Totem seçimi, diyalog, oda başlığı, bölüm sonu). Şef "başla" demeden başlama.
- Yazılacak yer: yalnız `design/ui/preview/`. `assets/ui/`, `art_src/` yalnız okunur. Godot açılmaz.

## 2. Sayfalar
| Sayfa | Adres | Slug | Kaynak | Erişim |
|---|---|---|---|---|
| Kut – Ana karakter önizleme | https://claude.ai/artifact/6n76FDaqka1to3rYxuHyCJ | `2ec9ea93-7808-483d-b813-456ded87bfcf` | `design/ui/preview/index.html` ve `gorsel/` (35 görsel, 2 video) | yalnız kullanıcı (`read: owner`) |
| Kut – Tasarım Tuvali | https://claude.ai/artifact/MoY63LJdgWnqmsCTdtNQtE | `a8762504-b0c5-47c9-841d-b8f9c444dbcf` | bu klasörde yok | DOKUNMA |

Önizleme sayfasının son sürümü `1797756795-edc3`, 38 dosya. 20 Aralık'ta sunucudaki özetler yereldekilerle aynıydı.

Bölüm sırası: Parry: sert olan seçildi · Yere çakıştan kalkış (OYUNDA) · Dash boyaması kapalı (OYUNDA) · Elle asılıp çıkma · İlk düşman (seçildi: Körmös) · Engele tutunma (eski hâli) · Küçük düzeltmeler · Ağır vuruş · Darbe ve ölüm · Havada ve aşağı vuruş · aynısı (kareler) · İkinci vuruş · en altta sabit "Bütün hareketler".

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
