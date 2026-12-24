# Yapım günlüğü: devir notu

Son güncelleme: 24 Aralık 2026. Oturum temizlendiyse önce bu notu oku, sonra `gunluk.md` başındaki okuma notlarını.

## Görevin
Kut oyununun yapım günlüğünü tutmak. Oyunun sahibi Instagram'da "oyun yapıyorum, gün 1, gün 2…" kısa video serisi açacak; her güne konu ve görüntü bu klasörden çıkar. İşi Şef verir, sonucu Şef kullanıcıya gösterir.

## Dosya alanın
Yalnız `design/gunluk/`:

| Dosya | Ne |
|---|---|
| `gunluk.md` | Gün gün günlük. Şu an 8 gün: 17–24 Aralık 2026. |
| `konular.md` | Günlerden bağımsız 19 seri konusu, dayandığı günlerle. |
| `yol_denetle.py` | Günlükteki "Eldeki görüntüler" yollarını diske karşı denetler. Hiçbir dosyayı değiştirmez. |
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
- `gunluk.md`: 8 gün (17–24 Aralık), her biri kalıpla; sonda toplam bölümü.
- `konular.md`: 19 konu + seriyi açma önerisi + konu bazında eksik görüntüler.
- `yol_denetle.py`: 24 Aralık'ta koşuldu, "Toplam 245 yol, eksik 0". `konular.md` içindeki 43 yol da ayrıca diske karşı denetlendi, eksik yok.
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
- Kesin olmayanlar:
  - 17 Aralık öncesi iş: depoda iz yok. İlk commit "Adım 4" diye başlıyor; önceki adımlar depo dışında yapılmış olabilir.
  - 19 Aralık 00:57–01:45 commit'leri 18 Aralık'ın gece işi sayıldı.
  - 22 Aralık'ta kredi sayacında kayıtta olmayan yaklaşık 2.370 kredilik fark var; günün harcaması "kayıtlı ≈235, kesin değil" yazıldı.
  - Okçu'nun bir sürümünün dosya saati 23 Aralık 00:00, harcama kaydı 22 Aralık diyor; Gün 6'ya yazıldı.
  - Toplam kredi: kayıtlı ≈55.000, farkla ≈57.000.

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
| `git log --all` (36 commit, 17–24 Aralık) | Günlerin omurgası, commit sayıları, işlerin sırası |
| `art_src/harcama.md` | Günlük kredi, video ve resim sayıları, boşa giden üretimler, sayaç farkları |
| Şef'in hafıza klasörü (`sef-devir.md`, `yarim-kalan-isler.md` ve tarihli karar dosyaları) | Kararlar, retler, oyunun sahibinin sözleri, karar tarihleri |
| Alan devir notları (`design/kod/`, `design/oynanis/`, `design/story/`, `design/ui/preview/`, `art_src/character/anim/`) | Tarihli satırlardan o gün ne yapıldığı. Bu notlar tam okunmadı, tarih aramasıyla tarandı. |
| `design/gap/oyun-eksikleri.md`, `design/oynanis/kararlar.md`, `design/yol-haritasi.md` | Eksik listesi, karar başlıkları |
| Notlar klasörü (`N/`) dosya listesi ve tarihleri | Film, GIF ve görüntülerin hangi güne ait olduğu |
| `art_src/` ve `design/ui/preview/` dosya tarihleri | Commit'siz günlerin (21 ve 22 Aralık) çalışma günü olduğu; eldeki görüntüler |

## Yöntem notları
- `.mp4` dosyaları `.gitignore` yüzünden git'te yok, yalnız diskte. Yedeklenmezlerse kaybolurlar; bunu Şef biliyor.
- Tırnak içindeki sözler oyunun sahibinin sözleridir; yazım düzeltildi, kısaltma "…" ile işaretlendi.
- Sayı yazarken kaynağa bak: ilk yazımda birkaç sayı yanlış çıkmış ve düzeltilmişti (resim sayısı, ses kaydı sayısı, hareket sayısı).
