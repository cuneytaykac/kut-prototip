class_name Pacing
extends RefCounted
## Bir yerin iki yanında yürüyüp durma: uca ya da engele varınca dinlenir, döner, yeniden yürür.
## Devriye ve yetişemediği oyuncunun altında gezinme (EnemyAwareness). Zarı kendinindir: iki düşman eş adım gezmez.

const SHIFT := 8.0                           ## İzlediği bundan az oynadıysa gezdiği yer değişmez
const FAR := 16.0                            ## Alanının bu kadar dışındaysa ortasına döner. Yarım adımını bitirirken biraz taşar: o sayılmaz
const LEAST := 24.0                          ## Önündeki yol bundan kısaysa alanından taşar: dar yerde heykel gibi durmasın

var side: float = 1.0                        ## Baktığı yön
var center: float = 0.0
var reach: float = 40.0
var rest: Vector2
var walk_share: float = 1.0                  ## Döndükten sonra yürüme olasılığı
var leg: float = 0.0                         ## Bir seferde yürüdüğü; 0: uca kadar
var _is_open: Callable                       ## (yön, uzaklık) → o yana o kadar yol var mı
var _resting: float = 0.0
var _walks: bool = false
var _goal: float = 0.0                       ## Yürüdüğü yer
var _blocked: bool = false                   ## Son yürüyüşünü engel kesti: duvar, kenar, arkadaşı
var _detour: bool = false                    ## Alanına dönemiyor: biraz öteye yürüyüp yeniden dener
var _followed: float = INF
var _dice := RandomNumberGenerator.new()


func _init(p_reach: float, p_rest: Vector2, is_open: Callable) -> void:
	reach = p_reach
	rest = p_rest
	_is_open = is_open
	_dice.seed = randi()                     # ölçümlerde tohumla aynı çıksın


## Baktığı yöne bakarak, rastgele bir süre durarak başlar
func begin(spot: float, towards: float) -> void:
	center = spot
	side = towards
	_followed = INF
	_walks = false
	_blocked = false
	_detour = false
	_resting = _dice.randf_range(0.01, rest.y)


## Gezdiği yeri kaydırır; x düşmanın yeri. Alanının dışında kaldıysa dinlenmeden ona döner
func follow(spot: float, x: float) -> void:
	if _detour or absf(spot - _followed) <= SHIFT:
		return
	_followed = spot
	center = spot
	if _is_away(x) and not _blocked:
		_set_out(x)


## Bu karede yürüyeceği yön: -1, 0 ya da 1
func step(delta: float, x: float) -> float:
	if _resting > 0.0:
		_resting -= delta
		if _resting > 0.0:
			return 0.0
		_set_out(x)
	if _walks and (_goal - x) * side > 0.0:
		if _is_open.call(side, 0.0):
			return side
		_blocked = true
	_walks = false
	_resting = _dice.randf_range(rest.x, rest.y)
	return 0.0


func _is_away(x: float) -> bool:
	return absf(x - center) > reach + FAR


## Alanının dışındaysa ortasına, içindeyse öbür uca
func _set_out(x: float) -> void:
	var home := signf(center - x)
	_detour = _is_away(x) and _blocked and side == home
	_blocked = false
	_resting = 0.0
	if _is_away(x) and not _detour:
		side = home
		_goal = center
		_walks = true
		return
	side = -side
	var room := (center + side * reach - x) * side
	_walks = _dice.randf() < walk_share
	if leg > 0.0:
		_goal = x + side * minf(leg, room)
		_walks = _walks and _is_open.call(side, leg)
	else:
		_goal = x + side * (room if room >= LEAST else reach)
