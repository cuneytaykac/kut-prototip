class_name TrialSwordView
extends Node2D
## Isı denemesi: kılıç kutusu. Isının ekrandaki TEK göstergesi: gri → uçtan kabzaya kızarır → beyaz-sarı.
## Açısı vuruşun aşamasından gelir. Oyun mantığı içermez.

const SEGMENTS := 12
const BLADE_LENGTH := 26.0
const BLADE_WIDTH := 4.0
const IDLE_ANGLE := -50.0
const HOLD_ANGLE := -150.0

const COLD_COLOR := Color(0.55, 0.57, 0.6, 1)
const DIM_COLOR := Color(0.55, 0.22, 0.16, 1)      ## Soğuk hâlde ucun belli belirsiz kızarması
const RED_COLOR := Color(0.9, 0.2, 0.08, 1)        ## Kızıl girişi
const ORANGE_COLOR := Color(1.0, 0.55, 0.12, 1)    ## Akkora yakın
const WHITE_COLOR := Color(1.0, 0.97, 0.78, 1)
const DARK_COLOR := Color(0.1, 0.13, 0.28, 1)      ## Kararma
const HILT_COLOR := Color(0.3, 0.22, 0.16, 1)
const DARK_TIME := 0.7

var config: HeatTrialConfig
var heat: TrialHeat
var combat: TrialCombat
var facing: float = 1.0
var _angle: float = IDLE_ANGLE
var _dark_left: float = 0.0


## Kılıç kararır (su verme ya da akkorun bitmesi)
func darken() -> void:
	_dark_left = DARK_TIME


func _process(delta: float) -> void:
	_dark_left -= delta
	_angle = _target_angle(delta)
	queue_redraw()


func _target_angle(delta: float) -> float:
	if combat.is_striking():
		var strike := combat.current_strike()
		match combat.phase:
			TrialCombat.Phase.STARTUP:
				return lerpf(_angle, strike.swing_from, 0.6)
			TrialCombat.Phase.ACTIVE:
				return lerpf(strike.swing_from, strike.swing_to, combat.phase_ratio())
		return strike.swing_to
	var rest := lerpf(IDLE_ANGLE, HOLD_ANGLE, combat.hold_ratio())
	return lerpf(_angle, rest, minf(delta * 22.0, 1.0))


func _draw() -> void:
	var shake := Vector2.ZERO
	if heat.is_warning():
		shake = Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5))
	var radians := deg_to_rad(_angle)
	draw_set_transform(Vector2(4.0 * facing, 0.0) + shake, radians if facing > 0.0 else PI - radians)
	if heat.is_white():
		draw_rect(Rect2(0.0, -BLADE_WIDTH, BLADE_LENGTH + 2.0, BLADE_WIDTH * 2.0), Color(1.0, 0.85, 0.4, 0.35))
	var step := BLADE_LENGTH / SEGMENTS
	for i in SEGMENTS:
		draw_rect(Rect2(i * step, -BLADE_WIDTH / 2.0, step + 0.1, BLADE_WIDTH), color_at((i + 0.5) / SEGMENTS))
	draw_rect(Rect2(-5.0, -1.5, 5.0, 3.0), HILT_COLOR)
	draw_rect(Rect2(-1.0, -3.5, 2.0, 7.0), HILT_COLOR)


## Ağzın bir noktasının rengi. along: 0 kabza, 1 uç
func color_at(along: float) -> Color:
	if heat.is_white():
		# Son anlarda beyazla turuncu arasında titreşir
		if heat.is_warning() and fmod(heat.white_left, 0.16) < 0.08:
			return ORANGE_COLOR
		return WHITE_COLOR
	var glow := _glow_at(along)
	var hot := DIM_COLOR
	if heat.stage == TrialHeat.Stage.RED:
		hot = RED_COLOR.lerp(ORANGE_COLOR, inverse_lerp(config.red_threshold, config.heat_max, heat.value))
	var color := COLD_COLOR.lerp(hot, glow)
	if _dark_left > 0.0:
		color = color.lerp(DARK_COLOR, clampf(_dark_left / DARK_TIME * 1.6, 0.0, 1.0))
	return color


## Isı arttıkça kızarma uçtan kabzaya iner
func _glow_at(along: float) -> float:
	if heat.value < config.tip_glow_start:
		return 0.0
	var filled := lerpf(0.15, 1.15, inverse_lerp(config.tip_glow_start, config.heat_max, heat.value))
	return clampf((along - (1.0 - filled)) / 0.2, 0.0, 1.0)
