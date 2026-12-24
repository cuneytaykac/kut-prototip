class_name PlayerFx
extends Node
## R5 — Oyuncunun görsel geri bildirimleri: renk parlaması, vuruş duraksaması, kamera sarsıntısı,
## dash gölgesi, can yenileme ve yatıştırma zerreleri. Oyun mantığı içermez.

const BODY_COLOR := Color(0.86, 0.55, 0.24, 1)
const GHOST_COLOR := Color(1.0, 0.7, 0.35, 0.5)

@export var body: ColorRect                  ## Renkli kutu (katmanlı görsel kapalıyken görünen)
@export var camera: Camera2D
@export var hitstop_light: float = 0.045     ## Vuruş isabet edince oyunun duraksaması (1. ve 2. vuruş)
@export var hitstop_heavy: float = 0.09      ## Bitirici vuruşta duraksama
@export var shake_heavy: float = 2.0         ## Bitirici vuruşta kamera sarsıntısı (piksel)
@export var hitstop_slam: float = 0.05       ## Aşağı vuruş boşa yere çarpınca duraksama (isabette bitiricininki geçerli)
@export var shake_slam: float = 2.0          ## Boşa çarpışta kamera sarsıntısı (piksel)
@export var shake_slam_time: float = 0.1
@export var ghost_trail: bool = false        ## Dash'te karakterin siluet kopyaları (yerini hız çizgileri aldı); renkli kutuyu etkilemez
@export var dash_tint: bool = false          ## Dash boyunca gövdeye binen renk (kutu döneminden); renkli kutuyu etkilemez
@export_range(0.0, 1.0) var overlay_strength: float = 0.55  ## Katmanlı görselde parlama renginin gücü

var visual: PlayerVisual                     ## Katmanlı karakter; kutu kullanılıyorsa null (oyuncu verir)

var _hitstop_running: bool = false
var _hitstop_id: int = 0
var _shake_id: int = 0                       ## reset() süren sarsıntıları bununla durdurur
var _host: Node2D


func _ready() -> void:
	_host = get_parent() as Node2D


## Oda değişti: süren duraksama ve sarsıntı yeni odaya taşınmasın
func reset() -> void:
	_hitstop_id += 1
	_shake_id += 1
	camera.offset = Vector2.ZERO
	if _hitstop_running:
		_hitstop_running = false
		Engine.time_scale = 1.0


func set_dash_color(c: Color) -> void:
	body.color = c
	if visual and dash_tint:
		visual.set_overlay(c, overlay_strength)


func clear_color() -> void:
	body.color = BODY_COLOR
	if visual:
		visual.set_overlay(BODY_COLOR, 0.0)


func flash(c: Color, back_time: float) -> void:
	if visual:
		visual.flash(c, overlay_strength, back_time)
	body.color = c
	var tw := create_tween()
	tw.tween_property(body, "color", BODY_COLOR, back_time)


func on_hit_landed(step: AttackStep) -> void:
	if step.hitstop > 0.0:
		hitstop(step.hitstop)
	else:
		hitstop(hitstop_heavy if step.heavy else hitstop_light)
	if step.heavy:
		shake(step.shake if step.shake > 0.0 else shake_heavy, 0.1)


## İsabet varsa duraksamayı ve sarsıntıyı on_hit_landed zaten verdi
func on_slammed(hit_any: bool) -> void:
	if hit_any:
		return
	hitstop(hitstop_slam)
	shake(shake_slam, shake_slam_time)


## override: süren duraksamanın yerini alır, yoksa süren varken yenisi yok sayılır
func hitstop(duration: float, override: bool = false) -> void:
	# Oyunu çok kısa dondur: vuruşun "oturma" hissi
	if _hitstop_running and not override:
		return
	_hitstop_running = true
	_hitstop_id += 1
	var id := _hitstop_id
	Engine.time_scale = 0.0
	await get_tree().create_timer(duration, true, false, true).timeout
	if id != _hitstop_id:
		return
	Engine.time_scale = 1.0
	_hitstop_running = false


## Süren sarsıntı biter: yerine başkası gelecek
func still() -> void:
	_shake_id += 1
	camera.offset = Vector2.ZERO


func shake(strength: float, duration: float) -> void:
	if not Settings.screen_shake:
		return  # Ayarlar > Oyun > Ekran sarsıntısı kapalı
	var id := _shake_id
	var t := 0.0
	while t < duration:
		camera.offset = Vector2(randf_range(-strength, strength), randf_range(-strength, strength)).round()
		await get_tree().create_timer(0.02, true, false, true).timeout
		if id != _shake_id:
			return
		t += 0.02
	camera.offset = Vector2.ZERO


## Yönlü sarsıntı: görüntü önce `direction` yönüne itilir, geri sallanarak söner. swings 0.5: tek itiş, geri sallanmaz
func jolt(direction: Vector2, strength: float, duration: float, swings: float = 3.0) -> void:
	if not Settings.screen_shake:
		return
	var id := _shake_id
	var t := 0.0
	while t < duration:
		var left := 1.0 - t / duration
		camera.offset = (-direction.normalized() * strength * left * cos(t / duration * PI * swings)).round()
		await get_tree().create_timer(0.016, true, false, true).timeout
		if id != _shake_id:
			return
		t += 0.016
	camera.offset = Vector2.ZERO


func spawn_afterimage() -> void:
	# Dash'in arkasında kalan, sönen gölge izi
	if visual:
		if not ghost_trail:
			return
		var shadow := visual.create_ghost(GHOST_COLOR)
		_add_behind(shadow)
		shadow.global_position = visual.global_position
		_fade_out(shadow, "self_modulate:a")
		return
	var ghost := ColorRect.new()
	ghost.size = body.size
	ghost.color = GHOST_COLOR
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_behind(ghost)
	ghost.global_position = body.global_position
	_fade_out(ghost, "modulate:a")


func _fade_out(ghost: CanvasItem, alpha_property: NodePath) -> void:
	var tw := ghost.create_tween()
	tw.tween_property(ghost, alpha_property, 0.0, 0.18)
	tw.tween_callback(ghost.queue_free)


func heal_motes() -> void:
	# Can yenilenmesi: gövdenin çevresinden yukarı süzülüp sönen sıcak ışık kıvılcımları
	for i in 12:
		var mote := _mote(Color(1.0, 0.85, 0.45, 1) if i % 3 else Color(1.0, 0.98, 0.8, 1))
		mote.global_position = _host.global_position + Vector2(randf_range(-11.0, 9.0), randf_range(-30.0, -2.0))
		mote.modulate.a = 0.0
		var rise := randf_range(16.0, 28.0)
		var dur := randf_range(0.55, 0.85)
		var t := mote.create_tween()
		t.tween_interval(i * 0.04)
		t.tween_property(mote, "modulate:a", 1.0, 0.08)
		t.parallel().tween_property(mote, "position:y", mote.position.y - rise, dur)
		t.tween_property(mote, "modulate:a", 0.0, 0.2)
		t.tween_callback(mote.queue_free)


func soothe_motes() -> void:
	# Yatıştırma: karakterden mor zerreler çekilip sıcak kıvılcımla söner
	for i in 8:
		var mote := _mote(Color(0.5, 0.25, 0.7, 1))
		mote.global_position = _host.global_position + Vector2(randf_range(-10.0, 8.0), randf_range(-30.0, -4.0))
		var dir := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, -0.2)).normalized() * randf_range(12.0, 22.0)
		var t := mote.create_tween()
		t.tween_property(mote, "position", mote.position + dir, 0.4)
		t.parallel().tween_property(mote, "color", Color(1.0, 0.8, 0.4, 0.0), 0.4)
		t.tween_callback(mote.queue_free)


func _mote(c: Color) -> ColorRect:
	var mote := ColorRect.new()
	mote.size = Vector2(2, 2)
	mote.color = c
	mote.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_host.get_parent().add_child(mote)
	return mote


func _add_behind(node: CanvasItem) -> void:
	var parent := _host.get_parent()
	parent.add_child(node)
	parent.move_child(node, _host.get_index())  # karakterin arkasında çizilsin
