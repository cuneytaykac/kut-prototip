class_name SwordPose
extends Resource
## Kılıcın çizimlerdeki yeri (kaynak pikseli, ayak noktasına göre). tools/pack_sword_pose.py ölçer.
## Her klipte hücre başına iki nokta: uçların kabzaya yakını, sonra uzağı. Görünmüyorsa ikisi de sıfır.

@export var blade: Dictionary[StringName, PackedVector2Array]   ## Çekilmiş kılıç: namlunun dibi, ucu
@export var hilt: Dictionary[StringName, PackedVector2Array]    ## Kındaki kılıç: kının ağzı, topuz
@export var dash_tip: Vector2                                   ## Dash duruşunda kının ucu
@export var dash_mouth: Vector2


## Karedeki parça; görünmüyorsa boş
func segment(poses: Dictionary[StringName, PackedVector2Array], clip: CharacterClip, frame: int) -> PackedVector2Array:
	if not poses.has(clip.clip_name):
		return []
	var at := clip.cell_of(frame) * 2
	var ends := poses[clip.clip_name].slice(at, at + 2)
	return ends if ends[0] != ends[1] else PackedVector2Array()
