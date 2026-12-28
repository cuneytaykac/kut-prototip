# Okçu yürüyüşü v3 (27 Aralık 2026, kullanıcı mp4 getirdi)
Kaynak: `kaynak/okcu_yuruyus_v3.mp4` (1280x720, saniyede 24, 10 sn, 240 kare; sesli). Oku silinmiş ilk yürüyüşle 28 hızında: `okcu_yuruyus_1_ve_3.gif`.
Kareler `art_src/character/anim/tools/extract_frames.py` ile tarayıcıdan çıkarılır (yavaş, ~3 dk).
- İyi: gerçek piksel sanatı, tam yandan, okçu ~615 px (bizim 339'a yeter), kadraj tam, gölge yok. Boş kol bacakla ters sallanıyor. Basan ayak karede 12 px, eşit kayıyor. Döngü 75-106 (32 kare); adımlar 15 ve 16 kare.
- Doğal hızı ~20; 28'de dakikada ~125 adım (elit ölçü örneği 126).
- AYNI KİŞİ DEĞİL: miğfer ve yüzlük (delikli), omuzluk, etek şeritleri, tuğ (lacivert, gür), sadak farklı; zırh lacivert değil çelik grisi ve kahverengi. Onaylı koşu v2 ve atış v1 ile birlikte kullanılamaz.
- Kusur: iki eli de çıplak ten (ölü savaşçı, eldiven gerekir); yay kol geri gelince gövdenin arkasından boydan boya geçiyor, ucu pelerinin gerisinden çıkıyor.
- Şef görüşü: kalite öncekilerin çok üstünde; bu okçu seçilirse koşu ve atış aynı araçta, bu görünüşle yeniden istenir. Karar kullanıcıda.
- **KARAR: "Evet, yenisine geç"** Bu okçuya geçildi; ayrıntı `yeni_okcu_kosu_istegi.md`.
