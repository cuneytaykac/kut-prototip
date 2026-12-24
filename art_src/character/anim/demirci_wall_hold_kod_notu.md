# Duvara tek elle tutunma (`wall_hold`): kod notu (23 Aralık 2026)

`wall_hold` pakete girdi. Godot'da içe aktarma ve oyunda sınama YAPILMADI. **Önce `--import`:** 13 yeni resim var, içe aktarılmadan oyuncunun katmanları yüklenmez.

Tek kare, döngüsüz, sağa bakar (duvar sağda); sola `set_facing(-1)` ile döner. Kaynak: tutunma videosunun 16. karesi, 13 katman, yeni çizim yok.
Önizleme: `demirci_wall_hold_onizleme.png`, `demirci_wall_hold.gif`. Bilgisayarda birleştirildi, oyundan çekim değil.

## Ölçüler
Birim: dünya (8 kaynak pikseli), köke göre, duvar sağdayken; x sağa, y aşağı artı. Duvar soldaysa x ters çevrilir. Yeniden ölçmek için: `tools/demirci_wall_hold_olc.py`.

| Nokta | x | y |
|---|---|---|
| Kök (gövdenin ayak noktası) | 0 | 0 |
| Duvar yüzü | +7 | – |
| Avuç ortası | +6,1 | −43,1 |
| Avucun duvar yanı | +8,1 (kayaya 1,1 girer) | – |
| Parmak ucu, en sağ / en üst | +9,4 | −47,1 |
| Baş ortası | −2,8 | −34,7 |
| Bel | −4,4 | −20,9 |
| Çizmelerin ortası | −12,3 | −1,8 |
| Çizme tabanı | – | +3,9 (kökün altında) |
| Kılıç ucu | −21,5 | −2,5 |

- **Gövde çarpışma kutusunun gerisinde durur:** ortalama 7,3 birim (baş 2,8, bel 4,4, çizmeler 12,3). Gövdenin %48'i kutunun arka kenarının dışında.
- **El kayaya değiyor mu:** kayanın çizili kenarı yüzden 2,25 birim dışarı ile 2,75 birim içeri arasında oynar. 256 satırın hepsi denendi: sola bakan yüzde el her yükseklikte değer, sağa bakan yüzde yüksekliklerin %2'sinde en çok yarım ekran pikseli aralık kalır.

## Bağlarken
1. Tutunurken görsel kaydırılmaz: `visual.position = Vector2.ZERO`, `facing` duvara doğru.
2. Duvar şartı gövdeye değil ele bakmalı: kökün 41–47 birim üstünde katı yüz yoksa el boşta kalır. Köşenin 36–46 birim yukarıda olduğu yer asılıp çıkmanın alanıdır (`data/player_ledge.tres`).
3. Kökün altında en az 5 birim boşluk olmalı; yoksa çizmeler zemine girer.
4. Oyuncu kayanın önünde çizilmeli (asılıp çıkmadaki gibi).
5. Hasar kutusu (12×28) bugünkü yerinde çizili gövdenin yalnız %28'ini örter; tutunurken duvardan 6 birim uzağa kaydırılırsa %59 olur. Öneri, karar Şef'in.

## Geçişler (baş, birim)
| Geçiş | Yana | Dikey |
|---|---|---|
| `jump_rise` son kare → `wall_hold` | 2,8 (duvardan uzağa) | 1,4 yukarı |
| `jump_fall` ilk kare → `wall_hold` | 3,1 (uzağa) | 0,7 yukarı |
| `jump_fall` son kare → `wall_hold` | 3,4 (uzağa) | 2,9 aşağı |
| `wall_hold` → `jump_rise` ilk kare (kopuş, yön döner) | **3,5 (duvara doğru)** | 0,1 aşağı |

Kopuşta baş 3,5, bel 5,1, çizmeler 13,4 birim duvara doğru atlar, sonra gövde uzaklaşır. Ayakların duvara çekilmesi "itip koptu" gibi okunur. Başın bir karelik geri tepmesi göze batarsa: görsel kopuş yönüne 3,5 birim kaymış başlasın, 60 ms'de sıfıra insin (`ledge_climb`'deki `blend_time` gibi). Denenmedi.

## Kılıç
**Göze batıyor.** Zıplama ve düşmede kılıç kında; tutunurken elde 62 piksellik namlu bir karede belirir, kopuşta bir karede yok olur.

**Öneri: tutunurken iki katmanı gizle.** El yumruk olarak kalır, geçişte beliren bir şey olmaz (önizlemede "kılıç gizli", GIF'te 3. tur).
```gdscript
visual.set_layer_visible(&"sword", false)
visual.set_layer_visible(&"blade", false)
```
- Yalnız duruma girerken ve çıkarken çağrılır, her karede değil. Çıkışta ikisi de `true` olmalı: kopuş, dash, vuruş, darbe, ölüm. Unutulursa vuruşta kılıç görünmez.
- Kalan kusur: yumruğun altı düz kesik (oyun boyunda seçilmiyor) ve beldeki kabza tutunma boyunca yok.
- Kılıç elde kalsın denirse: kopuşta tutunma duruşunun gölgesi (`create_ghost`) 0,1 saniyede sönsün; kılıç birden değil, solarak gider. Denenmedi.

## 2. seçenek: tutununca kısa salınım
Aynı ad, 4 kare, döngüsüz: 50, 60, 110, 100 ms (video 18, 16, 15, 16). Bacaklar duvara doğru bir kez salınır, sonra 1. seçeneğin karesinde durur; avuç üç karede de aynı yerde (1 piksel içinde). Hazır ama pakette değil: `demirci_wall_hold_salinim_katman/`.
Geçmek için: `tools/pack_player_demirci.py` içindeki `HOLD` satırında klasör adını değiştir, betiği proje kökünden çalıştır, `--import`. Kod değişmez.

Sürekli kıpırtı çıkmadı: temiz üç kare var ve 16 ile 18 arasında ekranda çizme 4, kılıç ucu 8 piksel birden atlıyor; bekleme klibinde baş ve kol bir adımda en çok 1 piksel oynuyor. Döngüde tik gibi görünür. 14 ve 17 bulanık, 19–21'in önlüğü video bloğunun kenarında kesik.

## "Güzel his" listesi
| Madde | Sonuç |
|---|---|
| a. Siluet | Kısmen: tek el yukarıda, gölgeden okunur. Gövde 24° yana yatık, uzun durunca "asılı" değil "uzanıyor" gibi |
| b. Üç aşama | Uygulanmaz (duruş) |
| c. Ağırlık | 1. seçenekte karşılamıyor (yakalayınca esneme yok); 2. seçenekte kısmen |
| d. Zamanlama | Oyunda bakılmadı |
| e. Oyunun desteği | Oyunda bakılmadı. Tutunma anında avuçta, kopuşta ayakta toz önerilir |
| f. Tutarlılık | Kısmen: kılıç elde, komşu kliplerde kında |

## Denetim
- 13 katman üst üste gelince kareyle birebir aynı; paketten geri kurulan kare de kaynakla aynı.
- Etiket düzeltmesi: parmak ucunun 19 pikseli gömlek katmanındaydı, ele alındı. Görünen kare değişmedi.
- Paket sınırı büyümedi: `wall_hold` öteki kliplerin sınırı içinde.
- Betikler: `tools/demirci_wall_hold_katman.py`, `_onizleme.py`, `_olc.py`. Etiket resmi: `demirci_wall_hold_etiket.png`.
