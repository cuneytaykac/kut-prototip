class_name IronDrops
extends Node
## Ölen düşmandan demir düşürür: elit ve boss kendi sayısını (FiresideRules.iron_by_group), sıradan düşman geçici anahtar açıkken.
## Düşmana dokunmaz: sahnedeki düşmanları izler, öldüğü karede yerine bırakır.
## Demir düşmanın odasına eklenir; oda silinince toplanmamış olan da gider.

signal dropped(drop: IronDrop)

const CHEST := 10.0                          ## Düşmanın ayağından bu kadar yukarıdan çıkar (birim)

var _rules: FiresideRules
var _scene: PackedScene
var _living: Array[Enemy] = []
var _dice := RandomNumberGenerator.new()     ## Kendi zarı: oyunun rastgeleliğini kaydırmaz


func setup(rules: FiresideRules, scene: PackedScene) -> void:
	_rules = rules
	_scene = scene
	_dice.randomize()


func _physics_process(_delta: float) -> void:
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		var enemy := node as Enemy
		if enemy and not enemy.dead and not enemy in _living:
			_living.append(enemy)
	for index: int in range(_living.size() - 1, -1, -1):
		var enemy := _living[index]
		if not is_instance_valid(enemy):
			_living.remove_at(index)
		elif enemy.dead:
			_living.remove_at(index)
			_drop(enemy)


## Bu düşmanın bıraktığı demir: grubunun sayısı (elit, boss); grubu yoksa geçici anahtar açıkken sıradan düşmanınki
func amount_for(enemy: Enemy) -> int:
	var most := 0
	for group: StringName in _rules.iron_by_group:
		if enemy.is_in_group(group):
			most = maxi(most, _rules.iron_by_group[group])
	if most > 0:
		return most
	return _rules.iron_per_enemy if _rules.temp_common_iron else 0


func _drop(enemy: Enemy) -> void:
	for index: int in amount_for(enemy):
		var drop := _scene.instantiate() as IronDrop
		drop.position = enemy.position + Vector2(0.0, -CHEST)
		drop.velocity = Vector2(_dice.randf_range(-_rules.iron_throw.x, _rules.iron_throw.x), -_dice.randf_range(0.6, 1.0) * _rules.iron_throw.y)
		enemy.get_parent().add_child(drop)
		dropped.emit(drop)
