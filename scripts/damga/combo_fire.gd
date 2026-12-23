extends SwordFire
## Gün boyu, kombo yuvası: her savuruşun hilali alevdir; son vuruş öne bir alev yelpazesi açar ve vurduğunu tutuşturur.
## İlk vuruşlar ve boşa giden yelpaze yakmaz. Vuruşun hasarına, süresine ve alanına dokunmaz.

const LAST_GROW := 1.45
const FAN_AT := Vector2(12.0, -13.0)         ## Yelpazenin çıktığı yer: çırağın önü

@onready var _swing: AudioStreamPlayer = $Swing
@onready var _burst: AudioStreamPlayer = $Burst


func _ready() -> void:
	super()
	_swing.stream = _rules.swing_sound
	_burst.stream = _rules.burst_sound


func _is_last() -> bool:
	return player.combat._index == player.combat.combo.steps.size() - 1


func move_struck() -> void:
	var last := _is_last()
	_crescent(LAST_GROW if last else 1.0)
	_swing.pitch_scale = 1.25 if last else 1.9 + 0.15 * player.combat._index
	_swing.play()
	if last:
		var from := player.global_position + FAN_AT * Vector2(player.combat.facing, 1.0)
		_fan(from, false, _rules.fan_reach, _rules.fan_time)
		_spray(from, Vector2(player.combat.facing, -0.45).normalized(), 30, 300.0)


func move_hit(target: Hurtbox) -> void:
	if not (_is_last() or player.combat.last_hit.finisher):
		return
	var middle := (target.get_node(^"CollisionShape2D") as Node2D).global_position
	_fan(middle, true, _rules.hit_reach, _rules.hit_time)
	_spray(middle, Vector2.ZERO, 26, 230.0)
	_burst.play()
	var enemy := target.get_parent() as Enemy
	if enemy and (enemy.dead or EnemyBurn.ignite(enemy, _rules)):
		_stage.follow(enemy)                 # bu vuruşla ölen de kor kor dağılır
