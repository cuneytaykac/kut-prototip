class_name ToughQueue
extends Node
## Sert düşman: saldırı sırasını kalabalıklaştırır, oyuncunun canı azalınca yavaşlatır. Kapalıyken temponun sayıları geçerlidir.

var rules: FeelRules
var _player: Player
var _queue: AttackQueue
var _tempo: FightTempo


func setup(player: Player, with_rules: FeelRules) -> void:
	_player = player
	rules = with_rules
	process_physics_priority = -3            # düşmanlar sormadan önce


## Yeni oda. Dövüşsüz odada ikisi de boş
func enter(queue: AttackQueue, tempo: FightTempo) -> void:
	_queue = queue
	_tempo = tempo


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_queue):
		return
	var hp := _player.health.hp
	_queue.max_attackers = rules.tough.tuned_attackers(_tempo, hp) if rules.tough.is_on else _tempo.max_attackers
	_queue.hit_gap = rules.tough.tuned_gap(_tempo, hp) if rules.tough.is_on else _tempo.hit_gap
