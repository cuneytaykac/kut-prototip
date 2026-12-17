class_name RoomTitles
extends Resource
## 4.11 — LDtk oda kimliği → oyuncuya gösterilen oda adı (data/room_titles.tres)

@export var titles: Dictionary = {}


func title_for(room_id: String) -> String:
	return String(titles.get(room_id, room_id))
