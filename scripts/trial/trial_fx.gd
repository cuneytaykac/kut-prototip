class_name TrialFx
extends Node
## Isı denemesi: yalnız görünüş. Duraksama, kamera sarsıntısı, gövde parlaması, atılma gölgesi, kıvılcım.
## Süreler fizik karesiyle sayılır; oyun donukken (time_scale 0) bile ilerler.

const BODY_COLOR := Color(0.62, 0.56, 0.5, 1)
const GHOST_COLOR := Color(0.75, 0.75, 0.8, 0.45)

@export var body: ColorRect
@export var camera: Camera2D
@export var screen: ColorRect                  ## Bütün ekranı kaplayan beyaz örtü

var config: HeatTrialConfig
var _freeze_left: float = 0.0
var _shake_left: float = 0.0
var _shake_strength: float = 0.0
var _screen_left: float = 0.0
var _screen_time: float = 1.0
var _screen_strength: float = 0.0
var _flash_tween: Tween
var _host: Node2D


func _ready() -> void:
	_host = get_parent() as Node2D
	body.color = BODY_COLOR
	screen.visible = false


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _physics_process(_delta: float) -> void:
	var step := 1.0 / Engine.physics_ticks_per_second
	if _freeze_left > 0.0:
		_freeze_left -= step
		if _freeze_left <= 0.0:
			Engine.time_scale = 1.0
	if _shake_left > 0.0:
		_shake_left -= step
		if _shake_left > 0.0:
			camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_strength
		else:
			camera.offset = Vector2.ZERO
	if screen.visible:
		_screen_left -= step
		screen.color.a = _screen_strength * clampf(_screen_left / _screen_time, 0.0, 1.0)
		screen.visible = _screen_left > 0.0


## Oyunu çok kısa dondurur; üst üste gelirse uzun olan geçerlidir
func freeze(duration: float) -> void:
	if duration <= 0.0:
		return
	_freeze_left = maxf(_freeze_left, duration)
	Engine.time_scale = 0.0


func shake(strength: float, duration: float) -> void:
	if not config.screen_shake or strength <= 0.0:
		return
	_shake_strength = strength
	_shake_left = duration


## Ekran bir an ağarır ve söner
func flash_screen(strength: float, duration: float) -> void:
	if strength <= 0.0 or duration <= 0.0:
		return
	_screen_strength = strength
	_screen_time = duration
	_screen_left = duration
	screen.color.a = strength
	screen.visible = true


func set_body_color(c: Color) -> void:
	if _flash_tween:
		_flash_tween.kill()
	body.color = c


func clear_body_color() -> void:
	set_body_color(BODY_COLOR)


func flash_body(c: Color, back_time: float) -> void:
	set_body_color(c)
	_flash_tween = create_tween()
	_flash_tween.tween_property(body, "color", BODY_COLOR, back_time)


func spawn_afterimage() -> void:
	var ghost := ColorRect.new()
	ghost.size = body.size
	ghost.color = GHOST_COLOR
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var parent := _host.get_parent()
	parent.add_child(ghost)
	parent.move_child(ghost, _host.get_index())  # oyuncunun arkasında çizilsin
	ghost.global_position = body.global_position
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.0, 0.18)
	tw.tween_callback(ghost.queue_free)


## Noktadan saçılıp sönen küçük kareler (kıvılcım ya da buhar)
func burst(at: Vector2, count: int, color: Color, spread: float, rise: float, size: float, life: float) -> void:
	for i in count:
		var mote := ColorRect.new()
		mote.size = Vector2(size, size)
		mote.color = color
		mote.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_host.get_parent().add_child(mote)
		mote.global_position = at
		var goal := at + Vector2(randf_range(-spread, spread), randf_range(-spread, spread * 0.5) - rise)
		var tw := mote.create_tween().set_parallel()
		tw.tween_property(mote, "global_position", goal, life).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(mote, "modulate:a", 0.0, life)
		tw.chain().tween_callback(mote.queue_free)
