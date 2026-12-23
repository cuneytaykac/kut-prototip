class_name TimedClip
extends Resource
## Süreli kare dizisi (tools/pack_kormos_anim.py yazar).

const TOLERANCE := 0.0005      ## Fizik karelerinin yuvarlaması sınırı bir kare geciktirmesin

@export var durations: PackedFloat32Array = []   ## Her karenin süresi (sn)
@export var lit_frames: int = 0                  ## Baştan bu kadar karede göz ışığı yanar
@export var entry_frames: PackedInt32Array = []  ## Geçişte: hangi yürüyüş karesinden hangi kareye girilir; -1: yakını yok, önce adım biter
@export var hold_frame: int = -1                  ## Klip uzatılınca bekletilen kare; -1: yok


## Klip bittiyse kare sayısını verir
func frame_at(time: float) -> int:
	var left := time + TOLERANCE
	for i in durations.size():
		left -= durations[i]
		if left < 0.0:
			return i
	return durations.size()


## Dönen klip: sonuna gelince (payıyla birlikte) ilk kareye sarar
func looped_frame_at(time: float) -> int:
	return frame_at(fposmod(time, length())) % durations.size()


func start_of(frame: int) -> float:
	var total := 0.0
	for i in frame:
		total += durations[i]
	return total


func length() -> float:
	return start_of(durations.size())


## Klip `extra` saniye uzatılmışken görünen kare; uzayan süre hold_frame'de geçer
func frame_held_at(time: float, extra: float) -> int:
	var held_until := start_of(hold_frame + 1)
	if time < held_until:
		return frame_at(time)
	return hold_frame if time + TOLERANCE < held_until + extra else frame_at(time - extra)
