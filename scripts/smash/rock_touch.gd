class_name RockTouch
extends Node
## Oyuncunun kayaya değdiği yerler: tutunan el, duvarı iten ayak, düşmana inmeyen kılıç. Her dokunuş kayadan kırıntı koparır
## ve kısa bir taş sesi çıkarır; çatlak perdeden kıymık kopar. Yalnız görüntü ve ses: duraklama, geri itme, sarsıntı yoktur.
## Tutunan yumruk kayayı çatlatır, küçük bir dudağı kavrar; el kayınca ya da bırakınca dudak kopar. Çatlak ve kopan taşın oyuğu
## odada kalır (GroundCracks). Eski oyuğa denk gelen yumruk onun sağlam kenarına uzanır: boşluğu tutmaz.
## Kütük duvarda taş yoktur: kıymık kopar, tahta sesi çıkar, yarık kalır; dudak ve oyuk olmaz (Timber).
## Ses sinyalle, kırıntı çizimde yumruk kapanınca ve bacaklar açılınca çıkar.
## Bu kırıntılar öteki kırıntılardan iridir ve karakterlerin önünde uçar: koyu kayanın dibinde, oyuncunun üstüne sıçrarlar.
## Fizik önceliği artı: vuruşun o karedeki isabeti işlenmiş olur.

const TREAD := 9.0                           ## Elin, ayağın ve kılıcın değdiği yerin boyu (birim)
const SAMPLES: Array[float] = [0.0, -0.25, 0.25, -0.45, 0.45]   ## Kılıcın alanında bakılan hizalar: önce ortası
const OPEN_FRAMES := 2                       ## Vuruş alanı bu kadar karedir açık: isabet varsa işlenmiştir
const ENEMY_NEAR := 14.0                     ## Bu kadar yakındaki düşman, savuruş bitmeden vurulabilir: kaya susar
const BITE := 9.0                            ## Kılıç kayaya bu kadar girer: kırıntı yüzden değil, girdiği yerden kopar
const LIT := 0.75                            ## Zeminin bundan parlak renkleri açık sayılır
const SLIP := 1.5                            ## El bu kadar kayınca dudak kopar (birim)
const CRACK_BELOW := 2.0                     ## Çatlak yumruğun ortasından bu kadar aşağıda başlar
const LIP_SOUND := &"parca_tas"              ## Kopan dudak yere düşünce

var _player: Player
var _watch: SmashWatch
var _edges: Vector2
var _is_spent: bool = true                   ## Bu savuruş bir şeye indi ya da kayaya değdi
var _open: int = 0
var _lit: PackedColorArray                   ## Kılıcın kırıntısı: koyu kayanın ve oyuncunun önünde seçilsin
var _stone: PackedColorArray                 ## Elin ve ayağınki: kayanın kendi rengi, beşte biri açık
var _next: Callable                          ## Yumruk kapanınca ya da bacaklar açılınca olacak
var _next_in: int = 0
var _grip_y: float = INF                     ## Yumruğun kapandığı yer; INF: kapalı değil
var _still: int = 0                          ## Kapanmamış el bu kadar adımdır yerinde
var _crack: RockCrack                         ## Tutulan taşın altındaki; kopunca oyuk onun yerinde kalır

@onready var crumbs: Crumbs = $Crumbs
@onready var lip: RockLip = $Lip


func setup(player: Player, watch: SmashWatch, edges: Vector2, look: GroundLook) -> void:
	_player = player
	_watch = watch
	_edges = edges
	_sort_colors(watch.soil, Crumbs.colors_of(look.body))
	crumbs.ground = watch.ground
	lip.setup(look, watch.pieces)
	watch.sounds.prepare(LIP_SOUND)
	player.combat.phase_started.connect(_on_phase_started)
	player.combat.hit_landed.connect(func(_step: AttackStep) -> void: _is_spent = true)
	watch.broke.connect(func(_thing: Node2D, _blow: Blow) -> void: _is_spent = true)
	if player.wall_hold:
		player.wall_hold.gripped.connect(_on_gripped)
		player.wall_hold.scraped.connect(_on_scraped)
		player.wall_hold.kicked.connect(_on_kicked)


# ---------------- Kılıç ----------------

func _on_phase_started(phase: PlayerCombat.Phase, move: PlayerCombat.Move, _index: int) -> void:
	if phase == PlayerCombat.Phase.STARTUP:
		_is_spent = move == PlayerCombat.Move.SLAM
		_open = 0


func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return
	_touch_blade()
	if _player.wall_hold:
		_follow_hand()


func _touch_blade() -> void:
	if _is_spent or _player.combat.phase != PlayerCombat.Phase.ACTIVE:
		return
	_open += 1
	var area := _player.combat.area()
	if _open < OPEN_FRAMES or _may_hit(area):
		return
	var spot := _touched(area)
	if not spot.is_finite():
		return
	_is_spent = true
	var is_heavy := _player.combat.move == PlayerCombat.Move.HEAVY
	var rules := _watch.sounds.rules
	var side := _player.combat.facing
	_crumble(_watch.settings.heavy_blade_crumbs if is_heavy else _watch.settings.blade_crumbs, spot, side, _lit, BITE)
	_splinter(spot, side, _watch.settings.blade_slivers * (2 if is_heavy else 1))
	if _wood(spot, side):
		_watch.sounds.play(SmashSounds.WOOD, rules.heavy_wood_db if is_heavy else rules.wood_db)
	else:
		_watch.sounds.play(SmashSounds.ROCK, rules.heavy_rock_db if is_heavy else rules.rock_db)


## Kılıcın alanı içinde kalan kaya yüzünde, ortasına en yakın nokta; yoksa Vector2.INF
func _touched(area: Rect2) -> Vector2:
	var facing := _player.combat.facing
	var from := _player.global_position.x
	var reach := absf(area.get_center().x + facing * area.size.x / 2.0 - from)
	for share: float in SAMPLES:
		var y := area.get_center().y + area.size.y * share
		var face := RockFace.find(_player.get_world_2d(), Vector2(from, y), facing, reach, _edges)
		if face:
			return Vector2.INF if face.wall is CrackedWall else Vector2(face.x, y)
	return Vector2.INF


func _may_hit(area: Rect2) -> bool:
	return get_tree().get_nodes_in_group(Enemy.GROUP_ALL).any(func(enemy: Enemy) -> bool:
		return not enemy.dead and HitPath.box_of(enemy.hurtbox).intersects(area.grow(ENEMY_NEAR)) and HitPath.is_open(_player, enemy.hurtbox))


# ---------------- El ve ayak ----------------

func _on_gripped(hand: Vector2, side: float, wall: StaticBody2D) -> void:
	_sound_grip(wall, hand, side)
	_reach_stone()
	_wait(_player.wall_hold.settings.touch_steps, _close_fist)


## Çatlak perdede oyuk olmaz: orada yol hep 0
func _reach_stone() -> void:
	var hold := _player.wall_hold
	hold.stretch = _watch.cracks.hollows.way_to_stone(hold.hand(), hold.side) if not hold.wall() is CrackedWall else 0.0


func _on_scraped(hand: Vector2, side: float, _wall: StaticBody2D) -> void:
	for spot: Vector2 in [hand] + _soles(hand):
		_crumble(_player.wall_hold.settings.scrape_crumbs, spot, side, _stone)


func _on_kicked(foot: Vector2, side: float, wall: StaticBody2D) -> void:
	_sound(wall, foot - Vector2(0.0, _player.wall_hold.settings.kick_soles.y), side, SmashSounds.ROCK, _watch.sounds.rules.kick_db, _watch.sounds.rules.wood_kick_db)
	_wait(0 if _player.wall_hold.is_far else _player.wall_hold.settings.touch_steps, _push_off.bind(foot, side, wall))


## Yalnız sonuncusu bekler: kopan oyuncunun yumruğu artık kapanmaz
func _wait(steps: int, what: Callable) -> void:
	_next = what
	_next_in = steps


func _follow_hand() -> void:
	if _next.is_valid():
		if _next_in <= 0:
			var now := _next
			_next = Callable()
			now.call()
		_next_in -= 1
		return
	var hold := _player.wall_hold
	if _player.state != Player.State.WALL:
		_let_go(hold.side, Vector2(8.0, 0.0))
	elif _grip_y < INF and absf(hold.hand().y - _grip_y) > SLIP:
		_let_go(hold.side, Vector2(14.0, 0.0))
		hold.stretch = 0.0
	elif _grip_y == INF:
		_still = _still + 1 if _player.velocity.y == 0.0 else 0
		if _still > hold.settings.touch_steps:   # kayması bitti, yeni yerinden kavradı
			_sound_grip(hold.wall(), hold.hand(), hold.side)
			_reach_stone()
			_close_fist()


func _close_fist() -> void:
	_still = 0
	if _player.state != Player.State.WALL or _player.velocity.y > 0.0:
		return
	var hold := _player.wall_hold
	var hand := hold.hand()
	var fist := hand + Vector2(0.0, hold.stretch)
	_grip_y = hand.y
	_crumble(hold.settings.grip_crumbs, fist, hold.side, _stone)
	for sole: Vector2 in _soles(fist):
		_crumble(hold.settings.sole_dust, sole, hold.side, _stone)
	_splinter(fist, hold.side, _watch.settings.grip_slivers)
	if not hold.wall() is CrackedWall:
		_crack = _watch.cracks.split(hand, hold.side, CRACK_BELOW, hold.settings.crack_length)
		if _crack and not _wood(fist, hold.side):    # çok kez tutunulmuş yerde kaya artık kopmaz
			lip.grow(fist, hold.side, _watch.cracks.hollows)


## Asılıyken iki tabanın duvardaki yeri
func _soles(hand: Vector2) -> Array[Vector2]:
	var rules := _player.wall_hold.settings
	return [hand + Vector2(0.0, rules.hand_height - rules.hold_soles.x), hand + Vector2(0.0, rules.hand_height - rules.hold_soles.y)]


## Bacaklar açıldı: iki taban kayayı ayrı ayrı ufalar, dudak kopar
func _push_off(foot: Vector2, side: float, wall: StaticBody2D) -> void:
	var rules := _player.wall_hold.settings
	_let_go(side, Vector2(randf_range(26.0, 50.0), -randf_range(20.0, 45.0)))
	for height: float in [rules.kick_soles.x, rules.kick_soles.y]:
		var sole := foot + Vector2(0.0, _player.wall_hold.visual_offset().y - height)
		_crumble(rules.kick_crumbs, sole, side, _stone)
		if _wood(sole, side):
			_splinter(sole, side, _watch.settings.kick_slivers)
		elif not wall is CrackedWall:
			_watch.throw_lumps(sole, ceili(_watch.settings.step_chips / 2.0), -side)


## speed.x duvardan uzağa
func _let_go(side: float, speed: Vector2) -> void:
	_grip_y = INF
	if lip.is_out():
		_watch.knocks.choose([lip.break_off(Vector2(-side * speed.x, speed.y))], LIP_SOUND, 1)
		_watch.cracks.dig(_crack, lip.torn)


func _sound_grip(wall: StaticBody2D, hand: Vector2, side: float) -> void:
	_sound(wall, hand, side, SmashSounds.CHIP, _watch.sounds.rules.grip_db, _watch.sounds.rules.wood_grip_db)


func _sound(wall: StaticBody2D, spot: Vector2, side: float, kind: StringName, gain_db: float, wood_db: float) -> void:
	if wall is CrackedWall:
		_watch.chip(wall as CrackedWall, spot.y, -side)
	elif _wood(spot, side):
		_watch.sounds.play(SmashSounds.WOOD, wood_db)
	else:
		_watch.sounds.play(kind, gain_db)


## Duvarın o yüzü tahtaysa resmi, kayaysa null
func _wood(spot: Vector2, side: float) -> Texture2D:
	return _watch.timber.at(spot + Vector2(side, 0.0))


func _splinter(spot: Vector2, side: float, count: int) -> void:
	var wood := _wood(spot, side)
	if wood:
		_watch.throw_slivers(wood, spot, count, -side)


## Tahtada taneler onun renginde. bite 1: kayanın önünde, havada. Daha büyükse kayanın o kadar içinden başlar
func _crumble(spec: CrumbBurst, spot: Vector2, side: float, colors: PackedColorArray, bite: float = 1.0) -> void:
	var left := spot.x - 1.0 if side > 0.0 else spot.x - bite + 1.0
	var wood := _wood(spot, side)
	crumbs.burst(spec, Rect2(left, spot.y - TREAD / 2.0, bite, TREAD), -side, Crumbs.colors_of(wood) if wood else colors)


func _sort_colors(soil: PackedColorArray, rock: PackedColorArray) -> void:
	for color: Color in soil:
		if color.v > LIT:
			_lit.append(color)
	if _lit.is_empty():
		_lit = soil
	_stone = rock + _lit.slice(0, rock.size() / 4)
