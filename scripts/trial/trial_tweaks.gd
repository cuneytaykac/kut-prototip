class_name TrialTweaks
extends Node2D
## Yalnız Kül Bozkırı denemesi: 2, 3 ve 4 tuşlarıyla açılıp kapanan üç his denemesi ve ağır anların sesi. Sayıları rules'ta.
## Açılıp kapanınca oda sürer: aynı yerde ikisi karşılaştırılabilsin. Oyuncu ve düşman bunları bilmez, yalnız anahtarı okur.

## Değeri, açıp kapatan rakam tuşudur. 1 kalıcı oldu (havada yön); ötekilerin numarası kaymasın diye yeniden verilmedi
enum Tweak { KEY_SIGNS = 2, BRAKE = 3, ANSWER = 4 }

const TITLES: Dictionary[Tweak, String] = {
	Tweak.KEY_SIGNS: "Tuş işareti",
	Tweak.BRAKE: "Fren ve toz",
	Tweak.ANSWER: "Hızlı karşılık",
}

@export var rules: FeelRules
@export var starts_on: Dictionary[Tweak, bool] = {
	Tweak.KEY_SIGNS: true,
	Tweak.BRAKE: true,
	Tweak.ANSWER: false,
}

var dust := GroundDust.new()
var signs := KeySigns.new()
var axe_drop := AxeDrop.new()
var sounds := HeavySounds.new()
var _on: Dictionary[Tweak, bool] = {}
var _player: Player


func setup(player: Player) -> void:
	_player = player
	for part: Node in [dust, signs, axe_drop, sounds]:
		add_child(part)
		part.call(&"setup", player, rules)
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
	dust.watch = smash.watch if smash else null
	if fight:
		fight.joined.connect(_join)
		fight.set_off.connect(sounds.set_off)


func _join(enemy: Enemy) -> void:
	sounds.join(enemy)
	if enemy is Kormos:
		(enemy as Kormos).answers_hit = _on[Tweak.ANSWER]
		axe_drop.watch(enemy as Kormos)


func _apply(tweak: Tweak) -> void:
	var on := _on[tweak]
	match tweak:
		Tweak.KEY_SIGNS:
			signs.is_shown = on
		Tweak.BRAKE:
			dust.is_running = on
			(_player.get_node(^"Animator") as PlayerAnimator).brake = rules.brake if on else null
		Tweak.ANSWER:
			for kormos: Kormos in get_tree().get_nodes_in_group(Kormos.GROUP):
				kormos.answers_hit = on
