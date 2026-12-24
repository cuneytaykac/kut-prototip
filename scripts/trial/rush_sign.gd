class_name RushSign
extends Node
## Bozkır denemesi, sert düşman: arkadaşı için atılan Körmös belli olur. Kalkarken geriye yaylanır, ayağını yere vurur;
## koşarken öne eğilir, ardında toz bırakır. Hızını, sırasını ve hamlesini değiştirmez (FriendRush).

const FOOT := 5.0                            ## Tozun kalktığı topuk, ortadan bu kadar geride (birim)

var rules: FeelRules
var stamp := VariedSound.new()
var _dust: GroundDust
var _friends: FriendRush
var _last_x: float = 0.0
var _way: float = 0.0                        ## Son tozdan beri gittiği yol


func setup(with_rules: FeelRules, friends: FriendRush, dust: GroundDust) -> void:
	rules = with_rules
	_friends = friends
	_dust = dust
	process_physics_priority = 2             # Körmös yürüdükten sonra
	stamp.variants = rules.rush_stamps
	stamp.volume_db = rules.rush_stamp_db
	stamp.pitch_spread = 0.05
	add_child(stamp)
	friends.called.connect(_brace)
	friends.set_off.connect(_start)
	friends.finished.connect(func(kormos: Kormos) -> void: kormos.visual.lean(0.0, rules.rush_lean_time))


## Vurulan arkadaşına irkilir: geriye yaylanır
func _brace(kormos: Kormos) -> void:
	kormos.visual.lean(-rules.rush_lean / 2.0, rules.rush_ready)


func _start(kormos: Kormos) -> void:
	_last_x = kormos.global_position.x
	_way = 0.0
	kormos.visual.lean(rules.rush_lean, rules.rush_lean_time)
	stamp.play_from(kormos.global_position, rules.pan)
	_kick_up(kormos, rules.rush_dust)


func _physics_process(_delta: float) -> void:
	var kormos := _friends.runner
	if not is_instance_valid(kormos) or not _friends.is_running():
		return
	_way += absf(kormos.global_position.x - _last_x)
	_last_x = kormos.global_position.x
	if _way >= rules.rush_dust_gap and kormos.is_on_floor():
		_way = 0.0
		_kick_up(kormos, rules.rush_step_dust)


func _kick_up(kormos: Kormos, spec: CrumbBurst) -> void:
	_dust.puff(spec, kormos.global_position - Vector2(kormos.facing * FOOT, 0.0), -kormos.facing, kormos.facing)
