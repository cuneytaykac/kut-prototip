class_name TempoSwitch
extends Label
## Ana oyunda karar bekleyen tek deneme tuşu: F8 (ya da T) dövüşün temposunu değiştirir, oda baştan kurulur; sol altta yazar.
## Oyun düzenleyicinin içinde açıldıysa F8 onu durdurur: harf bunun için. Karar verilince bu düğüm sahneden çıkarılır.

@export var trial: SteppeTrial


func _ready() -> void:
	trial.choice_changed.connect(_write)
	trial.ready.connect(_write)


func _write() -> void:
	text = "Tempo: %s  [F8 / T]" % trial.tempo_title()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode in [KEY_F8, KEY_T]:
		trial.next_tempo.call_deferred()
