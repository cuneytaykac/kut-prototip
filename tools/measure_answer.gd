extends "res://tools/check_feel.gd"
## Vuruşa karşılık kalkan balta (sert düşman): komboyu kesmeden sürdüren oyuncu dash'e ya da parry'ye ne zaman basarsa kurtulur? Pencere açmaz.
## godot --headless --fixed-fps 60 --path . res://tools/measure_answer.tscn -- <balta süresi, sn> [balta süresi...]

const LAST := 40                                    ## İlk isabetten sonra denenen en geç basış (kare)


func _run() -> void:
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	for time: String in OS.get_cmdline_user_args():
		world.tweaks.rules.tough.answer_time = float(time)
		_turn(TrialTweaks.Tweak.TOUGH, true)
		for enters: bool in [false, true]:
			var way := "dash'le girip" if enters else "yanindan"
			var plain := await _try(&"", 0, enters)
			print("OLC balta %s sn, %s, savunmadan: %s" % [time, way, plain])
			for action: StringName in [&"dash", &"parry"]:
				var saved: Array[int] = []
				var notes: Dictionary[String, Array] = {}
				for at in range(0, LAST):
					var one := await _try(action, at, enters)
					if one[0] == "kurtuldu" and int(one[2]) >= 0:
						saved.append(at)
					notes.get_or_add("%s" % one[0], []).append(at)
				print("OLC   %s: %d kare (%.2f sn)  %s" % [action, saved.size(), saved.size() / 60.0, notes])
	get_tree().quit()


## Dönen: [sonuç, inene dek geçen kare, baltanın ilk isabetten kaç kare sonra kalktığı, atılan vuruş]
func _try(action: StringName, at: int, enters: bool) -> Array:
	var kormos := await _duel(98.0 if enters else 28.0, 42)
	kormos._cooldown = 9.0
	kormos._enter(Kormos.State.IDLE)
	kormos.visual.stand()
	player.combat.drop_order()                   # önceki denemenin zinciri sürmesin
	kormos.set_physics_process(false)            # yerinden kıpırdamasın
	await _frames(20)
	kormos.set_physics_process(not enters)
	if enters:
		await _tap(&"dash")
		await _until(func() -> bool: return player.state != Player.State.DASH, 30)
		kormos.set_physics_process(true)
		kormos._cooldown = 9.0
	var blows: Array[int] = [0]
	var count := func(_step: AttackStep) -> void: blows[0] += 1
	player.combat.hit_landed.connect(count)
	var hp := player.health.hp
	var since := -1
	var raised := -1
	var ended := -1
	var result := ""
	for i in 120:
		if since >= 0:
			since += 1
		if since < 0 and blows[0] > 0:
			since = 0
		if raised < 0 and kormos.is_answering:
			raised = since
		Input.action_release(&"attack")
		Input.action_release(&"dash")
		Input.action_release(&"parry")
		if action != &"" and since == at:
			Input.action_press(action)
		elif i % 4 == 0 and (action == &"" or since < at):
			Input.action_press(&"attack")
		await _frames(1)
		if player.health.hp < hp:
			result = "vuruldu"
		elif kormos.dead:
			result = "oldurdu"
		elif raised >= 0 and kormos.state == Kormos.State.STAGGER:
			result = "kurtuldu" if action == &"parry" and kormos._parry else "dusurdu"
		elif raised >= 0 and kormos.state == Kormos.State.STUCK:
			result = "kurtuldu"
		if result:
			ended = since
			break
	player.combat.hit_landed.disconnect(count)
	_let_go()
	await _until(func() -> bool: return Engine.time_scale == 1.0 and player.state == Player.State.MOVE, 90)
	await _frames(40)                             # dash'in beklemesi sonraki denemeye taşmasın
	if result == "":
		result = "? kalkti %d vurus %d, %s %s %d" % [raised, blows[0], Kormos.State.keys()[kormos.state], Player.State.keys()[player.state], roundi(player.global_position.x - kormos.global_position.x)]
	return [result, ended, raised, blows[0]]
