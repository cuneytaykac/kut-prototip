class_name TrialSwitch
extends Label
## Yalnız Kül Bozkırı denemesi: F8 (ya da T) tempoyu değiştirir; sol altta yazar.
## F7 (ya da Y) oyuncunun gücünü değiştirir: sınama aracı, yalnız açılıştakinden başkası seçiliyken yazar.
## Oyun düzenleyicinin içinde açıldıysa F8 onu durdurur: harfler bunun için.

const GAP := "      "

@export var trial: SteppeTrial


func _ready() -> void:
	trial.choice_changed.connect(_write)
	trial.room_changed.connect(func(_index: int) -> void: _write())
	trial.ready.connect(_write)
	trial.ready.connect(func() -> void: add_child(GuardSwitch.new(trial.tweaks.guards)))   # 0 tuşu: savunan Körmös (deneme)


func _write() -> void:
	text = "Tempo: %s  [F8 / T]" % trial.tempo_title()
	if trial.power_index > 0:
		text += GAP + "Güç: %s  [F7 / Y]" % trial.power_title()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_F7, KEY_Y:
			trial.next_power.call_deferred()
		KEY_F8, KEY_T:
			trial.next_tempo.call_deferred()
