# Baltalı fark etme anı ve göz ışığı v1 (28 Aralık 2026)
Kullanıcı: "onu sen ekleyebilirmisin". Yeni video yok; yalnız kullanıcının videolarındaki kareler. `fark_etme_goster.py`, `kormos_fark_etme_v1.gif`, sesli `kormos_fark_etme_v1_sesli.mp4`.
Diziliş (.30 sn = oyundaki `notice_time`): durur parry2 110 (.05) -> savunma 4,5,6,7 (.11) göz yanar -> 109 (.03) -> 121,120 öne eğik (.085) -> 7 (.025) -> koşu (189. kareden). Basan ayak sesi: yürüyüşte döngünün 10. ve 30., koşuda 4. ve 16. karesi.
Göz ışığı: `goz_bul.py` miğferin yarığını her karede kendisi bulur (`goz_isigi/`, maske); renk kor (255,206,112), hale (255,120,34), yanarken kısa parlama (.32 sn). Öteki hareketlerin kareleri için aynı betik koşturulur.
Öneri (kural): devriyede karanlık; fark edince yanar; savaşta yanık; seni unutunca söner; ölünce söner.
Zayıf: yürüyüşten duruşa tek karede geçiyor; 109'da gövdede iki kırmızı köz beneği (.03 sn; paketlerken silinir); gözü oyuncu çok uzaktayken seçmek zor.
Durum: hareket kullanıldı (kullanıcıya "gözle birlikte ekletirim, beğenmediysen yaz" dendi, itiraz etmeden gözü seçti).

## Göz rengi karşılaştırması (28 Aralık, kullanıcı: "bizim suanki olsa nasıl olur", "göz efecti için diyorum")
Şimdiki Körmös'ün göz ışığı turkuaz (iç 190,255,250; orta 38,190,196; dış 16,92,100) ve koda göre YALNIZ balta kalkarken yanar (`kormos_attack.tres` lit_frames=8): saldırı uyarısı.
`goz_rengi_goster.py`, `kormos_goz_rengi.gif`. 1: hep turkuaz (fark edince parlar, koşarken .6 kısık, balta kalkınca yine parlar). 2: fark edince kor, balta kalkınca turkuaz.
Şef önerisi 1: lacivert zırha ve oyunun eski uyarı rengine uyar, sarı bozkırda turuncudan ayrılır, turuncu oyuncunun kor rengidir. Zayıf: koşarken kısık hâli soluk; 28 ve 30. karelerde kol gözü örter. GIF paletinde göz renklerine ayrı yer açmak şart (yoksa gri çıkar).
Durum: **1 SEÇİLDİ ("Birinci, turkuaz", 28 Aralık).** Kodlama tarifi: `oyuna_koyma_tarifi.md` son ek.
