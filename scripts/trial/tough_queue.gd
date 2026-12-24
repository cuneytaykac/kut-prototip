class_name ToughQueue
extends Node
## Bozkır denemesi, sert düşman: saldırı sırasını kalabalıklaştırır, oyuncunun canı azalınca yavaşlatır. Kapanınca tempodaki sayılar döner.

var rules: FeelRules
var is_on: bool = false:
	set(value):
		is_on = value
		set_physics_process(value)
		if not value:
			_give_back()
var _player: Player
var _fight: RoomFight


func setup(player: Player, with_rules: FeelRules) -> void:
	_player = player
	rules = with_rules
	process_physics_priority = -3            # düşmanlar sormadan önce
	set_physics_process(is_on)


func enter(fight: RoomFight) -> void:
	_fight = fight


func _physics_process(_delta: float) -> void:
	if is_instance_valid(_fight):
		_fight.queue.max_attackers = rules.tough.tuned_attackers(_fight.tempo(), _player.health.hp)
		_fight.queue.hit_gap = rules.tough.tuned_gap(_fight.tempo(), _player.health.hp)


func _give_back() -> void:
	if is_instance_valid(_fight):
		_fight.queue.max_attackers = _fight.tempo().max_attackers
		_fight.queue.hit_gap = _fight.tempo().hit_gap
