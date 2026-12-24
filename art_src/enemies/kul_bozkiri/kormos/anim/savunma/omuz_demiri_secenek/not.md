# Savunan Körmös'ün omuzluğu: üç seçenek (24 Aralık 2026, kredisiz)
> SEÇİLDİ: dağ parçası. Oyuna giden iri hâli ve bağlama: `kod_notu.md`. Aşağısı seçimden önceki kayıttır.

Sayfa: `omuz_demiri_secenekler.png`. Oyun dosyaları değişmedi; bugünkü `iron.png` yerinde.
- **Katmanlar:** `<ad>_parca.png` (düz duruş, 180×180, omuz ortası 90,95), `<ad>_kalan.png` (kırılınca omuzda kalan), `<ad>_savunma_katmani.png` (539×411, `iron` ile `head` arasına, kök 266,371). Adlar: `dag`, `teke`, `pul`.
- **Kural:** parça, her Körmös'te olan sıradan omuz demirinin ÜSTÜNE gelir. Kırılınca parça gider, alttaki kalır; gövde yeniden boyanmaz. `iron.png` soğuk durur, `plate_heat` ve omuz boyama gerekmez.
- **Oyun boyunda ölçü** (savunanın gölgesine eklenen ekran pikseli; ayakta / savunma / yürüyüş / balta kalkık): bugünkü 0/0/0/0, dağ 357/358/446/459, teke 622/626/704/654, pul 635/566/678/678.
- **Çakışmalar:** teke boynuzu Kemik Ormanı'nın Kara Teke'siyle, pul zırh Baş Körmös'ün "ağır zırh"ıyla (`design/story/dusman-kadrosu-bolgeler.md`, `dusman-kaynak-kormos-cesitleri.md`). "Neden yalnız onda" cümleleri öneridir, senaryoda yoktur.
- **Seçilirse:** idle, walk, settle, attack, hurt, parry_reel sayfalarının dolu karelerine aynı ölçüde ayrı katman sayfası; her karede yer, açı ve kolun örttüğü yer elle. Balta kalkarken ve yere inince omuz döner: bir iki ayrı açı çizilir. Kredi 0.
- **Yeniden kurma** (depo kökünden): `python -B art_src/enemies/kul_bozkiri/tools/kormos_omuz_secenek_sayfa.py <klasör>`; çizim `kormos_omuz_secenek.py`, yazılar `kormos_omuz_secenek_yazi.py`.
- **Denenmedi:** Godot, oyun hızı. "Balta kalkık" görünüşü aynı parçanın 50° döndürülmüşü.
