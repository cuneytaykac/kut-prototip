class_name AimFigure
extends Node2D
## Nişan alan Okçu'nun atış kareleri: bacak yerinde durur, gövde belden, kol ve baş omuzdan döner. 0°'de tek parça kareyle
## aynıdır. Çizim sırası düğümlerin sırasıdır; ölçüler AimPose'da.

@export var pose: AimPose

@onready var legs: Sprite2D = $Legs
@onready var waist: Node2D = $Waist
@onready var belly: Sprite2D = $Waist/Belly
@onready var shoulder: Node2D = $Waist/Shoulder
@onready var arms: Sprite2D = $Waist/Shoulder/Arms
@onready var eye: Sprite2D = $Waist/Shoulder/Eye


func covers(frame: int) -> bool:
	return pose.covers(frame)


## time: atışın başından beri geçen süre
func show_frame(frame: int, time: float, angle: float) -> void:
	var index := frame - pose.first_frame
	var turn := pose.turn_at(time, frame, angle)
	for sprite: Sprite2D in [legs, belly, arms]:
		sprite.frame = index
	waist.position = pose.waist[index]
	waist.rotation = turn / 2.0
	shoulder.position = pose.shoulder[index]
	shoulder.rotation = turn / 2.0
	eye.visible = index < pose.eye.size()
	if eye.visible:
		eye.position = pose.eye[index]
