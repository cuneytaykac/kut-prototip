class_name ArcherVisual
extends Node2D
## Okçu Körmös'ün görünüşü: bekleme, yürüyüş, atış, darbe. Kareler tools/pack_archer_anim.py'den; kök hepsinde
## aynı yerde, atışın hücresi büyük (kol ve ok başın üstüne çıkar). Nişan alan atışın orta kareleri katmanlıdır (AimFigure).

@export var walk_clip: WalkCycle
@export var idle_clip: TimedClip
@export var shot_clip: TimedClip
@export var hurt_clip: TimedClip
@export var flash_time: float = 0.12
@export var hit_ash: DustBurst
@export var hit_ash_height: float = 24.0
@export var death_hold: float = 0.15         ## Çözülmeden önce en açık darbe karesinde kaldığı süre (sn)
@export var death_flash_time: float = 0.05
@export var halt_frames: Array[int] = [22, 23, 24, 25]    ## Yürüyüşün beklemeye en yakın kareleri: devriyede bunlarda durur

var _travel: float = 0.0
var _idle_time: float = 0.0
var _hurt_time: float = 0.0
var _hit_direction: float = 0.0
var _flash_tween: Tween
var _death_tween: Tween

@onready var stance: Node2D = $Figure/Stance
@onready var walk_figure: Node2D = $Figure/Walk
@onready var shot_figure: Node2D = $Figure/Shot
@onready var aim_figure: AimFigure = $Figure/Aim
@onready var hurt_figure: Node2D = $Figure/Hurt
@onready var ash: PixelDust = $Ash
@onready var ash_dissolve: AshDissolve = $AshDissolve
@onready var _hurt_body: Sprite2D = $Figure/Hurt/Body
@onready var _material: ShaderMaterial = _hurt_body.material as ShaderMaterial


func _ready() -> void:
	ash_dissolve.prepare(_hurt_body, hurt_clip.hold_frame)
	stand()


func _process(delta: float) -> void:
	if stance.visible:
		_idle_time += delta
		_set_frame(stance, idle_clip.looped_frame_at(_idle_time))
	elif hurt_figure.visible:
		_hurt_time += delta
		_set_frame(hurt_figure, mini(hurt_clip.frame_at(_hurt_time), hurt_clip.durations.size() - 1))


func face(direction: float) -> void:
	scale.x = -signf(direction)


func walk(distance: float) -> void:
	if not walk_figure.visible:
		_travel = walk_clip.start_of(walk_clip.start_frame) + 0.001
	_travel = fposmod(_travel + distance, walk_clip.distance)
	_set_frame(walk_figure, walk_clip.frame_at(_travel))
	_show(walk_figure)


## Ayakları beklemeye denk gelene dek yürüyeceği yol, önce `ahead` kadar gitse; 0: orada durabilir
func way_to_halt(ahead: float = 0.0) -> float:
	if ahead == 0.0 and not walk_figure.visible:
		return 0.0
	var from := _travel if walk_figure.visible else walk_clip.start_of(walk_clip.start_frame)
	return ahead + walk_clip.way_to(halt_frames, from + ahead)


## Hamlenin başından beri geçen süreyle, her fizik karesinde
func shoot(time: float) -> void:
	_set_frame(shot_figure, mini(shot_clip.frame_at(time), shot_clip.durations.size() - 1))
	_show(shot_figure)


## Nişan alan atış: üst gövde açıya döner
func aim(time: float, angle: float) -> void:
	var frame := shot_clip.frame_at(time)
	if not aim_figure.covers(frame):
		shoot(time)
		return
	aim_figure.show_frame(frame, time, angle)
	_show(aim_figure)


## Germede döndü (face çağrıldı): geçiş çizen görünüş doldurur
func turn() -> void:
	pass


## Gökten indi: atışın son karelerindeki gibi diz çökmüş, left sonra ayakta
func rise(left: float) -> void:
	shoot(shot_clip.length() - left)


func hurt() -> void:
	_hurt_time = 0.0
	_set_frame(hurt_figure, 0)
	_show(hurt_figure)


func stand() -> void:
	_idle_time = 0.0
	_set_frame(stance, 0)
	_show(stance)


func flash(direction: float) -> void:
	_hit_direction = direction
	_fade_flash(flash_time)
	ash.emit_burst(hit_ash, global_position + Vector2(0.0, -hit_ash_height), direction)


## Ölürken görünen duruş
func corpse() -> Sprite2D:
	set_process(false)
	_set_frame(hurt_figure, hurt_clip.hold_frame)
	_show(hurt_figure)
	return _hurt_body


## Dönen tween kül de sönünce biter
func dissolve() -> Tween:
	corpse()
	_fade_flash(death_flash_time)
	_death_tween = create_tween()
	_death_tween.tween_interval(death_hold)
	_death_tween.tween_callback(func() -> void: ash_dissolve.play(_hurt_body, global_position.y, _hit_direction))
	_death_tween.tween_interval(ash_dissolve.length())
	return _death_tween


func restore() -> void:
	if _death_tween:
		_death_tween.kill()
	ash_dissolve.reset()
	set_process(true)
	_set_flash(0.0)
	stand()


func _fade_flash(duration: float) -> void:
	_set_flash(1.0)
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_method(_set_flash, 1.0, 0.0, duration)


func _set_flash(amount: float) -> void:
	_material.set_shader_parameter(&"overlay_amount", amount)


func _show(wanted: Node2D) -> void:
	for pose: Node2D in [stance, walk_figure, shot_figure, aim_figure, hurt_figure]:
		pose.visible = pose == wanted


## Göz ışığı sayfası gövdeyle aynı düzende; yanmadığı karede boştur
func _set_frame(pose: Node2D, frame: int) -> void:
	for sprite: Sprite2D in pose.get_children():
		sprite.frame = frame
