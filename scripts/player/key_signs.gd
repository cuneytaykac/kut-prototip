class_name KeySigns
extends Node2D
## İki hareketi oynarken öğreten levhalar. Sıçrama taşında dash tuşu, yalnız basınca gerçekten fırlatacağı yerde, bir kez sıçrayana dek.
## Kalkan baltada, koşan domuzda ve gelen okta parry tuşu: silik durur, isabete az kala parlar. Olağan balta, karşılık baltası, domuz ve ok ayrı
## derstir, öğrenilince çıkmaz; olağan baltanınki her karşılamada küçülüp silikleşir.
## Öğrenilen, oda değişince unutulmaz. Yalnız görüntü.

const FONT_SIZE := 7
const TALL := 10.0                           ## Levhanın boyu (birim)
const PAD := 3.5
const ABOVE := 5.0                           ## Levha, yerinin en az bu kadar üstünde ekranda kalır

@export var player: Player
@export var rules: SignRules

enum Lesson { AXE, ANSWER, CHARGE, ARROW }

var _leap: PlayerLeap
var _has_leapt: bool = false
var _met: Dictionary[Lesson, int] = {}       ## Karşılananlar
var _signs: Array[Sign] = []


class Sign:
	var text: String
	var place: Vector2
	var is_bright: bool
	var size: float
	var strength: float


## Yeni koşu: ikisi de yeniden öğretilir
func start_over() -> void:
	_has_leapt = false
	_met = { Lesson.AXE: 0, Lesson.ANSWER: 0, Lesson.CHARGE: 0, Lesson.ARROW: 0 }


func shown() -> Array[Sign]:
	return _signs


func _ready() -> void:
	top_level = true
	start_over()
	player.ready.connect(func() -> void: player.parry.met.connect(_learn))


func _physics_process(_delta: float) -> void:
	if _leap == null and player.leap:
		_leap = player.leap
		_leap.kicked_off.connect(func() -> void: _has_leapt = true)
	_signs.clear()
	if player.state != Player.State.DEAD:
		_mark_blow()
		if _leap and not _has_leapt and not _is_fighting():
			_mark_stone()
	queue_redraw()


## Yanında düşman varken taş öğretilmez: dövüşte tek işaret baltanınki
func _is_fighting() -> bool:
	return get_tree().get_nodes_in_group(Enemy.GROUP_ALL).any(func(node: Node) -> bool:
		var enemy := node as Enemy
		return not enemy.dead and enemy.global_position.distance_to(player.global_position) <= rules.quiet_range)


## Tuş şimdi basılsa fırlatacak taş
func _mark_stone() -> void:
	if player.state != Player.State.MOVE or not player.dash.is_ready(player.is_on_floor()):
		return
	for stone: LeapStone in get_tree().get_nodes_in_group(LeapStone.GROUP):
		if _leap.is_caught_by(stone):
			_add(&"dash", stone.global_position + rules.stone_place, true)
			return


## Karşılanabilir hamlelerden, dersi bitmemiş olanların en önce ineni
func _mark_blow() -> void:
	var soonest := INF
	var taught := Lesson.AXE
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		var enemy := node as Enemy
		var lesson := lesson_of(enemy)
		if enemy.dead or enemy.falling_in < INF or lesson < 0 or _met[lesson] >= _lessons(lesson) or enemy.hit_in() >= soonest or not _is_aimed(enemy):
			continue
		soonest = enemy.hit_in()
		taught = lesson as Lesson
	if soonest < INF:
		_add(&"parry", player.global_position + rules.place, soonest <= rules.bright, _met[taught] if taught == Lesson.AXE else 0)


## Şu anki hamlesinin dersi, ya da -1: öğretilmeyen hamle (gökten iniş) ya da düşman
static func lesson_of(enemy: Enemy) -> int:
	var kormos := enemy as Kormos
	if kormos:
		if kormos.state < Kormos.State.RAISE or kormos.state > Kormos.State.STRIKE:
			return -1
		return Lesson.ANSWER if kormos.is_answering else Lesson.AXE
	if enemy is Boar:
		return Lesson.CHARGE
	return Lesson.ARROW if enemy is KormosArcher and not (enemy as KormosArcher).is_landing() else -1


func _lessons(lesson: Lesson) -> int:
	match lesson:
		Lesson.ANSWER:
			return rules.answer_lessons
		Lesson.CHARGE:
			return rules.charge_lessons
		Lesson.ARROW:
			return rules.arrow_lessons
	return rules.axe_lessons


## Hamle oyuncuya mı geliyor. Okun yolunu Okçu kendisi hesaplar (hit_in)
func _is_aimed(enemy: Enemy) -> bool:
	var off := player.global_position - enemy.global_position
	var kormos := enemy as Kormos
	if kormos:
		var lifted := kormos.state == Kormos.State.RAISE or kormos.state == Kormos.State.HOLD
		return lifted and off.x * kormos.facing > 0.0 and absf(off.x) <= rules.axe_near and absf(off.y) <= rules.level
	return enemy is KormosArcher or absf(off.y) <= rules.level


func _learn(enemy: Enemy) -> void:
	var lesson := lesson_of(enemy)
	if lesson >= 0:
		_met[lesson] += 1


func _add(action: StringName, place: Vector2, is_bright: bool, lessons: int = 0) -> void:
	var mark := Sign.new()
	mark.text = key_name(action)
	mark.place = place
	mark.is_bright = is_bright
	mark.size = 1.0 - rules.shrink * lessons
	mark.strength = 1.0 - rules.fade * lessons
	_signs.append(mark)


## Hareketin klavyedeki ilk tuşu; ayar değişirse yazı da değişir
static func key_name(action: StringName) -> String:
	for event: InputEvent in InputMap.action_get_events(action):
		var key := event as InputEventKey
		if key:
			return OS.get_keycode_string(key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode)
	return ""


func _draw() -> void:
	for mark: Sign in _signs:
		_draw_sign(mark)


## Levha, alt ortasının çevresinde küçülür
func _draw_sign(mark: Sign) -> void:
	var font := ThemeDB.fallback_font
	var wide := font.get_string_size(mark.text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	var size := Vector2(maxf(wide + PAD * 2.0, TALL + 1.0), TALL).round()
	var top := get_canvas_transform().affine_inverse().origin.y + ABOVE + TALL
	draw_set_transform(Vector2(mark.place.x, maxf(mark.place.y, top)).snappedf(0.25), 0.0, Vector2.ONE * mark.size)
	var box := Rect2(-size.x / 2.0, -size.y, size.x, size.y)
	var see := func(color: Color, share: float = 1.0) -> Color: return Color(color, share * mark.strength)
	if mark.is_bright:
		for ring: int in [2, 1]:
			_plate(box.grow(ring), see.call(rules.glow, 0.35 if ring == 2 else 0.7), 2 + ring)
	_plate(Rect2(box.position + Vector2(0.0, 1.0), box.size), see.call(rules.dark, 1.0 if mark.is_bright else 0.7), 2)
	_plate(box, see.call(rules.light) if mark.is_bright else see.call(rules.dim, 0.7), 2)
	var base := Vector2(-wide / 2.0, box.get_center().y + (font.get_ascent(FONT_SIZE) - font.get_descent(FONT_SIZE)) / 2.0)
	draw_string(font, base, mark.text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, see.call(rules.dark) if mark.is_bright else see.call(rules.light, 0.85))


func _plate(box: Rect2, color: Color, corner: int) -> void:
	var plate := StyleBoxFlat.new()
	plate.bg_color = color
	plate.set_corner_radius_all(corner)
	draw_style_box(plate, box)
