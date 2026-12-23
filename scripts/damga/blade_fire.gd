class_name BladeFire
extends Node2D
## Yanan namlu: kılıç çekiliyken boydan boya alev alır. Alev namludan kopup yükselir; kılıç savrulunca geride kalır ve uzar, ucundan kor damlar.
## Figürün arkasında çizilir: namlunun kendisi (akkor, sword_mark.gdshader) ve kol alevin önündedir. Kındayken yanmaz.

const POSE := preload("res://data/damga/sword_pose.tres")
const SHADER := preload("res://assets/effects/blade_fire.gdshader")
const BLOBS := 112                           ## Gölgelendiricideki dizinin boyu
const FIXED := 9                             ## Namluya yapışık alevler: kütle kılıçtan ayrılmaz
const BEHIND := -1                           ## Çırağın hemen arkası, düşmanların önü
const CATCH_TIME := 0.05                     ## Kından çıkınca alev alması (sn)
const LIFE := 0.3
const DRAG := 3.0
const SWING_BLOBS := 46                      ## Savuruşta yol boyunca kopan alev
const TRAIL_COLOR := Color(1.0, 0.66, 0.2)   ## Yanan kılıcın izi: soğuk mavi alevin içinde sırıtır
const BEAT := 24.0                           ## Akkor namlu saniyede bu kadar tazelenir

var player: Player
var settings: SwordFireSettings
var power: float = 0.0                       ## 0 kında, 1 yanıyor, üstü hazırlık
var _blobs: Array[Blob] = []
var _ends: PackedVector2Array = []           ## Namlunun dibi ve ucu, dünyada
var _debt: float = 0.0
var _drip_debt: float = 0.0
var _clock: float = 0.0
var _beat: int = -1
var _striking: bool = false
var _going: bool = false                     ## Damga çıktı: kalan alev söner
var _embers: WindEmbers = WindEmbers.new()
var _cold: Color                             ## İzin Damgasız rengi
var _material: ShaderMaterial = ShaderMaterial.new()


class Blob:
	var at: Vector2
	var velocity: Vector2
	var age: float = 0.0
	var life: float
	var size: float


func _ready() -> void:
	top_level = true
	z_index = BEHIND
	process_priority = 2                     # animatör kareyi seçtikten sonra
	material = _material
	_material.shader = SHADER
	add_child(_embers)
	var trail := _trail()
	_cold = trail.color
	trail.color = TRAIL_COLOR


func _trail() -> SwordTrail:
	return (player.get_node(^"Effects") as PlayerEffects).trail


## Işık kaynağı olarak namlu: sol, sağ, yükseklik, güç
func fire() -> Vector4:
	var middle := _ends[0].lerp(_ends[1], 0.55)
	return Vector4(middle.x - 3.0, middle.x + 3.0, middle.y + 9.0, minf(power, 1.0) * 0.75)


func put_out() -> void:
	_going = true
	power = 0.0
	_trail().color = _cold
	(player.visual.layer_node(SwordMark.BLADE).material as ShaderMaterial).set_shader_parameter(&"burn", 0.0)


func clear() -> void:
	_blobs.clear()
	_embers.clear()


func _process(delta: float) -> void:
	_clock += delta
	if player.is_on_floor():
		_embers.floor_y = player.global_position.y
	var ends := _blade_now()
	if ends.is_empty():
		power = 0.0
		_ends = ends
	else:
		var wanted := settings.charge_power if player.combat.is_charging() else 1.0
		power = move_toward(power, wanted, delta / CATCH_TIME * wanted)
		_ends = ends
		_shed(delta)
	_swing()
	_age(delta)
	_heat_blade(delta)
	_paint()
	if _going and _blobs.is_empty() and _embers.count() == 0:
		queue_free()


## Namlunun dünyadaki yeri; görünmüyorsa boş
func _blade_now() -> PackedVector2Array:
	var visual := player.visual
	if _going:
		return []
	var ends := POSE.segment(POSE.blade, visual.clip, visual.frame)
	for i in ends.size():
		ends[i] = visual.to_global(ends[i] * Vector2(signf(visual._body.scale.x), 1.0) * visual.pixel_scale)
	return ends


func _shed(delta: float) -> void:
	_debt += settings.blade_rate * power * delta
	while _debt >= 1.0:
		_debt -= 1.0
		var along := WindEmbers.dice.randf()
		_add(_ends[0].lerp(_ends[1], along), Vector2(WindEmbers.dice.randf_range(-7.0, 7.0), -settings.blade_rise * power * WindEmbers.dice.randf_range(0.6, 1.35)), LIFE * WindEmbers.dice.randf_range(0.6, 1.4), settings.blade_size * lerpf(0.75, 1.1, along) * WindEmbers.dice.randf_range(0.7, 1.15))
	_drip_debt += settings.drip_rate * power * delta
	while _drip_debt >= 1.0:
		_drip_debt -= 1.0
		_embers.emit(_ends[0].lerp(_ends[1], WindEmbers.dice.randf_range(0.75, 1.0)), Vector2(WindEmbers.dice.randf_range(-14.0, 14.0), WindEmbers.dice.randf_range(0.0, 30.0)), WindEmbers.dice.randf_range(0.4, 0.8), 0.0, 0.5 if WindEmbers.dice.randf() < 0.4 else 0.25)


## Savuruş anında kılıç bir karede yer değiştirir: alev aradaki yola serilir, kuyruğu daha önce söner
func _swing() -> void:
	var striking := player.combat.phase == PlayerCombat.Phase.ACTIVE and player.combat.move != PlayerCombat.Move.SLAM
	if striking and not _striking and not _ends.is_empty():
		var effects := player.get_node(^"Effects") as PlayerEffects
		var arc := effects.trail.arcs[effects._arc_index()]
		var side := Vector2(player.combat.facing, 1.0) * player.visual.pixel_scale
		for i in SWING_BLOBS:
			var ratio := (i + WindEmbers.dice.randf()) / SWING_BLOBS
			var tip := arc.tip_at(ratio) * side
			var way := (arc.tip_at(minf(ratio + 0.03, 1.0)) - arc.tip_at(minf(ratio + 0.03, 1.0) - 0.03)) * side
			var spot := arc.hilt_at(ratio) * side
			_add(player.visual.global_position + spot.lerp(tip, WindEmbers.dice.randf_range(0.45, 1.05)), way.normalized() * 95.0 + Vector2(0.0, -22.0), LIFE * lerpf(0.45, 1.15, ratio), settings.blade_size * lerpf(0.6, 1.2, ratio))
		for i in 12:
			var ratio := WindEmbers.dice.randf_range(0.35, 1.0)
			var way := (arc.tip_at(ratio) - arc.tip_at(ratio - 0.05)) * side
			_embers.emit(player.visual.global_position + arc.tip_at(ratio) * side, way.normalized() * WindEmbers.dice.randf_range(70.0, 210.0), WindEmbers.dice.randf_range(0.35, 0.8), 0.0, 0.5 if i % 4 == 0 else 0.25)
	_striking = striking


func _add(at: Vector2, velocity: Vector2, life: float, size: float) -> void:
	var blob := Blob.new()
	blob.at = at
	blob.velocity = velocity
	blob.life = life
	blob.size = size
	_blobs.append(blob)
	if _blobs.size() > BLOBS - FIXED:
		_blobs.pop_front()


func _age(delta: float) -> void:
	for blob: Blob in _blobs:
		blob.age += delta
		blob.velocity.x *= exp(-DRAG * delta)
		blob.velocity.y = lerpf(blob.velocity.y, -settings.blade_rise, 1.0 - exp(-DRAG * delta))
		blob.at += blob.velocity * delta
	_blobs = _blobs.filter(func(blob: Blob) -> bool: return blob.age < blob.life)


## Namlunun kendi pikselleri akkor olur; işaretin malzemesine yazılır (SwordMark takar)
func _heat_blade(delta: float) -> void:
	var material := player.visual.layer_node(SwordMark.BLADE).material as ShaderMaterial
	if material == null:
		return
	material.set_shader_parameter(&"burn", minf(power, 1.0))
	material.set_shader_parameter(&"clock", _clock)
	if power > 0.0 and delta > 0.0 and int(_clock * BEAT) != _beat:
		_beat = int(_clock * BEAT)
		player.visual.repaint()


func _paint() -> void:
	var spots: PackedVector4Array = []
	var ways: PackedVector2Array = []
	if power > 0.0:
		for i in FIXED:
			var at := _ends[0].lerp(_ends[1], (i + 0.3) / FIXED)
			spots.append(Vector4(at.x, at.y - 0.6, settings.blade_size * lerpf(0.75, 1.0, i / float(FIXED)), 0.8 * minf(power, 1.0)))
			ways.append((_ends[1] - _ends[0]).normalized() * 1.3)
	for blob: Blob in _blobs:
		var left := 1.0 - blob.age / blob.life
		spots.append(Vector4(blob.at.x, blob.at.y, blob.size * lerpf(0.45, 1.0, left), lerpf(0.3, 0.8, left)))
		ways.append(blob.velocity.normalized() * lerpf(1.7, 2.6, minf(blob.velocity.length() / 100.0, 1.0)))
	visible = not spots.is_empty() and player.visible    # dokunulmazlıkta çırakla birlikte yanıp söner
	spots.resize(BLOBS)
	ways.resize(BLOBS)
	_material.set_shader_parameter(&"spots", spots)
	_material.set_shader_parameter(&"ways", ways)
	_material.set_shader_parameter(&"clock", _clock)
	_material.set_shader_parameter(&"ground", player.global_position.y if player.is_on_floor() else 100000.0)
	_material.set_shader_parameter(&"unit", PixelGrid.fit(self, FlameRow.FINE))
	queue_redraw()


func _draw() -> void:
	var box := Rect2()
	if power > 0.0:
		box = Rect2(_ends[0], Vector2.ZERO).expand(_ends[1])
	for blob: Blob in _blobs:
		box = box.expand(blob.at) if box != Rect2() else Rect2(blob.at, Vector2.ZERO)
	draw_rect(box.grow(settings.blade_size * 2.5 + 3.0), Color.WHITE)
