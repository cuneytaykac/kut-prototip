class_name EffectOutlines
extends Node
## Açık ovada zor seçilen iki efekte ince koyu kontur ve parlak çekirdek verir: Körmös'ün balta izi, parry kıvılcımı.
## Kapalı başlar: kullanıcı açıkken "kayma" gördü; karşılaştırma için duruyor. Kılıç izine ve ateşe dokunmaz. Yalnız Kül Bozkırı
## denemesinde; TrialSwitch açıp kapatır.

const GROUP := &"outlined_effect"
const OUTLINE := Color(0.24, 0.15, 0.09, 0.5)

var is_on: bool = false


func _enter_tree() -> void:
	get_tree().node_added.connect(_on_node_added)


func set_on(value: bool) -> void:
	is_on = value
	for effect: Node in get_tree().get_nodes_in_group(GROUP):
		_apply(effect)


func _on_node_added(node: Node) -> void:
	if node is ParrySparks or (node is SwordTrail and node.get_parent() is KormosVisual):
		node.add_to_group(GROUP)
		_apply(node)


func _apply(effect: Node) -> void:
	effect.set(&"outline", OUTLINE if is_on else Color.TRANSPARENT)
