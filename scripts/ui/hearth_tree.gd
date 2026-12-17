class_name HearthTree
extends Control
## Parça 4.6 — Ocak gelişim ağacı (Notion: Ruh Kabı · Kam Ritüeli · Totem ve İye Bağı)
## Kalıcı Kut Özü harcanır, açılan düğümler Meta'ya kaydedilir ve her koşuda geçerlidir.
## Bir sütunda alttaki düğüm için üstteki açık olmalı.
## Parça 4.7: "Totemler" sekmesi (Tab / Q ile geçiş): yuva seç (A/D), Space ile o yuvadaki Totem'i değiştir.
## Kontroller: ok tuşları / WASD seç · Space / Enter / J aç · E / Esc kapat · fare: üstüne gel = seç, tıkla = aç
## Düğümler data/hearth_tree.tres (HearthTreeData), Totem durumu Loadout autoload'u.

signal closed
signal purchased(id: StringName)

const C_DIM := Color(0.04, 0.03, 0.05, 0.75)
const C_PANEL := Color(0.11, 0.1, 0.13, 1)
const C_TEXT := Color(0.92, 0.88, 0.82)
const C_MUTED := Color(0.5, 0.47, 0.5)
const C_ESSENCE := Color(0.75, 0.9, 1.0)
const C_FIRE := Color(1.0, 0.7, 0.3)
const C_OPEN := Color(0.45, 0.3, 0.15)

var data: HearthTreeData
var col: int = 0
var row: int = 0
var tab: int = 0                 ## 0 = Ağaç, 1 = Totemler
var slot_sel: int = 0
var _msg: String = ""
var _msg_timer: float = 0.0
var _flash: float = 0.0
var _font: Font


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font = ThemeDB.fallback_font
	size = Vector2(480, 270)
	queue_redraw()


func _process(delta: float) -> void:
	if _msg_timer > 0.0 or _flash > 0.0:
		_msg_timer -= delta
		_flash = maxf(_flash - delta * 3.0, 0.0)
		queue_redraw()


func _key(e: InputEvent, code: Key) -> bool:
	return e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == code


func _box_at(p: Vector2) -> Vector2i:
	# Fare konumundaki düğüm (yoksa -1, -1)
	for c in data.columns.size():
		for r in 3:
			if Rect2(52 + c * 128 + 4, 70 + r * 40, 112, 32).has_point(p):
				return Vector2i(c, r)
	return Vector2i(-1, -1)


func _unhandled_input(e: InputEvent) -> void:
	if _key(e, KEY_TAB) or _key(e, KEY_Q):
		tab = 1 - tab
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	if tab == 1:
		_totem_input(e)
		return
	if e is InputEventMouseMotion:
		var b := _box_at(get_local_mouse_position())
		if b.x >= 0 and (b.x != col or b.y != row):
			col = b.x
			row = b.y
			queue_redraw()
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var hit := _box_at(get_local_mouse_position())
		if hit.x >= 0:
			col = hit.x
			row = hit.y
			_buy()
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	if e.is_action_pressed("ui_left") or e.is_action_pressed("move_left"):
		col = wrapi(col - 1, 0, data.columns.size())
	elif e.is_action_pressed("ui_right") or e.is_action_pressed("move_right"):
		col = wrapi(col + 1, 0, data.columns.size())
	elif e.is_action_pressed("ui_up") or _key(e, KEY_W):
		row = maxi(row - 1, 0)
	elif e.is_action_pressed("ui_down") or _key(e, KEY_S):
		row = mini(row + 1, 2)
	elif e.is_action_pressed("ui_cancel") or e.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		closed.emit()
		return
	elif e.is_action_pressed("ui_accept") or e.is_action_pressed("attack"):
		_buy()
	else:
		return
	get_viewport().set_input_as_handled()
	queue_redraw()


func _node(c: int, r: int) -> HearthNodeData:
	return data.columns[c].nodes[r]


func _is_open(c: int, r: int) -> bool:
	return Meta.is_unlocked(_node(c, r).id)


func _is_available(c: int, r: int) -> bool:
	return r == 0 or _is_open(c, r - 1)


func _buy() -> void:
	var n := _node(col, row)
	if _is_open(col, row):
		_say("Zaten açık.")
	elif not _is_available(col, row):
		_say("Önce üstteki düğümü aç.")
	elif not Meta.spend_kut_essence(n.cost):
		_say("Yetersiz Kut Özü (%d/%d)." % [Meta.kut_essence, n.cost])
	else:
		Meta.unlock(n.id)
		_flash = 1.0
		_say("%s açıldı." % n.display_name)
		purchased.emit(n.id)


func _say(text: String) -> void:
	_msg = text
	_msg_timer = 1.6
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), C_DIM)
	var panel := Rect2(40, 24, 400, 222)
	draw_rect(panel, C_PANEL)
	draw_rect(panel, C_OPEN, false, 1.0)
	_text(Vector2(52, 42), "OCAK", 12, C_FIRE)
	_text(Vector2(100, 42), "Ağaç", 10, C_TEXT if tab == 0 else C_MUTED)
	_text(Vector2(132, 42), "Totemler", 10, C_TEXT if tab == 1 else C_MUTED)
	_text(Vector2(182, 42), "[Tab]", 9, C_MUTED)
	draw_rect(Rect2(100 if tab == 0 else 132, 45, 26 if tab == 0 else 46, 1), C_FIRE)
	_text(Vector2(300, 42), "Kut Özü: %d" % Meta.kut_essence, 10, C_ESSENCE, 128, HORIZONTAL_ALIGNMENT_RIGHT)
	if tab == 1:
		_draw_totems()
		return

	for c in data.columns.size():
		var x := 52 + c * 128
		_text(Vector2(x, 62), data.columns[c].display_name, 10, C_TEXT, 120, HORIZONTAL_ALIGNMENT_CENTER)
		for r in 3:
			var n := _node(c, r)
			var box := Rect2(x + 4, 70 + r * 40, 112, 32)
			var open := _is_open(c, r)
			var avail := _is_available(c, r)
			var fill := C_OPEN if open else Color(0.16, 0.15, 0.18)
			if open and c == col and r == row and _flash > 0.0:
				fill = fill.lerp(C_FIRE, _flash * 0.6)
			draw_rect(box, fill)
			if r > 0:  # bağlantı çizgisi
				draw_rect(Rect2(x + 59, 70 + r * 40 - 8, 2, 8), C_OPEN if _is_open(c, r - 1) else C_MUTED)
			var tc := C_TEXT if (open or avail) else C_MUTED
			_text(box.position + Vector2(0, 14), n.display_name, 10, tc, 112, HORIZONTAL_ALIGNMENT_CENTER)
			var sub := "Açık" if open else "%d Öz" % n.cost
			_text(box.position + Vector2(0, 27), sub, 9, C_FIRE if open else (C_ESSENCE if avail else C_MUTED), 112, HORIZONTAL_ALIGNMENT_CENTER)
			if c == col and r == row:
				draw_rect(box.grow(1), C_FIRE, false, 1.0)

	var sel := _node(col, row)
	_text(Vector2(52, 206), sel.description, 10, C_TEXT, 376)
	if _msg_timer > 0.0:
		_text(Vector2(52, 222), _msg, 10, C_FIRE, 376)
	_text(Vector2(52, 238), "WASD / oklar / fare: seç    Space / J / tık: aç    E / Esc: kapat", 9, C_MUTED, 376)


func _text(pos: Vector2, s: String, fs: int, c: Color, w: float = -1, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(_font, pos, s, align, w, fs, c)



# ---------------- Totemler sekmesi ----------------

func _slot_rect(i: int) -> Rect2:
	var n: int = Loadout.equipped.size()
	var w := 84.0
	var gap := 12.0
	var x0 := 240.0 - (n * w + (n - 1) * gap) / 2.0
	return Rect2(x0 + i * (w + gap), 72, w, 40)


func _totem_input(e: InputEvent) -> void:
	if Loadout.equipped.is_empty():
		if e.is_action_pressed("ui_cancel") or e.is_action_pressed("interact"):
			closed.emit()
		return
	var n: int = Loadout.equipped.size()
	if e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		for i in n:
			if _slot_rect(i).has_point(get_local_mouse_position()):
				slot_sel = i
				if e is InputEventMouseButton:
					_cycle_slot()
		get_viewport().set_input_as_handled()
		queue_redraw()
		return
	if e.is_action_pressed("ui_left") or e.is_action_pressed("move_left"):
		slot_sel = wrapi(slot_sel - 1, 0, n)
	elif e.is_action_pressed("ui_right") or e.is_action_pressed("move_right"):
		slot_sel = wrapi(slot_sel + 1, 0, n)
	elif e.is_action_pressed("ui_cancel") or e.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		closed.emit()
		return
	elif e.is_action_pressed("ui_accept") or e.is_action_pressed("attack"):
		_cycle_slot()
	else:
		return
	get_viewport().set_input_as_handled()
	queue_redraw()


func _cycle_slot() -> void:
	# Bu yuvaya sırayla: boş → başka yuvada olmayan Totem'ler
	var options: Array[StringName] = [&""]
	for id: StringName in Loadout.owned:
		var elsewhere := false
		for i in Loadout.equipped.size():
			if i != slot_sel and Loadout.equipped[i] == id:
				elsewhere = true
		if not elsewhere:
			options.append(id)
	var idx := options.find(Loadout.equipped[slot_sel])
	Loadout.set_slot(slot_sel, options[(idx + 1) % options.size()])


func _draw_totems() -> void:
	var n: int = Loadout.equipped.size()
	_text(Vector2(52, 62), "Yuvalar (%d) · Aynı eksenden iki Totem yan yana = Rezonans" % n, 9, C_MUTED, 376)
	for i in n:
		var r := _slot_rect(i)
		var id: StringName = Loadout.equipped[i]
		draw_rect(r, Color(0.16, 0.15, 0.18))
		if id != &"":
			var t := TotemLoadout.CATALOG.get_totem(id)
			draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), t.axis.color)
			_text(r.position + Vector2(0, 20), t.display_name, 9, C_TEXT, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
			_text(r.position + Vector2(0, 32), t.axis.display_name, 8, t.axis.color, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			_text(r.position + Vector2(0, 25), "Boş", 9, C_MUTED, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		if i == slot_sel:
			draw_rect(r.grow(1), C_FIRE, false, 1.0)
		# komşu bağlantısı: aynı eksense parlak
		if i < n - 1:
			var a: StringName = Loadout.equipped[i]
			var b: StringName = Loadout.equipped[i + 1]
			var link := C_MUTED
			if a != &"" and b != &"" and Loadout.axis_of(a) == Loadout.axis_of(b):
				link = TotemLoadout.CATALOG.get_totem(a).axis.color
			draw_rect(Rect2(r.end.x + 2, r.position.y + 18, 8, 3), link)

	var y := 130
	var any_res := false
	for axis: TotemAxis in TotemLoadout.CATALOG.axes:
		if Loadout.has_resonance(axis.id):
			_text(Vector2(52, y), axis.resonance_text, 9, axis.color, 376)
			y += 12
			any_res = true
	if not any_res:
		_text(Vector2(52, y), "Aktif rezonans yok.", 9, C_MUTED, 376)
		y += 12
	var names := PackedStringArray()
	for id: StringName in Loadout.owned:
		names.append(TotemLoadout.CATALOG.get_totem(id).display_name)
	_text(Vector2(52, 172), "Bu koşudaki Totemler: " + (", ".join(names) if not names.is_empty() else "henüz yok"), 9, C_TEXT, 376)

	var cur: StringName = Loadout.equipped[slot_sel]
	if cur != &"":
		draw_multiline_string(_font, Vector2(52, 192), TotemLoadout.CATALOG.get_totem(cur).description, HORIZONTAL_ALIGNMENT_LEFT, 376, 10, 2, C_TEXT)
	_text(Vector2(52, 238), "A/D / fare: yuva seç    Space / J / tık: Totem değiştir    Tab: Ağaç    E: kapat", 9, C_MUTED, 376)
