class_name RunStop
extends Resource
## Bölgenin bir durağı: odalarının havuzu. Koşuya her sıradan (RunRoom.slot) bir oda gelir: kaç sıra varsa o kadar oda.
## Örnek: ilk sırada iki kolay oda, ikinci sırada üç zor oda → koşuya bir kolay, ardından bir zor oda.

@export var id: StringName
@export var title: String = ""
@export var rooms: Array[RunRoom] = []       ## Havuz
@export var introduces: Array[PackedScene] = []   ## Bu durağın tanıttığı düşman türleri: durak ilk kez geçilene dek önceki duraklarda çıkmazlar (RunChain.hidden_kinds)


func slots() -> Array[int]:
	var found: Array[int] = []
	for room: RunRoom in rooms:
		if not found.has(room.slot):
			found.append(room.slot)
	found.sort()
	return found


func rooms_in(slot: int) -> Array[RunRoom]:
	var found: Array[RunRoom] = []
	for room: RunRoom in rooms:
		if room.slot == slot:
			found.append(room)
	return found


## Bu durağın tanıtacağı bir şey var: öğretme odası ya da tanıtım dövüşü (RunRoom.teaches, first_fight)
func has_lesson() -> bool:
	return rooms.any(func(room: RunRoom) -> bool: return room.teaches or room.first_fight != null)


## Sıranın öğretme odası; yoksa null
func teacher_in(slot: int) -> RunRoom:
	for room: RunRoom in rooms_in(slot):
		if room.teaches:
			return room
	return null


## Bu koşunun odaları, sırayla. Her sıra kendi zarını atar: bir sıraya oda eklemek ötekinin seçimini değiştirmez.
## teaching (ilk koşu): öğretme odası olan sırada zar atılmaz, o oda gelir
func deal(run_seed: int, teaching: bool = false) -> Array[RunRoom]:
	var chosen: Array[RunRoom] = []
	for slot: int in slots():
		var teacher := teacher_in(slot) if teaching else null
		if teacher:
			chosen.append(teacher)
			continue
		var pool := rooms_in(slot)
		var dice := RandomNumberGenerator.new()          # kendi zarı: oyunun rastgeleliğine dokunmaz
		dice.seed = hash([run_seed, id, slot])
		chosen.append(pool[dice.randi_range(0, pool.size() - 1)])
	return chosen
