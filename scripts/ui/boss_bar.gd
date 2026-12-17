class_name BossBar
extends Control
## 4.9 — Boss göstergesi (alt orta). Uyanıştan sonra görünür.
## 12 mor dilim = Kara İz katmanı; kırılınca altın çubuk = arındırma penceresinin kalan süresi.
## Bütün veriler Events'ten gelir.

const BAR := Rect2(140, 248, 200, 5)
const LAYER_COLOR := Color(0.56, 0.36, 0.82)
const LAYER_EMPTY := Color(0.23, 0.19, 0.26)
const WINDOW_COLOR := Color(0.95, 0.77, 0.42)
const WINDOW_BG := Color(0.17, 0.15, 0.09)
const TEXT_COLOR := Color(0.91, 0.89, 0.85)

var title: String = ""
var layer: int = 0
var layer_max: int = 1
var window_ratio: float = -1.0
var _message: String = ""
var _message_timer: float = 0.0
var _flash: float = 0.0


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Events.boss_awakened.connect(_on_awakened)
	Events.boss_layer_changed.connect(_on_layer_changed)
	Events.boss_purify_window.connect(func(ratio: float) -> void:
		window_ratio = ratio
		queue_redraw())
	Events.boss_message.connect(func(text: String) -> void:
		_message = text
		_message_timer = 1.5
		queue_redraw())
	Events.boss_purified.connect(hide)
	Events.run_started.connect(hide)


func _on_awakened(display_name: String, value: int, max_value: int) -> void:
	title = display_name
	layer = value
	layer_max = max_value
	window_ratio = -1.0
	show()
	queue_redraw()


func _on_layer_changed(value: int, max_value: int) -> void:
	if value < layer:
		_flash = 1.0
	layer = value
	layer_max = max_value
	queue_redraw()


func _process(delta: float) -> void:
	if _message_timer > 0.0 or _flash > 0.0:
		_message_timer -= delta
		_flash = maxf(_flash - delta * 4.0, 0.0)
		queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var in_window := window_ratio >= 0.0
	var label := _message if _message_timer > 0.0 else ("Arındırma penceresi" if in_window else title)
	draw_string(font, Vector2(BAR.position.x, BAR.position.y - 4), label, HORIZONTAL_ALIGNMENT_CENTER, BAR.size.x, 10, WINDOW_COLOR if in_window else TEXT_COLOR)
	if in_window:
		draw_rect(BAR, WINDOW_BG)
		draw_rect(Rect2(BAR.position, Vector2(roundf(BAR.size.x * window_ratio), BAR.size.y)), WINDOW_COLOR)
		return
	# Katman dilimleri
	var gap := 2.0
	var seg := (BAR.size.x - gap * (layer_max - 1)) / layer_max
	for i in layer_max:
		var c := LAYER_COLOR if i < layer else LAYER_EMPTY
		if i == layer and _flash > 0.0:
			c = LAYER_EMPTY.lerp(Color.WHITE, _flash)
		draw_rect(Rect2(BAR.position.x + i * (seg + gap), BAR.position.y, seg, BAR.size.y), c)
