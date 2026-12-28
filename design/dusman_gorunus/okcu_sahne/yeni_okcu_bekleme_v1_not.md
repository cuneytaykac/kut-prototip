# Yeni okçu, bekleme 1 (27 Aralık 2026, GIF)
Kaynak `kaynak/yeni_okcu_bekleme_v1.gif` (640x360, 30 kare, 100 ms). Film `yeni_okcu_bekler_ve_atar.gif`, betik `yeni_okcu_bekle_ve_at.py`.
- İyi: kişi tuttu, ayak hiç kıpırdamıyor (259-339), nefes ve pelerin belli. DÖNGÜ 4-19 (16 kare, 1600 ms): baş ile son arasındaki fark komşu kareler kadar (6,0'a karşı ort. 5,7).
- GIF'in sonu başına bağlanmıyor (pelerin açık kalıyor); 24-29'da yayın alt ucu pelerinin arkasından çıkıyor. İkisi de döngünün dışında, kullanılmıyor.
- Ayaklar BİTİŞİK, atışta AÇIK: atış GIF'inin kendi adım karesi (1) başa ve sona eklendi. Atışın toplam süresi aynı (800+700 ms), germe karelerinin süresi biraz kısaldı.
- **Kullanıcı: "burda nefes alıp vermesi çok, sonuçta sakin sakin devriye atıyor".** 4-19 döngüsünde göğüs çöküyor. SAKİN HÂL: kare 0,1,2,3,3,2,1,0, 180 ms (1440 ms); başı en çok 4, yay eli ~8 kaynak pikseli oynar. Pelerin bu hâlde neredeyse durur. Film `yeni_okcu_devriye_sakin.gif` (üstte ilk, altta sakin), betik `yeni_okcu_devriye_bekleme.py`.
- Oyunda bekleme nerede (koddan): devriyenin ucunda 0,6-1,2 sn (`awareness_settings.gd` rest), iki atış arası 0,3-0,6 sn (`attack_cooldown` 0,3 + `cooldown_spread` 0,3), saldırı sırası beklerken.
- **KARAR: "Evet, sakin olan"** = sakin hâl.
