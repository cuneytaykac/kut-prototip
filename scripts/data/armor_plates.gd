class_name ArmorPlates
extends Resource
## İçi boş zırhın parçaları (tools/pack_kormos_yeni.py yazar): ölünce her biri ayrı savrulur.

@export var sheet: Texture2D
@export var names: PackedStringArray = []
@export var rects: Array[Rect2] = []                  ## Sayfadaki yeri (piksel)
@export var offsets: PackedVector2Array = []          ## Sol üstü, ayağa göre (sayfa pikseli, sola bakarken)
