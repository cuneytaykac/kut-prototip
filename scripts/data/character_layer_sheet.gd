class_name CharacterLayerSheet
extends Resource
## Bir katmanın bir hareketteki kareleri (sprite sheet).

@export var clip_name: StringName
@export var texture: Texture2D
@export var columns: int = 1
@export var cell: Rect2i          ## Hücrenin ayak noktasına göre yeri ve boyu (kaynak pikseli)


func region(frame: int) -> Rect2:
	@warning_ignore("integer_division")
	var grid := Vector2i(frame % columns, frame / columns)
	return Rect2(grid * cell.size, cell.size)
