class_name WindStep
extends TotemEffect
## Yel Adımı: kılıç birine değince dash hemen dolar (bekleme biter, havadaysa hava hakkı da geri gelir).
## Boşa atılan dash kendi beklemesini bekler. Hasara dokunmaz.

var _hits: int = 0                           ## Son dolumdan beri değen savuruşlar; dash doluyken de birikir
var _refilled: bool = false                  ## Sıradaki dash'i bu Totem doldurdu
var _flying: bool = false                    ## O dash sürüyor
var _dust: WindDust = WindDust.new()

@onready var _rules: WindStepRules = totem.settings as WindStepRules


func _ready() -> void:
	add_child(_dust)
	player.combat.hit_landed.connect(_on_hit_landed)
	player.dash.started.connect(_on_dash_started)


func _on_hit_landed(_step: AttackStep) -> void:
	if player.combat.is_first_target():      # bir savuruş kaç düşmana değerse değsin bir isabettir
		_hits = mini(_hits + 1, _rules.hits)
	if _hits < _rules.hits or player.dash.is_full():
		return
	_hits = 0
	_refilled = true
	player.dash.refill()
	_dust.ring(player.global_position, _rules)


func _on_dash_started() -> void:
	_flying = _refilled
	_refilled = false
	if _flying and player.visual:
		(player.get_node(^"Effects") as PlayerEffects).speed_lines.stretch(_rules.line_stretch)


func _physics_process(delta: float) -> void:
	if delta <= 0.0 or not _flying:
		return
	_flying = player.state == Player.State.DASH
	if _flying:
		_dust.part(player.global_position, player.dash.direction, _rules)
