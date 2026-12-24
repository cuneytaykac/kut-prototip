class_name KormosReelSwitch
extends Label
## KULLANILMIYOR (24 Aralık): yeni tepki kormos.tscn'de, her yerde açık. Dosya eski tepkiyi göstermek isteyen için durur.
## Yalnız test odası: odadaki ve sonradan gelen Körmöslerde yeni parry tepkisini açar. Y yeni ve eski tepki arasında gezer, köşede yazar.

const NAMES: Array[String] = ["yeni (yerde 0,4 sn)", "eski"]
const STAGGERS: Array[float] = [0.8, 0.0]    ## Sersemlik (sn); 0: oyunun ayarı (1,9)

@export var room: Node

var index: int = 0


func _ready() -> void:
	choose(0)
	room.child_entered_tree.connect(_set_up)


func choose(new_index: int) -> void:
	index = new_index
	text = "Körmös parry: %s  [Y]" % NAMES[index]
	for node: Node in room.get_children():
		_set_up(node)


func _set_up(node: Node) -> void:
	if node is Kormos:
		(node as Kormos).parry_stagger = STAGGERS[index]
		(node.get_node(^"Visual") as KormosVisual).parry_reel = index == 0


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY_Y:
		choose((index + 1) % NAMES.size())
