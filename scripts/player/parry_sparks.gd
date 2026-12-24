class_name ParrySparks
extends Node2D
## Parry çarpması: değme noktasında küçük parlama, ince kıvılcım yelpazesi ve birkaç sıcak çizgi.
## Duraksamada da akar: oyunun saati yerine gerçek saatle yürür.

const DRAG := 6.0
const FALL := 320.0                  ## Kıvılcımın düşüşü (birim/sn²)
const STREAK_TIME := 0.03            ## Çizginin boyu: son bu kadar sürede gittiği yol
const STREAK_PUSH := 1.5             ## Çizgiler tanelerden hızlı
const TONES: Array[Color] = [Color(1.0, 0.98, 0.9), Color(1.0, 0.86, 0.5), Color(1.0, 0.58, 0.2), Color(0.78, 0.28, 0.1)]

## Açık zeminde seçilsin diye ince koyu kontur ve sıcak çekirdek; saydamsa yok (EffectOutlines)
var outline: Color = Color.TRANSPARENT:
	set(value):
		outline = value
		queue_redraw()
var _clashes: Array[Clash] = []
var _under: bool = false                     ## Kontur turu çiziliyor


class Clash:
	var at: Vector2
	var feel: ParrySettings
	var age: float = 0.0
	var sparks: Array[Spark] = []


class Spark:
	var velocity: Vector2
	var lifetime: float
	var size: float                  ## Birim
	var streak: bool

	func position_at(time: float) -> Vector2:
		return velocity * (1.0 - exp(-DRAG * time)) / DRAG + Vector2(0.0, FALL * time * time / 2.0)


func _ready() -> void:
	top_level = true


func burst(at: Vector2, facing: float, feel: ParrySettings) -> void:
	var clash := Clash.new()
	clash.at = at
	clash.feel = feel
	for i in feel.grain_count + feel.streak_count:
		var spark := Spark.new()
		spark.streak = i >= feel.grain_count
		# Yelpaze: eşit aralıklı, biraz oynak; ortası çırağın üstüne doğru hafif yatık
		var share := (i + randf()) / feel.grain_count if not spark.streak else (i - feel.grain_count + randf()) / feel.streak_count
		var angle := deg_to_rad(lerpf(-feel.spark_spread, feel.spark_spread, share)) - facing * 0.15
		var speed := randf_range(feel.spark_speed.x, feel.spark_speed.y) if not spark.streak else feel.spark_speed.y * STREAK_PUSH * randf_range(0.8, 1.1)
		spark.velocity = Vector2.UP.rotated(angle) * speed
		spark.lifetime = randf_range(feel.spark_lifetime.x, feel.spark_lifetime.y) * (0.6 if spark.streak else 1.0)
		spark.size = 0.25 if spark.streak or i % 3 else 0.5
		clash.sparks.append(spark)
	_clashes.append(clash)
	var tween := create_tween().set_ignore_time_scale(true)
	tween.tween_method(_set_age.bind(clash), 0.0, feel.spark_lifetime.y, feel.spark_lifetime.y)
	tween.tween_callback(_finish.bind(clash))
	queue_redraw()


func clear() -> void:
	_clashes.clear()
	queue_redraw()


func is_playing() -> bool:
	return not _clashes.is_empty()


func _set_age(age: float, clash: Clash) -> void:
	clash.age = age
	queue_redraw()


func _finish(clash: Clash) -> void:
	_clashes.erase(clash)
	queue_redraw()


func _draw() -> void:
	var unit := PixelGrid.fit(self, 0.25)
	if outline.a > 0.0:
		_under = true
		_draw_clashes(unit)
	_under = false
	_draw_clashes(unit)


func _draw_clashes(unit: float) -> void:
	for clash: Clash in _clashes:
		for spark: Spark in clash.sparks:
			if clash.age < spark.lifetime:
				_draw_spark(clash, spark, unit)
		if clash.age < clash.feel.flash_time:
			_draw_flash(clash.at, clash.feel.flash_radius * (1.0 - clash.age / clash.feel.flash_time), unit)


func _dot(rect: Rect2, tone: Color, unit: float) -> void:
	draw_rect(rect.grow(unit) if _under else rect, outline if _under else tone)


func _draw_spark(clash: Clash, spark: Spark, unit: float) -> void:
	var cooled := int(clash.age / spark.lifetime * TONES.size())
	var tone := TONES[clampi(cooled - int(outline.a > 0.0), 0, TONES.size() - 1)]
	var head := clash.at + spark.position_at(clash.age)
	var side := maxf(snappedf(spark.size, unit), unit)
	if not spark.streak:
		_dot(Rect2(head.snapped(Vector2(unit, unit)), Vector2(side, side)), tone, unit)
		return
	var tail := clash.at + spark.position_at(maxf(clash.age - STREAK_TIME, 0.0))
	var steps := maxi(ceili((head - tail).length() / unit), 1)
	for step in steps:
		var share := float(step) / steps
		_dot(Rect2(head.lerp(tail, share).snapped(Vector2(unit, unit)), Vector2(unit, unit)), tone if share < 0.6 else TONES[2], unit)


## Dört kollu küçük yıldız: ortası beyaz, kolları sıcak
func _draw_flash(at: Vector2, radius: float, unit: float) -> void:
	var cells := ceili(radius / unit)
	for y in range(-cells, cells + 1):
		for x in range(-cells, cells + 1):
			var point := Vector2(absf(x), absf(y)) * unit
			# Yıldız eğrisi: |x|^½ + |y|^½ ≤ r^½
			var reach := (sqrt(point.x) + sqrt(point.y)) / sqrt(maxf(radius, unit))
			if reach <= 1.0:
				_dot(Rect2((at + Vector2(x, y) * unit).snapped(Vector2(unit, unit)), Vector2(unit, unit)), TONES[0] if reach < 0.8 else TONES[1], unit)
