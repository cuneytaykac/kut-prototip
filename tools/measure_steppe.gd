extends Node
## Kül Bozkırı denemesinin odalarını kusurlu oynatıcıyla (FlawedPlayer) koşturur, sayıları yazar. Pencere açmaz.
## godot --headless --fixed-fps 60 --path . res://tools/measure_steppe.tscn -- <oda 1-3> <tempo 0/1> <geliş 0/1> <koşu> [tohum] [fark etme gecikmesine ek, sn] [acemi: 1, kusursuz: 2; sonunda p: taşların yolunu bilen oynatıcı, çıkışa kadar; y: 2. odayı yerden geçen; b: 3. odayı bacadan çıkan] [yürüyüş] [hamle arası] [fazla düşman] [plan dosyası]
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
	var kills_at: Array[int] = []


class Fate:
	var kind := ""
	var fell := false                        ## Gökten çakıldı: inişi de bir hamledir
	var began := 0                           ## Yerde başlattığı hamle
	var attacking := false
	var blows := 0                           ## Yediği vuruş
	var hp := 0
	var first_blow := -1
	var died := 0


class Attack:
	var free := 0                            ## Fark ettikten sonra dash ya da parry'ye basabileceği kare
	var time := 0.0
	var off_screen := false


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
	if args.size() > 6 and (args[6].ends_with("p") or args[6].ends_with("y")):
		robot = ParkurPlayer.new()
		route = ParkurPlayer.CREEK if args[6].ends_with("y") else ParkurPlayer.STONES[room]
	if args.size() > 6 and args[6].ends_with("b"):       # 3. oda, bacadan
		robot = ParkurPlayer.new()
		route = ParkurPlayer.SHAFT
	seed(int(args[4]) if args.size() > 4 else 1)
	robot.random.seed = int(args[4]) if args.size() > 4 else 1
	if args.size() > 5:
		robot.reaction += Vector2.ONE * float(args[5])
	if args.size() > 6 and args[6].begins_with("1"):     # acemi: parry'nin üçte ikisini kaçırır, vuruşlarının arasını açar
		robot.miss_share = 2.0 / 3.0
		robot.tap_gap = Vector2(0.3, 0.6)
		if robot is ParkurPlayer:                        # duvarda geç basar, beş tutunuşun birinde yanlış tuşa basıp düşer
			(robot as ParkurPlayer).grip_wait = Vector2(0.25, 0.7)
			(robot as ParkurPlayer).slip_share = 0.2
	if args.size() > 6 and args[6].begins_with("2"):     # kusursuz: hiç kaçırmaz; can kaybediyorsa kaçılamayan an var demektir
		robot.miss_share = 0.0
		robot.dash_share = 0.0
		robot.reaction = Vector2(0.2, 0.2)
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	get_tree().node_added.connect(func(node: Node) -> void: arrows += int(node is Arrow))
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
	world.entrance_index = int(args[2])
	world.room_changed.connect(_on_room)
	Events.player_health_changed.connect(_on_health)
	Events.player_died.connect(func() -> void: run.died = true)
	Events.enemy_killed.connect(func(_id: String) -> void: run.kills_at.append(run.time); last_hit_tick = tick)
	world.player.combat.hit_landed.connect(func(_step: AttackStep) -> void: last_hit_tick = tick)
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
	last_strike = -1.0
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
	var player := world.player
	var view := Rect2(player.camera.get_screen_center_position() - Vector2(240, 135), Vector2(480, 270))
	var able := player.can_parry() or (player.dash._cooldown_timer <= 0.0 and player.state in [Player.State.MOVE, Player.State.ATTACK])
	_follow_fates()
	var living := world.fight.living()
	for i in living.size():
		var enemy := living[i]
		for j in i:
			if absf(living[j].global_position.x - enemy.global_position.x) < 12.0 and absf(living[j].global_position.y - enemy.global_position.y) < 20.0:
				run.pileup += 1
				var pair := "%s+%s" % [living[j].name.rstrip("0123456789@").get_slice("@", 0), "%s/%s" % [living[j].get(&"state"), enemy.get(&"state")]] if living[j] is Kormos and enemy is Kormos else _kind(living[j]) + "+" + _kind(enemy)
				pairs[pair] = pairs.get(pair, 0) + 1
		if enemy.hit_in() == INF:
			hits_seen.erase(enemy.get_instance_id())
	for enemy: Enemy in world.fight.attackers():
		if not hits_seen.has(enemy.get_instance_id()):
			hits_seen[enemy.get_instance_id()] = Attack.new()
			raised += 1
			hits_seen[enemy.get_instance_id()].off_screen = not view.has_point(enemy.position + Vector2(0, -20))
		var attack := hits_seen[enemy.get_instance_id()] as Attack
		attack.time += delta
		attack.free += int(attack.time > NOTICE and able)
		if enemy is Kormos and (enemy as Kormos).state == Kormos.State.STRIKE and is_equal_approx((enemy as Kormos)._timer, (enemy as Kormos)._data.axe_active_time) or enemy.hit_in() <= delta and not attack.has_meta(&"struck"):
			attack.set_meta(&"struck", true)
			struck += 1
			if last_strike >= 0.0:
				strike_gaps.append(Engine.get_physics_frames() / 60.0 - last_strike)
				if strike_gaps[-1] < 0.3:
					close.append("%s + %s %.2f" % [last_kind, _kind(enemy), strike_gaps[-1]])
			last_kind = _kind(enemy)
			last_strike = Engine.get_physics_frames() / 60.0


## Kim hiç hamle yapamadan öldü, kaç vuruşta, kaç saniyede
func _follow_fates() -> void:
	for id: int in fates.keys():
		var enemy := instance_from_id(id) as Enemy
		var fate := fates[id]
		if enemy == null or enemy.dead:
			fate.blows += int(fate.hp > 0)
			fate.first_blow = tick if fate.first_blow < 0 else fate.first_blow
			fate.died = tick
			ended.append(fate)
			fates.erase(id)
			continue
		var attacks := enemy.hit_in() < INF and enemy.falling_in == INF
		fate.began += int(attacks and not fate.attacking)
		fate.attacking = attacks
		if enemy.hp < fate.hp:
			fate.blows += 1
			fate.first_blow = tick if fate.first_blow < 0 else fate.first_blow
		fate.hp = enemy.hp
	for enemy: Enemy in world.fight.living():
		if not fates.has(enemy.get_instance_id()):
			var fate := Fate.new()
			fate.kind = _kind(enemy)
			fate.fell = enemy.falling_in < INF
			fate.kind = "ok" if enemy is KormosArcher else ("balta" if fate.fell else fate.kind)
			fate.hp = enemy.hp
			fates[enemy.get_instance_id()] = fate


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
				bad.append("%s kosu %d, %.1f sn, %s: serbest %d kare, ekran disi %s" % ["Oda %d" % (room + 1), results.size() + 1, run.time / 60.0, kind, attack.free, attack.off_screen])
	if not found:
		blows["?"] = blows.get("?", 0) + 1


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
	print("ODA %d, %s, %s: %d kosu" % [room + 1, world.tempo_title(), world.entrance_title(), results.size()])
	print("  bitirdi %d, oldu %d, takildi %d" % [won.size(), results.filter(func(one: Run) -> bool: return one.died).size(), results.filter(func(one: Run) -> bool: return one.stuck).size()])
	if not times.is_empty():
		print("  sure: ortanca %.1f, en kisa %.1f, en uzun %.1f sn" % [times[times.size() / 2], times[0], times[-1]])
	print("  kaybettigi can: ortalama %.2f   dagilim %s" % [lost.reduce(func(a: int, b: int) -> int: return a + b, 0) / float(results.size()), str(range(6).map(func(n: int) -> int: return lost.count(n)))])
	print("  en uzun bosluk: ortanca %.2f, en kotu %.2f sn (%.1f. saniyede)   ilk temas %.2f sn" % [gaps[gaps.size() / 2], gaps[-1], worst.longest_at / 60.0, results.map(func(one: Run) -> float: return one.contact / 60.0).reduce(func(a: float, b: float) -> float: return a + b, 0.0) / results.size()])
	print("  iki isabet arasi en az %.2f sn   ust uste govde: kosu basina %.1f sn" % [strike_gaps[0] if not strike_gaps.is_empty() else INF, results.map(func(one: Run) -> int: return one.pileup).reduce(func(a: int, b: int) -> int: return a + b, 0) / 60.0 / results.size()])
	print("  oynatici: ", robot.counts)
	print("  cok yakin isabetler: %d / %d " % [close.size(), struck], close.slice(0, 8))
	print("  ust uste ciftler: ", pairs)
	print("  cani alan: ", blows)
	print("  hamle: kosu basina %.1f basladi, %.1f indi, %.1f ok" % [float(raised) / results.size(), float(struck) / results.size(), float(arrows) / results.size()])
	_write_fates()
	print("  kacilamayan ya da ekran disindan: %d" % bad.size())
	for line: String in bad.slice(0, 6):
		print("    ", line)
	get_tree().quit()
