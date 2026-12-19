# Düşman tasarım kâğıdı (şablon)

Her yeni düşman için kopyala: `art_src/enemies/<bölge>/<ad>_tasarim.md`. **11 bölüm dolmadan ve kullanıcı siluete evet demeden üretim istenmez.** Dolu örnekler: `kul_bozkiri/kormos_tasarim.md`, `kul_bozkiri/kul_domuzu_tasarim.md`.
Her satıra durumunu yaz: **[K]** kullanıcının kararı, **[Ö]** öneri, **[?]** açık.

## Her düşmanda geçerli kurallar
- **[K]** Oynarken sırıtmaz: çırakla ve bölgenin ötekileriyle aynı oyundan görünür.
- **[K]** Heybetli, savaşçı ruhlu. Ezik, kambur, acınası değil.
- **[K]** Katı beden. Saydam, dumanlı, hayalet beden yok.
- **[K]** Ad iki sözcük, bildik Türkçe, somut. (Körmös bilinen istisna.)
- **[K]** Modüler: gövde, zırh, silah, ışık ve efekt ayrı katman.
- **[K]** Kredi değerlidir: yerelde çözülen şey üretilmez.
- Sıcak renk yalnız çırakta ve Töz'de. Turkuaz yalnız saldırı işaretinde (mor: parry ve dash yetmez).
- Ölçü: 1 birim = ekranda 4 px = çizimde 8 px. Çırak 37 birim, 147 px, çizimde 294 px.

## 1. Kimlik
Ad · bölge · rol (yürüyen, atılan, atan, uçan, elit, boss) · mit dayanağı · kaynaklı mı, uydurma mı.

## 2. Tek cümle his
"Oyuncu bunu görünce ne düşünmeli?" Cümlede bir **beden sözü** (geniş, dik, ağır) ve bir **niyet sözü** (bekliyor, üstüne geliyor) olsun. Acıma uyandırıyorsa baştan yaz.

## 3. Siluet (önce bu)
| | Birim | Ekran px | Çizim px | Çırağa oran |
|---|---|---|---|---|
| Boy | | | | |
| En / uzunluk | | | | |

- Düz siyah gölgede ayırt eden **iki** biçim:
- Bölgedeki ötekilerden farkı (dik/yatay, ince/geniş, üçgen/kare):
- En az iki, en çok üç karalama yap (`kul_bozkiri/tools/karalama.py`). Ekran boyunda açık ve koyu zeminde bak. Gölgede görünmeyen ayrıntı siluetten sayılmaz.

## 4. Beden ve malzeme
Bölge paletinden en çok üç malzeme; her biri renk koduyla. Kül Bozkırı (kodlar öneri):

| Malzeme | Koyu | Orta | Açık |
|---|---|---|---|
| Kül, nötr gri | #3F4148 | #6E7078 | #A3A5AB |
| Kemik | – | – | #CFC8B8 |
| Kara demir, çekiç izli | #23262D | – | #5A606B |

Çizgi #120E0D. En koyu malzeme dış çizgide toplanmasın, koyu zeminde beden kaybolur.

## 5. Silah
Ne · nasıl tutuyor (iki elle, vuruşa hazır) · boyu · hangi yüzü vuruyor. **Silahın ucu dövüş tarifindeki menzile yetiyor mu?** Hayvansa diş, boynuz, pençe buraya.

## 6. Işık ve işaret
Nerede · sönük hâli · saldırı hâli · çapı (ekran px). **Işık üretilen resme konmaz;** yeri koyu bir oyuk olarak çizilir, ışık oyunda ayrı katmandır.

## 7. Okunurluk
Süreler `design/oynanis/tasarim.md`'den alınır, burada değiştirilmez.

| Aşama | ms | Duruş (gölgeden okunur) |
|---|---|---|
| Hazırlık | | beklemeden açıkça farklı, ters yöne açılır |
| Donma + işaret | | |
| İsabet | | silah tam uzanmış |
| Toparlanma (ceza anı) | | neden açıkta, gözle belli |

- Dash: · Parry (silah neye çarpıyor, düşman nasıl geri tepiyor): · Zıplama:

## 8. Katmanlar
Arkadan öne. Her satırda: ne işe yarıyor (elitte değişir, ışık yanar, kırılır).

## 9. Aynı gövdeden türeyenler
Elit ve çeşitler. Fark **siluetten** okunur: boy, zırh, silah. Yalnız renk farkı yetmez.

## 10. Yapılmayacaklar
Ortak liste (bugünkü iki denemeden), altına düşmana özel olanlar:
- Çıplak iskelet; üstüne "kemik" yazınca model bütün bedeni kemik yapıyor.
- Mavi, pembemsi ya da kahve ton. "Hafif mavi" yazınca tam mavi çıktı; yalnız "nötr gri, çimento" yaz.
- Kambur duruş; omza yaslanmış silah; iş aleti gibi duran silah.
- Sürekli parlayan göz ya da göğüs; istemde "light, glow, lamp" sözcükleri.
- Başka hayvana kayan kafa (domuz → gergedan).
- Alından ya da burundan çıkan diş; tarifte olmayan ikinci zırh.
- Yalnız "büyük" ya da "uzun" demek: model oranı tutmadı. Oranı figürün kendi parçalarıyla ver ("silah, adamın boyunun üçte ikisi").

## 11. Üretim planı
**Önce kredisiz:** siluet (yalnız bizim konuşmamız için) → kesin istem → kullanıcı onayı. Sonra üretim.
**[K] Resmi biz kurmayız:** "biz sadece isteğimizin nasıl bir şey olduğunu belirtelim". Elle düzenlenmiş figür ya da karalama modele verilmez.

| Kural | Neden |
|---|---|
| Her resimde tek figür, düz yeşil zemin (#3FA35B) | Üç figürlü sahnede biri tutmayınca hepsi yandı |
| Tek referans: onaylı çırak, yalnız çizim tarzı için. **İçinde istenmeyen şey olan resim verilmez** | Model referansı kopyalıyor |
| **İstem kısa ve olumlu:** istenen şey tarif edilir, "yok, olmasın" yazılmaz | Model adı geçen şeyi çizebiliyor |
| Modüler yol seçilir: tam figür sonra ayrılır, parça sayfası ya da ayrı parçalar | Karşılaştırma: `kul_bozkiri/kormos_tasarim.md`, 11. bölüm |
| Renk ve ışık için üretilmez | Yerelde düzeliyor |
| Önce `estimate_only`; model adı ve bedel kullanıcıya söylenir; çağrı yinelenmez | Kalıcı kural. Liste 212 görünür, indirim sürdükçe 106 ödenir |
| Biri onaylanmadan sıradakine geçilmez | Hata ikiye katlanmasın |

**Kabul ölçütleri.** Resim gelince sırayla bak; ilk dördü biçimdir, biri bile tutmazsa **tutmadı**:
1. Gölgesi onaylı karalama gibi mi? Ekran boyunda tanınıyor mu?
2. Boy ve en istenenden en çok %10 sapıyor mu?
3. Doğru yaratık ve doğru duruş mu? (bölüm 10'daki hatalardan biri var mı?)
4. Silah ya da diş doğru yerde ve doğru biçimde mi?
5. Çizgi ve piksel iriliği çırağınkiyle aynı mı?
6. Renk ve ışık → yerelde düzeltilir, "tutmadı" sayılmaz.

**Sonuç:** tuttu · yerelde düzelir · tutmadı (nedenini bölüm 10'a ekle, yeniden üretmeden Şef'e yaz).

**Bütünlük denetimi (kredisiz, onaydan önce):** çırak ve bölgenin öteki düşmanlarıyla aynı zeminde; ekran boyunda; açık ve koyu zeminde; düz gölge satırı. Örnek sayfa: `kul_bozkiri/taslak_v1.png`.

**Hareketler ve kaba kredi:**

| Hareket | Zorunlu mu | Kaynak | Kredi |
|---|---|---|---|

Bugünkü fiyatlar: resim 106; 480p sessiz video 1:1 4 sn 1.629, 1:1 5 sn 2.036, 9:16 4 sn 1.706. Öteki biçimler önce sorulur.
