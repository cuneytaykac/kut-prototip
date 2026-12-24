class_name GuardTrial
extends Node
## Kül Bozkırı denemesi, 0 tuşu: işaretli dalganın (FightWave.guards) ilk Körmös'ünü savunan yapar (GuardRules).
## Kapalıyken hiçbir şey yapmaz. Dalga gelirken bakılır: tuş (GuardSwitch), sahadaki düşmanı değiştirmez.

var is_on: bool = false                      ## 0 tuşu, yalnız bu sahnede. Açılıştaki hâli veriden (GuardRules.is_on); veri değişmez

var _rules: GuardRules


func setup(_player: Player, rules: FeelRules) -> void:
	_rules = rules.guard
	is_on = _rules != null and _rules.is_on


func enter(fight: RoomFight) -> void:
	if fight and _rules:
		fight.made.connect(_on_made)


func _on_made(wave: FightWave, group: Array[Enemy]) -> void:
	if not is_on:
		return
	var left := wave.guards
	for enemy: Enemy in group:
		if left > 0 and enemy is Kormos:
			left -= 1
			arm(enemy as Kormos, _rules)


## Ağaca girmeden önce: canı, kararı, görünüşü ve sesi
static func arm(kormos: Kormos, rules: GuardRules) -> void:
	kormos.arm(rules)
	kormos.add_child(GuardLook.new(kormos))
	kormos.add_child(GuardSounds.new(kormos.guard))
