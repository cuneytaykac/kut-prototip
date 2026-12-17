class_name DialogBox
extends Control
## 4.10 — Diyalog kutusu: alt şerit, konuşanın adı renkli, yazı akarak gelir.
## E / Space / J: önce satırı tamamlar, sonra ilerletir. Bitince finished yayar.

signal finished

const PANEL := Rect2(12, 196, 456, 68)
const PANEL_COLOR := Color(0.08, 0.09, 0.11, 0.96)
const BORDER_COLOR := Color(0.43, 0.29, 0.15)
const TEXT_COLOR := Color(0.91, 0.89, 0.85)
const HINT_COLOR := Color(0.94, 0.63, 0.29)

@export var chars_per_second: float = 40.0

var dialog: DialogData
var _index: int = 0
var _shown: float = 0.0
var _t: float = 0.0
var _font: Font


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = Vector2(480, 270)
	_font = ThemeDB.fallback_font


func _line() -> DialogLine:
	return dialog.lines[_index]


func _line_done() -> bool:
	return _shown >= _line().text.length()


func _process(delta: float) -> void:
	_t += delta
	if not _line_done():
		_shown = minf(_shown + chars_per_second * delta, _line().text.length())
	queue_redraw()


func _unhandled_input(e: InputEvent) -> void:
	var advance := e.is_action_pressed("interact") or e.is_action_pressed("ui_accept") \
			or e.is_action_pressed("attack") or e.is_action_pressed("jump")
	if not advance or e.is_echo():
		return
	get_viewport().set_input_as_handled()
	if not _line_done():
		_shown = _line().text.length()
		return
	_index += 1
	_shown = 0.0
	if _index >= dialog.lines.size():
		_index = dialog.lines.size() - 1
		set_process_unhandled_input(false)
		finished.emit()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.03, 0.03, 0.04, 0.35))
	draw_rect(PANEL, PANEL_COLOR)
	draw_rect(PANEL, BORDER_COLOR, false, 1.0)
	var line := _line()
	draw_string(_font, PANEL.position + Vector2(12, 15), line.speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, line.speaker_color)
	var text := line.text.substr(0, int(_shown))
	draw_multiline_string(_font, PANEL.position + Vector2(12, 32), text, HORIZONTAL_ALIGNMENT_LEFT, PANEL.size.x - 40, 10, 3, TEXT_COLOR)
	if _line_done() and int(_t * 2.5) % 2 == 0:
		draw_string(_font, PANEL.end - Vector2(28, 8), "E ▸", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, HINT_COLOR)
