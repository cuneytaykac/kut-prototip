class_name CharacterClip
extends Resource
## Katmanlı karakterin bir hareketi: kare süreleri ve her karede katmanların çizim sırası.
## Görselin kendisi burada değil, CharacterLayerSkin'lerde. tools/pack_player_layers.py üretir.

@export var clip_name: StringName
@export var loop: bool = false
@export var frame_ms: PackedInt32Array              ## Her karenin süresi (milisaniye)
@export var draw_orders: Array[PackedStringArray]   ## Bu harekette geçen farklı sıralar (arkadan öne)
@export var frame_orders: PackedInt32Array          ## Kare → draw_orders sırası
@export var frame_cells: PackedInt32Array           ## Kare → görseldeki hücre; boşsa kare sırasıyla aynı (aynı çizim döngüde yinelenebilir)
@export var bounds: Rect2i                          ## Bütün karelerin ayak noktasına göre sınırı (kaynak pikseli)
@export var reference_speed: float = 0.0            ## Ayağın kaymadığı yürüme hızı (birim/sn); 0: hıza bağlı değil


func frame_count() -> int:
	return frame_ms.size()


## Karenin sprite sheet'teki hücresi
func cell_of(frame: int) -> int:
	return frame if frame_cells.is_empty() else frame_cells[frame]


func draw_order(frame: int) -> PackedStringArray:
	return draw_orders[frame_orders[frame]]
