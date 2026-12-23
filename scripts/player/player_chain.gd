class_name PlayerChain
extends Node
## Kombo zinciri. Üç kural: dash ve parry kombonun sırasını silmez; dash sürerken basılan vuruş ileri atılarak çıkar;
## dash basışı daha uzun hatırlanır. Oyuncu çağırır. Kapatmak: data/player_chain.tres içinde enabled.

const SIGHT_HEIGHT := 28.0                   ## Öndeki düşmanı arayan alanın boyu
const FLOOR_DROP := 8.0                      ## Zemin ayağın bu kadar altındaysa kenar sayılmaz

@export var rules: ChainRules                ## Boşsa ya da enabled değilse zincir hiçbir şey yapmaz

var _lunging: bool = false                   ## Süren vuruş dash'ten çıktı
var _left: float = 0.0                       ## Atılmanın kalan yolu
var _speed: float = 0.0
var _late_timer: float = 0.0                 ## Dash bittikten sonra atılmanın hâlâ açık olduğu süre

@onready var _player: Player = get_parent() as Player


func is_on() -> bool:
	return rules != null and rules.enabled


func dash_memory() -> float:
	return rules.dash_memory if is_on() else 0.0


func link_time() -> float:
	return rules.link_time if is_on() else 0.0


## Dash ya da parry sürerken sıranın süresi işlemez: bitince baştan sayılır. Geç basışın süresi de burada işler
func tick(delta: float, on_floor: bool) -> void:
	if not is_on():
		return
	var parrying := _player.parry.blocks_attack()
	if _player.state == Player.State.DASH or parrying:
		_player.combat.keep_order(rules.link_time)
	if not on_floor or parrying or _player.movement.wants_jump():
		_late_timer = 0.0                    # zıplayan, düşen ya da parry yapan başka bir işe geçti
	elif _player.state == Player.State.DASH:
		_late_timer = rules.late_time
	elif _player.state == Player.State.MOVE:
		_late_timer -= delta
	else:
		_late_timer = 0.0


## Darbe ve havada dash sırayı siler
func forget_order() -> void:
	if is_on():
		_player.combat.drop_order()


## Son komut geçerlidir: parry'den önce basılmış dash pencereyi sonradan kapatmaz
func forget_dash() -> void:
	if is_on():
		_player.dash.drop_buffer()


## Dash bittiği karede bekleyen vuruş varsa ara vermeden çıkar
func strikes_from_dash(on_floor: bool) -> bool:
	return is_on() and on_floor and _player.combat.wants_attack() and not _player.parry.blocks_attack()


## Her vuruşun başında çağrılır; dash'ten çıkan atılır, az sonra basılan da önünde erişilecek düşman varsa.
## Yol ilk karelere sığar: vuruş resimlerinde ayaklar yerinden oynamaz, sonraki her birim kayma görünür
func begin_strike(from_dash: bool, delta: float) -> void:
	_lunging = from_dash or (_late_timer > 0.0 and _player.combat.move == PlayerCombat.Move.COMBO and _reaches_enemy())
	_late_timer = 0.0
	_left = 0.0
	if _lunging:
		_left = minf(rules.lunge_distance, _room_ahead())
		var time := minf(rules.lunge_time, _player.combat.startup_time() - delta)
		_speed = _left / (maxi(roundi(time / delta), 1) * delta)


## Atılma sürüyor: karakter hâlâ dash duruşunda görünür
func is_gliding() -> bool:
	return _lunging and _left > 0.01


## Vuruş karesi işlendikten sonra: hazırlıkta atılır, vuruşun kendi adımı da düşmanı ve kenarı geçemez
func drive(delta: float) -> void:
	if not _lunging or delta <= 0.0:
		return
	var step := 0.0
	match _player.combat.phase:
		PlayerCombat.Phase.STARTUP:
			step = minf(_speed * delta, _left)
		PlayerCombat.Phase.ACTIVE:
			step = _player.velocity.x * _player.facing * delta
		_:
			_lunging = false
			return
	var room := _room_ahead()
	step = clampf(step, 0.0, room)
	if step > 0.0 and not _floor_at(step):
		step = 0.0
		room = 0.0
	_left = minf(_left - step, room - step)
	_player.velocity.x = _player.facing * step / delta


## Önündeki en yakın düşmana kadar gidilebilecek yol. Gövdesinin içinde durulan düşman da sayılır (yol 0): atılıp içinden çıkmasın
func _room_ahead() -> float:
	return maxf(_nearest_edge(rules.lunge_distance + rules.enemy_gap) - rules.enemy_gap, 0.0)


## Tam atılınca vuruş alanının yetiştiği bir düşman var mı
func _reaches_enemy() -> bool:
	var combat := _player.combat
	return _nearest_edge(rules.lunge_distance + absf(combat.hitbox.position.x) + (combat.hitbox_shape.shape as RectangleShape2D).size.x / 2.0) < INF


## Öndeki en yakın düşmanın kenarına uzaklık (oyuncunun ortasından); reach içinde kimse yoksa INF
func _nearest_edge(reach: float) -> float:
	var combat := _player.combat
	var area := RectangleShape2D.new()
	area.size = Vector2(reach, SIGHT_HEIGHT)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = area
	query.transform = Transform2D(0.0, _player.global_position + Vector2(_player.facing * reach / 2.0, -SIGHT_HEIGHT / 2.0 - 1.0))
	query.collision_mask = combat.hitbox.collision_mask
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var nearest := INF
	var blade := absf(combat.hitbox.position.x) - (combat.hitbox_shape.shape as RectangleShape2D).size.x / 2.0   # vuruş alanı buradan başlar
	for found: Dictionary in _player.get_world_2d().direct_space_state.intersect_shape(query):
		var enemy := found["collider"] as Hurtbox
		if enemy == null or not enemy.active:
			continue
		var gap := (enemy.global_position.x - _player.global_position.x) * _player.facing
		var half := enemy.shape_owner_get_shape(enemy.shape_find_owner(found["shape"]), 0).get_rect().size.x / 2.0
		if gap + half > blade:               # bütünü arkada kalana zaten değmez
			nearest = minf(nearest, gap - half)
	return nearest


## Bu kadar ilerleyince gövdenin ortasının altında zemin var mı
func _floor_at(step: float) -> bool:
	var half := (_player._shape.shape as RectangleShape2D).size.x / 2.0
	return _player.test_move(_player.global_transform.translated(Vector2(_player.facing * (half + step), -1.0)), Vector2(0.0, FLOOR_DROP))
