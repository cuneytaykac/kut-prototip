class_name WalkCycle
extends Resource
## Yürüyüş döngüsünün ölçüleri (tools/pack_kormos_anim.py yazar). Kareyi süre değil gidilen yol ilerletir,
## her kareye eşit yol düşer: hız değişince adımlar kendiliğinden uyar.

@export var distance: float = 30.5             ## Bir turda gidilen yol (birim)
@export var frame_count: int = 24
@export var start_frame: int = 0               ## Duruşa en benzeyen kare; yürüyüş buradan başlar


## Karenin başladığı yol
func start_of(frame: int) -> float:
	return distance * frame / frame_count


## Bu yoldan, verilen karelerden birine varana dek gidilecek yol; zaten birindeyse 0
func way_to(frames: Array[int], travelled: float) -> float:
	var frame := frame_at(travelled)
	for i in frame_count:
		if (frame + i) % frame_count in frames:
			return 0.0 if i == 0 else start_of(frame + i) - fposmod(travelled, distance)
	return 0.0


func frame_at(travelled: float) -> int:
	return mini(int(fposmod(travelled, distance) / distance * frame_count), frame_count - 1)
