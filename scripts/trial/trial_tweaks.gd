class_name TrialTweaks
extends Node2D
## Kül Bozkırı denemesi: sert düşmanın odaya bağlı yanı (atılan arkadaş, saldırı sırası, düşen balta) ve ağır anların sesi.
## Oyuncu ve düşman bunları bilmez. Sayıları rules'ta. Ana oyunda ve test odasında aynı işi ToughPack görür (ağır sesler hariç).

@export var rules: FeelRules

var axe_drop := AxeDrop.new()
var sounds := HeavySounds.new()
var friends := FriendRush.new()
var queue := ToughQueue.new()
var rush_sign := RushSign.new()
var guards := GuardTrial.new()
var _dust: GroundDust


func setup(player: Player) -> void:
	_dust = player.get_node(^"GroundDust") as GroundDust
	for part: Node in [axe_drop, sounds, friends, queue, guards]:
		add_child(part)
		part.call(&"setup", player, rules)
	add_child(rush_sign)
	rush_sign.setup(rules, friends, _dust)


## Yeni oda: dövüşü ve kırılmaları dinler
func enter(fight: RoomFight, smash: SmashRoom) -> void:
	sounds.leave_room()
	_dust.settle(smash.watch.ground if smash else null, smash.watch.earth if smash else Callable())
	friends.enter(fight.living if fight else Callable(), fight.queue if fight else null)
	queue.enter(fight.queue if fight else null, fight.tempo() if fight else null)
	guards.enter(fight)
	if fight:
		fight.joined.connect(_join)
		fight.set_off.connect(sounds.set_off)


func _join(enemy: Enemy) -> void:
	sounds.join(enemy)
	friends.watch(enemy)
	if enemy is Kormos:
		axe_drop.watch(enemy as Kormos)
