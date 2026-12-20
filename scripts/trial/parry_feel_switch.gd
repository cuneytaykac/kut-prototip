class_name ParryFeelSwitch
extends Label
## Yalnız test odası: F2 parry'nin his ayarını değiştirir (düşmanın istediğini ezer), köşede hangisi olduğu yazar.

const NAMES: Array[String] = ["normal", "sert"]

@export var parry: PlayerParry
@export var feels: Array[ParrySettings]      ## NAMES ile aynı sırada

var index: int = 0


func _ready() -> void:
	choose(feels.find(parry.settings))       # oyunun kullandığı hisle açılır


func choose(new_index: int) -> void:
	index = new_index
	parry.feel_override = feels[index]
	text = "Parry: %s  [F2]" % NAMES[index]


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY_F2 and not parry.frozen:
		choose((index + 1) % feels.size())
