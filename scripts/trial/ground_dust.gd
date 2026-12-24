class_name GroundDust
extends Node
## Bozkır denemesi: çırağın kenara tutunurken ve koşarken kaldırdığı toz, bastığı yerin kendi renginde ince kırıntıdır.
## Kenar tozu hep böyledir; koşununki (adım, kalkış, fren) is_running açıkken.

const EDGE: Array[StringName] = [&"grab", &"climb"]
const RUN: Array[StringName] = [&"run_start", &"run_stop"]
const RUN_CLIPS: Array[StringName] = [&"run", &"run_start"]
const MOST := 420                            ## Kırılmaların kırıntısından ayrı durur: adım tozu onları eksiltmesin
const TREAD := 3.0                           ## Tozun çıktığı yerin yarı genişliği (birim)

var rules: FeelRules
var watch: SmashWatch:                       ## Süren odanınki
	set(value):
		watch = value
		crumbs.clear()
		crumbs.ground = value.ground if value else null
var is_running: bool = false:
	set(value):
		is_running = value
		_effects.handed = EDGE + RUN if value else EDGE.duplicate()
var crumbs := Crumbs.new()
var _player: Player
var _effects: PlayerEffects
var _ran: bool = false                       ## Bir önceki karede koşuyor ya da frenliyordu
var _brakes: bool = false
var _way: float = 1.0                        ## Koştuğu yön
var _frame: int = -1                         ## Koşunun son görülen karesi; eksi: koşmuyor


func setup(player: Player, with_rules: FeelRules) -> void:
	_player = player
	rules = with_rules
	crumbs.most = MOST
	add_child(crumbs)
	_effects = player.get_node(^"Effects") as PlayerEffects
	_effects.dust_due.connect(_raise)
	is_running = false


## Koşu klibinde ayağın yere değdiği karelerden biri geçtiyse adım tozu; frene basınca gittiği yöne toz
func _process(_delta: float) -> void:
	var clip := _player.visual.clip
	var brakes := is_running and clip.clip_name == rules.brake.clip and _player.is_on_floor() and _ran
	if brakes and not _brakes:
		_puff(rules.brake_dust, _player.global_position + Vector2(_way * TREAD, 0.0), _way)
	_brakes = brakes
	_ran = brakes or clip.clip_name in RUN_CLIPS
	if _ran and not brakes and _player.velocity.x != 0.0:
		_way = signf(_player.velocity.x)
	if not is_running or clip.clip_name != &"run":
		_frame = -1
		return
	var now := _player.visual.frame
	if _frame >= 0 and _player.is_on_floor():
		for step: int in rules.step_frames:
			if posmod(step - _frame - 1, clip.frame_count()) < posmod(now - _frame, clip.frame_count()):
				_puff(rules.step_dust, _player.global_position + Vector2(_player.facing * TREAD, 0.0), -_player.facing)
	_frame = now


func _raise(kind: StringName, place: Vector2, direction: float) -> void:
	match kind:
		&"run_start":
			_puff(rules.step_dust, place, direction)
		&"run_stop":
			pass                             # fren başlarken kalktı
		_:
			_puff(rules.edge_dust, place, direction)


func _puff(spec: CrumbBurst, place: Vector2, direction: float) -> void:
	if is_instance_valid(watch):
		crumbs.burst(spec, Rect2(place.x - TREAD, place.y - 1.0, TREAD * 2.0, 1.0), direction, watch.earth(place + Vector2(_player.facing * 2.0, 3.0)))
