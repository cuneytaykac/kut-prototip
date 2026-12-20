class_name SettingsPanel
extends Control
## Ayarlar ekranı: Ses · Oyun · Kontroller sekmeleri (Tab ile geçiş).
## W/S seç · A/D değiştir · Enter/E onayla · Esc geri. Fare: üstüne gel = seç, tık = onayla.
## Kontroller'de Enter/E: tuş bekleme; bir tuşa basınca eylemin ana tuşu olur (Esc: vazgeç).
## Değerler Settings autoload'unda; bu ekran sadece gösterir ve değiştirir.

signal closed

const PANEL := Rect2(40, 24, 400, 222)
const ROW_Y := 60.0
const ROW_H := 18.0
const ROWS_HEIGHT := 178.0   ## Uzun listede satırlar sıklaşır, alttaki ipucuna binmez
const LABEL_X := 58.0
const VALUE_RIGHT := 422.0
const SLIDER_SEGMENTS := 10
const TABS: Array[String] = ["Ses", "Oyun", "Kontroller"]

var allow_progress_reset: bool = false   ## Sadece ana menüden açıkken
var tab: int = 0
var sel: int = 0
var _capturing: StringName = &""
var _reset_armed: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	size = Vector2(480, 270)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	match tab:
		0:
			rows.append({"id": "Master", "label": "Ana ses", "kind": "slider"})
			rows.append({"id": "Music", "label": "Müzik", "kind": "slider"})
			rows.append({"id": "SFX", "label": "Efektler", "kind": "slider"})
		1:
			rows.append({"id": "fullscreen", "label": "Tam ekran", "kind": "toggle"})
			rows.append({"id": "window_scale", "label": "Pencere boyutu", "kind": "choice"})
			rows.append({"id": "screen_shake", "label": "Ekran sarsıntısı", "kind": "toggle"})
			rows.append({"id": "reset_progress", "label": "İlerlemeyi sıfırla", "kind": "button", "disabled": not allow_progress_reset})
		2:
			for entry: Dictionary in GameSettings.REBINDABLE:
				rows.append({"id": entry["action"], "label": entry["label"], "kind": "key"})
			rows.append({"id": "reset_keys", "label": "Varsayılanlara dön", "kind": "button"})
	rows.append({"id": "back", "label": "Geri", "kind": "button"})
	return rows


# ---------------- Girdi ----------------

func _unhandled_input(e: InputEvent) -> void:
	if _capturing != &"":
		_capture(e)
		return
	var rows := _rows()
	if e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		var i := _row_at(get_local_mouse_position(), rows.size())
		if i >= 0:
			if i != sel:
				_reset_armed = false
			sel = i
			if e is InputEventMouseButton:
				_activate(rows[sel])
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	if e is InputEventKey and (e as InputEventKey).pressed and not e.is_echo() and (e as InputEventKey).physical_keycode == KEY_TAB:
		_switch_tab(1)
	elif MenuStyle.is_back(e):
		get_viewport().set_input_as_handled()
		closed.emit()
		return
	elif MenuStyle.is_up(e):
		sel = wrapi(sel - 1, 0, rows.size())
		_reset_armed = false
	elif MenuStyle.is_down(e):
		sel = wrapi(sel + 1, 0, rows.size())
		_reset_armed = false
	elif MenuStyle.is_left(e):
		_adjust(rows[sel], -1)
	elif MenuStyle.is_right(e):
		_adjust(rows[sel], 1)
	elif MenuStyle.is_accept(e):
		_activate(rows[sel])
	else:
		return
	get_viewport().set_input_as_handled()
	queue_redraw()


func _capture(e: InputEvent) -> void:
	var k := e as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	get_viewport().set_input_as_handled()
	if k.physical_keycode != KEY_ESCAPE:
		Settings.rebind(_capturing, k.physical_keycode)
	_capturing = &""
	queue_redraw()


func _switch_tab(direction: int) -> void:
	tab = wrapi(tab + direction, 0, TABS.size())
	sel = 0
	_reset_armed = false


func _row_height(count: int) -> float:
	return minf(ROW_H, floorf(ROWS_HEIGHT / count))


func _row_at(p: Vector2, count: int) -> int:
	var height := _row_height(count)
	for i in count:
		if Rect2(PANEL.position.x + 8, ROW_Y + i * height - 12, PANEL.size.x - 16, height).has_point(p):
			return i
	return -1


func _adjust(row: Dictionary, direction: int) -> void:
	match row["kind"]:
		"slider":
			Settings.set_volume(row["id"], Settings.volumes[row["id"]] + 0.1 * direction)
		"toggle", "choice":
			_activate(row, direction)


func _activate(row: Dictionary, direction: int = 1) -> void:
	match row["id"]:
		"back":
			closed.emit()
		"fullscreen":
			Settings.set_fullscreen(not Settings.fullscreen)
		"window_scale":
			Settings.cycle_window_scale(direction)
		"screen_shake":
			Settings.set_screen_shake(not Settings.screen_shake)
		"reset_progress":
			if row.get("disabled", false):
				return
			if _reset_armed:
				Meta.reset_progress()
				_reset_armed = false
			else:
				_reset_armed = true
		"reset_keys":
			Settings.reset_keys()
		_:
			if row["kind"] == "key":
				_capturing = row["id"]
	queue_redraw()


# ---------------- Çizim ----------------

func _value_text(row: Dictionary) -> String:
	match row["kind"]:
		"slider":
			return "%d%%" % roundi(Settings.volumes[row["id"]] * 100.0)
		"key":
			return "Bir tuşa bas… (Esc: vazgeç)" if _capturing == row["id"] else Settings.key_name(row["id"])
	match row["id"]:
		"fullscreen":
			return "Açık" if Settings.fullscreen else "Kapalı"
		"screen_shake":
			return "Açık" if Settings.screen_shake else "Kapalı"
		"window_scale":
			var s := GameSettings.BASE_SIZE * Settings.window_scale
			return "‹ %d× (%d × %d) ›" % [Settings.window_scale, s.x, s.y]
		"reset_progress":
			if row.get("disabled", false):
				return "Ana menüden"
			return "Emin misin? Tekrar bas" if _reset_armed else ""
	return ""


func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), MenuStyle.DIM)
	draw_rect(PANEL, MenuStyle.PANEL)
	draw_rect(PANEL, MenuStyle.BORDER, false, 1.0)
	MenuStyle.text(self, Vector2(58, 42), "AYARLAR", 12, MenuStyle.EMBER)
	var x := 130.0
	for i in TABS.size():
		var w := ThemeDB.fallback_font.get_string_size(TABS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		MenuStyle.text(self, Vector2(x, 42), TABS[i], 10, MenuStyle.TEXT if i == tab else MenuStyle.DISABLED)
		if i == tab:
			draw_rect(Rect2(x, 45, w, 1), MenuStyle.EMBER)
		x += w + 12.0
	MenuStyle.text(self, Vector2(x, 42), "[Tab]", 9, MenuStyle.DISABLED)

	var rows := _rows()
	for i in rows.size():
		var row: Dictionary = rows[i]
		var y := ROW_Y + i * _row_height(rows.size())
		var selected := i == sel
		var disabled: bool = row.get("disabled", false)
		var label_color := MenuStyle.EMBER if selected else (MenuStyle.DISABLED if disabled else MenuStyle.TEXT)
		var value_color := MenuStyle.EMBER if selected else (MenuStyle.DISABLED if disabled else MenuStyle.SOFT)
		MenuStyle.text(self, Vector2(LABEL_X, y), ("› " if selected else "") + String(row["label"]), 10, label_color)
		var value := _value_text(row)
		var value_w := ThemeDB.fallback_font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		MenuStyle.text(self, Vector2(VALUE_RIGHT - value_w, y), value, 10, value_color)
		if row["kind"] == "slider":
			# Kutular sabit yerde: yüzde yazısının en geniş hâli ("100%") kadar yer ayrılır.
			var bar_right := VALUE_RIGHT - _max_percent_width() - 6.0
			var filled := roundi(Settings.volumes[row["id"]] * float(SLIDER_SEGMENTS))
			for s in SLIDER_SEGMENTS:
				draw_rect(Rect2(bar_right - (SLIDER_SEGMENTS - s) * 7, y - 8, 5, 7), MenuStyle.EMBER if s < filled else MenuStyle.SEGMENT_OFF)

	var hint := "Yeni tuşa bas · Esc: vazgeç" if _capturing != &"" else "W/S seç · A/D değiştir · Enter/E onayla · Tab sekme · Esc geri"
	MenuStyle.text(self, Vector2(58, 238), hint, 9, MenuStyle.MUTED)


func _max_percent_width() -> float:
	return ThemeDB.fallback_font.get_string_size("100%", HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
