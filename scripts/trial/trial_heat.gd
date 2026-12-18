class_name TrialHeat
extends Node
## Isı denemesi: silahın ısısı. Yalnız sayıyı ve hâli tutar; renk, ses ve hasar başkalarının işi.
## Soğuk 0–39 · Kızıl 40–99 · Akkor: 100'e varınca süreli. Akkorken ısı yerine kalan süre işler.

signal stage_changed(stage: Stage)
signal white_started
signal white_expired                       ## Akkor harcanmadan bitti: kılıç karardı, ısı sıfır
signal quenched
signal warning_changed(on: bool)           ## Akkorun son anları: kılıç titreşir

enum Stage { COLD, RED, WHITE }

var config: HeatTrialConfig
var value: float = 0.0
var white_left: float = 0.0
var stage: Stage = Stage.COLD
var clock_paused: bool = false             ## Su verme savrulurken akkor süresi işlemez
var _idle: float = 0.0
var _warning: bool = false


func tick(delta: float) -> void:
	if is_white():
		if not clock_paused:
			_set_white_left(white_left - delta)
		return
	_idle += delta
	if _idle >= config.idle_delay and value > 0.0:
		_set_value(value - config.idle_cooling * delta)


func is_white() -> bool:
	return stage == Stage.WHITE


func is_warning() -> bool:
	return _warning


## Silahı yalnız isabet ısıtır. Akkorken ısı eklenmez, süre de uzamaz.
func add(amount: float) -> void:
	_idle = 0.0
	if not is_white():
		_set_value(value + amount)


func on_hurt() -> void:
	if is_white():
		_set_white_left(white_left - config.white_hurt_loss)
	else:
		_set_value(value - config.hurt_heat_loss)


## Bütün ısıyı harcar; kalan tam saniye sayısını döndürür
func quench() -> int:
	var seconds := int(floorf(white_left))
	_leave_white(config.heat_after_quench)
	quenched.emit()
	return seconds


func reset() -> void:
	clock_paused = false
	_leave_white(0.0)


func _set_value(v: float) -> void:
	value = clampf(v, 0.0, config.heat_max)
	if value >= config.heat_max:
		white_left = config.white_duration
		_set_stage(Stage.WHITE)
		white_started.emit()
	else:
		_set_stage(Stage.RED if value >= config.red_threshold else Stage.COLD)


func _set_white_left(v: float) -> void:
	white_left = v
	if white_left <= 0.0:
		_leave_white(0.0)
		white_expired.emit()
	else:
		_set_warning(white_left <= config.white_warning_time)


func _leave_white(new_value: float) -> void:
	white_left = 0.0
	_idle = 0.0
	_set_warning(false)
	_set_value(new_value)


func _set_stage(s: Stage) -> void:
	if s == stage:
		return
	stage = s
	stage_changed.emit(s)


func _set_warning(on: bool) -> void:
	if on == _warning:
		return
	_warning = on
	warning_changed.emit(on)
