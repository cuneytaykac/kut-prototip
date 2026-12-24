class_name StepSwitch
extends Label
## Test odası: U, çırağın adım sesi takımını değiştirir (StepSounds), köşede hangisinin çaldığını yazar.
## Karar bekleyen deneme: karar çıkınca bu düğüm ve seçilmeyen takımlar kalkar.

const KEY := KEY_U

@export var player: Player

@onready var _steps: StepSounds = player.get_node("StepSounds") as StepSounds


func _ready() -> void:
	_steps.chosen.connect(_write)
	_write()


func _write() -> void:
	text = line(_steps)


static func line(steps: StepSounds) -> String:
	return "Adım sesi: %s  [%s]" % [steps.title(), OS.get_keycode_string(KEY)]


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY:
		_steps.next()
