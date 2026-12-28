# Körmös ve Okçu: akıcı yürüyüş ve saldırı. Devir notu (27 Aralık 2026)

> **ÜRETİM ÇAĞRISI YASAK.** Fiyat sorgusu için bile akış açılmaz. Üretim ancak kullanıcı model ve bedelle "evet" derse ve ardından Şef "çağrıyı yap" yazarsa yapılır.

## Görevim
Kullanıcı elit kılavuz 2'yi izleyip "karakter akıcılığından kastımız bu" dedi; Körmös ve Okçu'yu robotik buluyor. İş: iki düşmanın yürüyüş ve saldırısını o ölçüye göre kredisiz teşhis etmek ve yeniden kurmak.

## Dosya alanım
- Yalnız `kormos/anim/akici/`, `okcu_kormos/anim/akici/` ve bu not.
- `art_src/character/anim/hareket_raporu/` ve `bas_kormos/yon_5/` yalnız okunur ve çalıştırılır.
- Teslim: Şef'in ortak not klasöründe `bolum_bitirme/kormos_akici/`; önce oradaki `teshis.md` okunur (baştan kurma komutları da orada).

## Kurallar
- Oyun kodu, sahne, `data/` ve `design/` değişmez. Hiçbir şey silinmez. Commit ve push yok.
- Saldırıda uyarı süresi, isabet anı ve toplam süre değişmez.
- Hareket oyun hızında gösterilir ve her hareket hareket raporuyla teslim edilir. Son karar filmi izleyen kullanıcının.

## Biten
- Dört hareketin teşhisi: yürüyüşler yeni üretim ister, saldırılar kredisiz düzeldi.
- Yürüyüş mankeni, hız 40 ve 60: `kormos/anim/akici/manken.py` (Okçu da buradan çıkar). 40'ta raporda kırmızı 0.
- Körmös vuruşu 68 kare (`vurus_yeni/`), Okçu saldırısı 74 kare (`saldiri_yeni/`).
- Ağır koşu, hız 60: `python -B manken.py <kormos|okcu> kosu <klasör>`; film `KOSU=1` ile `film_yuruyus.py`. Raporda kırmızı 0.
- Ders: hareket raporu gövde eğimini ve kalçanın ileri geri oynamasını ölçmez; kırmızı 0 iken de gövde kalıp gibi durabilir. İkisine elle bak.
- On film, on dört rapor, `teshis.md`.

## Yarım kalan ve bilinen kusur
- Körmös'ün baltası tek karede iniyor: kaynak videoda iniş yok (43 tepede, 44 yerde).
- Okçu'nun yayı bırakıştan sonra belirgin titremiyor; kaynakta da zayıf.
- Oyuna hiçbir şey girmedi, oyunda denenmedi. Kullanıcı filmleri daha izlemedi.

## Sıradaki adım
- **OKÇU MANKENİNDE YENİ İŞ YOK (Şef, 27 Aralık):** Okçu'nun devriye yürüyüşü kullanıcının kendi getirdiği videodan olacak; zırhlı okçunun hız 28 yürüyüşüne "Evet, bu olsun" dedi. Kaynak `design/dusman_gorunus/okcu_sahne/`, not `yuruyus_v1_not.md`. Hız 60 koşusunu da kullanıcı kendi aracında deneyecek. Körmös'ün düzeltilmiş ağır koşusu (`yuruyus_60_kosu2/`) kullanıcının yorumunu bekliyor. Aşağıdaki maddeler artık yürüyüşte yalnız Körmös için geçerli.
1. **KARAR (27 Aralık, kullanıcı): "Hız 60 kalsın."** 40 kılavuzu saklanır, yeniden önerilmez. Ardından kullanıcı "Ağır koşuyu çiz" dedi: **ağır koşu çizildi** (`yuruyus_60_kosu/`, iki düşmanda da). Kullanıcı onu izledi: "çok öne yatık, kalça kısmı robotik"; "Düzelt" dedi. **Düzeltildi: `yuruyus_60_kosu2/`** (manken ayarı `kosu2`, film `KOSU=2`, filmler 7 ve 8). Kullanıcı bunu daha izlemedi.
2. Yürüyüş beğenilirse üretim tarifi yazılır: seçilen 60 mankeni kılavuz olur. Çağrı ayrı onayla.
3. Saldırılar beğenilirse Kodlama'ya kod notu yazılır: nişan katmanları ve göz ışığı yeni karelere göre yeniden çıkarılır.
