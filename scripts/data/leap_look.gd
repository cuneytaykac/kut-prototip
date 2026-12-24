class_name LeapLook
extends Resource
## Sıçrama nesnesinin bir görünüşü: eğilmiş ağaç ya da dikilmiş yay. Üç kare: dinlenme, gerilmiş, fırlatmış.
## Al bez ayrı katmandır, bütün görünüşlerde vardır: uzaktan "burada sıçranır" diyen odur.

enum Place { ANY, SOIL }

@export var frames: Array[Texture2D] = []
@export var cloths: Array[Texture2D] = []    ## Karelerle aynı sırada, aynı tuvalde
@export var foot: Vector2 = Vector2(120, 304)   ## Ayak noktası (resmin pikseli)
@export var knot: float = 172.0              ## Bezin düğümü (piksel, soldan)
@export var knot_rows: Vector3 = Vector3(160, 192, 162)   ## Düğümün sırası (piksel, üstten), üç karede: bükülünce bez onunla kayar
@export var pixels_per_unit: float = 4.0
@export var place: Place = Place.ANY         ## SOIL: tahtaya konmaz
@export var share: int = 1                   ## Aynı yere uyanlar arasında payı
@export var sway: LeapSway                   ## İtilince nasıl sallanır, ne döker
@export var clip: StringName                 ## Oyuncunun bundan kopuş hareketi; yoksa dash duruşu
