class_name FootPlant
extends Resource
## Koşuda basan ayağın her karedeki yeri. Kare, gidilen yolla ilerler; bacak, ayak dünyada yerinden oynamayacak kadar eğilir.
## Yalnız görüntü: gövde, kılıç ve kutular yerinde kalır. Tabloyu tools/measure_foot_plant.py yazar; koşu değişince yeniden çalıştırılır.

@export var clip: StringName = &"run"
@export var frame_way: PackedFloat32Array    ## Karede gövdenin aldığı yol (birim)
@export var contact: PackedInt32Array        ## Kare → kaçıncı basış; -1: iki ayak da havada
@export var foot_x: PackedFloat32Array       ## Karede basan ayağın köke göre x'i, sağa bakarken (birim)
@export var lead_clip: StringName = &"run_start"   ## Kalkış; koşuya lead_frame'den girer, aynı ayak basılı kalır
@export var lead_x: PackedFloat32Array       ## Kalkışın karelerinde o ayağın x'i, foot_x'in ölçüsüyle
@export var lead_frame: int = 8
@export var entry_frame: int = 0             ## Kalkıştan başka hareketten (iniş, vuruş) koşuya giriş karesi
@export var entry_from: Dictionary[StringName, int] = {}   ## Şu klipten gelince başka: klip → kare

@export var jump: float = 24.0               ## Bir karede bundan uzağa giden yürümemiş, taşınmıştır (birim)

@export_group("Bacağın eğilmesi")
@export var boot_height: float = 5.0         ## Yerden bu yüksekliğe kadar bütünüyle kayar: çizme biçimini korur (birim)
@export var hip_height: float = 19.0         ## Buradan yukarısı hiç kaymaz (birim)
@export var most: float = 5.0                ## En çok bu kadar kayar (birim); aşarsa ayak kayar


func covers(clip_name: StringName) -> bool:
	return clip_name == clip or clip_name == lead_clip


## Koşuya bu klipten hangi kareden girilir: duruşu en az sıçratan
func entry_of(from_clip: StringName) -> int:
	return lead_frame if from_clip == lead_clip else entry_from.get(from_clip, entry_frame)


## Ayak bu karede yere değer
func starts_step(frame: int) -> bool:
	return contact[frame] >= 0 and contact[_wrap(frame - 1)] != contact[frame]


func is_down(clip_name: StringName, frame: int) -> bool:
	return clip_name == lead_clip or clip_name == clip and contact[frame] >= 0


func x_of(clip_name: StringName, frame: int) -> float:
	return lead_x[mini(frame, lead_x.size() - 1)] if clip_name == lead_clip else foot_x[frame]


## Karede gövdenin gideceği yol (birim); kalkışta ayağın resimde geri gittiği kadar
func way_of(clip_name: StringName, frame: int) -> float:
	if clip_name == clip:
		return frame_way[frame]
	var next := lead_x[frame + 1] if frame + 1 < lead_x.size() else foot_x[lead_frame]
	return maxf(lead_x[frame] - next, 0.5)


## İki karede de aynı ayak mı basıyor
func is_same_step(from_clip: StringName, from: int, to_clip: StringName, to: int) -> bool:
	if not is_down(from_clip, from) or not is_down(to_clip, to):
		return false
	var a := contact[lead_frame] if from_clip == lead_clip else contact[from]
	var b := contact[lead_frame] if to_clip == lead_clip else contact[to]
	return a == b


## Ayak bu karede basarken bacağın kayması: basışın iki ucunda eşit kalır, en az eğilir
func rest_shift(frame: int) -> float:
	var first := frame
	while contact[_wrap(first - 1)] == contact[frame]:
		first -= 1
	var way := 0.0
	var low := INF
	var high := -INF
	var here := 0.0
	var at := first
	while contact[_wrap(at)] == contact[frame]:
		var shift := -way - foot_x[_wrap(at)]
		if at == frame:
			here = shift
		way += frame_way[_wrap(at)]
		low = minf(low, shift - frame_way[_wrap(at)])
		high = maxf(high, shift)
		at += 1
	return here - (low + high) * 0.5


## Havadaki kareden sonraki basışın ilk karesi
func next_down(frame: int) -> int:
	while contact[_wrap(frame)] < 0:
		frame += 1
	return _wrap(frame)


func _wrap(frame: int) -> int:
	return posmod(frame, contact.size())
