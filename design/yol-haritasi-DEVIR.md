# Devir notu: yol haritası sohbeti (22 Aralık 2026)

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
- 21 Aralık: Damga **kalıcı**, üç yuva, 9 Damga, "yalnız ocakta" değişir (22 Aralık'ta genişledi: her ateşte, aşağıda) ("damgalar kalıcı olabilir ve oyuncu bunu isterse değiştirebilir"; "yere çakışa bir şey koyma şimdilik, bunlar şimdilik yeterli"); Totem kalıyor, koşuluk ("totemler olsun bence, o oynanışa rastgelelik katan güzel bir detay"); Töz kalktı ("Tözü kaldırabiliriz çok benzer aynen"); harita her koşuda değişir ("harita sabit olmayacak, oyunun çeşitliliği önemli").
- 22 Aralık: önce Kül Bozkırı bitecek, öteki bölgeler sonra. Ateş kuralı ("Evet, kesinleşsin"): Damga ve ustalık her ateşte, silah yalnız evde, Totem evde bedava, ara ocakta kıvılcımla. Ustalık 5 seviye, demirle, kalıcı ("bu güzel"). Bir koşuda en çok üç Totem ("Üç olsun"). Ocak menü değil ("Evet, bu olsun"), görünüşü beklemede.
- Kalan kararlar belgenin Kesinleşenler tablosunda.

## 5. Açık uyarılar
- **Belgenin düzeni (22 Aralık):** "Şu an neredeyiz"in altında iki liste var: onaylı "Bitenler ve sürenler", Şef'in önerisi "Kül Bozkırı'nda kalan". Ayrı tut.
- **Kaynak:** 22 Aralık kararları `oynanis/kararlar.md` 13–16. kararda. Oynanış o dosyaları düzeltirken yol haritası yalnız okur.
- **Kredi:** 121.134 (kullanıcı 20 Aralık'ta yükseltti), yenilenme 20 Ocak 2027. Bir video yaklaşık 1.631. "yine idareli kullanacağız": her üretim ayrı sorulur, önce kredisiz yol denenir.
- **Commit'siz işler:** Kül Domuzu, kombo zinciri, yeni ağır vuruş, iki yeni Totem (test odası). `git status` ile bak.
- **Bekleyenler:** Okçu Körmös'ün resmi (ElevenLabs arızası); ocağın görünüşü (önce Kül Bozkırı'nın görünüşü).
- **Sonra konuşulacak:** güç odası ve kapalı odalar (kullanıcının fikri, karar değil).
- **Harita:** başlangıç, ara ocak ve boss odasının sabit kalması çelişki değil; aradaki odalar değişir.
- **Commit:** bu iki dosyanın 21–22 Aralık güncellemesi commit edilmedi.
