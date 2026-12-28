extends "res://tools/check_kormos_yeni.gd"
## Yeni baltalı ile eski Körmös yan yana: kusurlu oynatıcı düz odada tek düşmanla dövüşür. Ölçülen: ilk isabetten ölüme süre,
## çırağın yediği can, seken vuruş, savunmaya geçiş sayısı, savunmada geçen süre payı ve komboyu bölme (sekme ya da balta). Pencere açmaz.
## godot --headless --fixed-fps 60 --path . res://tools/measure_kormos_yeni.tscn -- [koşu sayısı]

const LIMIT := 40.0                          ## Bu kadar sürede ölmeyen sayılmaz (sn)


func _run() -> void:
	seed(1)
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	var args := OS.get_cmdline_user_args()
	var runs := int(args[0]) if args.size() > 0 else 20
	print("%-9s %-17s %-9s %-9s %-10s %-7s %-7s %-10s %-10s %-12s %-10s %-8s" % ["oynatici", "dusman", "sure ort", "en cok", "yenen can", "seken", "vurus", "savunma/d", "savunma %", "savunan dovus", "bolme/d", "olmeyen"])
	for who: String in ["siradan", "acemi"]:
		for kind: Array in [["eski", false], ["yeni", true], ["yeni, savunmasiz", true]]:
			var times: Array[float] = []
			var lost := 0.0
			var turned := 0
			var landed := 0
			var alive := 0
			var stances := 0
			var braced := 0
			var held := 0.0
			var spent := 0.0
			var broken := 0
			for i in runs:
				var result := await _fight(who, kind[0], 100 + i)
				if result.time < 0.0:
					alive += 1
				else:
					times.append(result.time)
				lost += result.lost
				turned += result.turned
				landed += result.landed
				stances += result.stances
				braced += 1 if result.stances > 0 else 0
				held += result.held
				spent += result.spent
				broken += result.turned + result.axed
			var mean: float = times.reduce(func(sum: float, one: float) -> float: return sum + one, 0.0) / maxi(times.size(), 1)
			print("%-9s %-17s %-9.2f %-9.2f %-10.2f %-7.2f %-7.2f %-10.2f %-10.1f %d/%-10d %-10.2f %-8d" % [who, kind[0], mean, 0.0 if times.is_empty() else times.max(), lost / runs, float(turned) / runs, float(landed) / runs, float(stances) / runs, 100.0 * held / maxf(spent, 0.01), braced, runs, float(broken) / runs, alive])
	print("hata satiri: ", errors.total, " ", errors.first)
	get_tree().quit()


func _fight(who: String, kind: String, die: int) -> Dictionary:
	_let_go()
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)
	await _flat_room()
	for enemy: Enemy in _living():
		enemy.free()
	player.health.fill()
	player._iframe_timer = 0.0
	player.combat.drop_order()
	player.place_at(Vector2(320.0, FLOOR))
	player.facing = 1.0
	var kormos := (OLD if kind == "eski" else NEW).instantiate() as Kormos
	kormos.stats = world.fight._tempo.tuned(kormos.stats)
	world.fight._power.prepare(kormos)
	kormos.attack_gate = world.fight._may_attack
	if kind == "yeni, savunmasiz":
		(kormos as KormosYeni).guard_rules = null
	kormos.position = Vector2(440.0, FLOOR)
	world.fight._admit(kormos)
	var robot := FlawedPlayer.new()
	robot.random.seed = die
	seed(die)
	robot.play_as(who)
	robot.world = world
	add_child(robot)
	var result := {"time": -1.0, "lost": 0, "turned": 0, "landed": 0, "stances": 0, "held": 0.0, "spent": 0.0, "axed": 0}
	if kormos.guard:
		kormos.guard.stance_changed.connect(func(up: bool) -> void: result.stances += 1 if up else 0)
	var on_land := func(_step: AttackStep) -> void: result.landed += 1
	var on_turn := func(_hit: HitData) -> void: result.turned += 1
	player.combat.hit_landed.connect(on_land)
	player.combat.hit_turned.connect(on_turn)
	var hp := player.health.hp
	var clock_now := 0.0
	var first := -1.0
	for tick in roundi(LIMIT * 60.0):
		await get_tree().physics_frame
		if Engine.time_scale > 0.0:
			clock_now += 1.0 / 60.0
			result.spent += 1.0 / 60.0
			if is_instance_valid(kormos) and not kormos.dead and kormos.guard and kormos.guard.in_stance():
				result.held += 1.0 / 60.0
		if first < 0.0 and result.landed + result.turned > 0:
			first = clock_now
		if player.health.hp < hp:
			result.axed += 1
			result.lost += hp - player.health.hp
			player.health.fill()
		hp = player.health.hp
		if not is_instance_valid(kormos) or kormos.dead:
			result.time = clock_now - maxf(first, 0.0)
			break
	player.combat.hit_landed.disconnect(on_land)
	player.combat.hit_turned.disconnect(on_turn)
	robot.let_go()
	robot.free()
	return result
