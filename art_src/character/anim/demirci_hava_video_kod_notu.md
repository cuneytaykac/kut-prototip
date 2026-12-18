# Hava vuruşları: kod oturumu için not (18 Aralık 2026)

Klipler paketlendi: `air_attack`, `plunge`, `plunge_land`. Kaynak: `demirci_{air_attack,down_attack,down_land}_katman/`.
Konumlar köke (ayak noktasına) göre, sağa bakarken; y yukarı doğru eksi. Önce taban pikseli (dünya birimi), parantezde kaynak pikseli (8 kaynak = 1 taban).

| Hareket | Süreler (ms) | İsabet karesi | Kılıç ucu | Namlu dibi (siper) | Namlu kutusu x / y |
|---|---|---|---|---|---|
| `air_attack` | 40, 30, **70**, 50, 50, 70 | 2 (70 ms sonra) | 37,4, −34,8 (299, −278) | 23,8, −29,0 (190, −232) | 23,3..37,4 / −35,5..−28,9 |
| `plunge` | 40, 110, 40, sonra kare 3 düşüş boyunca tutulur | yok: kılıç başın arkasında | −21,0, −32,0 (−168, −256) | −8,9, −37,8 (−71, −302) | −21,0..−8,4 / −38,5..−31,8 |
| `plunge_land` | **110**, 60, 60, 60, 80, 120 | 0 (yere değdiği an) | 16,9, 0 (135, 0) | 16,9, −13,1 (135, −105) | 15,5..18,3 / −13,1..0 |

- Havada vuruşta şimdiki 1. vuruş alanı (x 4..28, y −25..−7) kullanılırsa namlu alanın tamamen ÜSTÜNDE kalır. Alan yukarı ve ileri taşınmalı.
- Havada vuruşta 70 ms hazırlık var; 1. vuruşun hazırlığı 50 ms. Aynı süre istenirse 40/30 yerine 30/20 yeter.
- Aşağı vuruşta düşerken isabet isteniyorsa alan gövdenin altına konmalı; namlu orada değil. Asıl isabet çarpış karesinde.
- GIF'teki asılı kalma (190 ms, hız 0) ve düşüş hızı (saniyede 500 birim) varsayımdır; oyunun şimdiki düşüş sınırı 380.
- `plunge_land` son karesinden beklemeye dönüş karesi yok (doğrudan kesilir).
