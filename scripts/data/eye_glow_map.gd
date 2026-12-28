class_name EyeGlowMap
extends Resource
## Ayrı katman göz ışığının atlası (tools/pack_kormos_yeni.py yazar): her sayfanın her karesinde gözün hücresi ve ayağa göre yeri.
## Hücrede R çekirdek, G yakın hale, B parlama halesi; renk ve güç gölgelendiricide (assets/effects/eye_glow.gdshader).

@export var atlas: Texture2D
@export var columns: int = 16
@export var rows: int = 1
@export var places: PackedVector2Array = []            ## Hücre → gözün ayağa göre yeri (sayfa pikseli, sola bakarken)
@export var sheets: Dictionary[StringName, PackedInt32Array] = {}   ## Sayfa → kare → hücre; -1: göz örtülü


func cell(sheet: StringName, frame: int) -> int:
	var frames: PackedInt32Array = sheets.get(sheet, PackedInt32Array())
	return frames[frame] if frame >= 0 and frame < frames.size() else -1
