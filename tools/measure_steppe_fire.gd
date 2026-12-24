extends "res://tools/measure_steppe.gd"
## measure_steppe'in aynısı; oyuncuda, menüden açılan oyundaki gibi, baştan takılı ateş Damgaları var (dash ve kombo).
## Aynı satırla çağrılır: ... res://tools/measure_steppe_fire.tscn -- <oda 1-3> <tempo> <geliş> <koşu> [tohum] ...

const DAMGAS: Array[String] = ["res://data/damga/fire_dash.tres", "res://data/damga/fire_combo.tres"]


func _start() -> void:
	super()
	var slots := (load("res://scenes/damga/damga_slots.tscn") as PackedScene).instantiate() as DamgaSlots
	slots.player = world.player
	world.add_child(slots)
	for path: String in DAMGAS:
		slots.equip(load(path) as Damga)
	world.room_changed.connect(func(_index: int) -> void: SteppeGame.put_out(slots))
