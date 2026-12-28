extends "res://tools/demo_road.gd"
## İki kuralın kısa gösterimi, oyun hızında (tools/film_gizli.ps1, ayrı kullanıcı klasörü; -Sahne res://tools/demo_two_rules.tscn):
## 1) Tür süzgeci: kayıtta yalnız açık bozkır geçilmiş (obada ölmüş oyuncu). Bozkır 2 her zamanki dalgalarıyla gelir ama Okçu yok:
##    dar tünekteki atlanmış, üst yolun sonundakinin yerinde Körmös duruyor.
## 2) Geç dalga: Oba 1'de oyuncu çıkışın dibinde, odanın sağ kenarı ekranda. Yürüyerek girecek Körmös ve domuz kenarda belirmez, gökten iner.
## Çıkış: 0 tamam, 1 süre doldu.

const TWO_PATHS := "Steppe2_TwoPaths"
const PEN := "Camp1_Pen"


func _set_up() -> void:
	super()
	Meta.set_flag(SteppeGame.RUN_ENDED)
	Meta.set_flag(SteppeGame.STOP_PASSED + "acik_bozkir")      # filmin kendi kaydı: oyuncu obada ölmüş


func _flow() -> void:
	_world.load_room(_world.chain.level_named(TWO_PATHS))
	await _frames(10)
	_say("Oba ve kurgan geçilmedi · Bozkır 2'de Okçu yok")
	_note("Bozkir 2: %s" % [_world.fight.living().map(func(enemy: Enemy) -> String: return "%s (%.0f, %.0f)" % [enemy.scene_file_path.get_file(), enemy.position.x, enemy.position.y])])
	await _frames(150)
	for enemy: Enemy in _world.fight.living():
		if enemy.position.x < 600.0:
			enemy.queue_free()
	_player.place_at(Vector2(700.0, _world.fight._floor_at(700.0, 230.0)))
	_say("Üst yolun sonu · Okçu'nun yerinde Körmös")
	await _frames(200)
	_world.load_room(_world.chain.level_named(PEN))
	await _frames(10)
	for enemy: Enemy in _world.fight.living():
		enemy.queue_free()
	var never := FightWave.new()                 # oyuncu yerine geçene dek kimse gelmesin
	never.past_x = 1000000.0
	var waiting: Array[FightWave] = _world.fight._waiting.duplicate()
	_world.fight._waiting.assign([never])
	_player.place_at(Vector2(1150.0, _world.fight._floor_at(1150.0, 240.0)))
	_say("Oba 1 · çıkışın dibinde: geç gelen dalga yürümez, gökten iner")
	await _frames(90)
	_world.fight.set_off.connect(func(enemy: Enemy, _time: float) -> void: _note("gokten inmeye basladi: %s" % enemy.scene_file_path.get_file()))
	_world.fight.landed.connect(func(enemy: Enemy) -> void: _note("indi: %s (%.0f, %.0f), oyuncu x %.0f" % [enemy.scene_file_path.get_file(), enemy.position.x, enemy.position.y, _player.global_position.x]))
	_world.fight.child_entered_tree.connect(func(node: Node) -> void:
		if node is EdgeEntrance:
			_note("DIKKAT: kenardan yuruyerek giren var"))
	_note("dalga cagriliyor")
	_world.fight._waiting.assign(waiting)
	await _frames(300)
