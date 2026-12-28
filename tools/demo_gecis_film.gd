extends "res://tools/demo_road_run.gd"
## Yeni baltalının ana oyundaki filmi: demo_road_run'ın koşusu (ana menü → ev ocağı → iniş → sekiz oda, yalnız tuşlarla); farkı,
## kesit seçmek için yeni baltalının olaylarını da yazması: gökten iniş, savunma, seken vuruş, ölüm. tools/film_gizli.ps1 ile çekilir,
## sonra kesitler birleştirilir. -Sahne res://tools/demo_gecis_film.tscn -Ek "<tohum> <kolay oba> <zor oba> <kolay kurgan> <zor kurgan>"

var _guarding: Dictionary[int, bool] = {}


func _note_arrivals(_index: int) -> void:
	_guarding.clear()
	var fight := _world.fight
	if fight == null:
		return
	var level := _world.loader.level_id(_world.current_index)
	fight.set_off.connect(func(enemy: Enemy, _time: float) -> void: _note("KARE %d %s gokten iniyor %s" % [_frame(), level, _kind(enemy)]))
	fight.joined.connect(func(enemy: Enemy) -> void:
		_note("KARE %d %s geldi %s" % [_frame(), level, _kind(enemy)])
		var axe := enemy as KormosYeni
		if axe == null:
			return
		(axe.visual as KormosVisualYeni).dying.connect(func(_death: KormosYeniDeath) -> void: _note("KARE %d %s OLDU baltali" % [_frame(), level]))
		if axe.guard:
			axe.guard.bounced.connect(func(_hit: HitData) -> void: _note("KARE %d %s SEKTI" % [_frame(), level])))


func _kind(enemy: Enemy) -> String:
	return "baltali" if enemy is KormosYeni else "okcu" if enemy is KormosArcher else "domuz" if enemy is Boar else "bas kormos" if enemy is KormosChief else "?"


## Filmin karesi: kesitler bu sayıyla kesilir
func _frame() -> int:
	return Engine.get_process_frames()


func _physics_process(delta: float) -> void:
	super(delta)
	if not is_instance_valid(_world) or _world.fight == null:
		return
	for enemy: Enemy in _world.fight.living():
		var axe := enemy as KormosYeni
		if axe == null or axe.guard == null:
			continue
		var stance := axe.guard.in_stance()
		if stance and not _guarding.get(axe.get_instance_id(), false):
			_note("KARE %d %s SAVUNMA" % [_frame(), _world.loader.level_id(_world.current_index)])
		_guarding[axe.get_instance_id()] = stance


func _caption_room() -> void:
	super()
	_note("KARE %d oda %s" % [_frame(), _world.loader.level_id(_world.current_index)])
