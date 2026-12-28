class_name RoomCaption
extends Label
## Yer tutucu odanın yazısı ("ARA OCAK", "BOSS"): girişteki ekranın ortasında durur. Odanın çocuğudur, odayla silinir.

const VIEW := Vector2(480, 270)
const TOP := 84.0                            ## Ekranın üstünden (px)
const COLOR := Color(0.95, 0.77, 0.42)


## room_size: odanın boyu (px); oda ekrandan yüksekse yazı zeminin ekranında durur
static func on(room: Node2D, words: String, room_size: Vector2) -> RoomCaption:
	var caption := RoomCaption.new()
	caption.text = words
	caption.position = Vector2(0.0, maxf(room_size.y - VIEW.y, 0.0) + TOP)
	caption.size = Vector2(minf(room_size.x, VIEW.x), 24.0)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override(&"font_size", 16)
	caption.add_theme_color_override(&"font_color", COLOR)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room.add_child(caption)
	return caption
