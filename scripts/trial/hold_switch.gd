class_name HoldSwitch
extends Label
## Yalnız test odası: F9 ağır vuruşun iki kuralı arasında geçer, köşede yazar. Oyundaki hâliyle (rules.after_strike) başlar.
## Yeni: basılı tutma süresi ilk vuruş bitince işler. Eski: basıldığı andan.
## F8 kullanılmaz: editörden açılan oyunu durdurur.

@export var player: Player
@export var rules: HoldRules


func _ready() -> void:
	set_on(rules.after_strike)


func is_on() -> bool:
	return _combat().hold.after_strike


func set_on(on: bool) -> void:
	var used := rules.duplicate() as HoldRules                # veri dosyası değişmesin
	used.after_strike = on
	_combat().hold = used
	text = "Ağır vuruş: %s  [F9]" % ("yeni" if on else "eski")


func _combat() -> PlayerCombat:
	return player.get_node("Combat") as PlayerCombat          # player.combat oyuncu hazır olunca dolar


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY_F9:
		set_on(not is_on())
