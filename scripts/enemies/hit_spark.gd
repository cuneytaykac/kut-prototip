class_name HitSpark
extends Sprite2D
## Bir kez oynayıp silinen kıvılcım katmanı: yatay dizili kare sayfası. Sahibinden bağımsız: sahibi ölse de biter.
## Oyunun saatiyle yürür: vuruş duraksamasında ilk karesi havada asılı kalır.

var _duration: float = 0.3
var _time: float = 0.0


## corner: sayfa hücresinin sol üstü, ayağa göre (sola bakarken, sayfa pikseli)
static func spawn(host: Node, sheet: Texture2D, frames: int, corner: Vector2, at: Vector2, flip: float, time: float, pixel: float) -> HitSpark:
	var spark := HitSpark.new()
	spark.texture = sheet
	spark.hframes = frames
	spark.centered = false
	spark.offset = corner
	spark.scale = Vector2(flip * pixel, pixel)
	spark._duration = time
	spark.z_index = -1                                     # düşmanın üstünde, çırağın arkasında
	host.add_child(spark)
	spark.global_position = at
	return spark


func _process(delta: float) -> void:
	_time += delta
	if _time >= _duration:
		queue_free()
		return
	frame = mini(int(_time / _duration * hframes), hframes - 1)
