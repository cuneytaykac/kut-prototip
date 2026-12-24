class_name PlayerWallHold
extends Node
## Duvara tek elle tutunma ve karşıya kopuş. Havada, yükselmezken gövdesi kayaya değen oyuncu tutunur: kaymaz, süresi yoktur.
## Zıplayınca duvardan uzağa fırlar, karşıya dek hızını korur. Zıplamaya duvara değmeden az önce ya da yükselirken basan
## hiç tutunmadan fırlar.
## Çıkışta duvara basılı kalmış yön tuşu, bırakılıp yeniden basılana ya da yere değene dek sayılmaz: ne uçuşu geri çevirir
## ne vuruşu duvara döndürür.
## Bu düğüm player.tscn'de yoktur: isteyen sahne takar (on). Ana oyunda hiçbir kodu çalışmaz.
## Havadaki dash hakkını geri vermez: verse tek duvar sonsuza dek tırmanılırdı.

signal gripped(hand: Vector2, side: float, wall: StaticBody2D)   ## side: duvar hangi yanda (1 sağ, -1 sol)
signal scraped(hand: Vector2, side: float, wall: StaticBody2D)   ## Aşağı inerken el duvara sürttü
signal kicked(foot: Vector2, side: float, wall: StaticBody2D)    ## foot: gövdenin kökü hizasında, duvarın yüzü

const SKIN := 0.5
const DRIFT_SPEED := 20.0

var settings: WallHoldSettings
var edges: Vector2 = Vector2(-INF, INF)      ## Odanın iki yan sınırı (RockFace.edges_of)
var side: float = 1.0                        ## Tutulan duvarın yanı
var is_lost: bool = false                    ## Tutunulan yüz bitti ya da yıkıldı
var kicks: int = 0                           ## Kaç kez koptu: çizim yenisini buradan anlar
var is_far: bool = false                     ## Son kopuşta duvar, ayağın yetişmeyeceği kadar uzaktaydı
var stretch: float = 0.0                     ## Yumruk bir oyuğa denk geldiyse çizim bu kadar aşağıda (eksi: yukarıda) sağlam taşı tutar; gövde yerinde
var _face: RockFace
var _half: float                             ## Gövdenin yarı eni
var _is_holding: bool = false
var _held: float = 0.0
var _scraped: float = 0.0
var _flight: float = 0.0                     ## Kopuşun yönü: yere basana, bir yere tutunana ya da geri basana dek
var _stale: float = 0.0                      ## Sayılmayan yön tuşu
var _lock_left: float = 0.0
var _late_left: float = 0.0
var _drift: float = 0.0
var _drift_left: float = 0.0
var _shift: float = 0.0                      ## Duvar bırakılırken çizim, gövdeden duvara doğru bu kadar kaymış
var _settle_left: float = 0.0
var _stretched: float = 0.0

@onready var _player: Player = get_parent() as Player


static func on(player: Player, rules: WallHoldSettings) -> PlayerWallHold:
	var made := PlayerWallHold.new()
	made.name = "WallHold"
	made.settings = rules
	player.wall_hold = made
	player.add_child(made)
	return made


func _ready() -> void:
	_half = HitPath.box_of(_player).size.x / 2.0


func reset() -> void:
	_is_holding = false
	_flight = 0.0
	_stale = 0.0
	_lock_left = 0.0
	_late_left = 0.0
	_drift_left = 0.0
	_settle_left = 0.0
	_stretched = 0.0


## Her karede, oyuncu yön tuşunu kullanmadan önce
func tick(delta: float, on_floor: bool) -> void:
	_lock_left -= delta
	_late_left -= delta
	_drift_left -= delta
	_settle_left -= delta
	_held += delta
	if _is_holding and _player.state != Player.State.WALL:
		let_go()                             # darbe düşürdü
	_stretched = move_toward(_stretched, stretch if _is_holding else 0.0, settings.stretch_speed * delta)
	if on_floor or _player.state not in [Player.State.MOVE, Player.State.ATTACK, Player.State.WALL]:
		_lock_left = 0.0
		_flight = 0.0
	if on_floor or not Input.is_action_pressed(_key(_stale)) or Input.is_action_just_pressed(_key(_stale)):
		_stale = 0.0
	if on_floor:
		_late_left = 0.0
	if steer(Input.get_axis("move_left", "move_right")) * _flight < 0.0:
		_flight = 0.0
	if _player.state == Player.State.LEAP or absf(_player.velocity.x) > DRIFT_SPEED:
		_drift = _player.leap.direction if _player.state == Player.State.LEAP else signf(_player.velocity.x)
		_drift_left = settings.drift_time


## Yön tuşunun şu an sayılan hâli
func steer(dir: float) -> float:
	return 0.0 if is_carrying() or signf(dir) == _stale else dir


## Duvardan yeni koptu: yön tuşu işlemiyor
func is_carrying() -> bool:
	return _lock_left > 0.0


## Kopuşun gittiği yön (yoksa 0): yön tuşu yokken de o yandaki kenara asılınır
func heading() -> float:
	return _flight


## Karşıya uçarken hız düşmez: yön tuşu yok ya da gidiş yönünde
func coasts(dir: float) -> bool:
	return is_carrying() or _flight != 0.0 and dir * _flight >= 0.0 and _player.velocity.x * _flight >= _player.movement.max_speed


# ---------------- Tutunma ----------------

func can_grip(dir: float) -> bool:
	if _player.is_on_floor() or _player.velocity.y < 0.0 or Input.is_action_pressed("move_down"):
		return false
	var towards := signf(dir) if dir != 0.0 else _flight if _flight != 0.0 else _drift if _drift_left > 0.0 else 0.0
	return towards != 0.0 and _finds(towards, settings.reach, settings.hand_height) and not _is_near_floor()


## can_grip'in bulduğu duvara
func grip(delta: float) -> void:
	_is_holding = true
	is_lost = false
	_held = 0.0
	_scraped = 0.0
	_flight = 0.0
	_lock_left = 0.0
	stretch = 0.0
	_player.movement.forget_floor()
	_rest(delta, 0.0)
	gripped.emit(hand(), side, _face.wall)


## Tutunma karesi. Zıplayan, karşı yöne basan, tuttuğu yüz biten ya da yere inen bırakır: false döner
func process(delta: float, dir: float) -> bool:
	if _player.movement.remembers_jump():
		kick()
		return false
	is_lost = not _finds(side, settings.reach, settings.hand_height)
	var goes_down := Input.is_action_pressed("move_down")
	if is_lost or dir * side < 0.0 or goes_down and _is_near_floor():
		_leave()
		_late_left = 0.0 if is_lost else settings.late_time
		return false
	_rest(delta, settings.slide_speed if goes_down else 0.0)
	return true


## Dash, vuruş ya da darbe ayırdı
func let_go() -> void:
	_leave()
	_ignore_key()


## Gövde duvara yanaşır, durur; aşağı basılıysa iner
func _rest(delta: float, fall: float) -> void:
	_player.velocity = Vector2(side * _gap() / maxf(delta, 0.001) * 0.5, fall)
	_scraped += fall * delta
	if _scraped >= settings.scrape_step:
		_scraped = 0.0
		scraped.emit(hand(), side, _face.wall)


func _leave() -> void:
	_shift = visual_offset().x
	_settle_left = settings.settle_time
	_is_holding = false


## Gövdeye göre yumruğun duvardaki yeri; çizimdeki bundan `stretch` kadar aşağıdadır
func hand() -> Vector2:
	return Vector2(_face.x, _player.global_position.y - settings.hand_height)


## Tutulan duvar
func wall() -> StaticBody2D:
	return _face.wall


# ---------------- Kopuş ----------------

## Zıplama basışı bekliyor ve basılacak duvar var: tutunmadan sekilir. Duvara doğru basılı tutan, bu yükselişle üstüne
## varacağı duvardan sekmez: basışı onu çıkacağı yerden uzağa atmasın
func can_kick(dir: float) -> bool:
	if _player.is_on_floor() or not _player.movement.remembers_jump() or _player.movement.wants_jump() or is_carrying():
		return false
	var first := signf(dir) if dir != 0.0 else _player.facing
	for towards: float in [first, -first]:
		if _finds(towards, settings.reach, settings.shoulder_height):
			return not _is_near_floor() and (dir != towards or _outgrows(towards))
	return _late_left > 0.0 and _finds(side, settings.late_reach, settings.shoulder_height) and not _is_near_floor()


## Duvardan uzağa ve yukarı
func kick() -> void:
	_is_holding = false
	kicks += 1
	is_far = _gap() > settings.lean_gap
	_shift = 0.0 if is_far else side * _gap()
	_settle_left = settings.lean_time + settings.settle_time
	_ignore_key()
	_lock_left = settings.lock_time
	_late_left = 0.0
	_flight = -side
	_player.movement.drop_jump()
	_player.movement.launch(_player, settings.height)
	_player.velocity.x = -side * settings.speed
	kicked.emit(Vector2(_face.x, _player.global_position.y), side, _face.wall)


func _ignore_key() -> void:
	_stale = side if Input.is_action_pressed(_key(side)) else 0.0


func _key(towards: float) -> StringName:
	return &"move_right" if towards > 0.0 else &"move_left"


## Çizimin gövdeye göre kayması: el ve ayaklar, gövde duvara tam değmese de kayaya bassın, yumruk boşluğu tutmasın
func visual_offset() -> Vector2:
	if _is_holding:
		return Vector2(side * _gap() * clampf(_held / settings.settle_time, 0.0, 1.0), _stretched)
	return Vector2(_shift * clampf(_settle_left / settings.settle_time, 0.0, 1.0), _stretched)


# ---------------- Duvar arama ----------------

## Gövdenin duvara uzaklığı
func _gap() -> float:
	return absf(_face.x - _player.global_position.x) - _half


## O yanda ayaktan `up_to`'ya kadar aynı düzlemde dolu bir yüz; bulunca side ve _face o olur
func _finds(towards: float, reach: float, up_to: float) -> bool:
	var found: RockFace = null
	for height: float in [settings.foot_height, settings.shoulder_height, settings.hand_height]:
		if height > up_to:
			break
		var face := _face_at(height, towards, reach)
		if face == null or found and absf(found.x - face.x) > SKIN:
			return false
		found = face
	side = towards
	_face = found
	return true


func _face_at(height: float, towards: float, reach: float) -> RockFace:
	return RockFace.find(_player.get_world_2d(), _player.global_position + Vector2(0.0, -height), towards, _half + reach, edges)


## Yükselişin tepesinde bile duvarın üstüne el yetmiyor
func _outgrows(towards: float) -> bool:
	var top := _player.movement.rise_left(_player, get_physics_process_delta_time()) + _player.climb.settings.max_height
	return _face_at(top, towards, settings.reach) != null


func _is_near_floor() -> bool:
	return [-1.0, 1.0].any(func(towards: float) -> bool:
		var from := _player.global_position + Vector2(towards * (_half - SKIN), -SKIN)
		var ray := PhysicsRayQueryParameters2D.create(from, from + Vector2(0.0, settings.floor_gap), HitPath.SOLID)
		return not _player.get_world_2d().direct_space_state.intersect_ray(ray).is_empty())
