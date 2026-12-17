class_name DetourAltar
extends Node2D
## Parça 4.8 — Sapma Sunağı: odadaki bütün düşmanlar yenilince açılır.
## E: ödül (Kut Özü + Totem seçimi, dünya verir). Sonra dönüş kapısı olur: E ile ana yola dön.
## Kalan düşman sayısını DetourController bildirir (set_remaining).

signal used
signal returned

enum State { LOCKED, READY, USED }

var state: State = State.LOCKED
var remaining: int = 0
var _t: float = 0.0

@onready var crystal: ColorRect = $Crystal
@onready var glow: ColorRect = $Glow
@onready var prompt: Label = $Prompt
@onready var zone: InteractionZone = $InteractionZone


func _ready() -> void:
	zone.interacted.connect(_on_interacted)


func set_remaining(count: int) -> void:
	remaining = count
	if state == State.LOCKED and remaining <= 0:
		state = State.READY


func _process(delta: float) -> void:
	_t += delta
	match state:
		State.LOCKED:
			crystal.color = Color(0.3, 0.2, 0.4, 1)
			glow.visible = false
			prompt.text = "Kalan yaratık: %d" % remaining
		State.READY:
			crystal.color = Color(1.0, 0.75, 0.4, 1)
			glow.visible = true
			glow.modulate.a = 0.6 + 0.3 * sin(_t * 5.0)
			prompt.text = "[E] Sunağa dokun"
		State.USED:
			crystal.color = Color(0.55, 0.9, 0.85, 1)
			glow.visible = true
			glow.modulate.a = 0.4 + 0.2 * sin(_t * 3.0)
			prompt.text = "[E] Geri dön"
	prompt.visible = zone.has_player() or state == State.LOCKED


func _on_interacted(_p: Player) -> void:
	match state:
		State.READY:
			state = State.USED
			used.emit()
		State.USED:
			returned.emit()
