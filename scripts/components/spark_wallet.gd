class_name SparkWallet
extends Node
## R5 — Koşu içi Kut Kıvılcımı cüzdanı

signal changed(amount: int)

var amount: int = 0


func set_amount(value: int) -> void:
	amount = maxi(value, 0)
	changed.emit(amount)


func add(value: int) -> void:
	set_amount(amount + value)


func spend(value: int) -> bool:
	if amount < value:
		return false
	set_amount(amount - value)
	return true
