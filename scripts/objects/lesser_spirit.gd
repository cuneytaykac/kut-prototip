class_name LesserSpirit
extends Node2D
## Parça 4.4 — Küçük İye (kutsama ruhu)
## E ile kutsama ister. Sonuç oyuncunun Kara İz düzeyine bağlıdır (Notion: Küçük İye Kuralı):
##   Dengeli (<40): +2 can   ·   Ağır (40–69): +1 can (zayıf kutsama)   ·   Yoğun (70+): bozulma, can yok, +15 Kara İz
## Her İye bir kez kutsar, sonra söner.

@export var bless_full: int = 2
@export var bless_weak: int = 1
@export var corrupt_amount: int = 15

const COLOR_USED := Color(0.35, 0.45, 0.42, 1)
const COLOR_CORRUPT := Color(0.55, 0.25, 0.6, 1)

var used: bool = false
var _t: float = 0.0

@onready var body: ColorRect = $Body
@onready var halo: ColorRect = $Halo
@onready var prompt: Label = $Prompt
@onready var zone: InteractionZone = $InteractionZone


func _ready() -> void:
	zone.interacted.connect(_bless)
	prompt.text = "[E] Kutsama iste"


func _process(delta: float) -> void:
	_t += delta
	body.position.y = -22.0 + roundf(sin(_t * 2.5) * 2.0)  # süzülme
	halo.position.y = body.position.y - 4.0
	prompt.visible = not used and zone.has_player()
	if not used:
		halo.modulate.a = 0.5 + 0.3 * sin(_t * 3.0)


func _bless(p: Player) -> void:
	if used:
		return
	used = true
	var level := p.corruption_tier()
	if level == 1 and Meta.is_unlocked("spirit_friend"):
		level = 0  # İye Dostu: Ağır Kara İz'de de tam kutsama
	var whisper := Loadout.has_totem(&"spirit_whisper")
	if level == 2 and whisper:
		level = 1  # Ruh Fısıltısı: Yoğun Kara İz'de bozmaz
	var extra := int(whisper) + int(Loadout.has_resonance(&"movement"))
	halo.visible = false
	match level:
		0:
			p.heal(bless_full + extra)
		1:
			p.heal(bless_weak + extra)
		_:
			p.add_corruption(corrupt_amount)
			body.color = COLOR_CORRUPT
			var tw := create_tween()
			tw.tween_property(body, "color", COLOR_USED, 0.8)
			return
	body.color = COLOR_USED
