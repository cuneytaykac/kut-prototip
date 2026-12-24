class_name TrialTweaks
extends Node2D
## Yalnız Kül Bozkırı denemesi: 8 tuşuyla açılıp kapanan his denemesi (sert düşman) ve ağır anların sesi. Sayıları rules'ta.
## Açılıp kapanınca oda sürer: aynı yerde ikisi karşılaştırılabilsin. Oyuncu ve düşman bunları bilmez, yalnız anahtarı okur.

## Değeri, açıp kapatan rakam tuşudur; kararı verilenin (1–7, 9) numarası yeniden verilmez, ötekilerinki kaymaz
enum Tweak { TOUGH = 8 }

const TITLES: Dictionary[Tweak, String] = {
	Tweak.TOUGH: "Sert düşman",
}

@export var rules: FeelRules
@export var starts_on: Dictionary[Tweak, bool] = {
	Tweak.TOUGH: false,
}

var axe_drop := AxeDrop.new()
var sounds := HeavySounds.new()
var friends := FriendRush.new()
var queue := ToughQueue.new()
var rush_sign := RushSign.new()
var _on: Dictionary[Tweak, bool] = {}
var _dust: GroundDust


func setup(player: Player) -> void:
	_dust = player.get_node(^"GroundDust") as GroundDust
	for part: Node in [axe_drop, sounds, friends, queue]:
		add_child(part)
		part.call(&"setup", player, rules)
	add_child(rush_sign)
	rush_sign.setup(rules, friends, _dust)
	_on = starts_on.duplicate()
	for tweak: Tweak in TITLES:
		_apply(tweak)


func is_on(tweak: Tweak) -> bool:
	return _on[tweak]


func toggle(tweak: Tweak) -> void:
	_on[tweak] = not _on[tweak]
	_apply(tweak)


## Yeni oda: dövüşü ve kırılmaları dinler
func enter(fight: RoomFight, smash: SmashRoom) -> void:
	sounds.leave_room()
	_dust.settle(smash.watch.ground if smash else null, smash.watch.earth if smash else Callable())
	friends.enter(fight)
	queue.enter(fight)
	if fight:
		fight.joined.connect(_join)
		fight.set_off.connect(sounds.set_off)


func _join(enemy: Enemy) -> void:
	sounds.join(enemy)
	friends.watch(enemy)
	var kormos := enemy as Kormos
	if kormos:
		_teach(kormos)
		axe_drop.watch(kormos)


func _teach(kormos: Kormos) -> void:
	kormos.tough = rules.tough if _on[Tweak.TOUGH] else null


func _apply(tweak: Tweak) -> void:
	var on := _on[tweak]
	match tweak:
		Tweak.TOUGH:
			for kormos: Kormos in get_tree().get_nodes_in_group(Kormos.GROUP):
				_teach(kormos)
			friends.is_on = on
			queue.is_on = on

