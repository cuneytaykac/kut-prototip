extends SceneTree
## Isı denemesinin ayar ölçümü: robotlar dövüşür, akkora kaç saniyede varıldığı ve payı sayılır.
## Robot insan değildir; sayıları KIYASLAMAYA yarar, hissi ölçmez.
## godot --headless --fixed-fps 60 --path . --script res://tools/trial/measure_heat_pace.gd
## Aday sayıları denemek için sona: -- 9,9,15,22,2.5 (kombo 1, 2, 3, ağır, soğuma başlangıcı)

const SCENE := "res://scenes/trial/heat_trial.tscn"
const CONFIG := "res://scenes/trial/heat_trial_config.tres"
const SECONDS := 120
const SEEDS: Array[int] = [1, 2, 3]
const LUNGE_REACH := 28.0       ## Isırığın oyuncuya değdiği uzaklık

var trial: HeatTrial
var player: TrialPlayer
var config: HeatTrialConfig


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var candidates := OS.get_cmdline_user_args()
	if candidates.is_empty():
		await _measure_dodge_windows()
		candidates = [""]
	for candidate: String in candidates:
		print("\nisi sayilari: %s" % (candidate if candidate else "heat_trial_config.tres"))
		for count: int in [1, 3]:
			for mode: String in ["hasarsiz", "dash", "zipla", "acemi"]:
				await _measure_pace(candidate, mode, count)
	trial.queue_free()
	await process_frame
	quit()


func _open(candidate: String, count: int) -> void:
	_release_all()
	if trial:
		trial.queue_free()
		await process_frame
	Engine.time_scale = 1.0
	config = (load(CONFIG) as HeatTrialConfig).duplicate(true) as HeatTrialConfig
	if candidate:
		var numbers := candidate.split_floats(",")
		for i in 3:
			config.combo[i].heat = numbers[i]
		config.heavy.heat = numbers[3]
		config.idle_delay = numbers[4]
	trial = (load(SCENE) as PackedScene).instantiate() as HeatTrial
	trial.config = config
	player = trial.get_node("Player") as TrialPlayer
	player.config = config
	var spawner := trial.get_node("Spawner") as TrialSpawner
	spawner.config = config
	spawner.target_count = count
	root.add_child(trial)
	await physics_frame
	await physics_frame


func _release_all() -> void:
	for action: StringName in [&"move_left", &"move_right", &"jump", &"dash", &"attack"]:
		Input.action_release(action)


func _walk(direction: float) -> void:
	Input.action_press(&"move_right" if direction > 0.0 else &"move_left")


# ---------------- Isınma hızı ----------------

## hasarsiz: dash robotu, darbesi sayılmaz (ayar hedefi buna göre) ·
## dash: içinden atılır (atılma dolmadıysa zıplar) · zipla: kaçmak için yalnız zıplar · acemi: üç saldırıdan birini fark etmez
func _measure_pace(candidate: String, mode: String, count: int) -> void:
	var first := 0.0
	var reached := 0
	var white := 0
	var whites := 0
	var hurts := 0
	var kills := [0]
	for run_seed: int in SEEDS:
		seed(run_seed)
		await _open(candidate, count)
		trial.spawner.child_exiting_tree.connect(func(_n: Node) -> void: kills[0] += 1)
		var first_frame := -1
		var was_white := false
		var last_hp := player.hp
		var attack_gap := 0
		var jump_hold := 0
		var dash_hold := 0            ## Tek karelik basışı oyun görmeyebilir: 3 kare tutulur
		var ignored: Dictionary[TrialKormos, bool] = {}
		for frame in SECONDS * 60:
			if mode == "hasarsiz":
				player._iframe_timer = 1.0
			attack_gap -= 1
			jump_hold -= 1
			dash_hold -= 1
			if dash_hold <= 0:
				for action: StringName in [&"move_left", &"move_right", &"dash"]:
					Input.action_release(action)
			if attack_gap <= 3:
				Input.action_release(&"attack")
			if jump_hold <= 0:
				Input.action_release(&"jump")
			var near := _nearest()
			var threat := _threat(mode, ignored)
			if dash_hold > 0:
				pass  # atılma yönü tutuluyor
			elif threat:
				var gap := threat.global_position.x - player.global_position.x
				var eta := _time_to_bite(threat)
				var can_dash := mode != "zipla" and player.dash._cooldown_timer <= 0.0
				if can_dash and eta < 0.05:
					_walk(gap)
					Input.action_press(&"dash")
					dash_hold = 3
				elif not can_dash and eta < 0.19 and jump_hold <= 0 and player.is_on_floor():
					Input.action_press(&"jump")
					jump_hold = 20
			elif near:
				var gap := near.global_position.x - player.global_position.x
				if absf(gap) > 36.0 or signf(gap) != player.facing:
					_walk(gap)
					# Kaçınca ara açılır; körmös toparlanırken atılarak yetişir
					if absf(gap) > 90.0 and not near.is_attacking() and player.dash._cooldown_timer <= 0.0:
						Input.action_press(&"dash")
						dash_hold = 3
				elif attack_gap <= 0:
					Input.action_press(&"attack")
					attack_gap = 7
			await physics_frame
			if player.hp < last_hp:
				hurts += 1
			last_hp = player.hp
			var is_white := player.heat.is_white()
			if is_white:
				white += 1
				if not was_white:
					whites += 1
					if first_frame < 0:
						first_frame = frame
			was_white = is_white
		if first_frame >= 0:
			first += first_frame / 60.0
			reached += 1
	var minutes := SECONDS * SEEDS.size() / 60.0
	print("  %-8s x%d  ilk akkor %s sn  akkor payi %%%2d  akkor/dk %.1f  darbe/dk %.1f  oldurme/dk %.1f" % [
			mode, count, "%4.1f" % (first / reached) if reached else " yok",
			roundi(white * 100.0 / (minutes * 3600.0)), whites / minutes, hurts / minutes, kills[0] / minutes])


func _nearest() -> TrialKormos:
	var best: TrialKormos = null
	for k: TrialKormos in trial.spawner.alive():
		if best == null or absf(k.global_position.x - player.global_position.x) < absf(best.global_position.x - player.global_position.x):
			best = k
	return best


## Isırığına en az süre kalan körmös; uzaktakiler ve oyuncuyu geçmiş olanlar tehdit değil
func _threat(mode: String, ignored: Dictionary[TrialKormos, bool]) -> TrialKormos:
	var best: TrialKormos = null
	for k: TrialKormos in trial.spawner.alive():
		if not k.is_attacking():
			ignored.erase(k)
			continue
		if not ignored.has(k):
			ignored[k] = mode == "acemi" and randf() < 0.34
		if ignored[k] or _time_to_bite(k) > 0.22:
			continue
		if best == null or _time_to_bite(k) < _time_to_bite(best):
			best = k
	return best


func _time_to_bite(k: TrialKormos) -> float:
	var gap := player.global_position.x - k.global_position.x
	if k.state == TrialKormos.State.LUNGE and signf(gap) != k._dir:
		return INF
	var travel := maxf(absf(gap) - LUNGE_REACH, 0.0) / config.kormos_lunge_speed
	if travel > config.kormos_lunge_time:
		return INF
	return travel + (maxf(k._timer, 0.0) if k.state == TrialKormos.State.TELEGRAPH else 0.0)


# ---------------- Kaçış payı ----------------

## İşaret başladıktan kaç saniye sonra basılırsa kaçılıyor? (duran oyuncu, tek körmös)
func _measure_dodge_windows() -> void:
	print("kacis payi (isaretten sonra su araliktaki basis kurtarir; isaret %.2f sn)" % (load(CONFIG) as HeatTrialConfig).kormos_telegraph_time)
	for distance: float in [30.0, 60.0, 100.0, 140.0]:
		var line := "  uzaklik %3d px" % int(distance)
		for mode: String in ["icinden atil", "geri atil", "zipla"]:
			var safe: Array[float] = []
			for press_frame in range(9, 48, 1):
				if await _survives(distance, mode, press_frame):
					safe.append(press_frame / 60.0)
			line += "  |  %s %s" % [mode, "%.2f-%.2f" % [safe[0], safe[-1]] if safe else "yok"]
		print(line)


func _survives(distance: float, mode: String, press_frame: int) -> bool:
	await _open("", 1)
	config.kormos_patrol_speed = 0.0
	var k := trial.spawner.alive()[0]
	k.global_position = Vector2(player.global_position.x + distance, 238.0)
	await physics_frame
	await physics_frame
	k._enter(TrialKormos.State.TELEGRAPH)
	for frame in 75:
		if frame == press_frame:
			if mode == "zipla":
				Input.action_press(&"jump")
			else:
				_walk(1.0 if mode == "icinden atil" else -1.0)
				Input.action_press(&"dash")
		elif frame == press_frame + 3 and mode != "zipla":
			_release_all()
		elif frame == press_frame + 20:
			_release_all()
		await physics_frame
	return player.hp == config.player_max_hp
