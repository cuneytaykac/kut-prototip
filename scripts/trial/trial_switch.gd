class_name TrialSwitch
extends Label
## Yalnız Kül Bozkırı denemesi: F8 (ya da T) tempoyu, 8 his denemesini (TrialTweaks) değiştirir; sol altta yazar.
## F7 (ya da Y) oyuncunun gücünü değiştirir: sınama aracı, yalnız açılıştakinden başkası seçiliyken yazar.
## Oyun düzenleyicinin içinde açıldıysa F8 onu durdurur: harfler bunun için.

const GAP := "      "

@export var trial: SteppeTrial


func _ready() -> void:
	trial.choice_changed.connect(_write)
	trial.room_changed.connect(func(_index: int) -> void: _write())
	trial.ready.connect(_write)


func _write() -> void:
	var first := "Tempo: %s  [F8 / T]" % trial.tempo_title()
	if trial.power_index > 0:
		first += GAP + "Güç: %s  [F7 / Y]" % trial.power_title()
	var keys := TrialTweaks.TITLES.keys().map(func(tweak: TrialTweaks.Tweak) -> String:
		return "[%d]  %s: %s" % [tweak, TrialTweaks.TITLES[tweak], "açık" if trial.tweaks.is_on(tweak) else "kapalı"])
	text = first + "\n" + GAP.join(keys)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_F7, KEY_Y:
			trial.next_power.call_deferred()
		KEY_F8, KEY_T:
			trial.next_tempo.call_deferred()
		KEY_8:
			trial.toggle((key.physical_keycode - KEY_0) as TrialTweaks.Tweak)
