class_name Health
extends Node
## R5 — Can bileşeni. Sadece sayıyı tutar; dokunulmazlık ve tepkiler sahibinde.

signal changed(hp: int, max_hp: int)
signal depleted

@export var max_hp: int = 5

var hp: int


func _ready() -> void:
	hp = max_hp


func is_full() -> bool:
	return hp >= max_hp


func set_max_hp(value: int, keep_missing: bool = true) -> void:
	## Kalıcı can artışı mevcut canı da artırır (keep_missing = eksik can aynı kalır)
	var gained := value - max_hp
	max_hp = value
	hp = clampi(hp + gained, 0, max_hp) if keep_missing else mini(hp, max_hp)
	changed.emit(hp, max_hp)


func damage(amount: int) -> void:
	hp = maxi(hp - amount, 0)
	changed.emit(hp, max_hp)
	if hp == 0:
		depleted.emit()


func heal(amount: int) -> void:
	hp = mini(hp + amount, max_hp)
	changed.emit(hp, max_hp)


func set_hp(value: int) -> void:
	hp = clampi(value, 0, max_hp)
	changed.emit(hp, max_hp)


func fill() -> void:
	set_hp(max_hp)
