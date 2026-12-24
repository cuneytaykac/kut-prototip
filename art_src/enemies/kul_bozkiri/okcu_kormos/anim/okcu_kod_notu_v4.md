# Okçu Körmös: saldırı v4 kod notu (23 Aralık, kredisiz; ONAY BEKLİYOR)

**Durum:** v4 kullanıcının seçimini bekliyor. Kodlama şimdilik v3'le sürer: `okcu_kod_notu.md` ve `saldiri_v3_339/` değişmedi. v4 seçilirse yalnız **saldırı** satırı değişir; bekleme, yürüyüş ve darbe aynı kalır.

Sayılar `okcu_kod_notu_v4.json`'da. Betikler:
- `tools/okcu_oksokme_cevir.py`: ok çekme videosunu 339 ölçeğe çevirir.
- `tools/okcu_saldiri_v4.py`: klibi kurar, GIF'leri ve sayfaları yapar.

## Ne değişti

Okçu artık oku sırtındaki sadaktan çekiyor. v3'ün ilk iki karesi (20, 23) düştü; yerine ok çekme videosunun yedi karesi girdi. Diz çökme ve germe (26–40), atış ve kalkış (66–91) v3'ün kareleri.

Hazırlık yine 800 ms. Toplam saldırı yine 1.500 ms.

## Tuval (öteki kliplerden FARKLI)

- **Saldırı v4:** 595 × 547, kök x **322**, zemin satırı **507**.
- **Öteki klipler** (bekleme, yürüyüş, darbe): 539 × 411, kök 266, zemin 371.

Eski tuval sola 56, yukarı 136 px büyütüldü. Nedeni şu: ok çekerken kol ve ok başın 126 px üstüne çıkıyor (46. kare), oku yaya getirirken ok ucu eski tuvalin 50 px soluna taşıyor (58. kare). Hiçbir kare kesilmedi.

Kök ve zemin her karede aynı; Körmös paketleyicisi gibi kök ve zemini klip başına alan bir paketleyicide yalnız bu iki sayı değişir.

## Kareler

| Dosya | Kaynak | ms | Başlar | Aşama |
|---|---|---|---|---|
| `saldiri_v4_339/00` | ok çekme videosu 10 | 40 | 0 | el yaydan ayrıldı (yay öbür elde) |
| `01` | video 16 | 40 | 40 | sadağa uzanır |
| `02` | video 24 | 90 | 80 | el sadakta (en net an, tutulur) |
| `03` | video 46 | 60 | 170 | oku çeker (kol başın üstünde) |
| `04` | video 52 | 60 | 230 | oku öne getirir |
| `05` | video 58 | 60 | 290 | oku yaya getirir |
| `06` | video 64 | 50 | **350** | ok yayda · **göz yanar** |
| `07` | v3 26 (leke açıldı) | 50 | 400 | diz çöker |
| `08` | v3 29 | 50 | 450 | diz |
| `09` | v3 32 | 50 | 500 | germe |
| `10` | v3 35 | 50 | 550 | germe |
| `11` | v3 40 | 200 | 600 | gerili |
| `12` | v3 66 | 60 | **800** | **atış**: ok kodda çıkar, göz söner |
| `13`–`15` | v3 68, 70, 72 | 3 × 60 | 860 | ceza |
| `16` | v3 76 | 110 | 1.040 | ceza |
| `17`–`21` | v3 79, 81, 87, 89, 91 | 5 × 70 | 1.150 | kalkış; 21 = bekleme 0 |

Hazırlık 800 ms (00–11), atış 60, ceza 290, kalkış 350: toplam 1.500 ms. Saldırı bekleme 0'dan (v3 91) başlar; 00'ın ayakları ve gövdesi onunla aynı yerde.

## Göz ışığı

Resimde yok; ayrı katman, renk geçici turkuaz (çekirdek `#26BEC4`, parlak `#BEFFFA`).
- 350. ms'de, yani atıştan 450 ms önce, `06`'nın başında yanar. Kare sınırına denk gelir.
- Yandığı kareler `06`–`11`. Atışta (`12`) söner.

| Kare | Tuvalde px | Köke göre px | Birim (önde, yukarı) |
|---|---|---|---|
| `06` (video 64, ayakta) | 292, 230 | −30, −277 | 3,8, 34,6 |
| `07` (v3 26) | 269, 279 | −53, −228 | 6,6, 28,5 |
| `08` (v3 29) | 275, 305 | −47, −202 | 5,9, 25,2 |
| `09` (v3 32) | 284, 303 | −38, −204 | 4,8, 25,5 |
| `10` (v3 35) | 297, 295 | −25, −212 | 3,1, 26,5 |
| `11` (v3 40, gerili) | 305, 294 | −17, −213 | 2,1, 26,6 |

10 ve 11 v3 notundaki değerler. Yeni kareler aynı yolla ölçüldü: gözdeki açık pikselin ortası, v3 35'teki kaymayla (−7, −3), göz çukurunun ön ucu. Ölçüm gözle denetlendi.

## Değişmeyenler

- **Ok çıkış noktası:** gerili karede (`11` = v3 40) köke göre (−248, −220): 31 birim önde, 27,5 birim yukarıda. v3'le aynı.
- **Ok efekti, iz, ıslık ve parry kıvılcımı:** `okcu_kod_notu.md`'deki gibi.

## Bilinenler

- **El değiştirme (videonun kendisi):** başta yay soldaki sargılı elde. Bu el yayı bırakıp oku almaya gider (video 7–8), yayı kelepçeli el tutar (`00`–`09`). `10`'da (v3 35) yay yine sargılı elde. İki el değişimi de hareketin içinde kalıyor.
- **32 → 35'te eller yer değiştiriyor** (v3'te de vardı). İki kol bu arada aşağıdan omuz hizasına kalkıyor; koyu kelepçe bandının öbür kola geçmesi bu büyük hareketin içinde kalıyor. Siluette fark yok; yalnız 3 kat büyütmede seçiliyor. Oyunda bakılmadı.
- **Diz çökerken yay bir an iniyor:** `06`'da yay dik ve ok yatay, `07`–`08`'de yay yatık ve ok aşağı bakıyor, `09`'dan sonra yay yine dik. Bu iki kare 100 ms sürüyor.
- **Ok sadaktan ucu yukarıda çıkıyor** (sadaktakilerin tüyü yukarıda). Videonun kendisi; düzeltilmedi. Oyun boyunda seçilmesi zor.
- **Okun gövdesi** videoda kahverengiydi. Parlaklığı korunarak v12'nin soğuk grisine çevrildi; v3'teki ok gibi.
- **v3 26'nın uyluğundaki kahverengi leke** (278 piksel) açıldı. Dokusu kaldı, yalnız parlaklığı üstteki uyluğa yaklaştırıldı (× 1,39). Yeni çizgi eklenmedi.
