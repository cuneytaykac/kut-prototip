class_name CharacterLayerSkin
extends Resource
## Bir katmana takılan görsel (ör. "robe" katmanının kaftanı). Başka kıyafet = aynı katman için başka skin.
## Bir harekette çizimi yoksa katman o harekette görünmez.

@export var layer: StringName
@export var sheets: Array[CharacterLayerSheet]


func sheet_for(clip_name: StringName) -> CharacterLayerSheet:
	for sheet: CharacterLayerSheet in sheets:
		if sheet.clip_name == clip_name:
			return sheet
	return null
