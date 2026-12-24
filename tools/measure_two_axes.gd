extends Node
## Oyuncunun iki yanındaki Körmös'ler arka arkaya vurunca kurtulma payı: her hamle için kaç karelik basış aralığı iki baltadan da kurtarıyor.
## godot --headless --fixed-fps 60 --path . res://tools/measure_two_axes.tscn -- [iki isabet arası, sn: 0.4]

const SCENE := "res://scenes/trial/steppe.tscn"
const PLACES: Array[Vector2] = [Vector2(-33, 33), Vector2(-33, 14), Vector2(-14, 33), Vector2(-14, 14), Vector2(14, -33), Vector2(24, 33)]  ## İlk vuran, ikinci vuran
const FIRST_HIT := 36                        ## Hazırlık 0,6 sn
const STEP := 2
const MOVES: Array[String] = ["dash", "zipla", "zipla_kac", "parry_dash", "parry_parry"]
const BLOWN := 7                             ## Parry'ye, isabetten bu kadar kare önce basılır

var player: Player
var world: SteppeTrial
var hurt := false


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var gap := float(args[0]) if args.size() > 0 else 0.4
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	world.load_room(2)
	world.fight.set_physics_process(false)
	Events.player_health_changed.connect(func(hp: int, most: int) -> void: hurt = hurt or hp < most)
	var worst := 1000
	print("iki isabet arasi %.2f sn; her hamle: kurtaran basis araligi (kare; 60 = 1 sn)" % gap)
	for place: Vector2 in PLACES:
		var line := "  ilk %+d, ikinci %+d: " % [place.x, place.y]
		var best := 0
		for move: String in MOVES:
			var wide := 0
			for side: float in [-1.0, 1.0] if move in ["dash", "zipla_kac", "parry_dash"] else [1.0]:
				wide = maxi(wide, await _window(place, move, side, roundi(gap * 60.0)))
			line += "%s %d   " % [move, wide]
			best = maxi(best, wide)
		worst = mini(worst, best)
		print(line)
	print("SONUC: en dar durumda en genis pay %d kare" % worst)
	get_tree().quit(0 if worst >= 6 else 1)


## Kurtaran basışların en uzun kesintisiz aralığı
func _window(place: Vector2, move: String, side: float, gap: int) -> int:
	var from := 14
	var to := FIRST_HIT + 4
	if move.begins_with("parry"):
		from = FIRST_HIT + 2
		to = FIRST_HIT + gap + 30            # parry'nin donması ikinciyi geciktirir
	var longest := 0
	var current := 0
	for press in range(from, to, STEP):
		current = current + STEP if await _survives(place, move, side, gap, press) else 0
		longest = maxi(longest, current)
	return longest


func _survives(place: Vector2, move: String, side: float, gap: int, press: int) -> bool:
	player.begin_run(world.max_hp, 0)
	player.place_at(Vector2(480.0, 240.0))
	var pair: Array[Kormos] = []
	for x: float in [place.x, place.y]:
		var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
		kormos.stats = world.tempos[0].tuned(kormos.stats)
		kormos.max_hp = 4
		kormos.position = Vector2(480.0 + x, 240.0)
		kormos.facing = -signf(x)
		kormos.attack_gate = func(_enemy: Enemy, _lead: float) -> bool: return false
		world.fight.add_child(kormos)
		kormos.awareness.stay_alert()
		pair.append(kormos)
	hurt = false
	await get_tree().physics_frame
	var turn := &"move_right" if place.y > 0.0 else &"move_left"
	for tick in 200:                         # ikinci balta inip saplanana dek
		if tick > gap and pair[1].state in [Kormos.State.STUCK, Kormos.State.STAGGER, Kormos.State.PULL]:
			break
		if tick == 0:
			pair[0]._enter(Kormos.State.RAISE)
		if tick == gap:
			pair[1]._enter(Kormos.State.RAISE)
		if move.begins_with("parry") and tick == FIRST_HIT - BLOWN - 2:
			Input.action_press(&"move_right" if place.x > 0.0 else &"move_left")
		if move.begins_with("parry") and tick == FIRST_HIT - BLOWN:
			Input.action_release(&"move_left")
			Input.action_release(&"move_right")
			Input.action_press(&"parry")
		if tick == press:
			match move:
				"dash", "parry_dash":
					Input.action_press(&"move_right" if side > 0.0 else &"move_left")
					Input.action_press(&"dash")
				"zipla":
					Input.action_press(&"jump")
				"zipla_kac":
					Input.action_press(&"move_right" if side > 0.0 else &"move_left")
					Input.action_press(&"jump")
				"parry_parry":
					Input.action_press(turn)
					Input.action_press(&"parry")
		await get_tree().physics_frame
		for action: StringName in [&"dash", &"parry"]:
			Input.action_release(action)
		if hurt:
			break
	for action: StringName in [&"move_left", &"move_right", &"jump"]:
		Input.action_release(action)
	for kormos: Kormos in pair:
		kormos.free()
	return not hurt
