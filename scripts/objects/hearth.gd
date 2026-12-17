class_name Hearth
extends Node2D
## Parça 4.3 — Ocak
## Sönükken E ile harlanır (ilk Ocak ücretsiz, sonrakiler Kut Kıvılcımı ister). Harlanınca can dolar, Kara İz arınır.
## Yanan Ocak'ta E = dinlen (gerekirse) + Ocak menüsü (4.6). Yazı çıkmaz; geri bildirim ateşin parlamasıdır.
## Oyuncuyu InteractionZone bildirir.

signal lit_up(hearth: Hearth)
signal rested(hearth: Hearth)
signal menu_requested(hearth: Hearth)

@export var kindle_cost: int = 5

var is_lit: bool = false
var _t: float = 0.0
var _burst: float = 0.0
var _deny_timer: float = 0.0  ## "Yetersiz Kut" yazısının ekranda kalma süresi

@onready var glow: ColorRect = $Glow
@onready var flames: Node2D = $Flames
@onready var embers: ColorRect = $Embers
@onready var prompt: Label = $Prompt
@onready var zone: InteractionZone = $InteractionZone


func _ready() -> void:
	zone.interacted.connect(_interact)
	_apply_visual()


func set_lit(value: bool) -> void:
	is_lit = value
	if is_node_ready():
		_apply_visual()


func _process(delta: float) -> void:
	_t += delta
	_deny_timer -= delta
	prompt.visible = zone.has_player() or _deny_timer > 0.0
	if zone.has_player() and _deny_timer <= 0.0:
		if is_lit:
			prompt.text = "[E] Ocak"
		elif kindle_cost == 0:
			prompt.text = "[E] Harla"
		else:
			prompt.text = "[E] Harla (%d Kut)" % kindle_cost
	if is_lit:
		# Alev titreşimi ve sıcak ışık
		for i in flames.get_child_count():
			var f := flames.get_child(i) as ColorRect
			f.offset_top = -roundf(8.0 + 4.0 * sin(_t * 9.0 + i * 2.1) + 2.0 * sin(_t * 23.0 + i))
		_burst = maxf(_burst - delta * 2.0, 0.0)
		glow.modulate.a = clampf(0.75 + 0.15 * sin(_t * 7.0) + _burst, 0.0, 1.0)
		glow.scale = Vector2.ONE * (1.0 + _burst * 0.5)
	else:
		embers.modulate.a = 0.45 + 0.3 * sin(_t * 2.0)


func _interact(p: Player) -> void:
	if is_lit:
		# Dinlen (can + Kara İz) ve Ocak menüsünü aç
		if p.needs_rest():
			p.rest()
			_burst = 0.8
		_deny_timer = 0.0
		rested.emit(self)
		menu_requested.emit(self)
		return
	if kindle_cost > 0 and not p.spend_sparks(kindle_cost):
		prompt.text = "Yetersiz Kut (%d/%d)" % [p.spark_count(), kindle_cost]
		_deny_timer = 1.2
		return
	set_lit(true)
	_burst = 1.0
	p.rest()
	_deny_timer = 0.0
	lit_up.emit(self)


func _apply_visual() -> void:
	flames.visible = is_lit
	glow.visible = is_lit
	embers.modulate.a = 1.0 if is_lit else 0.6
	embers.color = Color(1.0, 0.45, 0.15, 1) if is_lit else Color(0.45, 0.15, 0.1, 1)
