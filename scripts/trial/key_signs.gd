class_name KeySigns
extends Node2D
## Bozkır denemesi: iki hareketi oynarken öğretir. İlk taşın yanında dash tuşu, sıçrayana dek; kalkan baltada parry tuşu,
## bir kez karşılayana dek: silik durur, inmesine az kala parlar. Öğrenilen bir daha çıkmaz, oda değişse de.

const FONT_SIZE := 7
const TALL := 10.0                           ## Levhanın boyu (birim)
const PAD := 3.5
const ABOVE := 5.0                           ## Levha, yerinin en az bu kadar üstünde ekranda kalır

var rules: FeelRules
var is_shown: bool = true:                   ## Kapatıp açınca iki işaret yeniden öğretir
	set(value):
		is_shown = value
		_has_leapt = false
		_has_parried = false
var _player: Player
var _leap: PlayerLeap
var _has_leapt: bool = false
var _has_parried: bool = false
var _signs: Array[Sign] = []


class Sign:
	var text: String
	var place: Vector2
	var is_bright: bool


func setup(player: Player, with_rules: FeelRules) -> void:
	_player = player
	rules = with_rules
	z_as_relative = false
	z_index = 5
	process_physics_priority = 2
	player.parry.clashed.connect(func(_contact: Vector2, _facing: float, _feel: ParrySettings) -> void: _has_parried = true)


func shown() -> Array[Sign]:
	return _signs


func _physics_process(_delta: float) -> void:
	if _leap == null and _player.leap:
		_leap = _player.leap
		_leap.kicked_off.connect(func() -> void: _has_leapt = true)
	_signs.clear()
	if is_shown and _player.state != Player.State.DEAD:
		if not _has_parried:
			_mark_axe()
		if not _has_leapt and not _is_fighting():
			_mark_stone()
	queue_redraw()


## Yanında düşman varken taş öğretilmez: dövüşte tek işaret baltanınki
func _is_fighting() -> bool:
	return get_tree().get_nodes_in_group(Enemy.GROUP_ALL).any(func(node: Node) -> bool:
		var enemy := node as Enemy
		return not enemy.dead and enemy.global_position.distance_to(_player.global_position) <= rules.quiet_range)


## En yakın taş. Tuş şimdi basılsa fırlatacaksa parlar
func _mark_stone() -> void:
	var nearest: LeapStone = null
	for stone: LeapStone in get_tree().get_nodes_in_group(LeapStone.GROUP):
		var off := stone.global_position - _player.global_position
		if absf(off.x) <= rules.stone_near.x and absf(off.y) <= rules.stone_near.y and (nearest == null or off.length() < nearest.global_position.distance_to(_player.global_position)):
			nearest = stone
	if nearest:
		_add(&"dash", nearest.global_position + rules.stone_sign, _leap != null and _player.state != Player.State.DASH and _leap.is_caught_by(nearest))


## Baltası kalkmış, oyuncuya uzanan en yakın Körmös
func _mark_axe() -> void:
	var soonest := INF
	for kormos: Kormos in get_tree().get_nodes_in_group(Kormos.GROUP):
		var off := _player.global_position - kormos.global_position
		var lifted := kormos.state == Kormos.State.RAISE or kormos.state == Kormos.State.HOLD
		if not kormos.dead and lifted and off.x * kormos.facing > 0.0 and absf(off.x) <= rules.axe_near.x and absf(off.y) <= rules.axe_near.y:
			soonest = minf(soonest, kormos.hit_in())
	if soonest < INF:
		_add(&"parry", _player.global_position + rules.axe_sign, soonest <= rules.axe_bright)


func _add(action: StringName, place: Vector2, is_bright: bool) -> void:
	var mark := Sign.new()
	mark.text = key_name(action)
	mark.place = place
	mark.is_bright = is_bright
	_signs.append(mark)


## Hareketin klavyedeki ilk tuşu; ayar değişirse yazı da değişir
static func key_name(action: StringName) -> String:
	for event: InputEvent in InputMap.action_get_events(action):
		var key := event as InputEventKey
		if key:
			return OS.get_keycode_string(key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode)
	return ""


func _draw() -> void:
	var font := ThemeDB.fallback_font
	for mark: Sign in _signs:
		var wide := font.get_string_size(mark.text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
		var size := Vector2(maxf(wide + PAD * 2.0, TALL + 1.0), TALL)
		var top := get_canvas_transform().affine_inverse().origin.y + ABOVE
		var corner := Vector2(mark.place.x - size.x / 2.0, maxf(mark.place.y - size.y, top)).snappedf(0.25)
		var box := Rect2(corner, size.round())
		if mark.is_bright:
			for ring: int in [2, 1]:
				_plate(box.grow(ring), Color(rules.sign_glow, 0.35 if ring == 2 else 0.7), 2 + ring)
		_plate(Rect2(box.position + Vector2(0.0, 1.0), box.size), Color(rules.sign_dark, 1.0 if mark.is_bright else 0.7), 2)
		_plate(box, rules.sign_light if mark.is_bright else Color(rules.sign_dim, 0.7), 2)
		var base := Vector2(box.get_center().x - wide / 2.0, box.get_center().y + (font.get_ascent(FONT_SIZE) - font.get_descent(FONT_SIZE)) / 2.0)
		draw_string(font, base, mark.text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, rules.sign_dark if mark.is_bright else Color(rules.sign_light, 0.85))


func _plate(box: Rect2, color: Color, corner: int) -> void:
	var plate := StyleBoxFlat.new()
	plate.bg_color = color
	plate.set_corner_radius_all(corner)
	draw_style_box(plate, box)
