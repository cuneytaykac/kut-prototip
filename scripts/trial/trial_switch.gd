class_name TrialSwitch
extends Label
## Yalnız Kül Bozkırı denemesi: F7 (ya da Y) oyuncunun gücünü, F8 (ya da T) tempoyu, F9 (ya da G) düşmanın gelişini,
## F10 (ya da H) kırılmanın gücünü değiştirir; 2, 3 ve 4 üç his denemesini açıp kapatır (TrialTweaks). Adlarını sol altta yazar.
## Oyun düzenleyicinin içinde açıldıysa F8 onu durdurur: harfler bunun için.

@export var trial: SteppeTrial


func _ready() -> void:
	trial.choice_changed.connect(_write)
	trial.room_changed.connect(func(_index: int) -> void: _write())
	trial.ready.connect(_write)


func _write() -> void:
	text = "Güç: %s  [F7 / Y]\nTempo: %s  [F8 / T]      Geliş: %s  [F9 / G]      Kırılma: %s  [F10 / H]" % [trial.power_title(), trial.tempo_title(), trial.entrance_title(), trial.smash_title()]
	text += "\n" + "      ".join(TrialTweaks.TITLES.keys().map(func(tweak: TrialTweaks.Tweak) -> String:
		return "[%d]  %s: %s" % [tweak, TrialTweaks.TITLES[tweak], "açık" if trial.tweaks.is_on(tweak) else "kapalı"]))


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_F7, KEY_Y:
			trial.next_power.call_deferred()
		KEY_F8, KEY_T:
			trial.next_tempo.call_deferred()
		KEY_F9, KEY_G:
			trial.next_entrance.call_deferred()
		KEY_F10, KEY_H:
			trial.next_smash()
		KEY_2, KEY_3, KEY_4:
			trial.toggle((key.physical_keycode - KEY_0) as TrialTweaks.Tweak)
