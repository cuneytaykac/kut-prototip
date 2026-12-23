class_name DamgaSlots
extends Node
## Silahın Damga yuvaları: her harekete (kombo, ağır vuruş, dash) en çok bir Damga.
## Oyuncuyu yalnız izler; boşken hiçbir şey yapmaz. Fizik sırası oyuncudan sonradır (sahnede öncelik 1): yolu, o yürüdükten sonra okur.

signal changed

@export var player: Player

var _effects: Dictionary[Damga.Slot, DamgaEffect] = {}
var _running: Dictionary[Damga.Slot, bool] = {}
var _striking: Dictionary[Damga.Slot, bool] = {}
var _last: Vector2


func equip(damga: Damga) -> void:
	_remove(damga.slot)
	var effect := damga.effect.instantiate() as DamgaEffect
	effect.player = player
	effect.damga = damga
	_effects[damga.slot] = effect
	_last = player.global_position
	if not player.combat.hit_landed.is_connected(_on_hit_landed):
		player.combat.hit_landed.connect(_on_hit_landed)
	add_child(effect)
	changed.emit()


func unequip(slot: Damga.Slot) -> void:
	_remove(slot)
	changed.emit()


## Yuvadaki Damga; boşsa null
func damga_in(slot: Damga.Slot) -> Damga:
	return _effects[slot].damga if _effects.has(slot) else null


func equipped() -> Array[Damga]:
	var list: Array[Damga] = []
	for effect: DamgaEffect in _effects.values():
		list.append(effect.damga)
	return list


func _remove(slot: Damga.Slot) -> void:
	if _effects.has(slot):
		_effects[slot].clear()
		_effects[slot].removed()
		_effects[slot].queue_free()
	_effects.erase(slot)
	_running.erase(slot)
	_striking.erase(slot)


func _physics_process(delta: float) -> void:
	if _effects.is_empty() or delta <= 0.0:
		return
	var at := player.global_position
	for slot: Damga.Slot in _effects:
		var effect := _effects[slot]
		var runs := _is_running(slot)
		if runs and not _running.get(slot, false):
			effect.move_began(_last)
		if runs:
			effect.move_ran(_last, at)
		elif _running.get(slot, false):
			effect.move_ended()
		_running[slot] = runs
		var strikes := runs and slot != Damga.Slot.DASH and player.combat.phase == PlayerCombat.Phase.ACTIVE
		if strikes and not _striking.get(slot, false):
			effect.move_struck()
		_striking[slot] = strikes
	_last = at


## Oyuncunun fizik adımının içinde gelir; savuruşun haberi bir önceki adımda verilmiştir
func _on_hit_landed(_step: AttackStep) -> void:
	for slot: Damga.Slot in _effects:
		if slot != Damga.Slot.DASH and _is_running(slot):
			_effects[slot].move_hit(player.combat._hit_targets.back())


func _is_running(slot: Damga.Slot) -> bool:
	match slot:
		Damga.Slot.DASH:
			return player.state == Player.State.DASH
		Damga.Slot.HEAVY:
			return player.state == Player.State.ATTACK and player.combat.move == PlayerCombat.Move.HEAVY
		_:
			return player.state == Player.State.ATTACK and player.combat.move == PlayerCombat.Move.COMBO
