class_name BurnSpots
extends Resource
## Tutuşan resimli düşmanda alevlerin oturduğu gövde noktaları: sırt ve bacak çizgisi, her karede. tools/pack_burn_spots.py ölçer.

@export var sheets: Dictionary[String, PackedVector2Array]   ## Sayfanın yolu → kare kare noktalar; (0, 0): o karede yok
@export var sizes: Dictionary[String, PackedFloat32Array]    ## Noktanın alev boyu (1: tam)
@export var mane: Dictionary[String, PackedInt32Array]       ## 1: sırttaki yelenin taban noktası; 0: gövdenin önünde küçük alev


func knows(sprite: Sprite2D) -> bool:
	return sprite.texture != null and sheets.has(sprite.texture.resource_path)


## Karedeki noktalar, sprite'ın kendi düzleminde
func of(sprite: Sprite2D) -> PackedVector2Array:
	var points := sheets[sprite.texture.resource_path]
	var count := points.size() / (sprite.hframes * sprite.vframes)
	return points.slice(sprite.frame * count, (sprite.frame + 1) * count)
