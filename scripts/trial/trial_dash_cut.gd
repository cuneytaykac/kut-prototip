class_name TrialDashCut
extends Area2D
## Isı denemesi: akkorken atılma, içinden geçtiği her düşmanı bir kez keser.
## Ne zaman keseceğine oyuncu karar verir; burası yalnız teması bulur.

signal cut(at: Vector2)

var config: HeatTrialConfig
var _hit_targets: Array[TrialHurtbox] = []


func begin() -> void:
	_hit_targets.clear()


func process(direction: float) -> void:
	for area: Area2D in get_overlapping_areas():
		var target := area as TrialHurtbox
		if target == null or not target.active or target in _hit_targets or not HitPath.is_open(self, target):
			continue
		_hit_targets.append(target)
		target.receive(TrialHit.create(config.dash_cut_damage, direction, 0.0))
		cut.emit(target.global_position)
