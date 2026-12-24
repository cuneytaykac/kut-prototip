class_name SteppeEndScreen
extends CanvasLayer
## Kül Bozkırı'nın eldeki odaları bitince açılır, oyunu durdurur: süre ve toplanan kıvılcım.
## E / Enter / Space: baştan (again) · Esc: ana menü (left). Neyin başlayacağına açan karar verir.

signal again
signal left

const BG := Color(0.07, 0.06, 0.06, 1)
const GOLD := Color(0.95, 0.77, 0.42)
const QUIET := 0.5                   ## Açıldıktan sonra bu süre tuş almaz (sn): çıkıştan zıplayarak geçen, ekranı görmeden atlamasın

@export var region: String = "KÜL BOZKIRI"
@export var title: String = "Açık bozkır geçildi"
@export var note: String = "Yolun devamı yapılıyor."

var _screen: Control
var _time: float = 0.0
var _sparks: int = 0
var _takes_keys: bool = false


func _ready() -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS
	_screen = Control.new()
	_screen.size = Vector2(480, 270)
	_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	_screen.draw.connect(_draw_screen)
	_screen.visible = false
	add_child(_screen)


func is_open() -> bool:
	return _screen.visible


func takes_keys() -> bool:
	return _screen.visible and _takes_keys


## time: koşunun süresi (sn)
func open(time: float, sparks: int) -> void:
	_time = time
	_sparks = sparks
	_takes_keys = false
	_screen.visible = true
	_screen.queue_redraw()
	get_tree().paused = true
	await get_tree().create_timer(QUIET, true, false, true).timeout      # oyun dururken de, duraksamada da sayar
	_takes_keys = true
	_screen.queue_redraw()


func _unhandled_input(e: InputEvent) -> void:
	if not takes_keys() or e.is_echo():
		return
	if e.is_action_pressed("interact") or e.is_action_pressed("ui_accept") or e.is_action_pressed("jump"):
		_close()
		again.emit()
	elif MenuStyle.is_back(e):
		_close()
		left.emit()


func _close() -> void:
	get_viewport().set_input_as_handled()
	_screen.visible = false
	get_tree().paused = false


static func clock(time: float) -> String:
	var seconds := int(time)
	return "%d:%02d" % [seconds / 60, seconds % 60]


func _draw_screen() -> void:
	_screen.draw_rect(Rect2(0, 0, 480, 270), BG)
	MenuStyle.text(_screen, Vector2(0, 92), region, 9, MenuStyle.MUTED, 480, HORIZONTAL_ALIGNMENT_CENTER)
	MenuStyle.text(_screen, Vector2(0, 118), title, 18, GOLD, 480, HORIZONTAL_ALIGNMENT_CENTER)
	MenuStyle.text(_screen, Vector2(0, 142), "Süre %s  ·  Kıvılcım %d" % [clock(_time), _sparks], 10, MenuStyle.TEXT, 480, HORIZONTAL_ALIGNMENT_CENTER)
	MenuStyle.text(_screen, Vector2(0, 158), note, 9, MenuStyle.MUTED, 480, HORIZONTAL_ALIGNMENT_CENTER)
	if _takes_keys:
		MenuStyle.text(_screen, Vector2(0, 190), "[E] Baştan      [Esc] Ana menü", 10, MenuStyle.EMBER, 480, HORIZONTAL_ALIGNMENT_CENTER)
