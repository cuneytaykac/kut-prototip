class_name ChapterEndScreen
extends CanvasLayer
## 4.10 — Bölüm sonu ekranı: kapanış diyaloğundan sonra açılır, oyunu durdurur.
## E / Space: yeni koşu (Events.new_run_requested).

const BG := Color(0.05, 0.06, 0.07, 1)
const MUTED := Color(0.6, 0.59, 0.56)
const GOLD := Color(0.95, 0.77, 0.42)
const MOSS := Color(0.79, 0.89, 0.82)
const EMBER := Color(0.94, 0.63, 0.29)

var _screen: Control
var _gained: int = 0


func _ready() -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS
	_screen = Control.new()
	_screen.size = Vector2(480, 270)
	_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	_screen.draw.connect(_draw_screen)
	_screen.visible = false
	add_child(_screen)
	Events.chapter_completed.connect(_on_completed)


func _on_completed(kut_essence_gained: int) -> void:
	_gained = kut_essence_gained
	_screen.visible = true
	_screen.queue_redraw()
	get_tree().paused = true
	get_tree().set_deferred("paused", true)  # kapanan diyalog bu karenin sonunda oyunu sürdürüyor: ondan sonra yine durdur


func _unhandled_input(e: InputEvent) -> void:
	if not _screen.visible or e.is_echo():
		return
	if e.is_action_pressed("interact") or e.is_action_pressed("ui_accept") or e.is_action_pressed("jump"):
		get_viewport().set_input_as_handled()
		_screen.visible = false
		get_tree().set_deferred("paused", false)
		Events.new_run_requested.emit()


func _draw_screen() -> void:
	var f := ThemeDB.fallback_font
	_screen.draw_rect(Rect2(0, 0, 480, 270), BG)
	_screen.draw_string(f, Vector2(0, 92), "SİSLİ KAYIN ORMANI", HORIZONTAL_ALIGNMENT_CENTER, 480, 9, MUTED)
	_screen.draw_string(f, Vector2(0, 118), "1. Bölüm Tamamlandı", HORIZONTAL_ALIGNMENT_CENTER, 480, 18, GOLD)
	_screen.draw_string(f, Vector2(0, 140), "Kut Yankısı · +%d Kut Özü" % _gained, HORIZONTAL_ALIGNMENT_CENTER, 480, 10, MOSS)
	_screen.draw_string(f, Vector2(0, 156), "Sıradaki: Kızıl Bozkır ve Kurganlar (yakında)", HORIZONTAL_ALIGNMENT_CENTER, 480, 9, MUTED)
	_screen.draw_string(f, Vector2(0, 188), "[E] Yeni koşu", HORIZONTAL_ALIGNMENT_CENTER, 480, 10, EMBER)
