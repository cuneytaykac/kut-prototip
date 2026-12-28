class_name KormosYeniSwitch
extends Label
## Yeni baltalının deneme odasındaki TEK deneme tuşu: V, ağır vuruşun sersemliğini .30 ile .60 sn arasında değiştirir.

const KEY := KEY_V


func _ready() -> void:
	_write()


func _write() -> void:
	text = "Ağır sersemlik: %.2f sn  [V]" % KormosYeni.heavy_stagger


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo or key.physical_keycode != KEY:
		return
	var times := KormosYeni.HEAVY_TIMES
	KormosYeni.heavy_stagger = times[(times.find(KormosYeni.heavy_stagger) + 1) % times.size()]
	for enemy: Node in get_tree().get_nodes_in_group(Kormos.GROUP):
		if enemy is KormosYeni:
			(enemy as KormosYeni).set_heavy_stagger(KormosYeni.heavy_stagger)
	_write()
