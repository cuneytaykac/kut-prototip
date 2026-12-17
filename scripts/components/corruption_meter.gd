class_name CorruptionMeter
extends Node
## R5 — Kara İz göstergesi (0–100) ve düzeyleri.
## 0 = Dengeli, 1 = Ağır (İye kutsaması zayıflar), 2 = Yoğun (fazladan hasar, İye bozulur)

signal changed(value: int, tier: int)

@export var max_value: int = 100
@export var heavy_threshold: int = 40
@export var dense_threshold: int = 70

var value: int = 0


func set_value(v: int) -> void:
	value = clampi(v, 0, max_value)
	changed.emit(value, tier())


func add(amount: int) -> void:
	set_value(value + amount)


func tier() -> int:
	if value >= dense_threshold:
		return 2
	if value >= heavy_threshold:
		return 1
	return 0


func is_dense() -> bool:
	return value >= dense_threshold
