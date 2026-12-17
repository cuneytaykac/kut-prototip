class_name MenuStyle
extends RefCounted
## Menü ekranlarının ortak renkleri ve yazı yardımcıları (ana menü, duraklatma, ayarlar)

const BG := Color(0.055, 0.06, 0.07)
const PANEL := Color(0.106, 0.118, 0.141)
const BORDER := Color(0.43, 0.29, 0.15)
const DIM := Color(0.016, 0.012, 0.02, 0.7)
const TEXT := Color(0.914, 0.894, 0.855)
const SOFT := Color(0.79, 0.765, 0.72)
const MUTED := Color(0.54, 0.52, 0.49)
const DISABLED := Color(0.435, 0.42, 0.4)
const EMBER := Color(0.94, 0.63, 0.29)
const SEGMENT_OFF := Color(0.227, 0.208, 0.251)


static func text(ci: CanvasItem, pos: Vector2, s: String, size: int, color: Color, width: float = -1.0, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	ci.draw_string(ThemeDB.fallback_font, pos, s, align, width, size, color)


static func is_up(e: InputEvent) -> bool:
	return e.is_action_pressed("ui_up") or _key(e, KEY_W)


static func is_down(e: InputEvent) -> bool:
	return e.is_action_pressed("ui_down") or _key(e, KEY_S)


static func is_left(e: InputEvent) -> bool:
	return e.is_action_pressed("ui_left") or _key(e, KEY_A)


static func is_right(e: InputEvent) -> bool:
	return e.is_action_pressed("ui_right") or _key(e, KEY_D)


static func is_accept(e: InputEvent) -> bool:
	return e.is_action_pressed("ui_accept") or _key(e, KEY_E) or _key(e, KEY_J)


static func is_back(e: InputEvent) -> bool:
	return e.is_action_pressed("ui_cancel")


static func _key(e: InputEvent, code: Key) -> bool:
	var k := e as InputEventKey
	return k != null and k.pressed and not k.echo and k.physical_keycode == code
