class_name SmashWatch
extends Node2D
## Kırıp parçalama denemesi, bir oda için: oyuncunun ve koşan domuzun vuruşunu kırılana iletir; parçayı, çatlağı, duraklamayı ve
## sesi başlatır. Oyuncuyu ve düşmanı yalnız okur; bu düğüm yoksa oyunda hiçbir şey kırılmaz.
## Fizik önceliği eksi: perde, oyuncu o karede ilerlemeden kalkar, sıçrayış ona çarpmaz.

signal broke(thing: Node2D, blow: Blow)
signal slam_landed(foot: Vector2)

const BOAR_BOX := Vector2(40, 26)             ## Koşan domuzun ezdiği yer
const BOSS_BOX := Vector2(24, 60)             ## Dalan Aldaçı'nın kırdığı yer: gövdesi
const AHEAD := 6.0                           ## Sıçrayan ve dash atan gövdenin önünde bu kadar yer de kırılır
const DROP := 6.0
const TREAD := 9.0                          ## İnişte kırıntının çıktığı yerin yarı eni
const LANDING := Vector2(20, 12)            ## Gökten inenin ezdiği yer, ayağının dibinde
const SLIVER_LONG := Vector2(14, 34)         ## Kıymığın boyu ve eni, en ufağı ve en irisi (kütük resminin pikseli)
const SLIVER_WIDE := Vector2(3, 6)
const UNDERFOOT := 6.0                      ## Çakış ayağın altındakini de kırar: perdenin tepesine çakılınca

@export var settings: SmashSettings

var player: Player
var ground: RoomGround
var timber := Timber.new()                   ## Odanın tahta yerleri
var soil: PackedColorArray                   ## Zeminin renkleri: çoğu koyu dolgudan, açık renk ovanın önünde seçilmez
var _look: GroundLook
var _chipped: bool = false                   ## Bu savuruş perdeden kıymık kopardı
var _killed: bool = false                    ## Bu çakış birini öldürdü
var _hushed: bool = false
var _is_new: bool = true
var _leap: PlayerLeap

@onready var cracks: GroundCracks = $Cracks
@onready var pieces: SmashPieces = $Pieces
@onready var crumbs: Crumbs = $Crumbs
@onready var sounds: SmashSounds = $Sounds
@onready var knocks: PieceKnocks = $Knocks


func setup(who: Player, room: Node2D, room_ground: RoomGround, look: GroundLook) -> void:
	player = who
	ground = room_ground
	_look = look
	cracks.ground = ground
	cracks.rules = settings
	pieces.ground = ground
	pieces.settings = settings
	crumbs.ground = ground
	knocks.setup(sounds, pieces)
	var body := Crumbs.colors_of(look.body)
	soil = body + body + Crumbs.colors_of(look.top)
	player.combat.phase_started.connect(_on_phase_started)
	player.combat.hit_aimed.connect(_on_hit_aimed)
	player.combat.hit_landed.connect(_on_hit_landed)
	player.combat.slammed.connect(_on_slammed)
	var effects := player.get_node_or_null(^"Effects") as PlayerEffects
	if effects:
		effects.leap_landed.connect(_scatter.bind(settings.touchdown))
	for stone: LeapStone in room.find_children("*", "LeapStone", true, false):
		stone.body.crumbs.ground = ground
		stone.used.connect(_on_stone_used.bind(stone))


## Kırılmamış eşya ve perde
func whole() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for thing: Node in get_tree().get_nodes_in_group(Breakable.GROUP) + get_tree().get_nodes_in_group(CrackedWall.GROUP):
		if not thing.is_queued_for_deletion() and thing.get(&"is_whole"):
			found.append(thing as Node2D)
	return found


func _physics_process(delta: float) -> void:
	if _is_new:                              # eski odanın koşan domuzu henüz silinmemiştir
		_is_new = false
		return
	_listen_to_leap()
	if _hushed and not (player.combat.move == PlayerCombat.Move.SLAM and player.combat.is_attacking()):
		_hush(false)
	_ram_walls(delta)
	_dive_walls(delta)
	var blows := _blows(delta)
	if blows.is_empty():
		return
	for thing: Node2D in whole():
		var box: Rect2 = thing.call(&"box")
		for blow: Blow in blows:
			if blow.box.intersects(box) and (thing is CrackedWall or HitPath.is_clear(get_world_2d(), blow.from, box)):
				_strike(thing, blow)
				break


func _blows(delta: float) -> Array[Blow]:
	var blows: Array[Blow] = []
	if player.state == Player.State.LEAP or player.state == Player.State.DASH:
		var leaping := player.state == Player.State.LEAP
		var towards := player.leap.direction if leaping else player.dash.direction
		blows.append(Blow.create(Blow.Kind.LEAP if leaping else Blow.Kind.DASH, _swept(player, Vector2(14, 30), towards, delta), towards, HitPath.box_of(player)))
	if player.combat.phase == PlayerCombat.Phase.ACTIVE:
		var size := (player.combat.hitbox_shape.shape as RectangleShape2D).size
		var area := Rect2(player.combat.hitbox.global_position - size / 2.0, size)
		if player.combat.move == PlayerCombat.Move.SLAM:
			area.end.y += UNDERFOOT
		blows.append(Blow.create(player.combat.move as Blow.Kind, area, player.combat.facing, HitPath.box_of(player)))
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		var boar := enemy as Boar
		if boar and not boar.dead and (boar.entering or boar.state == Boar.State.RUN):
			blows.append(Blow.create(Blow.Kind.BOAR, _swept(boar, BOAR_BOX, boar.facing, delta), boar.facing, HitPath.box_of(boar)))
		var boss := enemy as Aldaci          # dalışı ve savuruşu önündeki eşyayı dağıtır; domuzunki gibi duraklatmaz
		if boss and boss.is_ramming():
			blows.append(Blow.create(Blow.Kind.BOAR, _swept(boss, BOSS_BOX, boss.facing, delta), boss.facing, HitPath.box_of(boss)))
		elif boss and boss.sweep_box().has_area():
			blows.append(Blow.create(Blow.Kind.BOAR, boss.sweep_box(), boss.facing, HitPath.box_of(boss)))
	return blows


## Hızla gelen domuz barikatı (CrackedWall.boar_breaks) kırar ve çarpmış sayılır; öteki perdelere yalnız toslar
func _ram_walls(delta: float) -> void:
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		var boar := enemy as Boar
		if boar == null or not boar.is_ramming():
			continue
		var box := _swept(boar, BOAR_BOX, boar.facing, delta)
		for node: Node in get_tree().get_nodes_in_group(CrackedWall.GROUP):
			var wall := node as CrackedWall
			if wall.boar_breaks and wall.is_whole and not wall.is_queued_for_deletion() and box.intersects(wall.box()):
				_break_wall(wall, Blow.create(Blow.Kind.BOAR, box, boar.facing, HitPath.box_of(boar)))
				boar.ram()
				break


## Aldaçı'nın dalışı ya da kayışı çatlak perdeye çarparsa perde yıkılır, o da altında kalır (Aldaci.bury)
func _dive_walls(delta: float) -> void:
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		var boss := enemy as Aldaci
		if boss == null or not boss.is_ramming():
			continue
		var box := _swept(boss, BOSS_BOX, boss.facing, delta)
		for node: Node in get_tree().get_nodes_in_group(CrackedWall.GROUP):
			var wall := node as CrackedWall
			if wall.is_whole and not wall.is_queued_for_deletion() and box.intersects(wall.box()):
				_break_wall(wall, Blow.create(Blow.Kind.DIVE, box, boss.facing, HitPath.box_of(boss)))
				boss.bury(wall)
				break


## Gövdenin bu karede geçeceği yer
func _swept(body: CharacterBody2D, size: Vector2, towards: float, delta: float) -> Rect2:
	var box := Rect2(body.global_position - Vector2(size.x / 2.0, size.y), size)
	var next := box
	next.position += body.velocity * delta
	return box.merge(next).expand(Vector2(next.get_center().x + towards * (size.x / 2.0 + AHEAD), next.get_center().y))


# ---------------- Kırılma ----------------

func _strike(thing: Node2D, blow: Blow) -> void:
	var wall := thing as CrackedWall
	if wall == null:
		_break_prop(thing as Breakable, blow)
	elif blow.is_heavy():
		_break_wall(wall, blow)
	elif blow.is_sword() and not _chipped:
		_chipped = true
		chip(wall, blow.box.get_center().y, -blow.direction)


func _break_prop(thing: Breakable, blow: Blow) -> void:
	var box := thing.box()
	var side := blow.side_of(thing.global_position)
	var parts := thing.fall_apart(_many(clampi(roundi(box.get_area() * 0.7 / settings.piece_area), settings.piece_count.x, settings.piece_count.y)), settings.stump)
	var flying: Array[SmashPieces.Piece] = []
	for part: ShardCutter.Cut in parts:
		var place := thing.place_of(part)
		var high := inverse_lerp(box.end.y, box.position.y, place.y)
		var away := side if blow.kind != Blow.Kind.FALL else signf(place.x - blow.box.get_center().x)      # ezilen iki yana saçılır
		flying.append(pieces.throw(part, place, Vector2(away * randf_range(settings.side_speed.x, settings.side_speed.y) * lerpf(0.7, 1.1, high),
				-randf_range(settings.rise_speed.x, settings.rise_speed.y)), thing.piece_scale()))
	for rag: ShardCutter.Cut in thing.cloth():
		var piece := pieces.throw(rag, thing.place_of(rag), Vector2(side * randf_range(30.0, 90.0), -randf_range(20.0, 70.0)), thing.piece_scale())
		piece.weight = 0.22
		piece.spin *= 0.25
	crumbs.burst(settings.puff, box, side, thing.colors())
	sounds.play(thing.sound, sounds.rules.break_db, thing.global_position)
	knocks.choose(flying, thing.piece_sound, sounds.rules.most_knocks)
	if blow.kind != Blow.Kind.BOAR and blow.kind != Blow.Kind.FALL:
		_stagger(thing.global_position, box, side)
	broke.emit(thing, blow)


func _break_wall(wall: CrackedWall, blow: Blow) -> void:
	sounds.play(wall.sound, sounds.rules.break_db, wall.global_position)       # duraklamadan önce başlar
	var side := blow.side_of(wall.global_position)
	var hit_height := wall.global_position.y - clampf(blow.box.get_center().y, wall.box().position.y, wall.global_position.y)
	var flying: Array[SmashPieces.Piece] = []
	for part: ShardCutter.Cut in wall.fall_apart(_many(settings.wall_pieces)):
		var place := wall.place_of(part)
		# Vurulan yere yakın parça hızlı gider, uzaktaki ardından yıkılır
		var near := 1.0 - clampf(absf(wall.global_position.y - hit_height - place.y) / 44.0, 0.0, 0.75)
		flying.append(pieces.throw(part, place, Vector2(side * randf_range(settings.wall_speed.x, settings.wall_speed.y) * near,
				-randf_range(settings.wall_rise.x, settings.wall_rise.y) * near), wall.piece_scale()))
	knocks.choose(flying, wall.piece_sound, sounds.rules.most_wall_knocks)
	crumbs.burst(settings.wall_puff, wall.box(), side, soil)
	_jolt(Vector2(side, 0.0), settings.level.wall_shake, settings.level.wall_shake_time)
	if blow.kind != Blow.Kind.BOAR:          # domuzun kırdığı oyuncuyu duraklatmaz, kimseyi sersemletmez (eşyadaki gibi)
		player.fx.hitstop(settings.level.wall_hitstop, true)
		_stagger(wall.global_position, wall.box(), side)
	broke.emit(wall, blow)


## Perdenin y yüksekliğinden kıymık kopar, away yanına sıçrar; perde kırılmaz
func chip(wall: CrackedWall, y: float, away: float) -> void:
	for part: ShardCutter.Cut in wall.chip(_many(settings.chips), wall.global_position.y - y):
		pieces.throw(part, wall.place_of(part), Vector2(away * randf_range(0.2, 1.0), -randf_range(0.2, 1.0)) * settings.chip_speed, wall.piece_scale())
	sounds.play(SmashSounds.CHIP, sounds.rules.chip_db, wall.global_position)


## Kayanın o yerinden kopan ufak topaklar, away yanına
func throw_lumps(spot: Vector2, count: int, away: float) -> void:
	for part: Array in _ground_parts(spot, _many(count)):
		pieces.throw(part[0], spot, Vector2(away * randf_range(0.2, 1.0), randf_range(-0.8, 0.3)) * settings.chip_speed, Vector2.ONE / _look.pixels_per_unit * 0.6)


## Tahtadan kopan kıymıklar, away yanına
func throw_slivers(wood: Texture2D, spot: Vector2, count: int, away: float) -> void:
	var dice := RandomNumberGenerator.new()
	dice.randomize()
	var edge := Vector2.ONE * SLIVER_LONG.y / 2.0
	for i in _many(count):
		var middle := edge + (wood.get_size() - edge * 2.0).max(Vector2.ZERO) * Vector2(dice.randf(), dice.randf())
		var shape := ShardCutter.sliver(middle, dice.randf_range(SLIVER_LONG.x, SLIVER_LONG.y), dice.randf_range(SLIVER_WIDE.x, SLIVER_WIDE.y), dice)
		for cut: ShardCutter.Cut in ShardCutter.dress([shape], wood, Rect2()):
			pieces.throw(cut, spot + Vector2(away, dice.randf_range(-3.0, 3.0)), Vector2(away * dice.randf_range(0.3, 1.1), dice.randf_range(-1.0, 0.2)) * settings.chip_speed, Vector2.ONE / _look.pixels_per_unit)


## Parçaların gittiği yandaki düşman sersemler, arada duvar varsa sersemlemez; gökten inmekte olan inişini sürdürür
func _stagger(from: Vector2, box: Rect2, side: float) -> void:
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		var enemy := node as Enemy
		var off := enemy.global_position - from
		if enemy.dead or absf(off.y) > settings.stagger_height or off.x * side < -DROP or off.x * side > settings.stagger_range:
			continue
		if enemy.falling_in < INF or not HitPath.is_clear(get_world_2d(), box, HitPath.box_of(enemy.hurtbox)):
			continue
		enemy.shaken(side, settings.stagger_push, settings.stagger_time)


# ---------------- Sıçrayıp çakma ----------------

func _listen_to_leap() -> void:
	if _leap == null and player.leap:
		_leap = player.leap
		_leap.landing.connect(func() -> void: _hush(true))


func _on_phase_started(phase: PlayerCombat.Phase, _move: PlayerCombat.Move, _index: int) -> void:
	if phase == PlayerCombat.Phase.STARTUP:
		_chipped = false
		_killed = false


func _is_leap_slam() -> bool:
	return player.combat.move == PlayerCombat.Move.SLAM and player.leap != null and player.leap.is_landing


## Bu çakışla ölürse parçalanacak
func _on_hit_aimed(target: Hurtbox, _hit: HitData) -> void:
	var enemy := target.get_parent() as Enemy
	if enemy and _is_leap_slam():
		enemy.shatters = _shatter


func _on_hit_landed(_step: AttackStep) -> void:
	if not _is_leap_slam():
		return
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		if not (node as Enemy).dead:
			(node as Enemy).shatters = Callable()


## Duraklama ve sarsıntı, isabetinkinin yerini alır
func _on_slammed(_hit_any: bool) -> void:
	if not _is_leap_slam():
		return
	var foot := player.global_position
	var now := settings.level
	player.fx.hitstop(now.slam_hitstop, true)
	_jolt(Vector2.DOWN, now.slam_shake, now.slam_shake_time)
	cracks.open(foot, settings.crack_reach)
	_throw_ground(foot, _many(settings.ground_pieces))
	_scatter(foot, settings.ring)
	sounds.play_slam(_killed)
	slam_landed.emit(foot)


## O yerin kırıntısının rengi: tahtaysa tahtadan, değilse kayadan
func earth(place: Vector2) -> PackedColorArray:
	var wood := timber.at(place)
	if wood == null and ground.is_plank(place):
		wood = _look.plank_steps[0]
	return Crumbs.colors_of(wood) if wood else soil


## Ayağın dibinden iki yana zeminin kırıntısı ve külü
func _scatter(foot: Vector2, spec: CrumbBurst) -> void:
	crumbs.burst(spec, Rect2(foot.x - TREAD, foot.y - 1.0, TREAD * 2.0, 1.0), 0.0, soil)


## Oyuncuyu fark eden düşman irkilir, basamaktan inen yere basar: ayağının dibinden kırıntı
func kick_up(enemy: Enemy) -> void:
	_scatter(enemy.global_position, settings.startle)


## Basamaktan inip çıkan yere basınca kırıntının sesi de duyulur
func tread(enemy: Enemy) -> void:
	kick_up(enemy)
	sounds.play(SmashSounds.CHIP, sounds.rules.tread_db, enemy.global_position)


## Gökten inen, altındaki eşyayı ezer; çakılarak inen (SlamEntrance) yeri de çatlatır. Çatlak oyuncunun çakışınınkiyle
## aynı sınıra ve kademeye sayılır
func crush(enemy: Enemy) -> void:
	if enemy.falling_in < INF:
		cracks.open(enemy.global_position, settings.landing_reach)
	var under := Rect2(enemy.global_position - Vector2(LANDING.x / 2.0, LANDING.y), LANDING)
	for thing: Node2D in whole():
		if thing is Breakable and under.intersects((thing as Breakable).box()):
			_break_prop(thing as Breakable, Blow.create(Blow.Kind.FALL, under, float(enemy.get(&"facing"))))


## Okçu'nun oku saplandığı kayadan parça koparır; perdedeki ok, perde yıkılınca düşer
func follow_arrow(arrow: Arrow) -> void:
	arrow.stuck.connect(_on_arrow_stuck.bind(arrow))


func _on_arrow_stuck(hit: Dictionary, arrow: Arrow) -> void:
	var spot: Vector2 = hit["position"]
	var normal: Vector2 = hit["normal"]
	var away := normal.x if absf(normal.x) > 0.5 else -arrow.direction
	var wall := hit["collider"] as CrackedWall
	var wood := timber.at(spot - normal) if wall == null else null
	crumbs.burst(settings.arrow_crumbs, Rect2(spot + normal - Vector2.ONE * 1.5, Vector2.ONE * 3.0), away, Crumbs.colors_of(wood) if wood else soil)
	if wood:
		throw_slivers(wood, spot + normal, settings.arrow_chips, away)
		sounds.play(SmashSounds.WOOD, sounds.rules.wood_kick_db, spot)
		return
	if wall == null:
		throw_lumps(spot + normal, settings.arrow_chips, away)
		sounds.play(SmashSounds.CHIP, sounds.rules.chip_db, spot)
		return
	chip(wall, spot.y, away)
	broke.connect(func(thing: Node2D, _blow: Blow) -> void:
		if thing == wall and is_instance_valid(arrow):
			arrow.knock_off())


## Zeminin o yerinden kesilmiş iri ufak parçalar, iki yana
func _throw_ground(foot: Vector2, count: int) -> void:
	for part: Array in _ground_parts(foot, count):
		var cut: ShardCutter.Cut = part[0]
		var place := foot + Vector2(part[1])
		var off := place.x - foot.x
		var light := 1.0 - clampf(cut.area / 900.0, 0.0, 0.4)  # ufağı yükseğe, irisi alçağa
		pieces.throw(cut, Vector2(place.x, foot.y - 1.0 - randf() * 2.0), Vector2(signf(off) * randf_range(settings.ground_side_speed.x, settings.ground_side_speed.y),
				-randf_range(settings.ground_rise_speed.x, settings.ground_rise_speed.y)) * light, Vector2.ONE / _look.pixels_per_unit)


## [parça, ayağa göre yeri]: birkaç iri, çoğu ufak topak; üçte biri açık renkli üst kenardan, kalanı dolgudan
func _ground_parts(foot: Vector2, count: int) -> Array[Array]:
	var parts: Array[Array] = []
	var dice := RandomNumberGenerator.new()
	dice.randomize()
	var unit := _look.pixels_per_unit
	for i in count:
		var source := _look.top if i % 3 == 0 else _look.body
		var radius := dice.randf_range(3.6, 5.6) if i % 4 == 1 else dice.randf_range(1.4, 2.8)
		var off := dice.randf_range(3.0, 13.0) * (1.0 if i % 2 else -1.0)
		var from := Vector2(posmod(roundi((foot.x + off) * unit), source.get_width() - 40) + 20, (radius + 1.0 if i % 3 == 0 else dice.randf_range(5.0, 40.0)) * unit)
		for cut: ShardCutter.Cut in ShardCutter.dress([ShardCutter.lump(from, radius * unit, dice)], source, Rect2()):
			parts.append([cut, Vector2(off, 0.0)])
	return parts


## Enemy.shatters: figürün o anki resmi parçalanıp savrulur, yerde küle döner. Dönen süre dolunca düşman silinir
func _shatter(enemy: Enemy) -> Tween:
	_killed = true
	var body := enemy.corpse()
	var dissolve := enemy.get_node(^"Visual/AshDissolve") as AshDissolve
	var image := dissolve.picture(body)
	var size := Vector2(image.get_size())
	var region := Rect2(Vector2(body.frame_coords) * size, size)
	var side := signf(enemy.global_position.x - player.global_position.x)
	if side == 0.0:
		side = player.facing
	var dice := RandomNumberGenerator.new()
	dice.randomize()
	var worn := body.material as ShaderMaterial
	var bone: Variant = worn.get_shader_parameter(&"cap_bone") if worn else null
	for cut: ShardCutter.Cut in ShardCutter.cut(body.texture, region, image, _many(settings.enemy_pieces), dice, 2):
		var place := body.to_global(body.get_rect().position + cut.middle)
		var high := clampf((enemy.global_position.y - place.y) / 40.0, 0.0, 1.0)
		var piece := pieces.throw(cut, place, Vector2(side * randf_range(settings.enemy_side_speed.x, settings.enemy_side_speed.y) * lerpf(0.6, 1.15, high),
				-randf_range(settings.enemy_rise_speed.x, settings.enemy_rise_speed.y) * lerpf(0.55, 1.0, high)), body.global_transform.get_scale() * Vector2(signf(body.global_transform.determinant()), 1.0))
		piece.is_ash = true
		piece.cap_bone = float(bone) if bone != null else 0.0
		piece.flash = 0.02
	enemy.visible = false
	var wait := enemy.create_tween()
	wait.tween_interval(0.05)
	return wait


func _on_stone_used(stone: LeapStone) -> void:
	for part: Array in _ground_parts(stone.global_position, _many(settings.chips)).slice(0, _many(settings.chips)):
		pieces.throw(part[0], stone.global_position + Vector2(part[1]), Vector2(-player.leap.direction * randf_range(-0.3, 1.0), -randf_range(0.5, 1.4)) * settings.chip_speed, Vector2.ONE / _look.pixels_per_unit * 0.7)


# ---------------- Yardımcı ----------------

func _many(count: int) -> int:
	return roundi(count * settings.level.pieces)


func _jolt(direction: Vector2, strength: float, duration: float) -> void:
	player.fx.still()
	player.fx.jolt(direction, strength, duration, 0.5)


func _hush(on: bool) -> void:
	_hushed = on
	var sword := player.get_node_or_null(^"SwordSounds") as SwordSounds
	if sword:
		sounds.hush(sword, on)
