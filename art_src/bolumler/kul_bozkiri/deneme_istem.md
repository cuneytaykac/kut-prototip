# Kül Bozkırı arka planı: tek deneme resmi

23 Aralık 2026 · **Üretildi, tek çağrı, toplam 110 kredi** (sandbox 4, resim 106). Kullanıcının onayı: "Evet, üretilsin", en çok 110 kredi, Şef üzerinden.

## Sonuç

- Resim: [deneme_v1_ham.png](deneme_v1_ham.png). Kıyas: [kiyas/v1.png](kiyas/v1.png), 480 piksel ve gri: [kiyas/v1_denetim.png](kiyas/v1_denetim.png).
- **Model referansı neredeyse aynen kopyaladı.** Dağ, güneş, ufuk, yol aynı yerde; yasaklı hiçbir şey çıkmadı. Yeni ayrıntı da çıkmadı.
- **Bozdukları:** piksel kenarları yer yer bulandı, kül yığınları kar gibi beyazladı, ot diplerindeki kareler koyulaştı.
- **Görülen iyileşmenin kaynağı referans:** ovanın kara gibi okunması ve karakterlerin ayrılması kodla çizilen referansta zaten vardı.
- **Şef'e önerim:** 1. durağın arka planı kodda kalsın; referanstaki yeni ova koda bedava alınsın.

## Çağrı

| | |
|---|---|
| Model | `bytedance-seedream-5-lite` |
| Ayar | 16:9, 2K, adet 1, tek çağrı, yineleme yok |
| Referans | `deneme_ref.png` (2560×1440, bütünüyle kendi çizimimiz) |
| Yükleme | Sandbox'a resim gitmez: `araclar/ref_yap.py`'nin işaretli parçası ve küçük dağ (`araclar/dag_ref.webp`, 2,3 KB) gider, resim orada aynen çizilir. Piksel md5'i `9637023151f21e28552fdd85cf1ba2b2` olmalı |

## Bedel

Kaynak: `art_src/harcama.md`, 23 Aralık'taki Okçu v11 çağrısı (aynı model, 2K).

| Kalem | Kredi |
|---|---|
| Resim | **106** (liste 212) |
| Referansı çizdirme (sandbox) | 4 |
| **Toplam** | **110; üst sınır 110** |

`estimate_only` hep liste fiyatını (212) söyler. Kalan kredi 116.674, indirimli hak 12.

## Üslup cümlesi

Bundan sonraki bütün bölüm resimlerinde **aynen** kullanılır. Yalnız köşeli ayraçtaki renk parçası bölgeye göre değişir.

> Style: finely detailed 2D pixel art background for a side-view action game, small crisp square pixels of one single size everywhere, no outlines, soft 3 to 4 tone shading in flat clean colour steps, no smooth gradients and no blur, [muted palette of dusty gold, dry straw and cold slate grey], low contrast, hazy air that makes everything paler with distance, one light source only: a low pale sun behind the scene, quiet and solemn mood, neither cheerful nor dark.

## Tam istem

Gönderilen metnin aynısı: [deneme_istem.txt](deneme_istem.txt)

> Repaint the reference image as a finished, richly detailed pixel art background. Keep the composition exactly as in the reference: the same horizon height, the same position, size and outline of the mountain, the same low hills, the same position of the sun, the same winding track, the same light direction. Only add fine detail and real materials inside the existing shapes.
>
> SKY, the upper two thirds: an empty, clean, calm sky. Slate grey-blue at the top, then dusty grey-green, then dusty gold near the horizon, in many fine even steps, with a soft round glow around the sun. No clouds, no light rays, no streaks, no birds, no stars.
>
> MOUNTAIN: one single lonely mountain of dark iron, very far away on the horizon, small in the picture, paler and hazy towards its foot. One deep gap splits it from top to bottom. Two horn-shaped peaks bend towards each other above the gap, one smaller spike stands on each outer slope. The outer slopes are angular, rough, hammered iron; next to the gap the iron once melted and froze again in vertical ridges. Matt and dull, no shine. A small, round, pale, dull sun stands directly behind the upper part of the gap; below it only the pale sky is visible through the gap. No lava, no fire, no snow, no chains, no second mountain.
>
> PLAIN, the lower third: dry steppe grass and drifts of pale ash on solid ground. Dry, dusty, trampled earth covered with countless short tufts of upright, straw-gold grass blades that lean a little to the right; bare patches of dry soil between them; a few low, soft drifts of pale warm-grey ash with grass growing through their edges; a few small stones; one faint old cart track of two thin ruts that winds away towards the mountain. The tufts are clearly readable in front and become smaller, denser and paler with distance until everything melts into pale dust. The plain is calm and low in contrast, nothing on it draws the eye. It is land, not water: no water, no sea, no waves, no reflections, no river, no lake, no beach, no sand dunes. No trees, no flowers.
>
> Style: finely detailed 2D pixel art background for a side-view action game, small crisp square pixels of one single size everywhere, no outlines, soft 3 to 4 tone shading in flat clean colour steps, no smooth gradients and no blur, muted palette of dusty gold, dry straw and cold slate grey, low contrast, hazy air that makes everything paler with distance, one light source only: a low pale sun behind the scene, quiet and solemn mood, neither cheerful nor dark.
>
> The left and right edges of the picture match each other: same heights, same colours.
>
> Nothing else in the picture: no characters, no people, no animals, no buildings, no ruins, no flags, no statues, no ground strip or platform in the foreground, no frame, no border, no text, no letters, no interface.

## Beklenen kusurlar

| Kusur | Önlem | Yine olursa |
|---|---|---|
| Referansı neredeyse aynen kopyalar, kazanç az olur | "Repaint… add fine detail and real materials" | En büyük belirsizlik bu. Kıyasta kazanç görünmüyorsa kodda kalırız |
| Piksel iriliği karışık çıkar | Üslup cümlesinde "one single size" | Küçültmede tek ızgaraya oturur (`katman_plani.md`) |
| Göğe bulut ya da ışık huzmesi koyar | "No clouds, no light rays" | Bulut varsa gök koddan alınır, dağ ve ova kullanılır |
| Renk sıfatını büyütür ("slightly blue" bir keresinde masmavi oldu) | Renk kodu ve "blue tint" yok, yalnız "slate grey" | Palet kodda çekilir |
| Ova denize ya da kumsala benzer | İlk referans denize benziyordu (iri, mavimsi, yatay lekeler). Yenisinde dik ot, toprak yol, taş ve sıcak renkli kül var; istemde su, dalga, yansıma, kumsal yasak | Ova koddan alınır |
| Güneş büyür, sahne tatil kartına döner | "small, pale, dull sun", "neither cheerful nor dark" | Güneş ayrı katman, koddaki konur |
| Dağ kayar ya da büyür | Yerleşim ilk cümlede | 20 pikselden az ise betikte sayı değişir |
| Dağın üstündeki ince demir ipler köprüye döner | Referanstan çıkarıldı, istemde yasak | Kodla geri konur |
| İki kenar tutmaz | Referans yana dönüyor, istemde yazılı | Uzak ova yavaş kaydığı için iki ekranlık odada dönüş gerekmez |

## Gelince bakılacaklar

1. `araclar/katman_ayir.py` ile ayır, `araclar/kiyas.py` ile koddaki hâlin yanına koy.
2. Geçme eşiği: alçak zeminde Körmös ile arkasının açıklık farkı en kötü yerde **17'nin altına inmesin** (oyundaki ufukla koddaki en kötü değer; referansta 32).
3. 480 pikselde ve gride bak. Kötüyse Şef'e öyle yaz; ikinci çağrı yok.
4. Harcama aynı gün `art_src/harcama.md`'ye.
