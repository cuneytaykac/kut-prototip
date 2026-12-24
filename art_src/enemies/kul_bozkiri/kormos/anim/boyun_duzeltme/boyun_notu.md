# Baltalı Körmös: boyundaki beyaz kayma (24 Aralık 2026, kredisiz)

**Neden:** kareler akşam sahnesine boyanırken (`karakter_al.py`) kemik rengi yüze bir elipsle sürülmüş. Elips çenenin altına taşıp boynu ve omzu beyazlatmış; yeri kare kare arandığı için de baştan ayrı kaymış. Katmanlar arasında boşluk ya da kayan parça yok.

**Taranan:** 6 klip, 88 kare (ölüm ayrı resim değil: `hurt` ve `parry_reel` karelerinden çözülür). Hepsinde vardı.

| Klip | Kare | Boyundan, omuzdan alınan piksel (kare başına, çizimde) | Not |
|---|---|---|---|
| idle | 0-11 | 451-572 | kare kare oynayan beyaz yaka |
| walk | 0-23 | 332-367 | omuz üstünde beyaz çizgi |
| settle | 0-7 | 349-394 | |
| attack | 0-13 | 419-942 | en kötüsü balta kalkıkken (2-5) ve yerdeyken (6-10) |
| hurt | 0-3 | 469-561 | |
| parry_reel | 6-25 | 492-861 | sersemlikte omuzda beyaz daire |
| parry_reel | 0-5 | | tersi: yüz hiç boyanmamış, boya başka yere düşmüş; yüz artık boyalı |

Ekrandaki piksel bunun yaklaşık dörtte biri.

**Düzeltme:** `tools/kormos_boyun.py`. Boyasız asıllar (git `e857604`, `parry_tepki/kare`) aynı renk tablosuyla yeniden boyanır; yüz rengi yalnız başın kendi resmindeki yüze iner. Yapıştırma, koyultma, bulanıklık yok.
**Sınama:** ölçü ve saydamlık birebir aynı, kurala uymayan piksel 0.
**Eski resimler:** `onceki/`. Geri almak için altı dosyayı `assets/character/kormos/` içine kopyala.

**Kalan:** çömelirken (vuruş 6, sersemlik 20-23) omuzun tepesinde küçük açık ışık var; gri asılda da var, dokunulmadı. Oyunun içinde bakılmadı.
**Dikkat:** `karakter_al.py` ya da `pack_kormos_anim.py` yeniden çalışırsa kusur geri gelir.
**Kanıt:** `boyun_once_sonra.gif` (oyun boyu ve hızı; altta sert ve sağa dönük), `boyun_oyun_boyu.png`, `boyun_yakin.png`.
