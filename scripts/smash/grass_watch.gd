class_name GrassWatch
extends Node
## Ota kimin değdiğini bulur: koşan yatırır, dash ve sıçrayış yolunu sırayla yatırır, kılıç ve koşan domuz biçer.
## Oyuncuyu ve düşmanı yalnız okur. Fizik önceliği 1: o karenin son yerine bakar.

signal cut_grass                             ## Ot biçildi (ses): vuruş başına ve domuzun koşusu başına bir kez

const MOVING := 20.0                         ## Bundan yavaş yürüyen otu yatırmaz (birim/sn)

var player: Player
var field: GrassField
var straws: Straws
var _settings: GrassSettings
var _last_x: float
var _last_wave: float = INF
var _is_new: bool = true                     ## İlk karede eski odanın düşmanı henüz silinmemiştir
var _wake: float = 0.0                       ## Saman teli için biriken yol
var _is_heard: bool = false                  ## Bu vuruşun ot sesi çıktı
var _ploughing: Array[Boar] = []             ## Bu koşusunun sesi çıkmış domuzlar


func setup(who: Player, grass: GrassField, dust: Straws) -> void:
	player = who
	field = grass
	straws = dust
	_settings = grass.settings
	straws.settings = _settings
	_last_x = player.global_position.x
	field.mown.connect(_on_mown)
	player.combat.phase_started.connect(_on_phase_started)


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or field.strips.is_empty() or _is_new:
		_is_new = false
		return
	_follow_player()
	var ploughing: Array[Boar] = []
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		var enemy := node as Enemy
		if enemy.dead or absf(enemy.velocity.x) < MOVING:
			continue
		var boar := enemy as Boar
		if boar and (boar.entering or boar.state == Boar.State.RUN):
			var heard := boar in _ploughing
			if _plough(boar) and not heard:
				heard = true
				cut_grass.emit()
			if heard:
				ploughing.append(boar)
		else:
			_brush(enemy.global_position, enemy.global_position.x, signf(enemy.velocity.x) * _settings.enemy_lean, _settings.step_height)
	_ploughing = ploughing
	if player.combat.phase == PlayerCombat.Phase.ACTIVE and _slice():
		_rustle()


func _follow_player() -> void:
	var foot := player.global_position
	var moved := foot.x - _last_x
	var fast := player.state == Player.State.DASH or player.state == Player.State.LEAP
	if absf(moved) > 60.0:                   # başka yere kondu
		moved = 0.0
	if fast and moved != 0.0:
		_brush(foot, foot.x - moved, signf(moved) * _settings.dash_lean, _settings.leap_height if player.state == Player.State.LEAP else _settings.step_height)
		_trail(foot, moved)
	elif absf(player.velocity.x) > MOVING:
		_brush(foot, foot.x - moved, signf(player.velocity.x) * _settings.run_lean, _settings.step_height)
	if not fast:
		_last_wave = INF
	_last_x = foot.x


## Yoldaki otu gidiş yönüne yatırır
func _brush(foot: Vector2, from_x: float, lean: float, height: float) -> void:
	var strip := _under(foot, height)
	if strip:
		field.press(strip, minf(from_x, foot.x) - _settings.reach, maxf(from_x, foot.x) + _settings.reach, lean)


## Dash'in ardından saman telleri kalkar, arkadaki ova dalgalanır
func _trail(foot: Vector2, moved: float) -> void:
	if absf(foot.x - _last_wave) >= _settings.plain_step:
		_last_wave = foot.x
		get_tree().call_group(Backdrop.GROUP, &"bend_grass", foot, _settings.plain_bend, _settings.plain_time)
	var strip := _under(foot, _settings.leap_height)
	if strip == null:
		return
	var i := strip.cell_at(foot.x)
	if i < 0 or i >= strip.grown.size() or strip.grown[i] <= 0.0:
		return
	_wake += absf(moved) * _settings.straws_per_wake
	while _wake >= 1.0:
		_wake -= 1.0
		straws.fling(Vector2(foot.x - moved, strip.y - 3.0), signf(moved), 0.6, strip.y)


## Bir öbek biçtiyse true
func _plough(boar: Boar) -> bool:
	var strip := _under(boar.global_position, _settings.step_height)
	if strip == null:
		return false
	var x := boar.global_position.x
	field.press(strip, x - 24.0, x + 24.0, boar.facing * _settings.dash_lean)
	return field.mow(strip, x - 18.0, x + 18.0, -boar.facing) > 0


## Kılıcın alanındaki ot; bir öbek biçtiyse true
func _slice() -> bool:
	var size := (player.combat.hitbox_shape.shape as RectangleShape2D).size
	var box := Rect2(player.combat.hitbox.global_position - size / 2.0, size).grow_individual(0.0, 0.0, 0.0, _settings.air_margin if player.combat.move == PlayerCombat.Move.AIR else _settings.blade_margin)
	var count := 0
	for strip: GrassField.Strip in field.strips:
		if box.end.x < strip.left or box.position.x > strip.right() or box.position.y > strip.y or box.end.y < strip.y - GrassField.TALLEST:
			continue
		count += field.mow(strip, box.position.x, box.end.x, player.combat.facing)
	return count > 0


func _on_phase_started(phase: PlayerCombat.Phase, move: PlayerCombat.Move, _index: int) -> void:
	if phase != PlayerCombat.Phase.ACTIVE:
		return
	_is_heard = move == PlayerCombat.Move.SLAM   # çakışın sesleri birbirine göre ayarlı, hışırtı da duyulmaz
	if move not in [PlayerCombat.Move.HEAVY, PlayerCombat.Move.SLAM]:
		return
	var ahead := player.combat.hitbox.position.x if move == PlayerCombat.Move.HEAVY else 0.0
	if field.pound(player.global_position + Vector2(ahead, 0.0)) > 0:
		_rustle()


func _rustle() -> void:
	if not _is_heard:
		_is_heard = true
		cut_grass.emit()


func _on_mown(place: Vector2, direction: float) -> void:
	var strip := _under(place, GrassField.TALLEST)
	var wanted := GrassField.CELL * _settings.straws_per_cut
	for i in int(wanted) + int(randf() < fposmod(wanted, 1.0)):
		straws.fling(place, direction, 1.0, strip.y if strip else place.y)


## foot'un altındaki zeminin otu; height'tan uzaksa null
func _under(foot: Vector2, height: float) -> GrassField.Strip:
	var nearest: GrassField.Strip = null
	for strip: GrassField.Strip in field.strips:
		if foot.x < strip.left or foot.x >= strip.right() or strip.y < foot.y - 2.0 or strip.y > foot.y + height:
			continue
		if nearest == null or strip.y < nearest.y:
			nearest = strip
	return nearest
