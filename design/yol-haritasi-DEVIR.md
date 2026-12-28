# Devir notu: yol haritası sohbeti (24 Aralık 2026)

Yarın yalnız bunu okuyup devam et. Önce `design/yol-haritasi.md` dosyasını aç.

## 1. Görev ve dosya alanı
- Proje: Kut, Godot 4.8, 2D yandan görünüşlü aksiyon roguelite, Türk mitolojisi; dal `kut`.
- Görev: `design/yol-haritasi.md` belgesini güncel tutmak ve kullanıcıyla yol haritasını konuşmak. Belgenin tek yazarı bu sohbet; Şef değişiklikleri mesajla iletir.
- Dosya alanı yalnız bu belge ve bu not. Başka dosyada değişiklik gerekiyorsa Şef'e yazılır.

## 2. Güncelleme yöntemi
0. **24 Aralık'tan beri:** kullanıcı onayladı: "güncellet tabi, bunları ben sormadan yapman lazım, okey verdikçe güncellet". Şef her günün kararlarını iletir, bu sohbet sorulmadan işler. Kullanıcının sözü kaynaktan aynen alınır: Şef'in hafızası (`C:/Users/User/.claude/projects/C--Users-User-Documents-GitHub-kut-prototip/memory/`: `yarim-kalan-isler.md`, `sef-devir.md`, tek tek karar dosyaları), salt okunur. Kaynakta bulunmayan yazılmaz, Şef'e sorulur.
1. Oku: `design/story/senaryo.md` (geçerli tek hikâye), `design/oynanis/tasarim.md` ve `kararlar.md`, `design/acik-konular/OKU.md`, `design/kod/DEVIR.md`, `art_src/harcama.md` (kalan kredi son satırda), `git log --oneline -15` (yalnız okunur).
2. Belgenin düzeni (24 Aralık): Şu an neredeyiz → Kontrol listesi (şu an yapılanlar ve kimde, kullanıcının sırası, Kül Bozkırı'nda başlamayanlar, bekleyenler) → Bitenler (onaylı, gün gün) → Sıra önerileri (Şef'in, onaysız) → ana karakter, bölgeler, çalışma düzeni → Kesinleşenler ve Çerçeve → en sonda "19 Aralık'ta değişti" başlığı altında eski bölümler.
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
- 23 Aralık: renk küllü altın; Okçu'nun görünüşü (v11, sadak), yürüyüşü, ok çekmesi, nişanı (B), oku ("Bizimki olsun"); Körmös'ün nefesi kapandı, parry tepkisi 0,4 sn; deneme sahnesi, taştan sıçrama, kırıp parçalama, çimen, duvara tutunma; fırtına ve külden kalkma kalktı; kırılma sesi nesneye göre; geri dönen ok yok; Totemler ertelendi; üç kapı konuşuluyor.
- 24 Aralık: görünüş Akşam altını (kullanıcı bu konuyu yeniden konuşmak istemiyor, soru olarak yazılmaz); havada yön, fren ve toz, tuş işareti kalıcı; `set_6` sesleri; koşu `run_v3`; sert düşman oyunun hâli, balta parlaması onaylı; önce düşman parry'si, sonra ağır vuruş işareti; menüdeki oyun bozkırla başlar; video serisi ve Yapım günlüğü; çalışma kuralları (eskisi görünmez, oyun hızında, hiçbir şey silinmez).
- Kalan kararlar belgenin Kesinleşenler tablosunda.

## 5. Açık uyarılar
- **Belgenin düzeni (24 Aralık):** kontrol listesi kısa kalır; ayrıntı ve sözler Kesinleşenler'de. Kullanıcının sırası ile Şef'in önerisi ayrı başlıkta durur.
- **Kredi:** kalan 104.007 (24 Aralık, ikinci koşu videosundan sonra), yenilenme 20 Ocak 2027. Sıçrayış videosu onaylı (Mini, en çok 2.650), harcaması gelince yaz.
- **Uçuştaki işler (24 Aralık akşamı):** ana oyuna alma planı, sert düşman kalıcı, 26 hareketin boyası, koşudan çıkış ara karesi, sıçrayış videosu, tek Körmös önerisi, düşman parry'si tarifi. Sonuç geldikçe kontrol listesinde işaretle.
- **Üç kapı:** iki karar verildi (en çok bir "güçlen, geri dön" kapısı; o kapı üç şey verir), konu sürüyor. Şef'in iş listesi "karar yok" diyor; Şef'e bildirildi.
- **Eski 22 Aralık bilgileri:** "Okçu sırtına saplı" ve "kombonun 3. vuruşu baltayı düşürür" kayıtları silinmedi, tarihle "değişti" diye işaretlendi.
- **Harita:** başlangıç, ara ocak ve boss odasının sabit kalması çelişki değil; aradaki odalar değişir.
- **Commit:** bu iki dosyayı Depo sohbeti alır; bu sohbet commit etmez.
- **27-28 Aralık:** yeni Okçu ve yeni baltalı Körmös ana oyuna geçti (baltalının canı 65). Açık kalanlar kontrol listesinde: Okçu'nun güvenli noktası, Büyük kurganda acemi ölümü, "düşman daha hızlı tepki versin" (karar değil), zorluk konuşması, Baş Körmös ve Aldaçı'da yeni karar yok.
