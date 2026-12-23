class_name SheetClips
extends Resource
## Bütün hareketleri tek sayfada duran figürün kare listesi (tools/pack_domuz_anim.py yazar).

@export var first: Dictionary[StringName, int] = {}          ## Hareketin sayfadaki ilk karesi
@export var timed: Dictionary[StringName, TimedClip] = {}    ## Süreyle oynayanlar
@export var cycles: Dictionary[StringName, WalkCycle] = {}   ## Gidilen yolla oynayanlar
@export var eyes: Dictionary[int, Vector2] = {}              ## Gözün yandığı kareler: göz çukurunun köke göre yeri (kaynak pikseli)
@export var faces: PackedVector2Array = []                   ## Her karede demir yüzü saran karenin sol üst köşesi, hücreye göre (kaynak pikseli)


## Tek sefer oynar, son karede kalır
func once(clip: StringName, time: float) -> int:
	var steps := timed[clip]
	return first[clip] + mini(steps.frame_at(time), steps.durations.size() - 1)


func looped(clip: StringName, time: float) -> int:
	return once(clip, fposmod(time, timed[clip].length()))


func walked(clip: StringName, distance: float) -> int:
	return first[clip] + cycles[clip].frame_at(distance)
