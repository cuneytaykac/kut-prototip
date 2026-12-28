class_name RunPlan
extends Resource
## Bölgenin yolu: duraklar baştan sona. Koşu her durağın her sırasından bir oda alır; aynı tohum aynı dizilişi verir.

@export var stops: Array[RunStop] = []
@export var level_files: Array[String] = []  ## Deneme sahnesinin oda dosyasına ek LDtk dosyaları (res://levels/...)
@export var stand_in: PackedScene            ## Daha tanıtılmamış türün yerine dalgaya konan düz düşman (RunStop.introduces)


## Koşunun odaları, sırayla. teaching (tanıtım açık): öğretme odası olan sırada o oda gelir (RunRoom.teaches);
## passed: oyuncunun daha önce geçtiği duraklar, onlarda zar atılır
func deal(run_seed: int, teaching: bool = false, passed: Array[StringName] = []) -> Array[RunRoom]:
	var order: Array[RunRoom] = []
	for stop: RunStop in stops:
		order.append_array(stop.deal(run_seed, teaching and not passed.has(stop.id)))
	return order


func rooms() -> Array[RunRoom]:
	var all: Array[RunRoom] = []
	for stop: RunStop in stops:
		all.append_array(stop.rooms)
	return all


func stop_of(room: RunRoom) -> RunStop:
	for stop: RunStop in stops:
		if stop.rooms.has(room):
			return stop
	return null
