class_name RoadPlayer
extends ParkurPlayer
## Yol odalarını (oba, kurgan) baştan sona geçen oynatıcı: odanın yolunu adım adım bilir, dövüşte FlawedPlayer gibi davranır.
## Ölçüm (measure_road) ve film (demo_road) kullanır. Yolu olmayan odayı (düz obalar) FlawedPlayer kendi oynar.
## ParkurPlayer'ın adımlarına dört adım ekler:
##   ["slam", x]: x'e yürür, zıplar, tepede yere çakılır (kapak taşını kırar, alta düşer)
##   ["smash", x]: aynısı, dik perdenin dibinde: çakış yanındaki perdeyi kırar. Yakında sağlam perde kalmayınca biter
##   ["strike", x, yan]: x'te durur, yana dönüp kılıcı savurur (demir yığını)
##   ["bait", x, yan]: x'te durur, yüzünü domuzun geleceği yana döner; koşan domuz varmak üzereyken dash ile içinden geçer
##   (arkasındaki barikatı domuz kırar). Domuz açık verince ya da ölünce biter.

const ROUTES: Dictionary[String, Array] = {
	# Kurgan 1: basamaklardan birinci tümseğe, taştan çukurun üstünden Okçu'ya, düzlükte inenler, basamaklardan son Okçu'ya
	"Barrow1_Twins": [["go", 384], ["leap", 0, 1], ["fight", 220], ["go", 870], ["fight", 320], ["go", 1150], ["fight", 200], ["go", 1268]],
	# Kurgan 2: soyguncu çukurunun üstünden atlar, kapağı çakışla kırıp mezara iner, taştan sıçrayıp kapı taşını kırar, iki basamaktan çıkışa
	"Barrow2_Roof": [["jump", 134, 222], ["slam", 512], ["fight", 220], ["go", 608], ["leap", 0, 1], ["fight", 120], ["go", 860], ["jump", 860, 900], ["fight", 150], ["jump", 956, 990], ["fight", 160], ["go", 1108]],
	# Oba 3: yerdeki domuz, tahtalardan kuleye tırmanış, tepede Okçu, iki taştan damdan dama, aşağıda son Körmös ve kenardan giren domuz
	"Camp3_Tower": [["fight", 260], ["go", 150], ["jump", 190, 226], ["jump", 233, 290], ["go", 322], ["jump", 290, 240], ["go", 226], ["jump", 240, 330], ["jump", 346, 390], ["fight", 120], ["leap", 0, 1], ["fight", 120],
		["leap", 1, 1], ["fight", 120], ["go", 930], ["fight", 320], ["go", 948]],
	# Oba 4: girişteki çadırın üstünden, ilk Körmös, meydanda inenler, kirişteki taştan çardaktaki Okçu'ya, barikatın önünde domuzu bekler (soldan gelir),
	# domuz barikatı kırmadıysa çakışla kendi kırar
	"Camp4_Square": [["jump", 204, 240], ["go", 370], ["fight", 200], ["go", 712], ["fight", 260], ["go", 650], ["jump", 702, 740], ["leap", 0, 1], ["fight", 120], ["go", 1012],
		["bait", 1062, -1], ["fight", 400], ["smash", 1066], ["go", 1268]],
	# Kurgan 3: altta domuz, tümseğin üstünden sağ dipteki basamağa, ikinci kat (Körmös, taştan Okçu'ya), soldaki tahtadan üçüncü kat (inenler, kenardan domuz)
	"Barrow3_Slope": [["fight", 300], ["go", 690], ["jump", 690, 722], ["go", 780], ["jump", 868, 906], ["jump", 906, 858], ["fight", 300], ["leap", 0, -1], ["fight", 200],
		["go", 230], ["jump", 178, 140], ["go", 100], ["jump", 138, 180], ["go", 380], ["fight", 320], ["go", 660], ["fight", 320], ["go", 948]],
	# Kurgan 4 (mezarsız): üç basamaktan tepeye, tepede inenler, sağdan aşağı, taştan son Okçu'ya
	"Barrow4_Great": [["jump", 232, 270], ["fight", 140], ["jump", 346, 382], ["fight", 120], ["jump", 442, 478], ["fight", 160], ["go", 640], ["fight", 320], ["go", 1012], ["go", 1050],
		["leap", 0, 1], ["fight", 200], ["go", 1268]],
	# Boss alanı (boss yok): sahanlıktan arenaya iner, sağ perdeyi çakışla kırar, çıkışa yürür
	"Steppe_Boss": [["go", 752], ["smash", 754], ["go", 948]],
}
## Odanın isteğe bağlı yolu: Kurgan 4'te tepeden sonra kapağı delip mezara, Baş Körmös'ün tepesine iner, onu keser, közden geçer, demir yığınını kırar, kapı taşını çakışla açar
const DETOURS: Dictionary[String, Array] = {
	"Barrow4_Great": [["jump", 232, 270], ["fight", 140], ["jump", 346, 382], ["fight", 120], ["jump", 442, 478], ["fight", 160], ["go", 640], ["fight", 320], ["slam", 736], ["fight", 320],
		["go", 566], ["strike", 624, -1], ["go", 640], ["go", 926], ["smash", 930], ["go", 1050], ["leap", 0, 1], ["fight", 200], ["go", 1268]],
}
## Yoldan düşünce nereden yeniden başlanır: [yer, bu adımdan, bu adıma kadar, şu adıma dön]. Tahtayı kaçıran ya da vurulup alt kata düşen
## oynatıcı, sıradaki adımı oradan sürdürmek yerine tırmanışı baştan alır (ParkurPlayer.CLIMB_BACK'in yol odalarındaki karşılığı)
const BACK: Dictionary[String, Array] = {
	"Camp3_Tower": [[Rect2(16, 504, 352, 12), 3, 16, 1], [Rect2(208, 440, 64, 12), 4, 16, 1], [Rect2(256, 376, 112, 12), 6, 16, 1], [Rect2(208, 312, 64, 12), 8, 16, 1],
		[Rect2(304, 280, 64, 12), 9, 16, 1]],
	"Camp4_Square": [[Rect2(330, 232, 750, 12), 7, 8, 5]],
	"Barrow3_Slope": [[Rect2(16, 408, 930, 44), 6, 17, 1], [Rect2(896, 376, 48, 12), 6, 17, 5], [Rect2(160, 312, 704, 12), 13, 17, 9]],
}
const BACK_LIMIT := 8                        ## Bu kadar geri dönüşten sonra bırakır: takıldı sayılır

## Film için (demo_road): Oba 1'de odanın dersini gösterir. Körmös'ü keser, domuzun yanından geçip barikatın önünde bekler,
## domuzu barikata çarptırır, açığına girer; sonra inen Körmös ve ikinci domuz. Ölçüm bunu kullanmaz: obayı kusurlu oynatıcı oynar.
const SHOW: Dictionary[String, Array] = {
	"Camp1_Pen": [["go", 330], ["fight", 220], ["go", 852], ["bait", 852, -1], ["fight", 400], ["go", 1010], ["fight", 320], ["go", 1150], ["fight", 320], ["go", 1268]],
}
const DODGE_AT := 0.12                       ## Domuzun burnu varmadan bu kadar önce dash (sn)
const BAIT_PATIENCE := 14.0                  ## Domuz bu sürede koşup gelmediyse beklemez (sn)
const FELL := 40.0                           ## Çakıştan sonra bu kadar aşağıdaysa kapak kırılmış, alta inilmiştir (birim)
const WALL_NEAR := 48.0                      ## Perde bu kadar yakındaysa "yanında" sayılır (birim)
const HEAVY_FITS := 0.75                     ## Baş Körmös (ChiefPlayer'dan): ağır vuruş 0,68 sn'de değer, açık bundan kısaysa kalkışmaz
const INSIDE := 14.0                         ## Baş Körmös'ün içinde duran (ortasının bu kadar gerisi) baltayı yer: tehlike sayılır

var trace: bool = false                      ## Her adım bitince adımı ve oyuncunun yerini yazar (yol kurarken)
var returns: int = 0                         ## Yoldan düştü, geri döndü
var slams: int = 0
var baits: int = 0                           ## Domuzu barikata çarptırdı
var _waited: float = 0.0
var _from_y: float = 0.0
var _struck: bool = false
var tear_share := 0.6                        ## Baş Körmös'ün açığında, demir dururken ağır vuruşa kalkma payı
var knows_second := true                     ## 2. baltanın geleceğini bilir: fark etme gecikmesi olmaz
var _swings: Dictionary[int, int] = {}       ## Düşmanın kimliği → gördüğü son balta numarası


static func knows(level: String) -> bool:
	return ROUTES.has(level)


func take(level: String) -> void:
	follow(ROUTES[level])


func show(level: String) -> void:
	follow(SHOW[level])


func detour(level: String) -> void:
	follow(DETOURS[level])


func let_go() -> void:
	super()
	Input.action_release(&"move_down")


## Dövüşsüz odada da (ara ocak, boss alanı) yolu yürür
func _is_on() -> bool:
	return world.fight != null or not steps.is_empty()


func _living() -> Array[Enemy]:
	var none: Array[Enemy] = []
	return world.fight.living() if world.fight else none


func _attackers() -> Array[Enemy]:
	var none: Array[Enemy] = []
	return world.fight.attackers() if world.fight else none


func _finish_step() -> void:
	if trace:
		print("IZ %.1f %s bitti, oyuncu %s %s" % [Time.get_ticks_msec() / 1000.0, steps[0], world.player.global_position.round(), Player.State.keys()[world.player.state]])
	super()


func _physics_process(delta: float) -> void:
	if not steps.is_empty() and steps[0][0] == "bait":
		_time = minf(_time, PATIENCE - 1.0)      # beklemek takılmak değil: süreyi adımın kendisi tutar
		_waited += delta
	super(delta)


## Barikatın önünde beklerken domuzu parry'lemez: içinden geçecek
func _nearest_danger(player: Player) -> Enemy:
	var danger := super(player)
	var baits: bool = not steps.is_empty() and steps[0][0] == "bait" and _begun
	if baits and danger is Boar:
		return null
	return danger if danger else _chief_inside(player)


# ---------------- Baş Körmös (Kurgan 4'ün mezarı) ----------------
# Kodlama'nın ChiefPlayer'ındaki (tools/chief_player.gd) dört karar, aynen: 2. balta ayrı tehlikedir, açığında ve demir dururken ağır vuruşa kalkar.
# Bu oynatıcı ParkurPlayer'dan türediği için ChiefPlayer'dan miras alamaz; ChiefPlayer değişirse burası da değişmeli.

func play_as(kind: String) -> void:
	super(kind)
	match kind:
		"usta":
			tear_share = 1.0
		"acemi":
			tear_share = 0.25
			knows_second = false


func _watch(enemies: Array[Enemy], delta: float) -> void:
	var fresh: Array[int] = []
	for enemy: Enemy in enemies:
		var chief := enemy as KormosChief
		if chief == null:
			continue
		var id := chief.get_instance_id()
		if _swings.get(id, 0) != chief.swing:
			_swings[id] = chief.swing
			if chief.swing == 2:
				_threats.erase(id)               # yeni balta: yeni karar
				fresh.append(id)
	super(enemies, delta)
	for id: int in fresh:
		if knows_second and _threats.has(id):
			_threats[id].unseen = 0.0


func _strike(goal: Enemy) -> void:
	var chief := goal as KormosChief
	var id := goal.get_instance_id()
	if chief and chief.irons > 0 and _heavy_on == null and goal.open_left() > HEAVY_FITS and not _judged.has(id):
		_judged[id] = true
		if random.randf() < tear_share:
			_heavy_on = goal
			counts["heavy"] += 1
			Input.action_press(&"attack")
			return
	super(goal)


## Açıktaki Baş Körmös'e ağır vuruşu basılı tutarak sokulur: geri savrulana yürürken bırakmaz
func _drop_heavy() -> void:
	var chief := _heavy_on as KormosChief
	var combat := _hero().combat
	var swinging := combat.move == PlayerCombat.Move.HEAVY and combat.is_attacking()
	if chief and is_instance_valid(chief) and not chief.dead and chief.irons > 0 and chief.open_left() > 0.0 and not swinging:
		return
	super()


## Temel oynatıcı, düşmanın ortasının 4 birim gerisini güvenli sayar; balta orada da değer (kapaktan tepesine inince)
func _chief_inside(player: Player) -> Enemy:
	for id: int in _threats.keys():
		var chief := instance_from_id(id) as KormosChief
		if chief == null or _threats[id].unseen > 0.0 or _threats[id].answered or not _is_in_line(chief, player):
			continue
		var ahead := (player.global_position.x - chief.position.x) * chief.facing
		if ahead >= -INSIDE and ahead < -4.0:
			return chief
	return null


func _act(player: Player, enemies: Array[Enemy]) -> void:
	_return_to_road(player)
	if not steps.is_empty() and steps[0][0] == "leap" and not _begun and int(steps[0][1]) >= world._room.get_children().filter(func(node: Node) -> bool: return node is LeapStone).size():
		_finish_step()                       # yol baştan alındı, bu sıçrama nesnesi önceki geçişte kırılmıştı: adım atlanır
		return
	if not steps.is_empty() and steps[0][0] in ["slam", "smash"]:
		_slam(player, steps[0][1], steps[0][0] == "smash")
	elif not steps.is_empty() and steps[0][0] == "strike":
		_strike_at(player, steps[0][1], float(steps[0][2]))
	elif not steps.is_empty() and steps[0][0] == "bait":
		_bait(player, steps[0][1], float(steps[0][2]), enemies)
	else:
		super(player, enemies)


func _bait(player: Player, x: float, side: float, enemies: Array[Enemy]) -> void:
	if not _begun:
		_walk(player, x)
		_hop(player)
		if absf(player.global_position.x - x) <= 4.0 and player.is_on_floor():
			_begun = true
			_struck = false
			_waited = 0.0
		return
	var boars := enemies.filter(func(enemy: Enemy) -> bool: return enemy is Boar and (enemy.global_position.x - player.global_position.x) * side > 0.0)
	if _waited > BAIT_PATIENCE or (boars.is_empty() and not _struck):
		_finish_step()
		return
	_go(side if player.facing != side and not _struck else 0.0)
	for enemy: Enemy in enemies:
		var boar := enemy as Boar
		if boar == null:
			continue
		if _struck and boar.state in [Boar.State.PANT, Boar.State.STAGGER]:
			baits += 1
			_finish_step()                   # açık verdi: vurma sırası
			return
		if not _struck and boar in boars and boar.state == Boar.State.RUN and boar.hit_in() <= DODGE_AT and player.facing == side:
			_struck = true
			_waited = BAIT_PATIENCE - 2.0    # açık vermezse iki saniye sonra geçer
			_tap(&"dash", "dash")


## Sıradaki adımın yerinden aşağıda duruyorsa (BACK) yolu oradan yeniden alır
func _return_to_road(player: Player) -> void:
	var level := world.loader.level_id(world.current_index)
	if not BACK.has(level) or _route != ROUTES.get(level) or _begun or steps.is_empty() or steps[0][0] == "fight" or not player.is_on_floor() or returns >= BACK_LIMIT:
		return
	var now := _route.size() - steps.size()
	for place: Array in BACK[level]:
		if (place[0] as Rect2).has_point(player.global_position) and now >= place[1] and now <= place[2]:
			returns += 1
			if trace:
				print("IZ %s yerinde yoldan dusmus (%d. adim), %d. adima doner" % [player.global_position.round(), now, place[3]])
			steps = _route.slice(place[3]).duplicate(true)
			_begin_next()
			return


## x'te durur, yana döner, bir kez savurur; vuruş bitince geçer
func _strike_at(player: Player, x: float, side: float) -> void:
	if not _begun:
		_walk(player, x)
		_hop(player)
		if absf(player.global_position.x - x) <= 4.0 and player.is_on_floor():
			_begun = true
			_struck = false
		return
	if not _struck:
		_go(side if player.facing != side else 0.0)
		if player.facing == side and player.state == Player.State.MOVE and player.combat.phase == PlayerCombat.Phase.NONE:
			_struck = true
			_tap(&"attack", "heavy")
		return
	_go(0.0)
	if player.combat.phase == PlayerCombat.Phase.NONE and _time > 0.5:
		_finish_step()


## Yakında (yanında) sağlam çatlak perde var mı
func _wall_near(player: Player) -> bool:
	return get_tree().get_nodes_in_group(CrackedWall.GROUP).any(func(node: Node) -> bool:
		var wall := node as CrackedWall
		return wall.is_whole and not wall.is_queued_for_deletion() and absf(wall.global_position.x - player.global_position.x) < WALL_NEAR and absf(wall.global_position.y - player.global_position.y) < WALL_NEAR)


## Kapağın ortasına (ya da perdenin dibine) yürür, zıplar; yükseliş bitince aşağı basıp vurur. Kırılmadıysa yeniden dener
func _slam(player: Player, x: float, beside: bool = false) -> void:
	if not _begun:
		Input.action_release(&"move_down")
		_walk(player, x)
		_hop(player)
		if absf(player.global_position.x - x) <= 4.0 and player.is_on_floor() and player.state == Player.State.MOVE and player.combat.phase == PlayerCombat.Phase.NONE:
			_begun = true
			_struck = false
			_from_y = player.global_position.y
			_go(0.0)
			_jump(0.3)
		return
	_go(0.0)
	_flown = _flown or not player.is_on_floor()
	if _flown and not _struck and player.velocity.y > -40.0:
		_struck = true
		slams += 1
		Input.action_press(&"move_down")
		_tap(&"attack", "plunge")
	if _flown and _struck and player.is_on_floor() and player.state == Player.State.MOVE and player.combat.phase == PlayerCombat.Phase.NONE:
		Input.action_release(&"move_down")
		if (not beside and player.global_position.y > _from_y + FELL) or (beside and not _wall_near(player)):
			_finish_step()
		else:
			_begin_next()                    # kapak durdu: bir daha
