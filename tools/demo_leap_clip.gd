extends "res://tools/demo_leap_sway.gd"
## Bozkır denemesi: çırağın ağaçtan ve yaydan kopuş hareketi (leap_tree, leap_bow), oyun hızında.
## Boş sıçrayış sağa ve sola, sıçrayıp vuruş, sıçrayıp dash, düşmana sıçrayış (bunda nesne düz yere alınır).
## `-- eski`: nesnelerin hareket adı boşaltılır, oyun eski dash duruşunu gösterir (aynı tuşlar; yan yana koymak için).
## `-- kisa`: ağaç en bükülü hâlinde beklemez (LeapSway.hold_time 0); dosya değişmez, yalnız bu çekimde.
## Her karede oyuncunun yeri, hareketi ve karesi kütüğe yazılır. tools/film_gizli.ps1 ile çekilir.

enum Then { NOTHING, STRIKE, DASH, ENEMY }

const TREE := 0                              ## LOOKS içindeki yeri
const BOW := 3
const STRIKE_AT := 8                         ## Kopuştan bu kadar kare sonra basar
const DASH_AT := 14
const ENEMY_GAP := 95.0                      ## Düşman nesneden bu kadar ötede
const FLAT := Vector2(440.0, 240.0)          ## Düşmana sıçrayışta nesne buraya alınır: odadaki yeri basamağın üstünde, önündeki düşman 32 birim aşağıda kalıyor

var _old := false
var _short := false


func _process(_delta: float) -> void:
	if _player and is_instance_valid(_player):
		var at := _player.get_global_transform_with_canvas().origin
		print("P %d %.2f %.2f %s %d %d" % [Engine.get_process_frames(), at.x, at.y, _player.visual.clip.clip_name, _player.visual.frame, _player.state])


func _run_all() -> void:
	_old = OS.get_cmdline_user_args().has("eski")
	_short = OS.get_cmdline_user_args().has("kisa")
	for index: int in [TREE, BOW]:
		var name := "Ağaç" if index == TREE else "Yay"
		for side: float in [1.0, -1.0]:
			await _go("%s: boş sıçrayış" % name, index, side, Then.NOTHING)
		await _go("%s: sıçrayıp vuruş" % name, index, 1.0, Then.STRIKE)
		await _go("%s: sıçrayıp dash" % name, index, 1.0, Then.DASH)
		await _go("%s: düşmana sıçrayış" % name, index, 1.0, Then.ENEMY)


func _go(title: String, index: int, side: float, then: Then) -> void:
	_title.text = title
	_world.load_room(0)
	_world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	var stone := get_tree().get_nodes_in_group(LeapStone.GROUP).filter(func(one: Node) -> bool: return not one.is_queued_for_deletion())[0] as LeapStone
	stone.look = _look(index)
	stone.body.dress(stone.look)
	if then == Then.ENEMY:
		stone.global_position = FLAT
	_player.health.fill()
	_player.place_at(stone.global_position + Vector2(-6.0 * side, 0.0))
	_player.facing = side
	if then == Then.ENEMY:
		var kormos := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
		kormos.position = stone.global_position + Vector2(ENEMY_GAP * side, 0.0)
		_world.fight._admit(kormos)
		kormos._cooldown = 9.0
	await _wait(35)
	print("SAHNE %d %s | nesne %.1f %.1f" % [Engine.get_process_frames(), title, stone.get_global_transform_with_canvas().origin.x, stone.get_global_transform_with_canvas().origin.y])
	await _press(&"dash")
	if then == Then.STRIKE:
		await _wait(STRIKE_AT)
		await _press(&"attack")
	elif then == Then.DASH:
		await _wait(DASH_AT)
		await _press(&"dash")
	await _wait(80)


func _press(action: StringName) -> void:
	Input.action_press(action)
	await _wait(2)
	Input.action_release(action)


## Çekimin görünüşü: dosyadakinin kopyası; istenirse hareketsiz ya da beklemesiz
func _look(index: int) -> LeapLook:
	var look := LOOKS[index].duplicate() as LeapLook
	if _old:
		look.clip = &""
	if _short and index == TREE:
		look.sway = look.sway.duplicate() as LeapSway
		look.sway.hold_time = 0.0
	return look
