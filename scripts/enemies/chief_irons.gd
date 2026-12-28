class_name ChiefIrons
extends Node2D
## Baş Körmös'ün omuz demirleri: YER TUTUCU görünüş, kodla çizilir (son hâli üretimle yapılacak). İki sade levha omuzda durur;
## vurulunca kenarı parlar ve kıvılcım çıkar, 2. balta karşılanınca kızarır, kopunca levha uçar ve kıymık saçılır.
## Sesleri de burada (eldeki seslerle). Yalnız görüntü ve ses: kararı KormosChief verir.

var _chief: KormosChief
var _rules: ChiefRules
var _clips: Dictionary[Node2D, GuardPieceClip] = {}
var _sparks := ParrySparks.new()
var _shards := IronShards.new()
var _ring := VariedSound.new()
var _tear := VariedSound.new()
var _heat := VariedSound.new()
var _rang: float = 0.0                       ## Artıysa demire vuruldu: kenarı parlak
var _time: float = 0.0


## Kopan levha: uçar, yere düşer, soğur, solar. Dünyada durur; kendini siler
class Piece extends Node2D:
	var rules: ChiefRules
	var size: Vector2
	var velocity: Vector2
	var ground: float
	var heat: float = 1.0
	var age: float = 0.0
	var resting: bool = false
	var spin: float

	func _process(delta: float) -> void:
		if delta <= 0.0:
			return
		age += delta
		heat = maxf(heat - delta / rules.piece_cool, 0.0)
		if not resting:
			velocity.y += rules.piece_gravity * delta
			position += velocity * delta
			rotation += spin * delta
			if position.y >= ground - size.y / 2.0 and velocity.y > 0.0:
				position.y = ground - size.y / 2.0
				resting = velocity.y < 90.0
				velocity = Vector2(velocity.x * 0.4, -velocity.y * 0.3)
				rotation = 0.0 if resting else rotation
		if age > rules.piece_rest + rules.piece_fade:
			queue_free()
			return
		modulate.a = clampf((rules.piece_rest + rules.piece_fade - age) / rules.piece_fade, 0.0, 1.0)
		queue_redraw()

	func _draw() -> void:
		ChiefIrons.draw_plate(self, Vector2.ZERO, size, rules, heat, false)


func _init(chief: KormosChief) -> void:
	_chief = chief
	_rules = chief.rules
	z_index = 1                              # resmin önünde


func _ready() -> void:
	var figure := _chief.visual.figure
	if _rules.shoulders:
		for clip: GuardPieceClip in _rules.shoulders.clips:
			var stand := figure.get_node_or_null(clip.pose) as Node2D
			if stand:
				_clips[stand] = clip
	_ring.variants = _rules.ring_sounds
	_ring.volume_db = _rules.ring_db
	_tear.variants = _rules.tear_sounds
	_tear.volume_db = _rules.tear_db
	_heat.variants = _rules.heat_sounds
	_heat.volume_db = _rules.heat_db
	for node: Node in [_sparks, _shards, _ring, _tear, _heat]:
		add_child(node)
	_chief.iron_rang.connect(_on_rang)
	_chief.iron_torn.connect(_on_torn)
	_chief.heated.connect(_heat.play)


func _process(delta: float) -> void:
	_time += delta
	_rang = maxf(_rang - delta, 0.0)
	queue_redraw()


## Omuzun dünyadaki yeri: görünen klibin o karesindeki ölçü
func shoulder() -> Vector2:
	for stand: Node2D in _clips:
		if stand.visible:
			var points := _clips[stand].shoulders
			if not points.is_empty():
				return stand.to_global(points[clampi((stand.get_node(^"Body") as Sprite2D).frame, 0, points.size() - 1)])
	return _chief.visual.figure.to_global(_rules.rest_spot)


## Demirin sıcaklığı (0 soğuk, 1 kızgın): kızgınken yanıp söner
func glow() -> float:
	if not _chief.is_heated():
		return 0.0
	return 0.78 + 0.22 * sin(TAU * _time / _rules.hot_pulse)


func shown() -> int:
	return 0 if _chief.dead else _chief.irons


func _draw() -> void:
	var count := shown()
	if count == 0:
		return
	var at := to_local(shoulder())
	var back := at + Vector2(-_chief.facing * _rules.back_offset.x, _rules.back_offset.y)
	var hot := glow()
	draw_plate(self, back, _rules.back_size, _rules, hot, _rang > 0.0)      # arkadaki hep durur, öndeki önce kopar
	if count > 1:
		draw_plate(self, at, _rules.plate_size, _rules, hot, _rang > 0.0)


## Sade levha: üstü yuvarlak, üst kenarı açık, altı koyu. heat: 0 soğuk demir, 1 kızgın
static func draw_plate(item: CanvasItem, middle: Vector2, size: Vector2, rules: ChiefRules, heat: float, lit: bool) -> void:
	var unit := PixelGrid.fit(item, 0.5)
	var rows := maxi(roundi(size.y / unit), 2)
	var top := middle.y - size.y / 2.0
	var body := rules.iron_color.lerp(rules.hot_color, heat)
	var edge := rules.iron_edge.lerp(rules.hot_core, heat)
	if lit:
		body = body.lightened(0.35)
		edge = Color.WHITE
	if heat > 0.0:
		item.draw_rect(Rect2(middle - size / 2.0 - Vector2(unit, unit), size + Vector2(unit, unit) * 2.0), Color(rules.hot_color, 0.28 * heat))
	for row in rows:
		var narrow := (2.0 if row == 0 else (1.0 if row == 1 else 0.0)) * unit
		var tone := edge if row == 0 else (body.darkened(0.3) if row == rows - 1 else body)
		item.draw_rect(Rect2(middle.x - size.x / 2.0 + narrow, top + row * unit, size.x - narrow * 2.0, unit), tone)
	item.draw_rect(Rect2(middle.x - unit / 2.0, top + unit * 2.0, unit, unit), edge.darkened(0.15))   # perçin


func _on_rang(hit: HitData) -> void:
	_rang = _rules.ring_flash
	var voice := _ring.play()
	if voice:
		voice.pitch_scale *= _rules.ring_pitch
	if _rules.ring_spark:
		_sparks.burst(shoulder(), -hit.direction, _rules.ring_spark)


func _on_torn(direction: float, left: int) -> void:
	_tear.play()
	var from := shoulder()
	_shards.burst(from, _rules.shard_radius, direction, _chief.global_position.y)
	var piece := Piece.new()
	piece.rules = _rules
	piece.size = _rules.plate_size if left > 0 else _rules.back_size
	piece.velocity = Vector2(direction * _rules.piece_speed.x, -_rules.piece_speed.y)
	piece.spin = _rules.piece_spin * direction
	piece.ground = _chief.global_position.y
	piece.heat = 1.0 if _chief.is_heated() else 0.35
	piece.z_index = _chief.z_index + 1
	_chief.get_parent().add_child(piece)
	piece.global_position = from
