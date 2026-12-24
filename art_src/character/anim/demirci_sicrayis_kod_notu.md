# Ağaçtan ve yaydan sıçrayış (`leap_tree`, `leap_bow`): kod notu (24 Aralık 2026)

**En zayıf yanı ağaçta uzanan el:** yumruk değil, tek parmağıyla ileriyi gösteriyor (2–15. kareler, 0,24 sn; oyun uzaklığında görülüyor). Videonun bütün karelerinde öyle, kare seçerek kurtulunmuyor.
Paket hazır, **oyuna girmedi**. Godot'da açılmadı; içe aktarma ve oyunda sınama yapılmadı.

## Adımlar
1. Önce 26 hareketin yeni boyası, sonra bu. Boya 18:10'da oyun dosyalarına girmiş, sıra bunda. (Boya bir daha kopyalanırsa 2. adımı yeniden çalıştır.)
2. Proje kökünde `python -B art_src/character/anim/tools/demirci_sicrayis_paketle.py ekle .`, sonra `--import`.
   - Yeni dosyalar: `clips/leap_tree.tres`, `clips/leap_bow.tres`, 12 katmanda `leap_tree.png` ve `leap_bow.png` (24 resim, 2,3 MB).
   - Yalnız kendi satırları eklenen: 12 `base/<katman>.tres`, `player_sprites.tres`, `data/damga/sword_pose.tres`. Var olan satıra dokunmaz, yeniden çalıştırmak güvenli.
   - 18:15'te oyunun boyalı hâlinin geçici kopyasında sınandı: eski satırlar bayt bayt yerinde, ikinci çalıştırma hiçbir şey değiştirmiyor, 68 kare geri birleşince kaynakla aynı.
3. **Oyun kodu değişmez.** `LeapLook.clip` adları hazır; `_show_leap()` klibi bulunca oynar.
4. Denetim: `tools/check_leap.gd`, `_check_clip()` (satır 780–802) "klip henüz yok" sayar. **Değişmezse iki madde düşer (786, 799); 801. satır da gerçek `leap_tree`'yi sözlükten siler, ardından gelen ilk ağaç sıçrayışı hata verir.**
   - Beklenen: `LOOKS[0]` ağaçta `leap_tree`, `LOOKS[3]` yayda `leap_bow`.
   - "Hareketi olmayan nesnede dash duruşu" maddesi kalsın: `LOOKS[0].duplicate()` al, `clip`'ini boşalt.
   - Sahte klip ekleyip silen satırlar (787–792, 800–801) kalksın.
   - `tools/check_damga.gd` değişmez, `COVERED` satırı gerekmez.

## Dokunma
- Çalıştırma: `pack_player_demirci.py` ve `karakter_al.py cirak` (boyayı bozar), `pack_sword_pose.py` (kabzanın elle verilen yerlerini siler).
- `dash` klibi kalır; kendi hareketi olmayan nesnede yine o oynar.

## Sayılar (ekran pikseli, çırak 147 piksel boyda)
| | Ağaç | Yay | Bugün (dash duruşu) |
|---|---|---|---|
| Kare, süre | 34 × 17 ms = 578 ms, döngüsüz | aynı | tek kare |
| Yüklenme, kopuş, fırlama, uçuş, açılma | 0 / 1–2 / 3–9 / 10–21 / 22–33 | aynı | – |
| İlk 67 ms'de aldığı yol | yakın el 158 | iki ayak 59 ve 57 | 0 |
| Fırlama duruşu (4–9), kareden kareye en çok | 7 | 3 | 0 |
| İten çizmenin ipin büküldüğü yere uzaklığı (0. ve 1. kare) | en çok 0,4 birim | 0,1 birim | – |
| Elin bir karede sıçraması: koşudan 0. kareye, ort. / en çok | 74 / 91 | 78 / 93 | 71 / 86 |
| Klibin sonundan `jump_fall` 0'a | 31 | 31 | 71 |
| Klibin sonundan `jump_land` 0'a | 39 | 39 | 33 (`jump_fall` 4'ten) |
| 0,16. saniyede `plunge` 3'e (düşmana sıçrayış) | 95 | 100 | 123 |

## İsteğe bağlı, üçü de küçük
- Boş sıçrayışta klip bitince `jump_fall` 4. kareden başlasın: elin sıçraması 31 → 19.
- Ağaç, ayak ayrıldıktan 4 kare sonra geri tepiyor: `leap_sway_tree.tres` `hold_time` (0,05) kısaltılabilir.
- Tuşa ortadan uzakta basılınca ayak ipten en çok 16 birim uzak kalır: kopuş karesinde yalnız görüntüyü ipe çekip 0,1 sn'de bırakmak.

## Kılıç (`sword_pose.tres`)
Kabzayı el ya da diz örtünce satır sıfırdır, Damga işareti o karede gizlenir: ağaç 1, 15, 18; yay 13–24. Bir parçası görünen: ağaç 14, 19; yay 10, 25. Komşusundan ara değer: yay 11.

## Zayıf kareler
- Baş koşudakinden yüzde 3,5 büyük (sınırım 3), ekranda yaklaşık 1 piksel. Düzeltmedim: küçültmek ayağı ipten ayırırdı.
- Yay 30–33 ağacın inişinden: video 114. karede dondu, el açık kaldı. 29 → 30'da önlük bir karede daralır, açık el yumruk olur.
- Ağaç 3–12: kaldırılan kolun yeni ağzı örter. Ağaç 16: el hafif yumuşak. Yay 13–19: iki yumruk üst üste biner.
- Son karede taban yerin 2 piksel altında, tek kare.
- Silinen: zemin artığı, korun zemine taşan halesi, kın ucundaki kırmızı üçgen (video 92–101). Ağacın 0. karesi bütün hâlinde 1 birim yukarı alındı; başka piksel oynamadı.

## "Güzel his" listesi
| Madde | Durum |
|---|---|
| a. Siluet | Karşılıyor: ağaç uzun ve tek kollu, yay düz çizgi, sonra top; dash ile karışmıyor |
| b. Üç aşama | Karşılıyor: yüklenme 52 ms (17 + oyunun 35 ms duraklaması), kopuş 33 ms, tutulan duruş 102 ms (4–9) |
| c. Ağırlık | Kısmen: gövde iter ve uzar, kuşak ile önlük geriden gelir; yayın kopuşu ağaçtan sakin |
| d. Zamanlama | Oyunda bakılmadı; hesapta tuşa basılan karede çıkıyor |
| e. Oyunun desteği | Oyunda bakılmadı; duraklama, kül ve nesnenin sallanması hazır |
| f. Tutarlılık | Kısmen: giysi, yüz, boy koşuyla aynı; baş yüzde 3,5 büyük |

## Kanıt
`demirci_sicrayis_agac_oyun.gif`, `demirci_sicrayis_yay_oyun.gif` (üstte bugün, altta yeni, **oyun hızı**), yavaşları `_oyun_yavas.gif`; `demirci_sicrayis_v1_manken_video.png` (manken | video | üst üste), `demirci_sicrayis_v1_gorunus.png` (koşuyla görünüş), `demirci_sicrayis_{agac,yay}_boya_sayfasi.png` (34'er kare).
Boyalı kareler `demirci_sicrayis_{agac,yay}_al/<katman>/NN.png`; kök (200, 390) = oyuncunun yeri, n. kare (n + 1). fizik adımı.
Baştan kurmak: `tools/demirci_sicrayis_{kare,katman,boya,gif,paketle}.py`, bu sırayla (oyuna yazmaz; komutları `DEVIR.md`'de).
