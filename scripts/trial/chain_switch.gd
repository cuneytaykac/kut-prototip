class_name ChainSwitch
extends Label
## Yalnız test odası: F6 kombo zincirinin üç kuralını birlikte açar kapatır, köşede yazar. Oyundaki hâliyle (rules.enabled) başlar.

@export var player: Player
@export var rules: ChainRules


func _ready() -> void:
	set_on(rules.enabled)


func is_on() -> bool:
	return (player.get_node("Chain") as PlayerChain).is_on()   # player.chain oyuncu hazır olunca dolar


func set_on(on: bool) -> void:
	var used := rules.duplicate() as ChainRules               # veri dosyası değişmesin
	used.enabled = on
	(player.get_node("Chain") as PlayerChain).rules = used
	text = "Zincir: %s  [F6]" % ("açık" if on else "kapalı")


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY_F6:
		set_on(not is_on())
