class_name ReelClip
extends Resource
## Parry yiyen düşmanın tepkisi: savrulur, çöker, sersem solur, toparlanır (tools/pack_kormos_anim.py yazar).
## Kare kalan süreden seçilir; süreyi klip değil davranış belirler.

@export var throw_frames: PackedInt32Array = []      ## Savrulma ve tutunma: sayfanın bu kareleri, bir kez
@export var throw_times: PackedFloat32Array = []     ## Onların süreleri (sn)
@export var daze_start: int = 0                      ## Döngünün sayfadaki ilk karesi
@export var daze_times: PackedFloat32Array = []      ## Sersemlik: döner
@export var flinch_times: PackedFloat32Array = []    ## Döngüdeyken vurulunca
@export var recover_frames: PackedInt32Array = []    ## Son bölüm: baltayı söker, ağır ağır doğrulur; duruşa sersemlik biterken varır
@export var recover_times: PackedFloat32Array = []
@export var resume_frame: int = 0                    ## İrkilmeden sonra döngünün bu karesinden sürer
@export var low_frames: PackedInt32Array = []        ## Gövdenin çökük olduğu kareler: ölüm bunlardan ayağa sıçramaz


## Bu kadar süren sersemliğe savrulma ile toparlanma sığar mı
func fits(duration: float) -> bool:
	return duration + TimedClip.TOLERANCE >= _length(throw_times) + _length(recover_times)


## Döngüde mi: yalnız orada irkilir
func in_daze(elapsed: float, left: float) -> bool:
	return elapsed + TimedClip.TOLERANCE >= _length(throw_times) and not in_recovery(left)


func in_recovery(left: float) -> bool:
	return left <= _length(recover_times) + TimedClip.TOLERANCE


## elapsed: tepkinin başından beri; left: sersemliğin kalanı; flinched_at: son irkilmenin anı (elapsed), eksi: yok
func frame_at(elapsed: float, left: float, flinched_at: float) -> int:
	if in_recovery(left):
		return recover_frames[_pick(recover_times, _length(recover_times) - left)]
	var time := elapsed - _length(throw_times)
	if time + TimedClip.TOLERANCE < 0.0:
		return throw_frames[_pick(throw_times, elapsed)]
	if flinched_at >= 0.0:
		time = elapsed - flinched_at
		if time + TimedClip.TOLERANCE < _length(flinch_times):
			return flinch_frame() + _pick(flinch_times, time)
		time += _length(daze_times.slice(0, resume_frame)) - _length(flinch_times)
	return daze_start + _pick(daze_times, fposmod(time + TimedClip.TOLERANCE, _length(daze_times)) - TimedClip.TOLERANCE)


## İrkilmenin ilk karesi: ölüm de bundan başlar
func flinch_frame() -> int:
	return daze_start + daze_times.size()


func _pick(times: PackedFloat32Array, time: float) -> int:
	var left := time + TimedClip.TOLERANCE
	for i in times.size():
		left -= times[i]
		if left < 0.0:
			return i
	return times.size() - 1


func _length(times: PackedFloat32Array) -> float:
	var total := 0.0
	for time: float in times:
		total += time
	return total
