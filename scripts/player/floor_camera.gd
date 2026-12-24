class_name FloorCamera
extends Node
## Bir ekrandan yüksek odada kamera zıplayışla inip çıkmaz: son basılan ya da tutunulan yere bakar, düşerken ve tırmanırken
## oyuncuyla gelir.
## Üstü daha çok gösterir: tırmanılacak yer ve oradaki düşman görünsün. Alçak odada kameraya dokunmaz.
## Bacaya girince ya da duvara tutununca duvarın bittiği yer görünene dek yukarı bakar: çıkılacak yer bilinsin. Kısa dokunuşta
## ve vururken kıpırdamaz, çıkınca hemen dönmez: dövüşte sallanmasın.

const REST := -16.0                          ## Kameranın sahnedeki yeri (player.tscn)
const LOOK_UP := -48.0                       ## Yüksek odada ayağın bu kadar üstüne bakar
const MOST_ABOVE := 110.0                    ## Oyuncu bastığı yerden bundan çok yükselirse kamera da yükselir
const LOOK_HIGHER := 70.0                    ## Duvarın tepesi için en çok bu kadar daha yukarı bakar: ayağın altı da görünsün
const TOP_ROOM := 14.0                       ## Tepenin üstünde görünen yer
const LOOK_AFTER := 0.2                      ## Bu kadar kalmadan bakmaz (sn)
const LOOK_KEEP := 0.6                       ## Çıkınca bu kadar öyle kalır (sn)
const LOOK_SPEED := 90.0                     ## Birim/sn

var is_tall: bool = false:
	set(value):
		is_tall = value
		_floor = _player.global_position.y
		_player.camera.position.y = LOOK_UP if value else REST
		_look = 0.0
		_top = INF
		_near = 0.0
var ground: RoomGround                       ## Odanın zemini; yoksa yukarı bakmaz
var _player: Player
var _floor: float
var _look: float = 0.0                       ## O an ne kadar daha yukarı bakıyor
var _top: float = INF                        ## Bakılan duvarın tepesi
var _near: float = 0.0                       ## Bacada ya da duvarda geçen süre
var _away: float = 0.0                       ## Çıkalı geçen süre


## Oyuncudan sonra, kameradan önce çalışır: aynı karede doğru yere bakar
static func on(player: Player) -> FloorCamera:
	var made := FloorCamera.new()
	made._player = player
	player.add_child(made)
	player.move_child(made, player.camera.get_index())
	return made


func _physics_process(delta: float) -> void:
	if not is_tall:
		return
	var here := _player.global_position.y
	if _player.is_on_floor() or _player.state == Player.State.CLIMB or _player.state == Player.State.WALL:
		_floor = here
	_floor = clampf(_floor, here, here + MOST_ABOVE)
	_watch_wall(delta)
	_player.camera.position.y = _floor - here + LOOK_UP - _look


## Bakışın payı: duvarın tepesi ekrana girecek kadar
func _watch_wall(delta: float) -> void:
	if ground == null or _player.state == Player.State.ATTACK or _player.state == Player.State.HURT:
		return
	var top := _wall_top()
	if is_finite(top):
		_near += delta
		_away = 0.0
		if _near >= LOOK_AFTER:
			_top = top
	else:
		_away += delta
		if _away >= LOOK_KEEP:
			_near = 0.0
			_top = INF
	var wanted := 0.0
	if is_finite(_top):
		wanted = clampf(_floor + LOOK_UP - Backdrop.VIEW.y / 2.0 - (_top - TOP_ROOM), 0.0, LOOK_HIGHER)
	_look = move_toward(_look, wanted, LOOK_SPEED * delta)


func _wall_top() -> float:
	var foot := _player.global_position
	if _player.state == Player.State.WALL:
		return ground.wall_top(foot + Vector2(_player.wall_hold.side * LdtkLevelLoader.GRID, -LdtkLevelLoader.GRID))
	return ground.shaft_top(foot)
