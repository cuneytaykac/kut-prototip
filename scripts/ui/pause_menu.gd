class_name PauseMenu
extends CanvasLayer
## Duraklatma menüsü (Esc): Devam · Ayarlar · Ana menüye dön · Oyundan çık.
## Başka bir menü ya da diyalog açıkken (oyun zaten durmuşken) açılmaz.
## Koşudan çıkmak onay ister (varsayılan Hayır); onaylanırsa koşu ölüm gibi biter (Events.run_abandon_requested).

const ITEMS: Array[String] = ["Devam", "Ayarlar", "Ana menüye dön", "Oyundan çık"]
const CONFIRM_ITEMS: Array[String] = ["Evet", "Hayır"]
const PANEL := Rect2(140, 60, 200, 150)

@export var abandon_note: String = ""   ## Koşudan çıkarken yazan uyarı; boşsa eski bölümünki (taşınan kıvılcım)

var sel: int = 0
var _open: bool = false
var _confirm_action: int = -1   ## 2 = ana menü, 3 = çıkış; -1 = onay yok
var _screen: Control
var _settings: SettingsPanel


func _ready() -> void:
	layer = 8
	process_mode = Node.PROCESS_MODE_ALWAYS
	_screen = Control.new()
	_screen.size = Vector2(480, 270)
	_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	_screen.visible = false
	_screen.draw.connect(_draw_screen)
	add_child(_screen)


func _items() -> Array[String]:
	return CONFIRM_ITEMS if _confirm_action >= 0 else ITEMS


func _item_y(i: int) -> float:
	return (139.0 if _confirm_action >= 0 else 103.0) + i * 18.0


func _unhandled_input(e: InputEvent) -> void:
	if not _open:
		if MenuStyle.is_back(e) and not get_tree().paused:
			get_viewport().set_input_as_handled()
			_set_open(true)
		return
	if _settings:
		return
	var items := _items()
	if e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		for i in items.size():
			if Rect2(PANEL.position.x + 10, _item_y(i) - 12, PANEL.size.x - 20, 16).has_point(_screen.get_local_mouse_position()):
				sel = i
				if e is InputEventMouseButton:
					_activate()  # sahne değişebilir
					return
		_screen.queue_redraw()
		return
	if MenuStyle.is_back(e):
		if _confirm_action >= 0:
			_confirm_action = -1
			sel = 0
		else:
			_set_open(false)
	elif MenuStyle.is_up(e):
		sel = wrapi(sel - 1, 0, items.size())
	elif MenuStyle.is_down(e):
		sel = wrapi(sel + 1, 0, items.size())
	elif MenuStyle.is_accept(e):
		get_viewport().set_input_as_handled()
		_activate()  # sahne değişebilir: bundan sonra viewport'a dokunma
		if is_inside_tree():
			_screen.queue_redraw()
		return
	else:
		return
	get_viewport().set_input_as_handled()
	_screen.queue_redraw()


func _set_open(value: bool) -> void:
	_open = value
	_screen.visible = value
	sel = 0
	_confirm_action = -1
	if value:
		get_tree().paused = true
	else:
		get_tree().set_deferred("paused", false)  # kapatan tuş aynı karede oyunu etkilemesin
	_screen.queue_redraw()


func _activate() -> void:
	if _confirm_action >= 0:
		if sel == 0:
			var to_menu := _confirm_action == 2
			_open = false
			_screen.visible = false
			Events.run_abandon_requested.emit(to_menu)
		else:
			_confirm_action = -1
			sel = 0
		return
	match sel:
		0:
			_set_open(false)
		1:
			_settings = SettingsPanel.new()
			add_child(_settings)
			_screen.visible = false
			_settings.closed.connect(func() -> void:
				_settings.queue_free()
				_settings = null
				_screen.visible = true
				_screen.queue_redraw())
		2, 3:
			_confirm_action = sel
			sel = 1  # varsayılan: Hayır


func _carry_text() -> String:
	if abandon_note:
		return abandon_note
	# Kor Avucu açıksa %40, değilse %25 taşınır
	return "Koşu biter. Kıvılcımların %40'ı taşınır." if Meta.is_unlocked("ember_palm") else "Koşu biter. Kıvılcımların %25'i taşınır."


func _draw_screen() -> void:
	var c := _screen
	c.draw_rect(Rect2(0, 0, 480, 270), MenuStyle.DIM)
	c.draw_rect(PANEL, MenuStyle.PANEL)
	c.draw_rect(PANEL, MenuStyle.BORDER, false, 1.0)
	var title := "EMİN MİSİN?" if _confirm_action >= 0 else "DURAKLATILDI"
	MenuStyle.text(c, Vector2(PANEL.position.x, 85), title, 11, MenuStyle.EMBER, PANEL.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	if _confirm_action >= 0:
		c.draw_multiline_string(ThemeDB.fallback_font, Vector2(PANEL.position.x + 15, 104), _carry_text(), HORIZONTAL_ALIGNMENT_CENTER, PANEL.size.x - 30, 10, 2, MenuStyle.SOFT)
	var items := _items()
	for i in items.size():
		var selected := i == sel
		MenuStyle.text(c, Vector2(PANEL.position.x, _item_y(i)), ("› " if selected else "") + items[i], 11, MenuStyle.EMBER if selected else MenuStyle.TEXT, PANEL.size.x, HORIZONTAL_ALIGNMENT_CENTER)
