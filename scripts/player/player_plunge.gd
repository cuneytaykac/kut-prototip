class_name PlayerPlunge
extends Node
## Aşağı vuruş: havada AŞAĞI + vuruş. Çok kısa asılı kalır, sonra dümdüz ve hızlı iner.
## Hasarı bu bileşen vermez: yere değince oyuncu PlayerCombat'ın çarpışını başlatır.

signal dive_started                          ## Asılı kalma bitti, iniş başladı
signal landed

@export var hang_time: float = 0.08          ## İnişten önce havada asılı kalma (sn)
@export var fall_speed: float = 560.0        ## İniş hızı (birim/sn); normal düşüş sınırından hızlı olmalı

var diving: bool = false                     ## Asılı kalma bitti mi
var _hang_timer: float = 0.0


func start() -> void:
	diving = false
	_hang_timer = hang_time


func process(body: CharacterBody2D, delta: float) -> void:
	if not diving:
		_hang_timer -= delta
		if _hang_timer <= 0.0:
			diving = true
			dive_started.emit()
	body.velocity = Vector2(0.0, fall_speed if diving else 0.0)


func finish() -> void:
	diving = false
	landed.emit()


func interrupt() -> void:
	diving = false
