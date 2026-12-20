# Devir notu: yol haritası sohbeti (20 Aralık 2026)

Yarın yalnız bunu okuyup devam et. Önce `design/yol-haritasi.md` dosyasını aç.

## 1. Görev ve dosya alanı
- Proje: Kut, Godot 4.8, 2D yandan görünüşlü aksiyon roguelite, Türk mitolojisi; dal `kut`.
- Görev: `design/yol-haritasi.md` belgesini güncel tutmak ve kullanıcıyla yol haritasını konuşmak. Belgenin tek yazarı bu sohbet; Şef değişiklikleri mesajla iletir.
- Dosya alanı yalnız bu belge ve bu not. Başka dosyada değişiklik gerekiyorsa Şef'e yazılır.

## 2. Güncelleme yöntemi
1. Oku: `design/story/senaryo.md` (geçerli tek hikâye), `design/oynanis/tasarim.md` ve `kararlar.md`, `design/acik-konular/OKU.md`, `design/kod/DEVIR.md`, `art_src/harcama.md` (kalan kredi son satırda), `git log --oneline -15` (yalnız okunur).
2. Belgenin düzeni: önde bugünkü durum, sıradaki işler, ana karakter, bölgeler, çalışma düzeni; sonra Kesinleşenler ve Çerçeve; en sonda "19 Aralık'ta değişti" başlığı altında eski bölümler.
3. Eskiyen silinmez: "şu tarihte değişti" diye işaretlenir ya da sona alınır.
4. Kullanıcı kararı tırnak içinde kendi sözüyle ve tarihle yazılır. Şef'in yorumu ya da önerisi kullanıcı kararı gibi yazılmaz.
5. Açık konular kopyalanmaz, `acik-konular/OKU.md` dosyasına bağlanır.
6. Yazdıktan sonra bağlantıları ve belge içi çelişkileri denetle.

## 3. Kurallar
- Alt oturum kuralı (Şef'in sözü): "Bu bir alt oturum. İşin Şef'in verdiği iştir; yalnız kendi dosya alanında çalış. Kullanıcıya gidecek soruyu ve bitti raporunu Şef'e gönder. Ortak derlemeyi ve testi Şef'ten sıra almadan çalıştırma."
- Bu sohbete özel istisna: kullanıcı burada yazarsa doğrudan yanıtlanır; kararı belgeye işlenir, Şef'e kısa not gider.
- Şef'in verdiği sınırlar: commit yok; yeni iş başlatma, kod, üretim ve kredi harcama yok. Kullanıcı "başlat" derse Şef'e iletilir.
- Belge kısa ve bir bakışta okunur kalır. Şef'e rapor kısa (son işlerde en çok 3 satır).

## 4. Kullanıcının kararları ve beğenileri
- Türkçe, kısa, sade; soyut tablo yerine somut örnek. Yanlış düşünüyorsa uyarılmak ister. "Rün" denmez, Damga denir; davul yok.
- İşleri yapılacaklar listesinden izlemek ister: "bunlar için de yapılacaklar listesi belirleyelim, alt sohbetten takip ederiz".
- Sıra: "Önce anakarakteri yapalım da düşmanlara vs geçeriz".
- Oyun küçültülmez: "oyunun çıkış süresi uzasın hiç önemli değil". Oynanış hikâyeden önce gelir.
- "akıcılık önemli bu arada"; "kalkan olmasın ya, vazgeçtim"; "kontrol etmeden alma".
- Üretimde durağan görsel Seedream, akan hareket video; her onayda model adı ve bedel yazılır.
- Kalan kararlar belgenin Kesinleşenler tablosunda.

## 5. Açık uyarılar
- **Kredi:** kalan 1.874, yenilenme 17 Ocak 2027. Bir video yaklaşık 1.631, yani pratikte tek video. Kalan düşmanlarda önce kredisiz yol denenir (Körmös'ün boşta durması, darbesi ve ölümü böyle yapıldı).
- **Körmös bitti** (3e77963, 5e9e812), ama yalnız test odasında; ana oyunun odalarında yok. Tek vuruşla kalır ("şimdilik tek vurus kalsın").
- **Kül Domuzu bekliyor:** kullanıcı "Şimdi değil" dedi; kendisi açmadan başlatılmaz.
- **Konuşulacak:** Damga ve parry. Parry olacak, konuşması sonraya bırakıldı.
- **Sıradaki işler öneridir,** kullanıcı sırayı onaylamadı.
- **Tasarım belgeleri:** `tasarim.md` ve `kararlar.md` 19 Aralık kararlarına göre güncel (ısı rafta, parry var); belgenin başındaki uyarı kaldırıldı.
- **Commit:** 19 Aralık'ın belge değişiklikleri commit'li (5e9e812). 20 Aralık'ın bu iki dosyadaki güncellemesi bu not yazılırken commit edilmemişti; `git status` ile bak.
