# Kaynaklar ve ölçüler

22 Aralık 2026'da toplandı. Kurallar kendi cümlemizle yazıldı; hiçbir depo kurulmadı, kodu kopyalanmadı.

## Ölçüler (1 birim = 1080p'de 4 piksel)
| Ne | Değer |
|---|---|
| Ekran | 480 × 270 birim (1920 × 1080) |
| Çırak | 37 birim; ekranda 147 piksel |
| Zıplama / dash | 48 / 72 birim |
| Basamak | en çok 48 birim |
| Asılıp çıkma | en çok 90 birim |
| Kül Domuzu'nun önünde düzlük | yaklaşık 270 birim |

Sayılar değişebilir; oda çizmeden önce `design/oynanis/tasarim.md` ve oyuncu sahnesinden doğrula.

**Katman hızları (başlangıç önerisi, denenmedi):** gök 0 · dağ 0,05 · uzak 0,1–0,3 · orta 0,5 · zemin 1. Uzak ve orta değerleri SuperTux'ın bölümlerinden.

## Ölçülen iki aday (açık bozkır, açıklık 0–100)
| | Mor | Küllü altın |
|---|---|---|
| Çırak ile arkasının farkı | 18 | 30 |
| Körmös ile arkasının farkı | 12 | 21 |

Altında karakter daha net; morda parlak efekte daha çok yer var, mavi ve mor efektler zorlanır. Renk SEÇİLMEDİ.

## GitHub depoları
| Depo | Alınan | Lisans |
|---|---|---|
| [gamestack](https://github.com/rondorkerin/gamestack) | Oda = tek cümle, öğretme sırası, işaret renginin tek anlamı, tempo. Örnekleri 3B; siper ve üç koridor kuralları bize uymaz | MIT |
| [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) | Zıplama ölçme (0,7 / 0,95), tempo denetimi | Apache-2.0 |
| [LDtk](https://github.com/deepnight/ldtk) | `AutoLayers_7_Biomes.ldtk`: biyom, bölümün bir alanı; çarpışma aynı kalır, görünüş değişir. Bizim dosya da 1.5.3; okuyucumuz karo katmanını okumuyor, ek kod ister | MIT |
| [SuperTux](https://github.com/SuperTux/supertux) | Katman hızları; aynı çizimin ışıkla gece olması. **Yalnız fikir ve ölçü** | GPL-3.0 |
| [Edgar.Godot](https://github.com/RickyYCheng/Edgar.Godot) | Oda grafiği + el yapımı oda; LDtk desteği yok | MIT |
| [Metroidvania-System](https://github.com/KoBeWi/Metroidvania-System) | Kamera sınırı odadan alınır; harita denetimi (dosyaları Şef açmadı) | MIT |
| [GodotPrompter](https://github.com/jame581/GodotPrompter) | `Parallax2D`, kamera bölgesi (dosyaları Şef açmadı) | MIT |
| [Claude-Code-Game-Studios](https://github.com/Donchitos/Claude-Code-Game-Studios) | Bölüm belgesi alanları (dosyaları Şef açmadı) | MIT |

## Yapımcıların anlattıkları
- Bölgeleri yan yana boyama: [Beast Breaker](https://www.gamedeveloper.com/art/how-color-scripting-conveyed-the-emotional-arcs-of-beast-breaker)
- Öncelik sırası, komşu bölgenin rengini değiştirme: [Dead Cells, sanat](https://www.gamedeveloper.com/production/art-design-deep-dive-giving-back-colors-to-cryptic-worlds-in-i-dead-cells-i-)
- El yapımı oda, bölgeye özel dizilim: [Dead Cells, bölüm](https://deepnight.net/tutorial/the-level-design-of-dead-cells-a-hybrid-approach/)
- Bölgeye özgü tehlike ve oda boyu: [Hades](https://kotaku.com/hades-level-design-is-less-random-than-it-seems-1845254545)
- Yalnız renge dayanmayan uyarı: [Xbox kılavuzu 103](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/103) (Şef açmadı)

## Bulunamadı
Dash ve parry'li 2D dövüş için oda kalıbı; Godot + LDtk + Dead Cells tarzı hazır dizici; ideal oda süresi; Hollow Knight, Silksong ve Blasphemous yapımcılarından renk gerekçesi.
