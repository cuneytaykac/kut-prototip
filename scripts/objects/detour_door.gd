class_name DetourDoor
extends Node2D
## Parça 4.8 — Sapma Kapısı: isteğe bağlı, yüksek Kara İz riskli yan odaya giriş.
## Koşu başına bir kez girilir; dönüşte mühürlenir.
## Uzaktan fark edilsin diye: parlak çerçeve, nabız gibi atan mor hale, yukarı süzülen Kara Sis zerreleri.
## İki alan: NoticeZone (yaklaşınca ad görünür) ve InteractionZone (E ile giriş).

signal entered(door: DetourDoor)

var sealed: bool = false
var _t: float = 0.0
var _mote_timer: float = 0.0

@onready var halo: ColorRect = $Halo
@onready var inner: ColorRect = $Inner
@onready var prompt: Label = $Prompt
@onready var notice_zone: InteractionZone = $NoticeZone
@onready var zone: InteractionZone = $InteractionZone


func set_sealed(v: bool) -> void:
	sealed = v
	if is_node_ready():
		_apply()


func _ready() -> void:
	zone.interacted.connect(_on_interacted)
	notice_zone.set_process_unhandled_input(false)  # sadece fark etme alanı
	_apply()


func _apply() -> void:
	inner.color = Color(0.3, 0.29, 0.32, 1) if sealed else Color(0.62, 0.32, 0.92, 1)
	halo.visible = not sealed


func _process(delta: float) -> void:
	_t += delta
	if sealed:
		prompt.visible = false
		return
	inner.modulate.a = 0.7 + 0.3 * sin(_t * 4.0)
	halo.modulate.a = 0.6 + 0.4 * sin(_t * 2.5)
	_mote_timer -= delta
	if _mote_timer <= 0.0:
		_mote_timer = 0.12
		_spawn_mote()
	prompt.visible = notice_zone.has_player() or zone.has_player()
	prompt.text = "[E] Gir · yüksek Kara İz" if zone.has_player() else "Sapma Kapısı"


func _on_interacted(_p: Player) -> void:
	if not sealed:
		entered.emit(self)


func _spawn_mote() -> void:
	var m := ColorRect.new()
	m.size = Vector2(2, 2)
	m.color = Color(0.7, 0.4, 1.0, 1)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.position = Vector2(randf_range(-9.0, 7.0), randf_range(-10.0, -2.0))
	add_child(m)
	var t := m.create_tween()
	t.tween_property(m, "position:y", m.position.y - randf_range(30.0, 46.0), 1.2)
	t.parallel().tween_property(m, "modulate:a", 0.0, 1.2)
	t.tween_callback(m.queue_free)
