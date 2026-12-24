class_name GroundDust
extends Node
## Çırağın koşarken, fren yaparken ve kenara tutunurken kaldırdığı toz: bastığı yerin kendi renginde ince kırıntı.
## Yalnız görüntü; adımın sesini StepSounds bu tozla birlikte çalar. Oyuncunun arkasında çizilir; animatörden sonra bakar (işlem önceliği 1).

signal stepped(foot: int)                    ## Koşarken ayak yere değdi: 0 ya da 1

const MOST := 420                            ## Kırılmaların kırıntısından ayrı durur: adım tozu onları eksiltmesin
const TREAD := 3.0                           ## Tozun çıktığı yerin yarı genişliği (birim)

@export var player: Player
@export var effects: PlayerEffects
@export var animator: PlayerAnimator         ## Frenlediğini o bilir
@export var rules: RunDust

var crumbs := Crumbs.new()
var _earth: Callable                         ## (yer) → renkler; boşsa rules.plain_soil
var _ran: bool = false                       ## Bir önceki karede koşuyor ya da frenliyordu
var _brakes: bool = false
var _way: float = 1.0                        ## Koştuğu yön
var _pace: float = 0.0                       ## Son koştuğu karedeki hızı
var _frame: int = -1                         ## Koşunun son görülen karesi; eksi: koşmuyor


func _ready() -> void:
	if not player.use_character_visual:
		queue_free()
		return
	crumbs.most = MOST
	add_child(crumbs)
	effects.run_started.connect(func(foot: Vector2, direction: float) -> void:
		puff(rules.step, foot, direction, player.facing)
		if _is_run(player.visual.clip.clip_name):              # parry'nin geri tepmesi de toz kaldırır, adım değildir
			stepped.emit(0))
	effects.edge_met.connect(func(place: Vector2) -> void: puff(rules.edge, place, 0.0, player.facing))
	Events.room_entered.connect(func(_room_id: String, _title: String) -> void: settle(null, Callable()))


## Yeni oda: yerin yüksekliği ve rengi. Resimsiz odada ikisi de boş
func settle(ground: RoomGround, earth: Callable) -> void:
	crumbs.clear()
	crumbs.ground = ground
	_earth = earth
	_ran = false                             # koşarken geçilen oda: yeni odada fren tozu kalkmasın
	_pace = 0.0
	_frame = -1


## Koşu klibinde ayağın yere değdiği karelerden biri geçtiyse adım tozu; frene basınca gittiği yöne toz
func _process(_delta: float) -> void:
	var clip := player.visual.clip
	var brakes := animator.is_braking() and player.is_on_floor() and _ran
	if brakes and not _brakes and _pace >= rules.skid_from:
		puff(rules.skid, player.global_position + Vector2(_way * TREAD, 0.0), _way, player.facing)
	_brakes = brakes
	_ran = brakes or _is_run(clip.clip_name)
	if _ran and not brakes and player.velocity.x != 0.0:
		_way = signf(player.velocity.x)
		_pace = absf(player.velocity.x)
	if clip.clip_name != player.visual.run_clip() or animator.is_closing():   # ara kareye atlayış adım değildir
		_frame = -1
		return
	var now := player.visual.frame
	if _frame >= 0 and player.is_on_floor():
		for ahead in posmod(now - _frame, clip.frame_count()):
			var foot := _foot_at(posmod(_frame + 1 + ahead, clip.frame_count()))
			if foot >= 0:
				puff(rules.step, player.global_position + Vector2(player.facing * TREAD, 0.0), -player.facing, player.facing)
				stepped.emit(foot)
	_frame = now


## Ayağın bastığı yer tahta basamak mı. Resimsiz odada zemin bilinmez, toprak sayılır
func is_on_wood() -> bool:
	return crumbs.ground != null and crumbs.ground.is_plank(player.global_position + Vector2(player.facing * 2.0, 3.0))


func _is_run(clip_name: StringName) -> bool:
	return clip_name in [player.visual.run_clip(), &"run_start"]


## Bu karede yere değen ayak (0 ya da 1); değmiyorsa -1
func _foot_at(frame: int) -> int:
	var plant := player.visual.plant
	var step := (plant.contact[frame] if plant.starts_step(frame) else -1) if plant else rules.step_frames.find(frame)
	return step % 2 if step >= 0 else -1


## Yerin kendi renginde toz. direction: savrulduğu yan; facing: tozu kaldıranın baktığı yan
func puff(spec: CrumbBurst, place: Vector2, direction: float, facing: float) -> void:
	var colors: PackedColorArray = _earth.call(place + Vector2(facing * 2.0, 3.0)) if _earth.is_valid() else rules.plain_soil
	crumbs.burst(spec, Rect2(place.x - TREAD, place.y - 1.0, TREAD * 2.0, 1.0), direction, colors)
