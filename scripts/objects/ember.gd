class_name Ember
extends Area2D
## Köz: yerde yanan küçük ateş, Od Ana'nın küçük ateşi (tasarim.md: "Dokununca 2 can verir, sonra söner; koşuda 1–2 tane").
## Canı eksik oyuncu değince can verir ve söner. Canı tam olana dokunmaz: yanmaya devam eder, boşa gitmez.
## Bir koşuda odalardan en çok EmberRules.max_per_run köz yanık gelir; fazlası sönük gelir. Aynı köz odaya dönünce bıraktığı hâlde bulunur.
## always_lit işaretli köz (mezar, boss alanı) bu sayıma girmez ve hep yanık gelir; can verince o da söner ve o koşuda sönük kalır.
## Koşu, sahne değişince kendiliğinden baştan sayılır; aynı sahnede yeni koşu başlatan Ember.start_run() çağırır.
## LDtk varlığı: Ember; tek alanı AlwaysLit (bool, boşsa false). Görünüşü yer tutucu, kodla çizilir; sesi yok.

signal given(ember: Ember)                   ## Can verdi

const PLAYER_LAYER := 2
const HALF_BODY := 8.0                       ## Oyuncunun gövdesinin yarı eni

static var _seen: Dictionary[String, bool] = {}   ## Bu koşuda yanık gelen közler: anahtarı → can verdi mi
static var _spent: Dictionary[String, bool] = {}  ## Hep yanık közlerden bu koşuda can verenler
static var _scene: int = 0                        ## Sayımın ait olduğu sahne

@export var rules: EmberRules
@export var always_lit: bool = false         ## LDtk alanı AlwaysLit: koşu sayımına girmez, hep yanık gelir

var is_lit: bool = true
var _age: float = 0.0
var _out_for: float = -1.0                   ## Eksi: yanıyor; değilse söneli geçen süre
var _dice := RandomNumberGenerator.new()     ## Kendi zarı: oyunun rastgeleliğini kaydırmaz


## Yeni koşu: közler yeniden sayılır
static func start_run() -> void:
	_seen.clear()
	_spent.clear()


## Bu koşuda sayıya girip yanık gelen köz (always_lit olanlar sayılmaz)
static func lit_this_run() -> int:
	return _seen.size()


func _ready() -> void:
	collision_layer = 0
	collision_mask = PLAYER_LAYER
	monitorable = false
	var shape := RectangleShape2D.new()
	shape.size = rules.reach
	var box := CollisionShape2D.new()
	box.shape = shape
	box.position = Vector2(0.0, -rules.reach.y / 2.0)
	add_child(box)
	_dice.seed = hash(key())
	var scene := get_tree().current_scene
	var now := scene.get_instance_id() if scene else 0
	if now != _scene:
		_scene = now
		start_run()
	if always_lit:
		is_lit = not _spent.has(key())
	elif _seen.has(key()):
		is_lit = not _seen[key()]
	elif _seen.size() < rules.max_per_run:
		_seen[key()] = false
	else:
		is_lit = false
	if not is_lit:
		_out_for = rules.die_time + rules.smoke_time


## Odası ve yeri: aynı köz odaya dönünce tanınır. Bozkırın odalarında odanın LDtk adı (yeniden kurulan odanın düğüm adı değişir);
## başka yerde annesinin adı
func key() -> String:
	var room := String(get_parent().name) if get_parent() else ""
	var host := get_parent()
	while host and not host is SteppeTrial:
		host = host.get_parent()
	if host:
		var trial := host as SteppeTrial
		room = trial.loader.level_id(trial.current_index)
	return "%s|%d|%d" % [room, roundi(position.x), roundi(position.y)]


func _physics_process(_delta: float) -> void:
	if not is_lit:
		return
	for body: Node2D in get_overlapping_bodies():
		var player := body as Player
		if player and player.state != Player.State.DEAD and not player.health.is_full() and _is_here(player):
			_give(player)
			return


## Oda yeniden kurulurken oyuncu başka yere konur; alan bir kare eski yerini görebilir. Gerçekten buradaysa verir
func _is_here(player: Player) -> bool:
	var off := player.global_position - global_position
	return absf(off.x) <= rules.reach.x / 2.0 + HALF_BODY and absf(off.y) <= rules.reach.y


func _process(delta: float) -> void:
	_age += delta
	if _out_for >= 0.0:
		_out_for += delta
	if is_lit or _out_for < rules.die_time + rules.smoke_time:
		queue_redraw()


func _give(player: Player) -> void:
	is_lit = false
	_out_for = 0.0
	if always_lit:
		_spent[key()] = true
	elif _seen.has(key()):
		_seen[key()] = true
	player.heal(rules.heal)
	given.emit(self)


func _draw() -> void:
	var unit := PixelGrid.fit(self, 0.5)
	var half := rules.bed / 2.0
	var fire := 1.0 if is_lit else clampf(1.0 - _out_for / rules.die_time, 0.0, 1.0)
	if fire > 0.0:
		draw_rect(Rect2(-half - 6.0, -rules.flame_height.y - 6.0, rules.bed + 12.0, rules.flame_height.y + 6.0), Color(rules.flame_color, rules.halo * fire))
	# Kor yatağı: sönünce kararır
	draw_rect(Rect2(-half, -unit * 3.0, rules.bed, unit * 3.0), rules.coal_color)
	draw_rect(Rect2(-half + unit, -unit * 4.0, rules.bed - unit * 2.0, unit), rules.coal_color.lightened(0.08))
	if fire > 0.0:
		for i in 5:
			var x := -half + unit * 2.0 + (rules.bed - unit * 4.0) * i / 4.0
			var lit := 0.5 + 0.5 * sin(_age * 7.0 + i * 2.1)
			draw_rect(Rect2(x - unit / 2.0, -unit * 3.0, unit, unit), Color(rules.ember_color.lerp(rules.core_color, lit * 0.5), fire))
		var beat := floorf(_age / rules.flicker)
		for i in 3:
			_dice.seed = hash(key()) + int(beat) * 7 + i
			var tall := lerpf(rules.flame_height.x, rules.flame_height.y, _dice.randf()) * (1.0 if i == 1 else 0.7) * fire
			var x := (i - 1) * rules.bed * 0.27 + _dice.randf_range(-unit, unit)
			_flame(Vector2(x, -unit * 3.0), tall, unit)
	elif _out_for < rules.die_time + rules.smoke_time:
		var share := (_out_for - rules.die_time) / rules.smoke_time
		for i in 3:
			var rise := share * 22.0 + i * 5.0
			var sway := sin(_age * 3.0 + i) * 2.0
			draw_rect(Rect2(sway - unit, -unit * 4.0 - rise, unit * 2.0, unit * 2.0), Color(rules.smoke_color, rules.smoke_color.a * (1.0 - share)))


## Sivri alev: aşağıdan yukarı daralır, ortası açık
func _flame(foot: Vector2, tall: float, unit: float) -> void:
	var rows := maxi(roundi(tall / unit), 1)
	for row in rows:
		var share := float(row) / rows
		var wide := maxf(roundf((1.0 - share) * 5.0), 1.0) * unit
		var tone := rules.flame_color.lerp(rules.ember_color, share)
		draw_rect(Rect2(foot.x - wide / 2.0, foot.y - (row + 1) * unit, wide, unit), tone)
		if share < 0.45 and wide > unit * 2.0:
			draw_rect(Rect2(foot.x - unit / 2.0, foot.y - (row + 1) * unit, unit, unit), rules.core_color)
