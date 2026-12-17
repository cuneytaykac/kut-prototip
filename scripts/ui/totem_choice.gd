class_name TotemChoice
extends Control
## Parça 4.7 — Totem seçimi: 3 Totem'den biri seçilir (Ocak'ın ilk harlanışı, Sapma Odası).
## Kontroller: A/D, oklar ya da fare ile seç · Space / Enter / J / tık ile al

signal picked(id: StringName)

var options: Array[StringName] = []
var title: String = "Bir Totem seç"
var sel: int = 0
var _font: Font


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font = ThemeDB.fallback_font
	size = Vector2(480, 270)
	queue_redraw()


func _card(i: int) -> Rect2:
	var n := options.size()
	var w := 128.0
	var gap := 10.0
	var x0 := 240.0 - (n * w + (n - 1) * gap) / 2.0
	return Rect2(x0 + i * (w + gap), 66, w, 132)


func _key(e: InputEvent, code: Key) -> bool:
	return e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == code


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		for i in options.size():
			if _card(i).has_point(get_local_mouse_position()):
				sel = i
				if e is InputEventMouseButton:
					get_viewport().set_input_as_handled()
					picked.emit(options[sel])
					return
		queue_redraw()
		return
	if e.is_action_pressed("ui_left") or e.is_action_pressed("move_left"):
		sel = wrapi(sel - 1, 0, options.size())
	elif e.is_action_pressed("ui_right") or e.is_action_pressed("move_right"):
		sel = wrapi(sel + 1, 0, options.size())
	elif e.is_action_pressed("ui_accept") or e.is_action_pressed("attack") or _key(e, KEY_J):
		get_viewport().set_input_as_handled()
		picked.emit(options[sel])
		return
	else:
		return
	get_viewport().set_input_as_handled()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.04, 0.03, 0.05, 0.8))
	draw_string(_font, Vector2(0, 46), title, HORIZONTAL_ALIGNMENT_CENTER, 480, 12, Color(1.0, 0.7, 0.3))
	for i in options.size():
		var t := TotemLoadout.CATALOG.get_totem(options[i])
		var r := _card(i)
		draw_rect(r, Color(0.13, 0.12, 0.15))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 4)), t.axis.color)
		draw_string(_font, r.position + Vector2(0, 22), t.display_name, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 11, Color(0.95, 0.9, 0.85))
		draw_string(_font, r.position + Vector2(0, 36), t.axis.display_name, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 9, t.axis.color)
		draw_multiline_string(_font, r.position + Vector2(8, 54), t.description, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 16, 9, 7, Color(0.8, 0.77, 0.75))
		if i == sel:
			draw_rect(r.grow(1), Color(1.0, 0.7, 0.3), false, 1.0)
	draw_string(_font, Vector2(0, 224), "A/D / oklar / fare: seç     Space / J / tık: al", HORIZONTAL_ALIGNMENT_CENTER, 480, 9, Color(0.5, 0.47, 0.5))
