class_name HeatTrial
extends Node2D
## Isı denemesinin kökü: deneme tuşlarını dinler.
## 1 / 3: körmös sayısı · R: baştan · H: yardım · F1: hata ayıklama yazısı

@export var config: HeatTrialConfig

@onready var player: TrialPlayer = $Player
@onready var spawner: TrialSpawner = $Spawner
@onready var overlay: TrialOverlay = $Overlay


func _ready() -> void:
	overlay.setup(config, player, spawner)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_1:
			_restart(1)
		KEY_3:
			_restart(3)
		KEY_R:
			_restart(spawner.target_count)
		KEY_H:
			overlay.toggle_help()
		KEY_F1:
			overlay.toggle_debug()


func _restart(count: int) -> void:
	player.reset()
	spawner.restart(count)
