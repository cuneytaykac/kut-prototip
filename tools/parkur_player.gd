class_name ParkurPlayer
extends FlawedPlayer
## Parkur odalarını baştan sona geçen oynatıcı: yolu adım adım bilir, dövüşte FlawedPlayer gibi davranır.
## Film (demo_parkur) ve "çıkışa varılır" denetimi (check_steppe) kullanır.
## Adımlar: ["go", x], ["jump", kalkış x, iniş x], ["leap", taş sırası, yön, sonraki taşlar...], ["boar", taş sırası], ["fight", uzaklık],
## ["shaft", ilk tutunulan duvarın yüzü, yanı, tepenin y'si]: iki duvarın arasında duvardan duvara tırmanır

const STONES: Array[Array] = [
	[["leap", 0, 1], ["fight", 200], ["go", 500], ["fight", 260], ["leap", 1, 1], ["boar", 2], ["fight", 260], ["go", 960]],
	[["leap", 0, 1, 1], ["fight", 60], ["leap", 2, 1], ["fight", 130], ["go", 700], ["fight", 200], ["go", 835], ["jump", 835, 866], ["fight", 130], ["go", 960]],
	[["jump", 64, 104], ["leap", 0, 1], ["fight", 120], ["jump", 290, 322], ["fight", 310], ["jump", 594, 624], ["jump", 632, 712], ["jump", 702, 646],
		["leap", 1, -1], ["fight", 100], ["jump", 486, 434], ["jump", 438, 494], ["leap", 2, 1], ["fight", 150], ["go", 780], ["fight", 260], ["go", 960]],
]
## Taşlara dokunmadan: perdenin üstünden aşar
const PLAIN: Array[Array] = [
	[["go", 254], ["jump", 254, 292], ["go", 620], ["jump", 624, 647], ["jump", 647, 700], ["go", 960]],
	[["go", 385], ["jump", 385, 416], ["go", 560], ["jump", 562, 594], ["jump", 596, 646], ["go", 835], ["jump", 835, 866], ["go", 960]],
	[["jump", 64, 104], ["go", 225], ["jump", 225, 262], ["jump", 290, 322], ["go", 590], ["jump", 594, 624], ["jump", 632, 712], ["jump", 702, 646], ["jump", 614, 546],
		["jump", 534, 484], ["jump", 486, 434], ["jump", 438, 494], ["jump", 520, 592], ["jump", 596, 646], ["go", 960]],
]
## 3. oda, ikinci yol: sahanlığın altındaki tünelden bacaya girer, duvardan duvara tepeye, son dövüşün arkasına çıkar
const SHAFT: Array = [["jump", 64, 104], ["leap", 0, 1], ["fight", 120], ["jump", 290, 322], ["fight", 310], ["jump", 594, 624], ["shaft", 848, 1, 144], ["fight", 260], ["go", 960]]
## 2. oda, yerden dövüşerek: dereye iner, direkten Okçu'nun basamağına tırmanır, perdeyi aşar
const CREEK: Array = [["go", 230], ["fight", 200], ["go", 385], ["jump", 385, 416], ["jump", 426, 470], ["fight", 60], ["jump", 506, 590], ["jump", 596, 646],
	["fight", 130], ["go", 700], ["fight", 200], ["go", 835], ["jump", 835, 866], ["fight", 130], ["go", 960]]
## 3. odada vurulup aşağı düşen nereden sürdürür: [bastığı yer, STONES'un kaçıncı adımı, ondan önce yapacağı]
const CLIMB_BACK: Array[Array] = [
	[Rect2(0, 508, 80, 8), 0], [Rect2(128, 508, 112, 8), 3, ["jump", 225, 262]], [Rect2(240, 444, 64, 8), 3], [Rect2(304, 380, 544, 8), 5], [Rect2(608, 348, 32, 8), 6], [Rect2(688, 316, 64, 8), 7], [Rect2(592, 252, 64, 8), 8],
	[Rect2(528, 268, 32, 8), 10, ["jump", 534, 484]], [Rect2(432, 252, 64, 8), 10], [Rect2(384, 188, 64, 8), 11],
]
const SHARED := 5                            ## CLIMB_BACK'in bu kadar adımı baca yolunda da aynı
const PATIENCE := 8.0                        ## Bir adım bu kadar sürede bitmezse takıldı (sn); dövüş sayılmaz
const LANDING := Rect2(680, 316, 72, 8)      ## Tünelin üstündeki sahanlık
const WALL_STAND := 18.0                     ## Bacada ilk zıplayış, duvarın bu kadar önünden

var steps: Array = []
var _route: Array = []                       ## İzlenen yolun tamamı
var falls: int = 0                           ## Vurulup alt basamağa düştü, yeniden tırmandı
var grip_wait := Vector2(0.07, 0.15)         ## Duvara tutununca zıplamaya basana dek (sn)
var slip_share := 0.0                        ## Duvarda yanlış tuşa basıp düşme payı (acemi)
var slips: int = 0
var _held: float = 0.0                       ## Bu tutunuşta geçen süre
var _wall_wait: float = 0.0
var _slipping: float = 0.0
var stuck_at: String = ""
var _begun: bool = false
var _flown: bool = false
var _time: float = 0.0
var _chain: Array = []
var _calm: float = 0.0


func follow(route: Array) -> void:
	_route = route
	steps = route.duplicate(true)
	_begin_next()


func _physics_process(delta: float) -> void:
	_time += delta
	if not steps.is_empty() and steps[0][0] != "fight" and _time > PATIENCE:
		stuck_at = "%s, oyuncu %s" % [steps[0], world.player.global_position.round()]
		steps.clear()
	super(delta)


## Yalnız yerdeyken savunur: havada dash yolu bozar. Taşın yanında domuzu parry'lemez, üstünden atlar
func _nearest_danger(player: Player) -> Enemy:
	if not player.is_on_floor() or player.state == Player.State.LEAP:
		return null
	var danger := super(player)
	var waits: bool = not steps.is_empty() and steps[0][0] == "boar"
	return null if waits and danger is Boar else danger


func _act(player: Player, enemies: Array[Enemy]) -> void:
	_climb_back(player)
	if steps.is_empty():
		_go(0.0)
		return
	var step: Array = steps[0]
	match step[0]:
		"go":
			_walk(player, step[1])
			_hop(player)
			if absf(player.global_position.x - step[1]) < 4.0 and player.is_on_floor():
				_finish_step()
		"jump":
			_jump_over(player, step[1], step[2])
		"leap":
			if _stone(step[1]) == null:
				_finish_step()               # sıçrama nesnesi yok (kırıldı ya da oda değişti): adım atlanır
			else:
				_leap(player, _stone(step[1]), float(step[2]), step.slice(3))
		"boar":
			if _stone(step[1]) == null:
				_finish_step()
			else:
				_wait_for_boar(player, _stone(step[1]), enemies)
		"fight":
			_fight(player, enemies, step[1])
		"shaft":
			_climb_shaft(player, step[1], float(step[2]), step[3])


## Sıradaki adımın başladığı yerden aşağıda duruyorsa yola oradan döner
func _climb_back(player: Player) -> void:
	var route := _route
	var now := route.size() - steps.size()
	if world.current_index != 2 or _begun or not player.is_on_floor() or steps.is_empty() or steps[0][0] == "fight" or now < 0 or route[now] != steps[0]:
		return
	for place: Array in CLIMB_BACK:
		if (place[0] as Rect2).has_point(player.global_position) and place[1] < now and (route == STONES[2] or route == SHAFT and place[1] < SHARED):
			falls += 1
			steps = (place.slice(2) + route.slice(place[1])).duplicate(true)
			_begin_next()
			return


func _begin_next() -> void:
	_begun = false
	_flown = false
	_time = 0.0
	_calm = 0.0


func _finish_step() -> void:
	steps.pop_front()
	_begin_next()


## Yolda olan düşman sayısı; odanın dövüşü yoksa (oda değişirken, ocakta) sıfır
func _coming() -> int:
	return world.fight.coming() if world.fight else 0


## Odanın index'inci sıçrama nesnesi; yoksa null (kırıldıysa ya da oda değiştiyse)
func _stone(index: int) -> LeapStone:
	var stones := world._room.get_children().filter(func(node: Node) -> bool: return node is LeapStone and not node.is_queued_for_deletion())
	return stones[index] if index >= 0 and index < stones.size() else null


## Yakına gelince bırakır, durur; geri dönmez
func _walk(player: Player, x: float) -> void:
	var gap := x - player.global_position.x
	_go(signf(gap) if absf(gap) > 3.0 else 0.0)


func _jump_over(player: Player, from: float, to: float) -> void:
	if not _begun:
		if (player.global_position.x - to) * signf(to - from) > 0.0 and player.is_on_floor():
			_finish_step()                   # dövüş onu oraya geçirmiş
			return
		_walk(player, from)
		_hop(player)
		if absf(player.global_position.x - from) <= 4.0 and player.is_on_floor():
			_begun = true
			_go(signf(to - from))            # yönü bırakıp basmak çift basış sayılır, dash çıkar
			_jump(0.3)
		return
	_go(signf(to - from) if (to - player.global_position.x) * signf(to - from) > 3.0 else 0.0)
	_flown = _flown or not player.is_on_floor() or _time > 2.0
	if _flown and player.is_on_floor() and player.state == Player.State.MOVE:
		_finish_step()


## Duvarın dibine yürür, zıplayıp tutunur; her tutunuşta biraz bekleyip zıplar, tuşu hiç değiştirmez. Acemi arada yanlış tuşa
## basar: düşer, dipten yeniden başlar
func _climb_shaft(player: Player, face: float, side: float, top: float) -> void:
	var delta := get_physics_process_delta_time()
	if player.is_on_floor() and player.global_position.y <= top + 1.0:
		_finish_step()
		return
	if _slipping > 0.0:
		_slipping -= delta                   # tuşu bırakır, sonra tutunduğu duvarın tersine basar: eli çözülür, düşer
		var away := -side if (player.global_position.x - (face - side * 32.0)) * side > 0.0 else side
		_go(0.0 if _slipping > 0.35 else away)
		if _slipping <= 0.0:
			_begun = false
		return
	if not _begun and player.state == Player.State.WALL:
		_begun = true
	if not _begun:
		if player.is_on_floor() and LANDING.has_point(player.global_position):
			_go(-side)                       # fazla zıplayıp sahanlığa çıkmış: kenarından iner, altından geçer
			return
		var stand := face - side * WALL_STAND
		_walk(player, stand)
		_hop(player)
		if absf(player.global_position.x - stand) <= 4.0 and player.is_on_floor():
			_begun = true
			_time = 0.0
			_held = 0.0
			_go(side)
			_jump(0.3)
		return
	_go(side)
	if player.state != Player.State.WALL:
		_held = 0.0
		if player.is_on_floor() and player.state == Player.State.MOVE and _time > 0.5:
			_begun = false                   # tutunamadı ya da düştü: yeniden
		return
	if _held == 0.0:
		_wall_wait = random.randf_range(grip_wait.x, grip_wait.y)
	_held += delta
	if _held >= _wall_wait and not Input.is_action_pressed(&"jump"):
		if random.randf() < slip_share:
			slips += 1
			_slipping = 0.5
		else:
			_jump(0.15)
		_held = 0.0


func _leap(player: Player, stone: LeapStone, side: float, chain: Array) -> void:
	if not _begun:
		_walk(player, stone.global_position.x)
		if absf(player.global_position.x - stone.global_position.x) <= 4.0 and player.is_on_floor() and player.dash._cooldown_timer <= 0.0:
			_begun = true
			_chain = chain
			_go(side)
			_tap(&"dash", "leap")
		return
	_go(side)
	_flown = _flown or not player.is_on_floor()
	if not _chain.is_empty() and _stone(_chain[0]) == null:
		_chain.pop_front()                   # zincirin sıradaki nesnesi yok
	elif not _chain.is_empty() and absf(player.global_position.x - _stone(_chain[0]).global_position.x) <= 8.0 and not Input.is_action_pressed(&"dash"):
		_chain.pop_front()
		_tap(&"dash", "leap")
	elif _flown and player.is_on_floor() and player.state != Player.State.LEAP:
		_finish_step()


## Domuz koşarak yaklaşınca taştan üstünden atlar; gelmediyse ya da öldüyse geçer
func _wait_for_boar(player: Player, stone: LeapStone, enemies: Array[Enemy]) -> void:
	if _begun:
		_leap(player, stone, 1.0, [])
		return
	_walk(player, stone.global_position.x)
	_hop(player)
	if _time > 5.0 or _coming() == 0 and not enemies.any(func(enemy: Enemy) -> bool: return enemy is Boar):
		_finish_step()
		return
	for enemy: Enemy in enemies:
		var gap := enemy.global_position.x - player.global_position.x
		if enemy is Boar and (enemy as Boar).state == Boar.State.RUN and gap > 0.0 and gap < 150.0:
			_leap(player, stone, 1.0, [])
		elif enemy is Boar and (enemy as Boar).state in [Boar.State.STAGGER, Boar.State.PANT]:
			_finish_step()                   # açık verdi: vurma sırası
			return


## Yakındakiler bitene dek; gelmekte olan varsa bekler
func _fight(player: Player, enemies: Array[Enemy], reach: float) -> void:
	var near := enemies.filter(func(enemy: Enemy) -> bool:
		var off := enemy.global_position - player.global_position
		return absf(off.x) < reach and absf(off.y) < 50.0)
	if near.is_empty():
		_go(0.0)
		_calm += get_physics_process_delta_time()
		if _coming() == 0 and _calm > 0.25:
			_drop_heavy()
			_finish_step()
		return
	_calm = 0.0
	_attack(player, near)
