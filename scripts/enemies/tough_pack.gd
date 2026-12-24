class_name ToughPack
extends Node2D
## Dalgasız odalarda (ana oyun, test odası) Körmöslerin birlikte sertliği: vurulanın arkadaşı atılır, baltalar sırayla iner,
## oyuncunun son canında sıra yavaşlar, ağır vuruşla düşen balta görünür ve duyulur. Tek Körmös'ünki Kormos.tough'ta.
## Yalnız Körmösleri sayar: domuzun ve ötekilerin hamlesini ne bekletir ne değiştirir. Kül Bozkırı'nda aynı işi RoomFight'ın sırası görür.

@export var player: Player                   ## Oyuncu sahnede hazırsa; sonradan kuruluyorsa setup çağrılır
@export var rules: FeelRules
@export var tempo: FightTempo                ## Sıranın sayıları (max_attackers, hit_gap)

var queue := AttackQueue.new()
var friends := FriendRush.new()
var tough_queue := ToughQueue.new()
var axe_drop := AxeDrop.new()
var rush_sign := RushSign.new()


func _ready() -> void:
	set_physics_process(false)
	if player:
		setup(player)


func setup(with_player: Player) -> void:
	player = with_player
	process_physics_priority = -4            # yeni gelen, sırasını sormadan önce tanınsın
	add_child(queue)
	for part: Node in [axe_drop, friends, tough_queue]:
		add_child(part)
		part.call(&"setup", player, rules)
	add_child(rush_sign)
	rush_sign.setup(rules, friends, player.get_node(^"GroundDust") as GroundDust)
	tough_queue.enter(queue, tempo)
	_start_over()
	Events.room_entered.connect(func(_id: String, _title: String) -> void: _start_over())
	set_physics_process(true)


func _start_over() -> void:
	friends.enter(_ready_to_come, queue)


func _physics_process(_delta: float) -> void:
	var known := queue.living()
	for kormos: Kormos in get_tree().get_nodes_in_group(Kormos.GROUP):
		if not kormos.attack_gate.is_valid():
			kormos.attack_gate = _may_attack
			friends.watch(kormos)
			axe_drop.watch(kormos)
		if not kormos.dead and kormos not in known:     # test odasında ölen yerinde dirilir
			queue.add(kormos)


func _may_attack(enemy: Enemy, lead: float) -> bool:
	return not rules.tough.is_on or queue.may_attack(enemy, lead)


## Oyuncuyu gören ve ona yürüyerek varabilenler: arada blok olan, kenarda öne eğilip beklemesin
func _ready_to_come() -> Array[Enemy]:
	return queue.living().filter(func(enemy: Enemy) -> bool:
		var prey := enemy.target()
		return prey != null and not enemy.test_move(enemy.global_transform, Vector2(prey.global_position.x - enemy.global_position.x, 0.0)))
