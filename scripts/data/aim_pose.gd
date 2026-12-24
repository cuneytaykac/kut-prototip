class_name AimPose
extends Resource
## Atışın nişana dönen kareleri (data/enemies/kormos_archer_aim.tres; tools/pack_archer_anim.py yazar). Üst gövde açının yarısını
## belden, yarısını omuzdan döner. Açı radyan, yukarı artı. Kare ölçüleri kaynak pikseli (resim sola bakar), ötekiler birim: (önde, yukarı).

@export var first_frame: int = 7             ## Atış klibinin bu karesinden başlar
@export var waist: PackedVector2Array = []   ## Karede belin yeri, köke göre
@export var shoulder: PackedVector2Array = []   ## Omzun yeri, bele göre
@export var eye: PackedVector2Array = []     ## Göz ışığının ortası, omza göre; sonraki karelerde yanmaz
@export var lowest: PackedFloat32Array = []  ## Karede en çok bu kadar aşağı döner (derece): yay o karede zaten aşağıdadır, zemine girmesin

@export_group("Gerili kare")
@export var waist_height: float = 14.0
@export var joint: Vector2 = Vector2(-0.25, 5.0)     ## Omuz, bele göre
@export var tip: Vector2 = Vector2(31.25, 8.5)       ## Okun ucu, omza göre

@export_group("Dönüş")                       ## Atışın başından beri geçen süre (sn)
@export var rise: Vector2 = Vector2(0.4, 0.55)       ## Bu arada açıya çıkar; bitişi kilit ânı, sonra kıpırdamaz
@export var settle: Vector2 = Vector2(0.92, 1.15)    ## Atıştan sonra bu arada doğrulur


func covers(frame: int) -> bool:
	return frame >= first_frame and frame < first_frame + waist.size()


## O anda çizilen açı
func turn_at(time: float, frame: int, angle: float) -> float:
	var share := smoothstep(rise.x, rise.y, time) * (1.0 - smoothstep(settle.x, settle.y, time))
	return maxf(angle * share, deg_to_rad(lowest[frame - first_frame]))


func shoulder_at(angle: float) -> Vector2:
	return Vector2(0.0, waist_height) + joint.rotated(angle / 2.0)


## Okun ucu, köke göre
func tip_at(angle: float) -> Vector2:
	return shoulder_at(angle) + tip.rotated(angle)


## Okun yolu hedefin tam üstünden geçsin diye gereken açı. Omuz da döndüğü için birkaç adımda oturur
func angle_to(spot: Vector2) -> float:
	var angle := 0.0
	for i in 4:
		var way := spot - shoulder_at(angle)
		angle = way.angle() - asin(minf(tip.y / way.length(), 1.0))
	return angle
