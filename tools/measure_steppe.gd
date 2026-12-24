extends Node
## Kül Bozkırı denemesinin odalarını kusurlu oynatıcıyla (FlawedPlayer) koşturur, sayıları yazar. Pencere açmaz.
## godot --headless --fixed-fps 60 --path . res://tools/measure_steppe.tscn -- <oda 1-3> <tempo 0/1> <geliş 0/1> <koşu> [tohum] [fark etme gecikmesine ek, sn] [acemi: 1, kusursuz: 2; sonunda p: taşların yolunu bilen oynatıcı, çıkışa kadar; y: 2. odayı yerden geçen; b: 3. odayı bacadan çıkan] [yürüyüş] [hamle arası] [fazla düşman] [plan dosyası]
## [acemi...] 3: yalnız kesen, hiç savunmaz. 4: dash'le dalıp ilk vuran, sıradan savunur; 5: dalar, savunmaz. 6: her düşmana ağır vuruşla başlar, sıradan savunur. KUT_SERT="attackers=2,last_life=2" sert düşmanın sayılarını (ToughRules) değiştirir; "is_on=false" yumuşak düşman.
## Süreler oyuncunun yaşadığı süredir: duraksamalar da sayılır.

const NEAR := 75.0                           ## Bu kadar yakındaki düşman oyuncuyu meşgul eder
const BUSY_AFTER := 0.3                      ## Vuruş ve parry'den sonra bu süre boş sayılmaz (sn)
const NOTICE := 0.25                         ## En çabuk fark etme: kaçılabilir miydi sorusu bundan sonrasına bakar
const RUN_LIMIT := 60.0 * 60

var world: SteppeTrial
var robot := FlawedPlayer.new()
var room: int
var route: Array                             ## Yolu bilen oynatıcının adımları
var runs: int
var results: Array[Run] = []
var run: Run = null
var hits_seen: Dictionary[int, Attack] = {}  ## Süren hamleler, düşmanın kimliğiyle (silinen düşman anahtar kalırsa sözlük bozulur)
var last_hit_tick := -1000
var tick := 0
var strike_gaps: Array[float] = []
var raised := 0                              ## Başlayan hamle
var struck := 0                              ## İsabet anına varan hamle
var last_strike := -1.0
var last_kind := ""
var close: Array[String] = []                ## Aralarında 0,3 sn bile olmayan isabetler
var blows: Dictionary[String, int] = {}      ## Canı kim aldı
var arrows := 0
var pairs: Dictionary[String, int] = {}      ## Üst üste duranlar: hangi çift, kaç kare
var bad: Array[String] = []
var fates: Dictionary[int, Fate] = {}        ## Sahadaki düşmanlar, kimlikleriyle
var ended: Array[Fate] = []                  ## Ölenler
var answers: Dictionary[String, int] = {}    ## Karşılık baltası ne oldu
var answering: Dictionary[int, String] = {}  ## Süren karşılıklar, düşmanın kimliğiyle
var axes: Dictionary[int, Axe] = {}          ## Kalkan baltalar, düşmanın kimliğiyle
var axe_ends: Dictionary[String, int] = {}   ## Kalkan balta ne oldu
var cut_at: Dictionary[String, Array] = {}   ## Neyle kesildi → hazırlığın ne kadarı geçmişti (0-1)
var game_time := 0.0                         ## Duraksamalar sayılmaz
var last_blow := ""
var last_blow_at := -1.0
var first_step_at := -1.0
var to_third: Array[float] = []              ## Kombonun ilk isabetinden üçüncüsüne (sn, duraksamasız)
var passing := 0                             ## Üst üste karelerden, çiftin biri oyuncunun öbür yanına dolanırken (FightRanks, PASS) olanlar
var knots := 0                               ## Üç Körmös'ün 14 birime sığdığı kare
var tangled := 0                             ## İnerken 14 birim içinde başka Körmös olan balta
var axes_down := 0
var rush_ends: Dictionary[String, int] = {}  ## Atılan, hamleye nasıl başladı ya da bitirdi
var rushes := 0                              ## Arkadaşı için atılan
var runner: Node = null
var tweaks: Node                             ## TrialTweaks; türü yazılmaz: betikler birbirini yüklerken döngü oluyor
var landed_blows := 0                        ## Oyuncunun işleyen vuruşu
var turned_blows := 0                        ## Savunanın geri çevirdiği vuruş
var last_turn_at := -9.0
var turner := 0                              ## Geri çevirenin kimliği
var hurt_after_turn := 0                     ## Sekmeden sonra 0,6 sn içinde başkasından yenen darbe
var guards_seen := 0
var iron_ends: Dictionary[String, int] = {}  ## Omuz demiri neyle kırıldı
var iron_broke_at := -9.0
var last_clash_at := -9.0
var duel_id := 0                             ## Üst üste vurulan düşman
var duel_from := 0.0
var duel_last := 0.0


class Run:
	var time := 0
	var lost := 0
	var died := false
	var stuck := false
	var contact := -1
	var gap := 0
	var longest := 0
	var longest_at := 0
	var blank := 0
	var pileup := 0
	var duel := 0.0                          ## İki düşman ayaktayken aynı düşmanla geçen en uzun süre
	var kills_at: Array[int] = []


class Fate:
	var kind := ""
	var fell := false                        ## Gökten çakıldı: inişi de bir hamledir
	var began := 0                           ## Yerde başlattığı hamle
	var attacking := false
	var blows := 0                           ## Yediği vuruş
	var free := 0                            ## İlk hamlesine dek yediği vuruş
	var hp := 0
	var first_blow := -1
	var state := -1                          ## Bir önceki kare
	var met := -2                            ## İlk vurulduğunda neyin içindeydi (Kormos.State; -1: iniş)
	var died := 0


class Axe:
	var lead := 0.0                          ## Hazırlığın bütünü
	var left := 0.0
	var hit := false
	var dashed := false


class Attack:
	var free := 0                            ## Fark ettikten sonra dash ya da parry'ye basabileceği kare
	var time := 0.0
	var off_screen := false
	var doing: Dictionary[String, int] = {}  ## Savunamadığı karelerde oyuncunun hâli


func _ready() -> void:
	if FileAccess.file_exists(Meta.PATH):
		print("DURDU: burada bir kayıt var. Ayrı kullanıcı klasörüyle çalıştır.")
		get_tree().quit(2)
		return
	_start.call_deferred()


func _start() -> void:
	var args := OS.get_cmdline_user_args()
	room = int(args[0]) - 1
	runs = int(args[3])
	if args.size() > 6 and (args[6].contains("p") or args[6].contains("y")):
		robot = ParkurPlayer.new()
		route = ParkurPlayer.CREEK if args[6].contains("y") else ParkurPlayer.STONES[room]
	if args.size() > 6 and args[6].contains("b"):       # 3. oda, bacadan
		robot = ParkurPlayer.new()
		route = ParkurPlayer.SHAFT
	seed(int(args[4]) if args.size() > 4 else 1)
	robot.random.seed = int(args[4]) if args.size() > 4 else 1
	if args.size() > 5:
		robot.reaction += Vector2.ONE * float(args[5])
	if args.size() > 6 and args[6].begins_with("1"):     # acemi: parry'nin üçte ikisini kaçırır, vuruşlarının arasını açar
		robot.play_as("acemi")
		if robot is ParkurPlayer:                        # duvarda geç basar, beş tutunuşun birinde yanlış tuşa basıp düşer
			(robot as ParkurPlayer).grip_wait = Vector2(0.25, 0.7)
			(robot as ParkurPlayer).slip_share = 0.2
	if args.size() > 6 and args[6].begins_with("2"):     # kusursuz: hiç kaçırmaz; can kaybediyorsa kaçılamayan an var demektir
		robot.play_as("usta")
	if args.size() > 6 and args[6].begins_with("3"):     # yalnız keser: ne dash ne parry
		robot.reaction = Vector2(99.0, 99.0)
	robot.dives = args.size() > 6 and args[6][0] in "45"  # dash'le dalıp ilk vuran; 5 hiç savunmaz
	robot.opens_heavy = args.size() > 6 and args[6][0] == "6"
	if robot.dives and args[6][0] == "5":
		robot.reaction = Vector2(99.0, 99.0)
	var tough := load("res://data/enemies/kormos_tough.tres") as ToughRules
	for change: String in OS.get_environment("KUT_SERT").split(",", false):
		tough.set(change.get_slice("=", 0), str_to_var(change.get_slice("=", 1)))
	var guard_rules := load("res://data/enemies/kormos_guard.tres") as GuardRules   # elde tutulur: bırakılırsa sahne yenisini yükler
	if OS.has_environment("KUT_SAVUNAN"):       # 0: savunan gelmez (karşılaştırma), 1: gelir; verilmezse veri (açık). Dosya değişmez
		guard_rules.is_on = OS.get_environment("KUT_SAVUNAN") == "1"
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	get_tree().node_added.connect(func(node: Node) -> void: arrows += int(node is Arrow))
	tweaks = world.get_node(^"Tweaks")
	world.player.dash.started.connect(_on_dash)
	robot.world = world
	add_child(robot)
	world.tempo_index = int(args[1])
	if args.size() > 10:
		world.fights[world.fights.keys()[room]] = load(args[10]) as RoomFightPlan
	if args.size() > 8:                        # başka sayılarla dene; veri dosyası değişmez
		var tempo := world.tempos[world.tempo_index].duplicate() as FightTempo
		tempo.kormos_walk_speed = float(args[7])
		tempo.kormos_cooldown = float(args[8])
		tempo.extra_enemies = int(args[9]) if args.size() > 9 else tempo.extra_enemies
		world.tempos[world.tempo_index] = tempo
	world.entrance = load("res://scenes/trial/%s_entrance.tscn" % ["slam", "mountain"][int(args[2])]) as PackedScene
	world.room_changed.connect(_on_room)
	Events.player_health_changed.connect(_on_health)
	Events.player_died.connect(func() -> void: run.died = true)
	Events.enemy_killed.connect(func(_id: String) -> void: run.kills_at.append(run.time); last_hit_tick = tick)
	world.player.combat.hit_landed.connect(_on_blow)
	world.player.combat.hit_turned.connect(_on_turned)
	world.player.parry.clashed.connect(func(_at: Vector2, _facing: float, _feel: ParrySettings) -> void: last_clash_at = game_time)
	world.player.parry.clashed.connect(func(_at: Vector2, _facing: float, _feel: ParrySettings) -> void: last_hit_tick = tick)
	world._start_over(room)


func _on_room(index: int) -> void:
	if index != room:
		world._start_over.call_deferred(room)
		return
	if run:
		results.append(run)
	if results.size() >= runs:
		_report()
		return
	robot.let_go()
	hits_seen.clear()
	fates.clear()
	answering.clear()
	axes.clear()
	first_step_at = -1.0
	last_strike = -1.0
	_close_duel()
	run = Run.new()
	last_hit_tick = -1000
	if robot is ParkurPlayer:
		(robot as ParkurPlayer).stuck_at = ""
		(robot as ParkurPlayer).follow(route)
		return
	world.fight.cleared.connect(func() -> void: world._start_over.call_deferred(room), CONNECT_DEFERRED)


func _process(_delta: float) -> void:
	tick += 1
	if run == null or world.fight == null or run.died:
		return
	run.time += 1
	if run.time > RUN_LIMIT or robot is ParkurPlayer and (robot as ParkurPlayer).stuck_at != "":
		run.stuck = true
		print("  TAKILDI %s: oyuncu %s %s | " % [robot.get(&"stuck_at"), world.player.global_position, Player.State.keys()[world.player.state]], world.fight.living().map(func(enemy: Enemy) -> String: return "%s %s durum %s" % [_kind(enemy), enemy.global_position, enemy.get(&"state")]), " gelen ", world.fight.coming())
		world._start_over(room)
		return
	var living := world.fight.living()
	var here := world.player.global_position
	var near := living.filter(func(enemy: Enemy) -> bool: return absf(enemy.global_position.x - here.x) < NEAR)
	if run.contact < 0:
		if near.is_empty():
			return
		run.contact = run.time
	if near.is_empty() and tick - last_hit_tick > BUSY_AFTER * 60 and not living.any(func(enemy: Enemy) -> bool: return enemy.hit_in() < INF):
		run.gap += 1
		run.blank += 1
		if run.gap > run.longest:
			run.longest = run.gap
			run.longest_at = run.time
	else:
		run.gap = 0


func _physics_process(delta: float) -> void:
	if run == null or world.fight == null:
		return
	game_time += delta
	if iron_broke_at >= 0.0:                 # bir kare sonra: parry ile mi kırıldı belli olur
		var way := "Q" if absf(iron_broke_at - last_clash_at) < 0.1 else "agir ya da cakis"
		iron_ends[way] = iron_ends.get(way, 0) + 1
		iron_broke_at = -9.0
	_follow_axes()
	var player := world.player
	var view := Rect2(player.camera.get_screen_center_position() - Vector2(240, 135), Vector2(480, 270))
	var able := player.can_parry() or (player.dash._cooldown_timer <= 0.0 and player.state in [Player.State.MOVE, Player.State.ATTACK])
	_follow_fates()
	_follow_answers()
	var living := world.fight.living()
	for i in living.size():
		var enemy := living[i]
		for j in i:
			if absf(living[j].global_position.x - enemy.global_position.x) < 12.0 and absf(living[j].global_position.y - enemy.global_position.y) < 20.0:
				run.pileup += 1
				passing += int([living[j], enemy].any(func(one: Enemy) -> bool: return one is Kormos and (one as Kormos).order == Kormos.Order.PASS))
				var pair := "%s+%s" % [living[j].name.rstrip("0123456789@").get_slice("@", 0), "%s/%s" % [living[j].get(&"state"), enemy.get(&"state")]] if living[j] is Kormos and enemy is Kormos else _kind(living[j]) + "+" + _kind(enemy)
				pairs[pair] = pairs.get(pair, 0) + 1
		if enemy.hit_in() == INF:
			hits_seen.erase(enemy.get_instance_id())
	knots += int(living.any(func(one: Enemy) -> bool: return one is Kormos and _crowd(one) >= 2))
	for enemy: Enemy in world.fight.attackers():
		if not hits_seen.has(enemy.get_instance_id()):
			hits_seen[enemy.get_instance_id()] = Attack.new()
			raised += 1
			hits_seen[enemy.get_instance_id()].off_screen = not view.has_point(enemy.position + Vector2(0, -20))
		var attack := hits_seen[enemy.get_instance_id()] as Attack
		attack.time += delta
		attack.free += int(attack.time > NOTICE and able)
		if attack.time > NOTICE and not able:
			var doing := "%s%s%s" % [Player.State.keys()[player.state], "" if player.is_on_floor() else " havada", " dash dolmamis" if player.dash._cooldown_timer > 0.0 else ""]
			attack.doing[doing] = attack.doing.get(doing, 0) + 1
		if enemy is Kormos and (enemy as Kormos).state == Kormos.State.STRIKE and is_equal_approx((enemy as Kormos)._timer, (enemy as Kormos)._data.axe_active_time) or enemy.hit_in() <= delta and not attack.has_meta(&"struck"):
			attack.set_meta(&"struck", true)
			if enemy is Kormos:
				axes_down += 1
				tangled += int(_crowd(enemy) >= 1)
			struck += 1
			if last_strike >= 0.0:
				strike_gaps.append(Engine.get_physics_frames() / 60.0 - last_strike)
				if strike_gaps[-1] < 0.3:
					close.append("%s + %s %.2f" % [last_kind, _kind(enemy), strike_gaps[-1]])
			last_kind = _kind(enemy)
			last_strike = Engine.get_physics_frames() / 60.0


## 14 birim içindeki öteki Körmösler
func _crowd(one: Enemy) -> int:
	return world.fight.living().filter(func(other: Enemy) -> bool: return other != one and other is Kormos and other.falling_in == INF and absf(other.global_position.x - one.global_position.x) < 14.0 and absf(other.global_position.y - one.global_position.y) < 20.0).size()


## Vuruşun adı: kombonun kaçıncısı, ağır, çakış ya da havada
func _on_turned(_hit: HitData) -> void:
	last_hit_tick = tick
	turned_blows += 1
	last_turn_at = game_time
	for enemy: Enemy in world.fight.living():
		if enemy.get(&"guard") != null:
			turner = enemy.get_instance_id()
			_blow_on(turner)


## Aynı düşmana üst üste vuruş: iki düşman ayaktayken sürerse düello
func _blow_on(id: int) -> void:
	if world.fight.living().filter(func(enemy: Enemy) -> bool: return not enemy.dead).size() < 2:
		_close_duel()
		return
	if id != duel_id:
		_close_duel()
		duel_id = id
		duel_from = game_time
	duel_last = game_time


func _close_duel() -> void:
	if duel_id != 0 and run:
		run.duel = maxf(run.duel, duel_last - duel_from)
	duel_id = 0


func _on_blow(step: AttackStep) -> void:
	last_hit_tick = tick
	landed_blows += 1
	var combat := world.player.combat
	var index := combat.combo.steps.find(step)
	last_blow = ["1.", "2.", "3."][index] if index >= 0 else step.resource_path.get_file().trim_prefix("player_").trim_suffix(".tres")
	last_blow_at = game_time
	if index == 0:
		first_step_at = game_time
	elif index == 2 and first_step_at >= 0.0:
		to_third.append(game_time - first_step_at)
		first_step_at = -1.0


## Kalkan her balta: indi mi, neyle kesildi, kesildiğinde hazırlığın ne kadarı geçmişti
func _follow_axes() -> void:
	for id: int in axes.keys():
		var kormos := instance_from_id(id) as Kormos
		var one := axes[id]
		var result := ""
		if kormos == null or kormos.dead:
			result = "sahibi oldu (%s)" % (last_blow if game_time - last_blow_at < 0.05 else "yanik")
		elif kormos._parry:
			result = "parry"
		elif kormos.state == Kormos.State.STAGGER:
			result = "kesildi (%s)" % (last_blow if game_time - last_blow_at < 0.05 else "sarsilma")
		elif kormos.state < Kormos.State.RAISE or kormos.state > Kormos.State.STRIKE:
			result = "indi: isabet" if one.hit else ("indi: dash" if one.dashed else "indi: bosa")
		if result:
			axe_ends[result] = axe_ends.get(result, 0) + 1
			if result.begins_with("kesildi"):
				if not cut_at.has(result):
					cut_at[result] = []
				cut_at[result].append(1.0 - one.left / one.lead)
			axes.erase(id)
		else:
			one.left = minf(kormos.hit_in(), one.lead)
	for enemy: Enemy in world.fight.living():
		var kormos := enemy as Kormos
		if kormos and kormos.state == Kormos.State.RAISE and not axes.has(kormos.get_instance_id()):
			var one := Axe.new()
			one.lead = kormos.hit_in()
			one.left = one.lead
			axes[kormos.get_instance_id()] = one


## Karşılık baltası: vurdu, parry yedi, dash'le geçildi, vuruşla düştü, sahibi öldü ya da boşa indi
func _follow_answers() -> void:
	if tweaks.friends.runner != runner:
		runner = tweaks.friends.runner
		rushes += int(runner != null)
	for id: int in answering.keys():
		var kormos := instance_from_id(id) as Kormos
		var result := ""
		if kormos == null or kormos.dead:
			result = "sahibi oldu"
		elif kormos._parry:
			result = "parry"
		elif kormos.state == Kormos.State.STAGGER:
			result = "vurusla dustu"
		elif not kormos.is_answering:
			result = answering[id] if answering[id] else "bosa indi"
		if result:
			answers[result] = answers.get(result, 0) + 1
			answering.erase(id)
	for enemy: Enemy in world.fight.living():
		if enemy is Kormos and (enemy as Kormos).is_answering and not answering.has(enemy.get_instance_id()):
			answering[enemy.get_instance_id()] = ""


func _on_dash() -> void:
	for one: Axe in axes.values():
		one.dashed = true
	for id: int in answering:
		if answering[id] == "":
			answering[id] = "dash"


## Kim hiç hamle yapamadan öldü, kaç vuruşta, kaç saniyede
func _follow_fates() -> void:
	for id: int in fates.keys():
		var enemy := instance_from_id(id) as Enemy
		var fate := fates[id]
		if enemy == null or enemy.dead:
			fate.blows += int(fate.hp > 0)
			fate.met = fate.state if fate.first_blow < 0 else fate.met
			fate.first_blow = tick if fate.first_blow < 0 else fate.first_blow
			fate.died = tick
			if duel_id == id:
				_close_duel()
			ended.append(fate)
			fates.erase(id)
			continue
		var attacks := enemy.hit_in() < INF and enemy.falling_in == INF
		fate.began += int(attacks and not fate.attacking)
		fate.attacking = attacks
		if enemy.hp < fate.hp:
			_blow_on(id)
			fate.blows += 1
			fate.free += int(fate.began == 0)
			fate.met = fate.state if fate.first_blow < 0 else fate.met
			fate.first_blow = tick if fate.first_blow < 0 else fate.first_blow
		fate.hp = enemy.hp
		fate.state = (enemy as Kormos).state if enemy is Kormos and enemy.falling_in == INF else -1
	for enemy: Enemy in world.fight.living():
		if not fates.has(enemy.get_instance_id()):
			var fate := Fate.new()
			fate.kind = _kind(enemy)
			fate.fell = enemy.falling_in < INF
			fate.kind = "ok" if enemy is KormosArcher else ("balta" if fate.fell else fate.kind)
			fate.hp = enemy.hp
			fates[enemy.get_instance_id()] = fate
			if enemy.get(&"guard") != null:
				guards_seen += 1
				enemy.get(&"guard").iron_broke.connect(func(_direction: float) -> void: iron_broke_at = game_time)


func _write_fates() -> void:
	for kind: String in ["balta", "ok", "domuz"]:
		for fell: bool in [false, true]:
			var all := ended.filter(func(fate: Fate) -> bool: return fate.kind == kind and fate.fell == fell)
			if all.is_empty():
				continue
			var idle := all.filter(func(fate: Fate) -> bool: return fate.began == 0)
			var spans := all.map(func(fate: Fate) -> float: return (fate.died - fate.first_blow) / 60.0)
			spans.sort()
			var blows_taken: float = all.map(func(fate: Fate) -> int: return fate.blows).reduce(func(a: int, b: int) -> int: return a + b, 0) / float(all.size())
			print("  olen %s%s: %d, hic hamle yapamadan %d (%%%.0f), ortalama %.1f vurus, ilk vurustan olume ortanca %.2f sn" % [kind, " (gokten inen, inisi sayilmadi)" if fell else "", all.size(), idle.size(), 100.0 * idle.size() / all.size(), blows_taken, spans[spans.size() / 2]])


func _on_health(hp: int, max_hp: int) -> void:
	if run == null or hp >= max_hp:
		return
	run.lost += 1
	for id: int in axes:
		var owner_of := instance_from_id(id) as Kormos
		if owner_of and owner_of.hit_in() <= 0.045:
			axes[id].hit = true
	for id: int in answering:
		var kormos := instance_from_id(id) as Kormos
		if kormos and kormos.hit_in() <= 0.045:
			answering[id] = "isabet"
	var found := false
	last_hit_tick = tick
	for id: int in hits_seen.keys():
		var enemy := instance_from_id(id) as Enemy
		if enemy == null:
			hits_seen.erase(id)
		elif enemy.hit_in() <= 0.045:
			var attack := hits_seen[enemy.get_instance_id()] as Attack
			var kind := _kind(enemy)
			blows[kind] = blows.get(kind, 0) + 1
			found = true
			if attack.free <= 2 or attack.off_screen:
				bad.append("%s kosu %d, %.1f sn, %s: serbest %d kare, ekran disi %s, %s" % ["Oda %d" % (room + 1), results.size() + 1, run.time / 60.0, kind, attack.free, attack.off_screen, attack.doing])
	if not found:
		blows["?"] = blows.get("?", 0) + 1
	if game_time - last_turn_at <= 0.6:
		last_turn_at = -9.0
		for id: int in hits_seen:
			var hitter := instance_from_id(id) as Enemy
			if hitter and id != turner and hitter.hit_in() <= 0.045:
				hurt_after_turn += 1
				break


func _kind(enemy: Enemy) -> String:
	if enemy.falling_in < INF:
		return "cakilma"
	if enemy is Kormos:
		return "balta"
	return "ok" if enemy is KormosArcher else "domuz"


func _report() -> void:
	robot.let_go()
	var won := results.filter(func(one: Run) -> bool: return not one.died and not one.stuck)
	var times: Array = won.map(func(one: Run) -> float: return one.time / 60.0)
	times.sort()
	var lost: Array = results.map(func(one: Run) -> int: return one.lost)
	var gaps: Array = results.map(func(one: Run) -> float: return one.longest / 60.0)
	gaps.sort()
	var worst: Run = results.reduce(func(a: Run, b: Run) -> Run: return a if a.longest >= b.longest else b)
	strike_gaps.sort()
	print("ODA %d, %s, %s: %d kosu" % [room + 1, world.tempo_title(), world.entrance.resource_path.get_file(), results.size()])
	print("  bitirdi %d, oldu %d, takildi %d" % [won.size(), results.filter(func(one: Run) -> bool: return one.died).size(), results.filter(func(one: Run) -> bool: return one.stuck).size()])
	if not times.is_empty():
		print("  sure: ortanca %.1f, en kisa %.1f, en uzun %.1f sn" % [times[times.size() / 2], times[0], times[-1]])
	print("  kaybettigi can: ortalama %.2f   dagilim %s" % [lost.reduce(func(a: int, b: int) -> int: return a + b, 0) / float(results.size()), str(range(6).map(func(n: int) -> int: return lost.count(n)))])
	print("  en uzun bosluk: ortanca %.2f, en kotu %.2f sn (%.1f. saniyede)   ilk temas %.2f sn" % [gaps[gaps.size() / 2], gaps[-1], worst.longest_at / 60.0, results.map(func(one: Run) -> float: return one.contact / 60.0).reduce(func(a: float, b: float) -> float: return a + b, 0.0) / results.size()])
	print("  iki isabet arasi en az %.2f sn   ust uste govde: kosu basina %.1f sn" % [strike_gaps[0] if not strike_gaps.is_empty() else INF, results.map(func(one: Run) -> int: return one.pileup).reduce(func(a: int, b: int) -> int: return a + b, 0) / 60.0 / results.size()])
	print("  oynatici: ", robot.counts)
	print("  ust uste karelerin dolanirken olani: %.1f sn (kosu basina)" % (passing / 60.0 / results.size()))
	print("  cok yakin isabetler: %d / %d " % [close.size(), struck], close.slice(0, 8))
	print("  ust uste ciftler: ", pairs)
	print("  UC IC ICE: kosu basina %.2f sn   IC ICE INEN BALTA: %d / %d (%%%.0f)" % [knots / 60.0 / results.size(), tangled, axes_down, 100.0 * tangled / maxi(axes_down, 1)])
	print("  cani alan: ", blows)
	print("  hamle: kosu basina %.1f basladi, %.1f indi, %.1f ok" % [float(raised) / results.size(), float(struck) / results.size(), float(arrows) / results.size()])
	_write_fates()
	var cut := ended.filter(func(fate: Fate) -> bool: return fate.kind == "balta" and fate.blows >= 3)
	print("  uc vurusu karsiliksiz yiyen kormos: %d / %d (gokten inen %d / %d)" % [cut.filter(func(fate: Fate) -> bool: return fate.free >= 3).size(), cut.size(), cut.filter(func(fate: Fate) -> bool: return fate.fell and fate.free >= 3).size(), cut.filter(func(fate: Fate) -> bool: return fate.fell).size()])
	axe_ends.sort()
	print("  kalkan balta %d: " % axe_ends.values().reduce(func(a: int, b: int) -> int: return a + b, 0), axe_ends)
	for way: String in cut_at:
		var shares: Array = cut_at[way]
		shares.sort()
		print("    %s: hazirligin ortanca %%%.0f'i gecmisti, ilk yarida %d / %d" % [way, 100.0 * shares[shares.size() / 2], shares.filter(func(share: float) -> bool: return share < 0.5).size(), shares.size()])
	to_third.sort()
	print("  ilk isabetten ucuncuye: ", "ortanca %.2f, en kisa %.2f sn (%d)" % [to_third[to_third.size() / 2], to_third[0], to_third.size()] if to_third else "yok")
	var met: Dictionary[String, int] = {}
	for fate: Fate in ended:
		if fate.kind == "balta" and fate.began == 0:
			var name_of: String = "inis" if fate.met < 0 else Kormos.State.keys()[fate.met]
			met[name_of] = met.get(name_of, 0) + 1
	print("  hic kaldirmadan olen, ilk vuruldugunda: ", met, " / ", ended.filter(func(fate: Fate) -> bool: return fate.kind == "balta").size())
	print("  karsilik: ", answers, "   atilan arkadas: ", rushes)
	var duels: Array = results.map(func(one: Run) -> float: return one.duel)
	duels.sort()
	print("  DUELLO (iki dusman ayaktayken ayni dusmanla): ortanca %.1f, en uzun %.1f sn, 4 sn'yi gecen kosu %d / %d" % [duels[duels.size() / 2], duels[-1], duels.filter(func(time: float) -> bool: return time > 4.0).size(), duels.size()])
	print("  SAVUNAN: %d geldi   vurus %d, seken %d (%%%.1f)   sekmeden sonra 0,6 sn'de baskasindan darbe: %d (%%%.0f)   demir: " % [guards_seen, landed_blows + turned_blows, turned_blows, 100.0 * turned_blows / maxi(landed_blows + turned_blows, 1), hurt_after_turn, 100.0 * hurt_after_turn / maxi(turned_blows, 1)], iron_ends)
	print("  kacilamayan ya da ekran disindan: %d" % bad.size())
	for line: String in bad.slice(0, 6):
		print("    ", line)
	get_tree().quit()
