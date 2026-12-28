# Yeni baltalı Körmös: oyuna koyma tarifi (Şef, 28 Aralık 2026)
Durum: DENEME ODASI ONAYLI (kullanıcı, 28 Aralık 2026: "Evet, koydur"). Ana oyuna geçiş ONAYLI DEĞİL, kullanıcı oynadıktan sonra ayrıca sorulur. Eski Körmös'ün dosyalarına dokunulmaz (yeni okçudaki yol: ayrı sahne, ayrı veri).
## Hareketler (kare listeleri ve kusurlar her birinin notunda)
yürüyüş `yuruyus_v1_not.md` (devriye 28) · koşu `kosu_v1_not.md` (85) · balta vuruşu `vurus_v1_not.md` · vuruş yeme hafif/ağır `vurus_yeme_v1_not.md` · parry yeme AYAKTA `parry_yeme_v2_not.md` (v1, dizine çöken, KULLANILMAZ)
Boy 43 birim (172 px); resimler sağa bakar. Okçunun paketleme yolu örnek.
## Oyuncunun vuruşunu geri çevirme (KARAR, 28 Aralık: "Evet, parry'lesin")
Kural hazır: `KormosGuard`, `data/enemies/kormos_guard.tres` (kapalı; eski Körmös'te kapalı KALIR, yeni baltalının kendi verisi olur). Her yeni baltalı yapabilir, aynı anda en çok BİRİ savunur. Duruş görünür; önden sıradan vuruş seker; karşılık baltası iner; o parry'lenince sendeler. Aşma yolları: karşılığı parry'lemek, dash ile arkaya geçmek, ağır vuruşla kırmak. Can artmaz. Omuz demiri ve dağ parçası yok. Hareket SEÇİLDİ: tek elli savunma, `savunma_v1_not.md`. Sekmeden karşılığın değmesine .5 sn (GIF'te .58): kaldırma hızlanır. Duruş boştaki duruşa yakın: oyuncu savunduğunu zamanında anlıyor mu, deneme odasında özellikle bakılır; anlamıyorsa çare kullanıcıya sorulur.
Ölç: acemi oynatıcının ölümü (eski denemede savunan +8 puan getirmişti), kombonun ne sıklıkta bölündüğü.
## Bu adımdaki efektler
1. Balta izi: `vurus_izi/` ayrı katman. 2. Parry patlaması: `parry2_katman/*_efekt.png`; çırağı kapatmasın. 3. Kılıç isabeti: `vurus_yeme_katman/*_efekt.png`, kılıcın yönüne yatık, hafifte yarım boy. 4. Geri itme ve donma anı oyunda zaten var (hafif .045, ağır .09 sn), değişmez. 5. Son düşmanda kısa ağır çekim. 6. Ölünce zırh parçalanır, içi boş (SEÇİLDİ: video kareleri, `olum_v1_not.md`; kodla parçalanma yok); miğfer ve levhalar düşer; parçalar son vuruşun yönüne savrulur, kısa süre yerde kalıp küle döner. Kıvılcım büyüklüğü: hafif küçük, ağır büyük, parry en büyük.
Turkuaz ve yeşil yok. Efekt ayrı katman, gövdeye gömülmez.
## Bu adımda yok
Demir isabet sesi (oyunda yok, "sesler" sohbetinin işi; ayrı onay). Radyal bulanıklık (Şef önermiyor). Yanan kılıç (ateş Damgası'nın işi).
## Davranış
Hasar, can, süreler eskisiyle aynı. Yalnız: balta resimde ~38 birime uzanıyor, menzil 40: vuruş kutusu resme eşitlenir. Ağır sersemlik .30 kalır; .60 hâli deneme odasında tuşla karşılaştırılır.
## Denetim
Ayak kaymaz; balta kutusu resimle eşleşir; vuruş-parry-vuruş yeme geçişlerinde poz atlamaz; duvar dibinde ve basamakta parçalar takılmaz; üç düşman aynı anda ölünce kare hızı düşmez; `kut-oyun-yonetmeni` 1. bölümdeki tablo; film gizli pencerede.

## Ek: göz ışığı ve fark etme anı (28 Aralık 2026, kullanıcı SEÇTİ: "Birinci, turkuaz")
Kapsam yine yalnız DENEME ODASI ve yalnız yeni baltalı. Eski Körmös değişmez. Örnek film: `kormos_goz_rengi.gif` üst satır; sesli `kormos_fark_etme_v1_sesli.mp4` (orada göz turuncu, renk geçersiz, hareket ve ses geçerli). Betikler: `goz_rengi_goster.py`, `fark_etme_goster.py`.

**Göz ışığı.** `goz_isigi/<kaynak klasör>_<kare>.png`: 1280x800 maske (paketleyicinin tuvaliyle aynı, sağa bakar). Paketlenen 179 karenin hepsi var; yerler `goz_isigi/yerler.json` (null = göz örtülü: vurus 28, 30, 41, 43; parry2 25). Elle girilen EYES/PUSH_EYES yerine bunlar. İç renk 190,255,250; hale 30,200,206 (iki bulanık katman: 13 ve 30 kaynak pikseli). Ayrı katman; bütün hareket sayfalarında olur.
| Hâl | Göz |
|---|---|
| Devriye, seni görmemiş | karanlık |
| Fark etme | .075. sn'de yanar, .06 sn'de tam; .32 sn süren parlama, sonra kısılır |
| Kovalama, yürüyüş, savunma duruşu, saplı balta, sökme, vuruş yeme, sendeleme | kısık (.6) |
| Balta kalkarken (.45 + .15) ve sekmeden sonraki karşılık | yeniden parlar, sonra TAM (1.0): saldırı uyarısı budur |
| Seni unutup devriyeye dönünce | .3 sn'de söner |
| Ölüm | ilk 10 karede (olum 6-30) söner |
`eyes_lit()` anlamı değişmez: yalnız uyarı (TAM) hâlinde doğru; kısık göz uyarı sayılmaz.

**Fark etme.** Süre oyundaki `notice_time` (.30), uzatılmaz. Kareler: parry2 110 (.05), savunma 4 (.025), 5 (.025), 6 (.03), 7 (.03), 109 (.03, lekesi `unsooted`), 121 (.05), 120 (.035), 7 (.025), sonra koşu 189. kareden. Eski 2 birimlik gövde zıplaması (`startle_height`) yeni baltalıda oynamaz. Ses: `ses/savunma_kur.wav`, .065. sn. Bu sırada vurulursa olağan vuruş yeme; oyuncu arkadaysa önce döner. Fark etme bitince oyuncu menzildeyse koşusuz saldırıya geçer.

**Denetim:** yakında ve uzakta oyun boyunda okunuyor mu; kısık ile TAM ayrılıyor mu (karşılaştırma karesi); göz kaskın yarığından taşıyor mu, iki yöne de; donma ve beyaz parlama sırasında göz kaybolmuyor mu; devriyede karanlık, unutunca sönüyor, ölünce yanık kalmıyor.
