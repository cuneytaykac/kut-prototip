class_name StepPoses
extends Resource
## Körmös'ün diz boyu basamaktaki duruşları, eldeki karelerden: çömelme ve iniş parry tepkisinin (Reel), havadakiler yürüyüşün (Walk).
## Kareler eşit süreyle, sırayla görünür; süreyi davranış belirler (KormosStats).

@export var crouch_frames: PackedInt32Array = []     ## Sıçramadan önce
@export var land_frames: PackedInt32Array = []       ## Yere basınca
@export var rise_frame: int = 0                      ## Çıkarken: dizi kalkık
@export var fall_frame: int = 0                      ## İnerken: bacağı yere uzanır


static func at(frames: PackedInt32Array, share: float) -> int:
	return frames[clampi(int(share * frames.size()), 0, frames.size() - 1)]
