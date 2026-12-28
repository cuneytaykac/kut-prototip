class_name ArcherVisualYeni
extends ArcherVisual
## Yeni Okçu'nun görünüşü: devriyede yürüyüş klibi, kovalarken koşu klibi. Hız, yürüyüş betiğinin aldığı yolun süreye bölümüdür
## (KormosArcher.walk ile gelir). Bekleme, atış, darbe ve nişan ArcherVisual'dan aynen gelir.

const RUN_FROM_SPEED := 52.0      ## Bu hızın üstü (px/sn) koşudur: devriye 45, kovalama 60
## Gökten iniş: darbe klibinin iki ayağın yerde, dizlerin bükük olduğu iki karesi (videodaki 13 ve 16), sonra bekleme.
## Yeni çizimde diz çökme yok; atışın son kareleri yürüyüş adımında bitiyor, orada inince yürürken belirmiş gibi duruyordu
const LAND_CROUCH := 3            ## Basış: kısa
const LAND_SETTLE := 4            ## Doğruluyor
const CROUCH_TIME := 0.08         ## Basış karesinin süresi (sn)
const STAND_TIME := 0.05          ## İnişin sonunda bekleme duruşu (sn)
## Germede dönüş: yarı gerili kare, ilk yarısında eski yana bakar, sonra yeni yana
const TURN_FRAME := 6             ## Kol uzanmış, ok düz, kiriş daha çekilmemiş
const TURN_TIME := 0.08           ## (sn)

@export var run_clip: WalkCycle
@onready var run_figure: Node2D = $Figure/Run
var _run_travel: float = 0.0
var _is_rising: bool = false      ## İniş karesi gösteriliyor: darbe klibi kendi kendine ilerlemesin
var _rise_time: float = 0.0       ## Bu inişin toplam süresi
var _side: float = 1.0            ## Baktığı yan
var _turn_left: float = 0.0


func _process(delta: float) -> void:
	if not _is_rising:
		super(delta)


## Gökten indi: basış, doğrulma, bekleme. left: ayağa kalkmasına kalan süre
func rise(left: float) -> void:
	if left <= STAND_TIME:
		stand()
		return
	if not _is_rising:
		_rise_time = left
	_set_frame(hurt_figure, LAND_CROUCH if _rise_time - left < CROUCH_TIME else LAND_SETTLE)
	_show(hurt_figure)
	_is_rising = true


func hurt() -> void:
	_is_rising = false
	super()


func corpse() -> Sprite2D:
	_is_rising = false
	return super()


## Yeni çizim sağa bakar (eskisi sola bakıyordu): aynalama ters
func face(direction: float) -> void:
	_side = signf(direction)
	_turn_left = 0.0
	scale.x = _side


func turn() -> void:
	_turn_left = TURN_TIME
	scale.x = -_side


func aim(time: float, angle: float) -> void:
	if _turn_left <= 0.0:
		super(time, angle)
		return
	_turn_left -= get_physics_process_delta_time()
	scale.x = -_side if _turn_left > TURN_TIME / 2.0 else _side
	shoot(shot_clip.start_of(TURN_FRAME))


func walk(distance: float) -> void:
	var speed := distance / maxf(get_physics_process_delta_time(), 0.0001)
	if speed <= RUN_FROM_SPEED:
		super(distance)
		return
	if not run_figure.visible:
		_run_travel = run_clip.start_of(run_clip.start_frame) + 0.001
	_run_travel = fposmod(_run_travel + distance, run_clip.distance)
	_set_frame(run_figure, run_clip.frame_at(_run_travel))
	_show(run_figure)


func _show(wanted: Node2D) -> void:
	if wanted != shot_figure and _turn_left > 0.0:
		face(_side)                  # darbe ya da duruş dönüşün ortasında geldi: yeni yanda
	if wanted != hurt_figure:
		_is_rising = false
	for pose: Node2D in [stance, walk_figure, run_figure, shot_figure, aim_figure, hurt_figure]:
		pose.visible = pose == wanted
