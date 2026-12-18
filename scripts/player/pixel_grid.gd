class_name PixelGrid
extends RefCounted
## Efektlerin ince piksel ölçüsü. Karakterin pikselleri taban pikselinden (480×270) küçüktür; efekt ona yaklaşsın
## diye yarım taban pikseli istenir, ama ekranda bölünmesin diye en yakın tam ekran pikseline yuvarlanır.


## İstenen boya en yakın, ekranda tam sayı piksel eden boy (dünya birimi)
static func fit(item: CanvasItem, wanted: float) -> float:
	var screen_scale := item.get_viewport().get_final_transform().get_scale().x
	return maxf(roundf(wanted * screen_scale), 1.0) / screen_scale
