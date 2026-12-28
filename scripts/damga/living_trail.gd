class_name LivingTrail
extends FireTrail
## Yaşayan ateşin izi: yüksek alev, dash'in başından ucuna koşan bir cepheyle kalkar ve uçta kısa bir patlamayla biter.
## Göz FireTrail'deki anda tutuşur ve yakar; alçak ön sıra da o anda yanar. Geciken yalnız arkadaki yüksek kütledir.

signal marked(mark: GroundMark)
signal caught(enemy: Enemy)
signal burst                                 ## Cephe uca vardı
signal died_down                             ## Alevler alçalmaya başladı

const RISE_TIME := 0.06                      ## Cephe geçince gözün tam boya çıkması (sn)
const CREST_TIME := 0.09
const WAITING := 0.35                        ## Cephenin henüz gelmediği yerde ışımanın payı
const BURST_REACH := 13.0                    ## Uçtaki patlamanın yarı eni (birim)
const BURST_EMBERS := 26
const EXTRA_EMBERS := 1.1                    ## Yanan göz başına saniyede, FireTrail'inkinin üstüne

var _live: LivingFireSettings
var _wind: WindEmbers = WindEmbers.new()
var _ground_marks: Dictionary[float, GroundMark] = {}
var _direction: float = 1.0
var _wave_start: float = -1.0                ## İlk göz tutuştuğu an: cephe o zaman yola çıkar
var _burst_age: float = -1.0                 ## Patlamanın anı; eksi: henüz değil
var _burst_x: float = 0.0
var _told: Dictionary[int, bool] = {}
var _told_down: bool = false


func _init() -> void:
	embers.free()
	embers = _wind


func _ready() -> void:
	_live = settings as LivingFireSettings
	super()
	embers.z_index = WindEmbers.BEHIND


func stream(from: Vector2, to: Vector2) -> void:
	super(from, to)
	if to.x != from.x:
		_direction = signf(to.x - from.x)


## Yanan yerler: sol, sağ, zemin, güç
func fires() -> Array[Vector4]:
	var list: Array[Vector4] = []
	for ground: float in _rows:
		var first := -1
		var last := -1
		var total := 0.0
		for i in FlameRow.CELLS:
			if _rows[ground].glow.powers[i] > 0.05:
				first = i if first < 0 else first
				last = i
				total += _rows[ground].glow.powers[i]
		if first >= 0:
			list.append(Vector4(_origin + first * CELL, _origin + (last + 1) * CELL, ground, minf(total / (last - first + 1) * 1.3, 1.3)))
	return list


func _new_row(ground: float) -> Row:
	var row := super(ground)
	var mark := GroundMark.new()
	mark.settings = _live
	mark.cell_size = CELL
	mark.position = Vector2(_origin, ground)
	mark.z_index = SCENERY_Z
	_place_behind_figures(mark)
	_ground_marks[ground] = mark
	_wind.floor_y = ground
	marked.emit(mark)
	return row


## Duman alevin ve düşmanların yelesinin arkasında: ağaçta ilk düşmandan önce durur (yele de zeminle aynı sıradadır).
## Ana oyunda düşmanlar oda düğümündedir; iz de o zaman odaya eklenir.
func _place_behind_figures(mark: GroundMark) -> void:
	var enemies := get_parent().find_children("*", "Enemy", true, false)
	var next: Node = enemies[0] if enemies else self
	next.get_parent().add_child(mark)
	next.get_parent().move_child(mark, next.get_index())


func _physics_process(delta: float) -> void:
	super(delta)
	if _fed and _drops.is_empty() and _burst_age < 0.0 and not _rows.is_empty():   # bütün damlalar düşmeden uç belli değil
		_try_burst()


func _ignite(at: Vector2) -> void:
	super(at)
	if _wave_start < 0.0:
		_wave_start = _age


func _burn(row: Row, ground: float, delta: float) -> bool:
	var burning := super(row, ground, delta)
	var running := 0.0
	for i in FlameRow.CELLS:
		if row.glow.powers[i] <= 0.0:
			continue
		var age := _age - row.born[i]
		var steady := row.glow.powers[i] / _flare(age)
		var passed := minf(age, _age - _wave_at(i))
		running = maxf(running, 1.0 - passed / 0.35)
		var tall := 0.0
		if passed > 0.0:
			tall = steady * clampf(passed / RISE_TIME, 0.0, 1.0) * (_flare(passed) + _live.wave_crest * exp(-pow(passed / CREST_TIME, 2.0)))
		tall = maxf(tall, _burst_at(i) * minf(age / GROW_TIME, 1.0))
		row.back.powers[i] = tall * row.share[i]
		row.glow.powers[i] = maxf(tall, steady * WAITING)
		if is_instance_valid(_ground_marks[ground]):         # yanık odanın düğümündedir: oda silindiyse o da silinmiştir
			_ground_marks[ground].feed(i, steady)
		if steady > 0.2 and WindEmbers.dice.randf() < EXTRA_EMBERS * delta:
			_wind.emit(Vector2(_origin + (i + WindEmbers.dice.randf()) * CELL, ground - WindEmbers.dice.randf_range(6.0, 34.0)), Vector2(WindEmbers.dice.randf_range(-30.0, 30.0), WindEmbers.dice.randf_range(-80.0, -25.0)), WindEmbers.dice.randf_range(0.6, 1.2), 60.0, 0.5)
		if not _told_down and age > settings.burn_time - settings.fade_time:
			_told_down = true
			died_down.emit()
	var surge := clampf(1.0 - (_age - _burst_age) / (_live.burst_time * 1.6), 0.0, 1.0) if _burst_age >= 0.0 else 0.0
	row.back.lean = _direction * _live.wave_lean * (0.3 * surge - clampf(running, 0.0, 1.0) * (1.0 - surge))   # koşarken geriye, uçta ileri savrulur
	return burning


## Cephenin bu göze vardığı an
func _wave_at(cell: int) -> float:
	return _wave_start + absf(_origin + (cell + 0.5) * CELL - _start) / _live.wave_speed


func _burst_at(cell: int) -> float:
	if _burst_age < 0.0:
		return 0.0
	var near := (_origin + (cell + 0.5) * CELL - _burst_x) / BURST_REACH
	var left := 1.0 - (_age - _burst_age) / _live.burst_time
	return _live.burst_power * exp(-near * near) * sqrt(left) if left > 0.0 else 0.0


func _try_burst() -> void:
	var end := -1
	var ground := 0.0
	for y: float in _rows:
		for i in FlameRow.CELLS:
			if _rows[y].born[i] >= 0.0 and (end < 0 or (i - end) * _direction > 0.0):
				end = i
				ground = y
	if end < 0 or _age < _wave_at(end):
		return
	_burst_age = _age
	_burst_x = _origin + (end + 0.5) * CELL - _direction * CELL * 4.0
	for i in BURST_EMBERS:
		var angle := WindEmbers.dice.randf_range(-0.9, 0.9) + _direction * 0.35
		var speed := WindEmbers.dice.randf_range(90.0, 270.0)
		_wind.emit(Vector2(_burst_x + WindEmbers.dice.randf_range(-9.0, 9.0), ground - WindEmbers.dice.randf_range(3.0, 22.0)), Vector2(sin(angle), -cos(angle)) * speed, WindEmbers.dice.randf_range(0.5, 1.1), 0.0, 0.5 if i % 7 == 0 else 0.25)
	burst.emit()


func _touch() -> void:
	super()
	for id: int in _touched:
		if not _told.has(id):
			_told[id] = true
			caught.emit(instance_from_id(id) as Enemy)
