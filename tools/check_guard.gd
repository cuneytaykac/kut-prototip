extends "res://tools/check_feel.gd"
## Savunan Körmös (kalıcı, tuşu yok; GuardRules, KormosGuard, GuardLook, GuardSounds, GuardTrial). Pencere açmaz.
## godot --headless --fixed-fps 60 --path . res://tools/check_guard.tscn   (APPDATA yolunda kut_demo olmalı)

const RULES := "res://data/enemies/kormos_guard.tres"
const KORMOS := preload("res://scenes/kormos.tscn")
const LAST_ROOM := 2
const GAME := "res://scenes/kul_bozkiri.tscn"
const TOP := Vector2(790.0, 144.0)           ## Üst kat: iki yanında da inecek yer var
const HP := 60
const PLAIN_HP := 42

var rules: GuardRules
var striker: Enemy                          ## Son çağrılan dalgada oyuncunun üstüne inen
var bounces: Array[HitData] = []
var breaks: Array[float] = []


func _run() -> void:
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	rules = world.tweaks.rules.guard
	await _guard_off()
	_switch_on()                                 # savunan veride kapalı; bütün maddeleri sahneye özel açılıp koşar, dosya değişmez
	_guard_data()
	await _guard_wave()
	await _guard_stance()
	await _guard_turns()
	await _guard_iron()
	await _guard_combo()
	await _guard_player()
	await _guard_look()
	rules.piece_on = true                        # dağ parçası veride kapalı; görünüşü sahneye özel açılıp denenir, dosya değişmez
	await _guard_piece()
	rules.piece_on = false
	_check("  parca denemesinden sonra veri yine kapali", not rules.piece_on and not (ResourceLoader.load("res://data/enemies/kormos_guard.tres", "", ResourceLoader.CACHE_MODE_IGNORE) as GuardRules).piece_on)
	await _guard_menu_game()
	_finish()


# ---------------- Yardımcılar ----------------

## Düz odada, oyuncunun gap kadar sağında savunan; kendiliğinden balta kaldırmaz
func _guarded(gap: float) -> Kormos:
	_let_go()
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	await _flat_room()
	for enemy: Enemy in _living():
		enemy.free()
	player.health.fill()
	player._iframe_timer = 0.0
	player.combat.drop_order()
	player.place_at(Vector2(400.0, FLOOR))
	player.facing = 1.0
	var kormos := _make(true)
	kormos.position = Vector2(400.0 + gap, FLOOR)
	world.fight._admit(kormos)
	kormos._cooldown = 9.0
	bounces.clear()
	breaks.clear()
	kormos.guard.bounced.connect(func(hit: HitData) -> void: bounces.append(hit))
	kormos.guard.iron_broke.connect(func(direction: float) -> void: breaks.append(direction))
	return kormos


func _make(guards: bool) -> Kormos:
	var kormos := KORMOS.instantiate() as Kormos
	kormos.stats = world.fight._tempo.tuned(kormos.stats)
	world.fight._power.prepare(kormos)
	kormos.attack_gate = world.fight._may_attack
	if guards:
		GuardTrial.arm(kormos, rules)
	return kormos


## Duruşu kurulana dek bekler
func _braced(gap: float) -> Kormos:
	var kormos := await _guarded(gap)
	await _until(kormos.guard.is_guarding, 30)
	return kormos


## Duruşta değil, yeniden duruş alabilir, az önce vurulmuş: komboyu yiyor
func _fresh(gap: float) -> Kormos:
	var kormos := await _braced(gap)
	kormos.guard._drop_stance()
	kormos.guard._spent = false
	return kormos


func _blow(kormos: Kormos, direction: float = 1.0, push: float = COMBO_PUSH, crushing: bool = false) -> HitData:
	var hit := HitData.create(3 if crushing else 1, direction, push, player.global_position.x)
	hit.crushing = crushing
	kormos.take_hit(hit)
	return hit


## Bu kadar vuruş puanından sonra kalan can (FightPower: her puan damage_scale kadar)
func _left(kormos: Kormos, points: Array[int]) -> int:
	var hp := kormos.max_hp
	for point: int in points:
		hp -= roundi(point * kormos.damage_scale)
	return hp


## Bu adlardaki katmanlar, bütün duruşlarda
func _named(figure: Node2D, names: Array[StringName]) -> Array[Node]:
	var found: Array[Node] = []
	for stand: Node in figure.get_children():
		found.append_array(stand.get_children().filter(func(layer: Node) -> bool: return layer.name in names))
	return found


## Körmös'ün düşen parçası (odada)
func _halves(kormos: Kormos) -> GuardPieceHalves:
	var found := kormos.get_parent().get_children().filter(func(node: Node) -> bool: return node is GuardPieceHalves and not node.is_queued_for_deletion())
	return found[-1] as GuardPieceHalves if not found.is_empty() else null


## Resmin dolu piksel sayısı
func _filled(texture: Texture2D) -> int:
	var image := texture.get_image()
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			count += int(image.get_pixel(x, y).a > 0.5)
	return count


## Dolu piksellerin ortalama rengi
func _mean(texture: Texture2D) -> Color:
	var image := texture.get_image()
	var sum := Vector3.ZERO
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			var pixel := image.get_pixel(x, y)
			if pixel.a > 0.5:
				sum += Vector3(pixel.r, pixel.g, pixel.b)
				count += 1
	sum /= maxf(count, 1.0)
	return Color(sum.x, sum.y, sum.z)


func _look(kormos: Kormos) -> GuardLook:
	return kormos.get_children().filter(func(node: Node) -> bool: return node is GuardLook)[0] as GuardLook


func _sounds(kormos: Kormos) -> GuardSounds:
	return kormos.get_children().filter(func(node: Node) -> bool: return node is GuardSounds)[0] as GuardSounds


## Dalgadaki savunanlar
func _armed(group: Array[Enemy]) -> int:
	return group.filter(func(enemy: Enemy) -> bool: return is_instance_valid(enemy) and enemy is Kormos and (enemy as Kormos).guard != null).size()


# ---------------- Veri ----------------

## Kural veride kapalı (25 Aralık): savunan gelmez, dalga eski hâliyle, sıradan Körmös'ler değişmedi
func _guard_off() -> void:
	var fresh := ResourceLoader.load(RULES, "", ResourceLoader.CACHE_MODE_IGNORE) as GuardRules
	_check("kapali: veride is_on kapali; bozkir acilinca da kapali", fresh != null and not fresh.is_on and not rules.is_on and not world.tweaks.guards.is_on)
	_check("  hicbir sey silinmedi: kurallar, poz, parca, sesler ve dalganin isareti yerinde", fresh.pose != null and fresh.piece != null and fresh.bounce_sounds.size() == 3 and fresh.break_sounds.size() == 3
			and (load("res://data/trial/steppe_fight_3.tres") as RoomFightPlan).waves[-1].guards == 1)
	var group := await _call_last()
	_check("  son dalga savunansiz gelir: uc siradan Kormos", group.size() == 3 and _armed(group) == 0 and group.all(func(enemy: Enemy) -> bool: return enemy is Kormos), [group.size(), _armed(group)])
	_check("    dizilis eskisi gibi: ilki oyuncunun tepesine iner, otekiler yanlara (en az %.0f birim)" % RoomFight.NEAREST, striker == group[0] and absf(striker.position.x - player.global_position.x) < 1.0
			and group.slice(1).all(func(enemy: Enemy) -> bool: return absf(enemy.position.x - player.global_position.x) >= RoomFight.NEAREST), group.map(func(enemy: Enemy) -> float: return enemy.position.x - player.global_position.x))
	await _until(func() -> bool: return group.all(func(enemy: Enemy) -> bool: return enemy.is_inside_tree() and enemy.is_on_floor()), 240)
	var plain := _make(false)
	plain.position = group[0].position + Vector2(0.0, -200.0)
	world.fight._admit(plain)
	_check("    bu dalgada eski savunma kurali yok: can 42, kormos_guard.tres eklentisi yok", group.all(_is_plain.bind(plain)), group.map(func(enemy: Enemy) -> int: return enemy.max_hp))
	plain.free()
	var first := group[1] as Kormos
	player.place_at(first.global_position - Vector2(40.0, 0.0))
	player.facing = 1.0
	var hp := first.hp
	var hit := _blow(first)
	_check("    vurus sekmez: hasar isler, durus yok", hit.turned == null and first.hp < hp and bounces.is_empty(), [first.hp, hp])
	group = await _call_last(1.0, SLAM, 1)
	_check("  fazla dusmanli tempoda da savunan yok (bes Kormos)", group.size() == 5 and _armed(group) == 0, [group.size(), _armed(group)])
	await _open_room(LAST_ROOM, SLAM, 0)         # tempoyu geri alır


## Savunanın hiçbir eki yok: sıradan Körmös (like) ile aynı can, boy ve boya
func _is_plain(enemy: Enemy, like: Kormos) -> bool:
	var kormos := enemy as Kormos
	# 28 Aralık: bu dalga artık yeni baltalıyla kurulur; onun kendi savunması var (kormos_yeni_guard.tres). Sınanan, kapalı eski kuralın
	# (kormos_guard.tres) ona bulaşmadığı: canı 42, savunması kendisininki, eski eklenti düğümleri yok
	if kormos is KormosYeni:
		return (kormos.max_hp == PLAIN_HP and kormos.guard is KormosGuardYeni
				and not kormos.get_children().any(func(node: Node) -> bool: return node is GuardLook or node is GuardSounds))
	return (kormos != null and kormos.max_hp == PLAIN_HP and kormos.guard == null and kormos.visual.guard_figure == null
			and not kormos.get_children().any(func(node: Node) -> bool: return node is GuardLook or node is GuardSounds)
			and kormos.visual.figure.scale == like.visual.figure.scale and kormos.visual.body_material().shader == like.visual.body_material().shader)


## Kuralı bu sahneye özel açar; veri dosyası değişmez
func _switch_on() -> void:
	rules.is_on = true
	world.tweaks.guards.setup(player, world.tweaks.rules)


func _guard_data() -> void:
	var fresh := ResourceLoader.load(RULES, "", ResourceLoader.CACHE_MODE_IGNORE) as GuardRules
	_check("veri: sahneye ozel acilir, dosya kapali kalir", fresh != null and not fresh.is_on and rules.is_on and world.tweaks.guards.is_on)
	_check("  bozkirin kurallari ayni dosyayi kullanir", rules == load(RULES))
	_check("  can 42 -> 60, omuz demiri 1", roundi(PLAIN_HP * rules.hp_share) == HP and rules.irons == 1, roundi(PLAIN_HP * rules.hp_share))
	_check("  durus: 0,10 sn'de kurulur, 1,2 sn surer, 110 birimden yakin, 0,4 sn'dir vurulmamis", rules.form_time == 0.1 and rules.stance_time == 1.2 and rules.near == 110.0 and rules.quiet_time == 0.4)
	_check("  sekme: yeni vurus 0,12 sn bekler, karsilik 0,5 sn, tus basiliysa 0,65 sn", rules.wait == 0.12 and rules.answer_time == 0.5 and rules.held_answer_time == 0.65)
	_check("  demir kirilinca 1,9 sn acik; boy yuzde 10 buyuk", rules.open_time == 1.9 and rules.open_feel != null and is_equal_approx(rules.size, 1.1))
	_check("  sesler eldekiler: direnc 3, catlama 3", rules.bounce_sounds.size() == 3 and rules.break_sounds.size() == 3 and rules.bounce_sounds.all(func(one: AudioStream) -> bool: return one.resource_path.contains("darbe_kormos_direnc")) and rules.break_sounds.all(func(one: AudioStream) -> bool: return one.resource_path.contains("domuz_yuz_catlama")) and rules.bounce_pitch < 1.0)
	var marked := 0
	for room: String in world.fights:
		for wave: FightWave in world.fights[room].waves:
			marked += wave.guards
	var last := (load("res://data/trial/steppe_fight_3.tres") as RoomFightPlan).waves[-1]
	_check("  yalniz 3. odanin son dalgasi isaretli: uc Kormos'tan biri", marked == 1 and last.guards == 1 and last.enemies.size() == 3, marked)


# ---------------- Dalga: tuş yok, savunan yandan iner ----------------

## Son dalga kendi gelir: oyuncu üst kata konur (oyundaki yol; dalga bölgesi, katta en çok bir düşman)
func _call_last(facing: float = 1.0, entrance: int = SLAM, tempo: int = 0) -> Array[Enemy]:
	await _open_room(LAST_ROOM, entrance, tempo)
	var wave := world.fight._waiting[-1]
	var made: Array[Enemy] = []
	striker = null
	world.fight.made.connect(func(which: FightWave, group: Array[Enemy], first: Enemy) -> void:
		if which == wave:
			made.assign(group)
			striker = first)
	player.place_at(TOP)
	player.facing = facing
	await _until(func() -> bool: return not made.is_empty(), 90)
	return made


func _keeper(group: Array[Enemy]) -> Kormos:
	var armed := group.filter(func(enemy: Enemy) -> bool: return enemy is Kormos and (enemy as Kormos).guard != null)
	return armed[0] as Kormos if not armed.is_empty() else null


## Savunanın oyuncuya uzaklığı, oyuncunun baktığı yan artı
func _ahead(keeper: Kormos) -> float:
	return (keeper.position.x - player.global_position.x) * player.facing if keeper else 0.0


func _guard_switches() -> Array[Node]:
	return _everything(world).filter(func(node: Node) -> bool: return node is GuardSwitch or node is Label and (node as Label).text.contains("Savunan"))


func _everything(from: Node, found: Array[Node] = []) -> Array[Node]:
	found.append(from)
	for child: Node in from.get_children():
		_everything(child, found)
	return found


func _guard_wave() -> void:
	var below := world.get_node(^"HUDLayer/TrialSwitch") as TrialSwitch
	_check("tus yok: 0'in dugumu ve 'Savunan' yazisi yok", below.get_node_or_null(^"GuardSwitch") == null and _guard_switches().is_empty(), _guard_switches().size())
	_check("  tempo yazisi oldugu gibi, tek satir", below.text == "Tempo: Hızlı  [F8 / T]", below.text)
	_press_number(below, KEY_0)
	Input.parse_input_event(_key_press(KEY_0))
	await _frames(3)
	_check("  0'a basmak bir sey degistirmez", world.tweaks.guards.is_on and rules.is_on and below.text == "Tempo: Hızlı  [F8 / T]" and _guard_switches().is_empty())
	var group := await _call_last()
	var keeper := _keeper(group)
	_check("son dalgada savunan gelir, tek; uc Kormos", group.size() == 3 and _armed(group) == 1, [group.size(), _armed(group)])
	_check("  tepeye inen (ilk) siradan Kormos: oyuncunun ustunde, cani 42", striker == group[0] and (striker as Kormos).guard == null and striker.max_hp == PLAIN_HP and absf(striker.position.x - player.global_position.x) < 1.0,
			striker.position.x - player.global_position.x if striker else "yok")
	_check("  savunan yana iner: oyuncunun baktigi yanda, en az %.0f birim otede" % RoomFight.NEAREST, keeper != null and keeper != striker and _ahead(keeper) >= RoomFight.NEAREST, _ahead(keeper))
	_check("    cani 60, otekilerin 42", keeper != null and keeper.max_hp == HP and group.all(func(enemy: Enemy) -> bool: return enemy == keeper or enemy.max_hp == PLAIN_HP), keeper.max_hp if keeper else 0)
	_check("    gorunusu ve sesi takili", keeper != null and _look(keeper) != null and _sounds(keeper) != null)
	var landed := await _until(func() -> bool: return keeper.is_inside_tree() and keeper.is_on_floor(), 240)
	_check("    indigi yer de oyuncunun onu: gelirken gorulur", landed and _ahead(keeper) >= RoomFight.NEAREST and RoomFight.is_on_screen(keeper), _ahead(keeper))
	group = await _call_last(-1.0)
	keeper = _keeper(group)
	_check("  oyuncu sola bakarken soluna iner; tepeye inen yine siradan", _armed(group) == 1 and keeper != striker and striker == group[0] and _ahead(keeper) >= RoomFight.NEAREST and keeper.position.x < player.global_position.x, _ahead(keeper))
	group = await _call_last(1.0, MOUNTAIN)
	keeper = _keeper(group)
	_check("  tepeye inen yokken (dagdan gelis) de tek savunan, oyuncunun onunde", striker == null and _armed(group) == 1 and _ahead(keeper) >= RoomFight.NEAREST, _ahead(keeper))
	group = await _call_last(1.0, SLAM, 1)
	keeper = _keeper(group)
	_check("  fazla dusmanli tempoda (bes Kormos) yine tek savunan, tepeye inen degil", group.size() == 5 and _armed(group) == 1 and keeper != striker and striker == group[0], [group.size(), _armed(group)])
	var feel := world.tweaks.rules.duplicate() as FeelRules
	feel.guard = rules.duplicate() as GuardRules
	feel.guard.is_on = false
	world.tweaks.guards.setup(player, feel)
	group = await _call_last()
	_check("  tek satirla donus (is_on kapali): savunan gelmez, uc siradan Kormos", not world.tweaks.guards.is_on and group.size() == 3 and _armed(group) == 0, _armed(group))
	world.tweaks.guards.setup(player, world.tweaks.rules)
	_check("    sahnede yeniden acik", rules.is_on and world.tweaks.guards.is_on)


## Menüden açılan oyun: veride kapalıyken savunan gelmez; kural açılınca aynı dalga, aynı savunan; tuşu ve yazısı yok
func _guard_menu_game() -> void:
	world.free()
	rules.is_on = false                          # dosyadaki hâl
	preload("res://scripts/ui/health_switch.gd")._kept_old = true   # bu denetim eski canın sayılarıyla (42 / 20); yeni canı check_health dener
	world = (load(GAME) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	var group := await _call_last()
	_check("menuden acilan oyun: kural kapali, 3. odanin son dalgasi savunansiz (uc siradan Kormos, ilki tepeye iner)", world.get_node_or_null(^"Game") is SteppeGame and not world.tweaks.guards.is_on
			and group.size() == 3 and _armed(group) == 0 and striker == group[0] and group.all(func(enemy: Enemy) -> bool: return enemy.max_hp == PLAIN_HP), [group.size(), _armed(group)])
	_switch_on()
	group = await _call_last()
	var keeper := _keeper(group)
	_check("  kural acilinca: 3. odanin son dalgasinda savunan gelir, tek", world.get_node_or_null(^"Game") is SteppeGame and group.size() == 3 and _armed(group) == 1, [group.size(), _armed(group)])
	_check("  orada da tepeye inen degil, oyuncunun onune iner", keeper != null and keeper != striker and striker == group[0] and _ahead(keeper) >= RoomFight.NEAREST, _ahead(keeper))
	_check("  tusu ve yazisi yok", _guard_switches().is_empty() and world.get_node_or_null(^"HUDLayer/TrialSwitch") == null)
	rules.is_on = false
	_check("  denemeden sonra veri yine kapali", not rules.is_on and not (ResourceLoader.load(RULES, "", ResourceLoader.CACHE_MODE_IGNORE) as GuardRules).is_on)


# ---------------- Duruş ----------------

func _guard_stance() -> void:
	var kormos := await _guarded(150.0)
	await _frames(12)
	_check("durus: 110 birimden uzakta almaz, yurur", not kormos.guard.in_stance() and kormos.state == Kormos.State.WALK, Kormos.State.keys()[kormos.state])
	await _until(kormos.guard.in_stance, 150)
	var gap := kormos.global_position.x - player.global_position.x
	_check("  110 birime girince alir", kormos.guard.in_stance() and gap < rules.near and gap > rules.near - 4.0, gap)

	kormos = await _guarded(60.0)
	await _until(kormos.guard.in_stance, 20)
	var began := Engine.get_physics_frames()
	_check("  yakinda hemen alir: durur, oyuncuya bakar", kormos.guard.in_stance() and kormos.state == Kormos.State.IDLE and kormos.facing == -1.0)
	_check("    kurulurken geri cevirmez", not kormos.guard.is_guarding())
	await _until(kormos.guard.is_guarding, 12)
	_check("    0,10 sn'de kurulur", absi(Engine.get_physics_frames() - began - roundi(rules.form_time * 60.0)) <= 1, Engine.get_physics_frames() - began)
	await _frames(2)
	var pose := kormos.visual.guard_figure
	var shown := kormos.visual.figure.get_children().filter(func(one: Node) -> bool: return (one as Node2D).visible)
	_check("    kendi pozu gorunur, yalniz o: sekiz katman; parca ayri (tas, kor), altinda siradan demir", _look(kormos).is_posed() and shown == [pose]
			and pose.get_children().map(func(layer: Node) -> String: return layer.name) == ["Body", "Cloth", "IronOld", "Iron", "IronGlow", "Head", "Weapon", "Hands"], pose.get_children().map(func(layer: Node) -> String: return layer.name))
	_check("    parca kapali: pozda tas ve kor gizli, siradan omuz demiri gorunur", not rules.piece_on and not (pose.get_node(^"Iron") as Sprite2D).visible and not (pose.get_node(^"IronGlow") as Sprite2D).visible
			and (pose.get_node(^"IronOld") as Sprite2D).visible)
	_check("    yanarsa alevler pozda da govdeye oturur", (load("res://data/damga/burn_spots.tres") as BurnSpots).knows(pose.get_node(^"Body") as Sprite2D))
	_check("    arkadasi vurulunca atilmaz", not kormos.can_rush())
	var place := kormos.global_position.x
	player.place_at(Vector2(place + 40.0, FLOOR))
	await _frames(12)
	_check("    yerinden oynamaz, arkasina gecene donmez", absf(kormos.global_position.x - place) < 0.5 and kormos.facing == -1.0 and kormos.state == Kormos.State.IDLE, kormos.facing)
	player.place_at(Vector2(place - 60.0, FLOOR))
	await _until(func() -> bool: return not kormos.guard.in_stance(), 120)
	var lasted := Engine.get_physics_frames() - began
	_check("  vurus gelmezse %.1f sn sonra biter" % (rules.form_time + rules.stance_time), absi(lasted - roundi((rules.form_time + rules.stance_time) * 60.0)) <= 2, lasted)
	_check("    beklemeden hamleye gecer", kormos._cooldown <= 0.0, kormos._cooldown)
	kormos._cooldown = 9.0
	await _frames(40)
	_check("    baltasini indirmeden yeniden durus almaz", not kormos.guard.in_stance() and kormos.guard.has_iron())
	kormos._enter(Kormos.State.STUCK)
	await _until(kormos.guard.in_stance, 90)
	_check("    baltasi indikten sonra yeniden alir", kormos.guard.in_stance())
	kormos.shaken(1.0, 10.0, 0.2)
	_check("  sarsilinca durus bozulur", not kormos.guard.in_stance() and kormos.state == Kormos.State.STAGGER)

	kormos = await _braced(40.0)
	var friend := _make(false)
	friend.position = kormos.position
	world.fight._admit(friend)
	friend._cooldown = 9.0
	place = kormos.global_position.x
	await _frames(14)
	_check("  durustayken ic ice giren arkadasi kayar, kendisi kaymaz", absf(kormos.global_position.x - place) < 0.5 and absf(friend.global_position.x - place) > 10.0, [kormos.global_position.x - place, friend.global_position.x - place])


# ---------------- Geri çevirme ----------------

func _guard_turns() -> void:
	var kormos := await _braced(40.0)
	var hit := _blow(kormos)
	_check("sekme: onden gelen vurus islemez, can gitmez", kormos.hp == HP and hit.turned == rules and bounces.size() == 1 and kormos.guard.bounces == 1, kormos.hp)
	_check("  itilmez, durus biter", kormos.velocity.x == 0.0 and not kormos.guard.in_stance())
	_check("  karsilik baltasi kalkar: %.1f sn'de iner, parlar" % rules.answer_time, kormos.state == Kormos.State.RAISE and kormos.is_answering and absf(kormos.hit_in() - rules.answer_time) < 0.02 and kormos.guard.is_countering, kormos.hit_in())
	var landed := await _wait_strike(kormos)
	_check("    %.1f sn sonra iner (sekmenin duraksamasi ayri)" % rules.answer_time, absi(landed - roundi((rules.answer_time + rules.hitstop) * 60.0)) <= 2, landed)
	await _until(func() -> bool: return kormos.state == Kormos.State.STUCK, 20)
	_check("    balta inince karsilik biter", not kormos.guard.is_countering)

	kormos = await _guarded(40.0)
	await _until(kormos.guard.in_stance, 20)
	hit = _blow(kormos)
	_check("  kurulurken vurulursa: islemis, durus bozulmus, demir yerinde", kormos.hp == _left(kormos, [1]) and hit.turned == null and not kormos.guard.in_stance() and kormos.guard.irons == 1 and bounces.is_empty(), kormos.hp)

	kormos = await _braced(40.0)
	hit = _blow(kormos, -1.0)
	_check("  arkadan vurus: hasar tam, durus bozulur, demir kalir", kormos.hp == _left(kormos, [1]) and hit.turned == null and not kormos.guard.in_stance() and kormos.guard.irons == 1, kormos.hp)

	kormos = await _braced(40.0)
	world.tweaks.queue._queue.max_attackers = 0
	_blow(kormos)
	_check("  saldiri sirasi doluysa karsilik bekler: borclanir", kormos.state == Kormos.State.IDLE and kormos._debt > 0.0 and kormos.guard.is_countering, Kormos.State.keys()[kormos.state])
	world.tweaks.queue._queue.max_attackers = 3

	var plain := _make(false)
	plain.position = Vector2(520.0, FLOOR)
	world.fight._admit(plain)
	await _frames(3)
	hit = _blow(plain)
	_check("  siradan Kormos: savunma yok, vurus isler", plain.guard == null and plain.hp == _left(plain, [1]) and hit.turned == null and plain.get_children().all(func(node: Node) -> bool: return not node is GuardLook), plain.hp)


func _wait_strike(kormos: Kormos) -> int:
	var frames := 0
	while frames < 120 and kormos.state != Kormos.State.STRIKE:
		await _frames(1)
		frames += 1
	return frames


# ---------------- Omuz demiri ----------------

func _guard_iron() -> void:
	for how: String in ["durusta onden", "durus kurulurken", "durusta arkadan", "durus yokken"]:
		var kormos: Kormos
		if how == "durus kurulurken":
			kormos = await _guarded(40.0)
			await _until(kormos.guard.in_stance, 20)
		else:
			kormos = await _braced(40.0)
		if how == "durus yokken":
			kormos.guard._drop_stance()
		var hit := _blow(kormos, -1.0 if how == "durusta arkadan" else 1.0, 240.0, true)
		_check("demir: agir vurus %s kirar" % how, kormos.guard.irons == 0 and breaks.size() == 1 and hit.turned == null and kormos.hp == _left(kormos, [3]), [kormos.guard.irons, kormos.hp])
		if how != "durusta onden":
			continue
		_check("  %.1f sn acik kalir" % rules.open_time, kormos.state == Kormos.State.STAGGER and absf(kormos.open_left() - rules.open_time) < 0.02 and kormos.is_open(), kormos.open_left())
		await _frames(30)
		var left := kormos.open_left()
		_blow(kormos, 1.0, THIRD_PUSH)
		_check("    acikken yedigi vurus sureyi kisaltmaz", kormos.state == Kormos.State.STAGGER and absf(kormos.open_left() - left) < 0.02 and kormos.hp == _left(kormos, [3, 1]), kormos.open_left())
		await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER, 120)
		kormos._cooldown = 9.0
		await _frames(50)
		_check("    demiri kirilan bir daha durus almaz", not kormos.guard.in_stance() and kormos.state <= Kormos.State.WALK)
		var hp := kormos.hp
		_blow(kormos)
		_check("    vurus artik hep isler", kormos.hp == hp - 10 and bounces.is_empty())

	var kormos := await _braced(40.0)
	_blow(kormos)
	kormos.parried(player, player.parry.feel_for(kormos))
	_check("  Q, sekmenin karsilik baltasini karsilayinca kirar: %.1f sn acik" % rules.open_time, kormos.guard.irons == 0 and breaks.size() == 1 and kormos.state == Kormos.State.STAGGER and absf(kormos.open_left() - rules.open_time) < 0.02, kormos.open_left())

	kormos = await _braced(40.0)
	kormos.guard._drop_stance()
	kormos._enter(Kormos.State.RAISE)
	kormos.parried(player, player.parry.feel_for(kormos))
	_check("  Q, siradan baltasinda kirmaz: olagan acik (%.1f sn)" % kormos.parry_stagger, kormos.guard.irons == 1 and breaks.is_empty() and absf(kormos.open_left() - kormos.parry_stagger) < 0.02, kormos.open_left())


# ---------------- Kombo ----------------

func _guard_combo() -> void:
	var kormos := await _fresh(40.0)
	_blow(kormos)
	await _frames(10)
	_check("kombo: ilk vurus isler; durus almaz, karsilik baltasi kaldirmaz", kormos.hp == _left(kormos, [1]) and not kormos.guard.in_stance() and kormos.state == Kormos.State.IDLE, Kormos.State.keys()[kormos.state])
	_blow(kormos)
	await _frames(10)
	_check("  ikinci vurus da", kormos.hp == _left(kormos, [1, 1]) and not kormos.guard.in_stance() and kormos.state == Kormos.State.IDLE)
	var hit := HitData.create(2, 1.0, THIRD_PUSH, player.global_position.x)
	kormos.take_hit(hit)
	_check("  son vurus isler ve iter, ama sersemletmez: durusunu kurar", kormos.hp == _left(kormos, [1, 1, 2]) and kormos.velocity.x > 0.0 and kormos.state == Kormos.State.IDLE and kormos.guard.in_stance() and kormos._debt <= 0.0, [kormos.hp, Kormos.State.keys()[kormos.state]])
	await _until(kormos.guard.is_guarding, 12)
	_blow(kormos)
	_check("  ardindan gelen vurus seker", kormos.hp == _left(kormos, [1, 1, 2]) and bounces.size() == 1)

	kormos = await _fresh(40.0)
	_blow(kormos)
	var waited := 0
	while waited < 60 and not kormos.guard.in_stance():
		await _frames(1)
		waited += 1
	_check("  kombo yarida kalirsa %.1f sn sonra durus alir" % rules.quiet_time, absi(waited - roundi(rules.quiet_time * 60.0)) <= 2, waited)

	kormos = await _braced(40.0)
	kormos.guard._drop_stance()
	_blow(kormos, 1.0, THIRD_PUSH)
	_check("  durusunu harcamissa son vurus sersemletir", kormos.state == Kormos.State.STAGGER and not kormos.guard.in_stance())

	kormos = await _fresh(40.0)
	_blow(kormos, -1.0, THIRD_PUSH)
	_check("  arkadan gelen son vurus sersemletir", kormos.state == Kormos.State.STAGGER and not kormos.guard.in_stance())

	kormos = await _fresh(40.0)
	kormos._enter(Kormos.State.STUCK)
	_blow(kormos, 1.0, THIRD_PUSH)
	_check("  baltasi sapliyken gelen son vurus sersemletir", kormos.state == Kormos.State.STAGGER and not kormos.guard.in_stance())


# ---------------- Oyuncu ----------------

func _swing_into(kormos: Kormos, holds: bool) -> Array[int]:
	var count: Array[int] = [0, 0]
	var on_land := func(_step: AttackStep) -> void: count[0] += 1
	var on_turn := func(_hit: HitData) -> void: count[1] += 1
	player.combat.hit_landed.connect(on_land)
	player.combat.hit_turned.connect(on_turn)
	Input.action_press(&"attack")
	await _frames(1)
	if not holds:
		Input.action_release(&"attack")
	await _until(func() -> bool: return count[1] > 0 or count[0] > 0, 30)
	player.combat.hit_landed.disconnect(on_land)
	player.combat.hit_turned.disconnect(on_turn)
	return count


func _guard_player() -> void:
	var kormos := await _braced(28.0)
	var count := await _swing_into(kormos, false)
	_check("oyuncu: vurusu seker; isabet sayilmaz", count == [0, 1] and kormos.hp == HP and bounces.size() == 1, count)
	_check("  can gitmez, sersemlemez, vurus kesilir", player.health.is_full() and player.state == Player.State.MOVE and not player.combat.is_attacking(), Player.State.keys()[player.state])
	_check("  kombo sirasi silinmez", player.combat._index == 1 and player.combat._grace_timer > 0.0, player.combat._index)
	_check("  karsilik %.1f sn'de (tus birakilmis)" % rules.answer_time, absf(kormos.hit_in() - rules.answer_time) < 0.05, kormos.hit_in())
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	await get_tree().process_frame
	_check("  resmi birkac kare geri oynar", player.visual.clip.clip_name == &"attack_1" and player.visual.frame < PlayerAnimator.HIT_FRAMES[0], [player.visual.clip.clip_name, player.visual.frame])
	Input.action_press(&"attack")
	var waited := 0
	while waited < 30 and player.state != Player.State.ATTACK:
		await _frames(1)
		waited += 1
		Input.action_release(&"attack")
		if waited % 2 == 0:
			Input.action_press(&"attack")
	_check("  yeni vurus %.2f sn bekler, sonra siradaki cikar" % rules.wait, waited >= roundi(rules.wait * 60.0) - 1 and waited <= roundi(rules.wait * 60.0) + 3 and player.combat._index == 1, waited)

	kormos = await _braced(28.0)
	await _swing_into(kormos, false)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	Input.action_press(&"dash")
	await _frames(2)
	_check("  dash hemen cikar", player.state == Player.State.DASH, Player.State.keys()[player.state])
	_let_go()

	kormos = await _braced(28.0)
	await _swing_into(kormos, false)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	Input.action_press(&"parry")
	await _frames(2)
	_check("  Q hemen cikar", player.parry.is_open())
	_let_go()

	kormos = await _braced(28.0)
	Input.action_press(&"jump")
	await _frames(2)
	Input.action_release(&"jump")
	await _frames(4)
	var in_air := not player.is_on_floor()
	count = await _swing_into(kormos, false)
	_check("  havadan vurus da seker: can gitmez, sersemlemez", in_air and count == [0, 1] and kormos.hp == HP and player.health.is_full() and player.state != Player.State.HURT, [in_air, count, Player.State.keys()[player.state]])
	_let_go()
	await _until(func() -> bool: return player.is_on_floor() and Engine.time_scale == 1.0, 90)

	kormos = await _braced(28.0)
	count = await _swing_into(kormos, true)
	_check("  tus basiliyken seken vurus: karsilik %.2f sn'de" % rules.held_answer_time, count == [0, 1] and absf(kormos.hit_in() - rules.held_answer_time) < 0.05, kormos.hit_in())
	var margin := INF
	for i in 80:
		if kormos.guard.irons == 0 or player.state == Player.State.HURT:
			break
		margin = kormos.hit_in()
		await _frames(1)
	_let_go()
	_check("    tusu birakmayanin agir vurusu baltadan once gelir, demiri kirar", kormos.guard.irons == 0 and player.health.is_full() and margin >= 0.08 and margin < 1.0, "pay %.2f sn" % margin)
	print("AGIR PAY %.3f" % margin)

	kormos = await _braced(28.0)
	await _swing_into(kormos, false)
	await _until(func() -> bool: return kormos.hit_in() <= 0.12, 60)
	Input.action_press(&"parry")
	await _until(func() -> bool: return kormos.guard.irons == 0 or player.state == Player.State.HURT, 40)
	_let_go()
	_check("  karsilik baltasini Q ile karsilayan demiri kirar", kormos.guard.irons == 0 and player.health.is_full() and kormos.state == Kormos.State.STAGGER, [kormos.guard.irons, Kormos.State.keys()[kormos.state]])
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)


# ---------------- Görünüş ve ses ----------------

func _guard_look() -> void:
	var fresh := ResourceLoader.load("res://data/enemies/kormos_guard.tres", "", ResourceLoader.CACHE_MODE_IGNORE) as GuardRules
	_check("gorunus: dag parcasi veride kapali (tek anahtar: piece_on); resimleri ve duzeni yerinde", fresh != null and not fresh.piece_on and not rules.piece_on
			and fresh.piece != null and fresh.piece.clips.size() == 6 and fresh.half_stones.size() == 2 and fresh.half_glows.size() == 2)
	var kormos := await _braced(40.0)
	var plain := _make(false)
	plain.position = Vector2(560.0, FLOOR)
	world.fight._admit(plain)
	var material := kormos.visual.body_material()
	var figure := kormos.visual.figure
	var pose := kormos.visual.guard_figure
	var look := _look(kormos)
	await _frames(2)
	_check("  savunanda parca gorunmez: kliplerde katman yok, pozda tas ve kor gizli; katman kodu calismaz", look.is_posed() and not look.piece.is_worn() and not look.piece.is_processing() and _named(figure, [&"Iron", &"IronGlow"]).size() == 2
			and _named(figure, [&"Iron", &"IronGlow"]).all(func(layer: Node) -> bool: return not (layer as Sprite2D).visible), _named(figure, [&"Iron", &"IronGlow"]).size())
	var same := true
	for stand: StringName in [&"Stance", &"Walk", &"Settle", &"Attack", &"Hurt", &"Reel"]:
		var mine := figure.get_node(NodePath(stand)) as Node2D
		var other := plain.visual.figure.get_node(NodePath(stand)) as Node2D
		same = same and mine.get_child_count() == other.get_child_count() and (mine.get_node(^"Body") as Sprite2D).texture == (other.get_node(^"Body") as Sprite2D).texture
	_check("  siradan Kormos'un govdesi ve omuz demiriyle gorunur: alti resimde ayni doku, ayni katman sayisi", same and (pose.get_node(^"IronOld") as Sprite2D).visible)
	_check("  turuncu boyama yok: govde siradan Kormos'un boyasiyla; eski iki boya kullanilmaz", material.shader == plain.visual.body_material().shader and material.get_shader_parameter(&"iron_heat") == null
			and not (&"iron_shader" in rules) and not (&"plate_shader" in rules) and not pose.get_children().any(func(layer: Node) -> bool:
				var paint := (layer as Sprite2D).material as ShaderMaterial
				return (layer as Sprite2D).visible and paint != material), material.shader.resource_path)
	_check("  ayiran boyu ve durusu: resmi yuzde 10 buyuk, kutulari ayni", is_equal_approx(figure.scale.y, plain.visual.figure.scale.y * rules.size) and kormos.scale == Vector2.ONE
			and (kormos.get_node(^"CollisionShape2D") as CollisionShape2D).shape == (plain.get_node(^"CollisionShape2D") as CollisionShape2D).shape
			and (kormos.hurtbox.get_child(0) as CollisionShape2D).shape == (plain.hurtbox.get_child(0) as CollisionShape2D).shape, figure.scale)
	var sounds := _sounds(kormos)
	var heard_bounce: Array[int] = []
	var heard_break: Array[int] = []
	sounds._bounce.played.connect(func(variant: int, _pitch: float, _db: float) -> void: heard_bounce.append(variant))
	sounds._break.played.connect(func(variant: int, _pitch: float, _db: float) -> void: heard_break.append(variant))
	var hp := kormos.hp
	var hit := _blow(kormos)
	_check("  mekanik calisir: vurus seker (hasar yok), kucuk kivilcim ve kalin direnc sesi", hit.turned == rules and kormos.hp == hp and bounces.size() == 1 and look._sparks.is_playing() and heard_bounce.size() == 1 and heard_break.is_empty(), [kormos.hp, bounces.size()])
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	await _frames(2)
	_check("    karsilik baltasi gelir; o resimde de parca yok", kormos.is_answering and not look.is_posed() and _named(figure, [&"Iron", &"IronGlow"]).all(func(layer: Node) -> bool: return not (layer as Sprite2D).is_visible_in_tree()))
	var from := look.piece.shoulder() - kormos.global_position
	kormos.parried(player, player.parry.feel_for(kormos))
	from += kormos.global_position
	_check("  Q savunmayi kirar: kiymiklar omuzdan sacilir, catlama sesi, uzun acik", kormos.guard.irons == 0 and breaks.size() == 1 and look._shards._shards.size() > 0 and heard_break.size() == 1
			and from.y < kormos.global_position.y - 20.0 and look._shards._shards.all(func(shard: IronShards.Shard) -> bool: return shard.position.distance_to(from) < 12.0)
			and is_equal_approx(kormos._timer, rules.open_time), [kormos.guard.irons, look._shards._shards.size(), from - kormos.global_position])
	_check("    dusen yari yok", _halves(kormos) == null)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)
	await _frames(20)
	_check("    sonra da yok; Kormos'un gorunusu degismez", _halves(kormos) == null and (figure.get_node(^"Reel/Body") as Sprite2D).texture == (plain.visual.figure.get_node(^"Reel/Body") as Sprite2D).texture)
	kormos = await _braced(40.0)
	heard_break.clear()
	_sounds(kormos)._break.played.connect(func(variant: int, _pitch: float, _db: float) -> void: heard_break.append(variant))
	_blow(kormos, 1.0, 240.0, true)
	_check("  ezici vurus (agir vurus, yere cakis) da kirar: kiymik ve ses var, dusen yari yok", kormos.guard.irons == 0 and breaks.size() == 1 and _look(kormos)._shards._shards.size() > 0 and heard_break.size() == 1 and _halves(kormos) == null, kormos.guard.irons)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)
	kormos = await _braced(40.0)
	kormos.hp = 1
	_blow(kormos, -1.0)
	await _frames(3)
	_check("  demiri kirilmadan olurse de dusen yari yok", kormos.dead and kormos.guard.has_iron() and _halves(kormos) == null, [kormos.dead, kormos.guard.has_iron(), _halves(kormos), kormos.hp])


## Dağ parçası açıkken (GuardRules.piece_on): görünüş, kırılma, ölüm. Veride kapalı; burada sahneye özel açılır
func _guard_piece() -> void:
	var kormos := await _braced(40.0)
	var plain := _make(false)
	plain.position = Vector2(560.0, FLOOR)
	world.fight._admit(plain)
	var material := kormos.visual.body_material()
	_check("parca acikken: resmi yuzde 10 buyuk, kutulari ayni", is_equal_approx(kormos.visual.figure.scale.y, plain.visual.figure.scale.y * rules.size) and kormos.scale == Vector2.ONE and (kormos.get_node(^"CollisionShape2D") as CollisionShape2D).shape == (plain.get_node(^"CollisionShape2D") as CollisionShape2D).shape and (kormos.hurtbox.get_child(0) as CollisionShape2D).shape == (plain.hurtbox.get_child(0) as CollisionShape2D).shape, kormos.visual.figure.scale)
	var look := _look(kormos)
	var piece := look.piece
	var pose := kormos.visual.guard_figure
	await _frames(2)
	var stone := pose.get_node(^"Iron") as Sprite2D
	var ember := pose.get_node(^"IronGlow") as Sprite2D
	_check("  durusta parca ayri katman: tas ve kor gorunur, altinda siradan demir", look.is_posed() and piece.is_worn() and stone.visible and ember.visible and (pose.get_node(^"IronOld") as Sprite2D).visible)
	var plain_material := plain.visual.body_material()
	_check("  turuncu boyama yok: govde siradan Kormos'un boyasiyla; eski iki boya kullanilmaz", material.shader == plain_material.shader and material.get_shader_parameter(&"iron_heat") == null
			and not (&"iron_shader" in rules) and not (&"plate_shader" in rules) and (pose.get_node(^"IronOld") as Sprite2D).material == material
			and not [stone.material, ember.material, material].any(func(one: ShaderMaterial) -> bool: return one.shader.resource_path.contains("guard_iron") or one.shader.resource_path.contains("guard_plate")), material.shader.resource_path)
	_check("  tas kendi renginde: kizdirma hesabi yok, gunes kenari govdeye bakar; kor ayri boya, kenarsiz", (stone.material as ShaderMaterial).shader == rules.piece_shader and stone.material != ember.material
			and (stone.material as ShaderMaterial).get_shader_parameter(&"has_under") == true and (stone.material as ShaderMaterial).get_shader_parameter(&"strength") == null
			and (ember.material as ShaderMaterial).get_shader_parameter(&"rim") == 0.0)
	var tone := _mean(ember.texture)
	_check("    kor yalniz yarikta: resmin en cok ucte biri; turuncu, turkuaz degil", _filled(ember.texture) * 3 < _filled(stone.texture) and tone.r > 0.6 and tone.r > tone.g * 1.3 and tone.g > tone.b * 1.3 and tone.b < 0.35, [_filled(ember.texture), _filled(stone.texture), tone])
	var glows: Array[float] = []
	for i in 100:
		glows.append(piece.glow())
		await _frames(1)
		kormos.guard.stance_left = 1.0           # duruş sürsün
	_check("    kor agir agir solur: %.2f ile 1 arasi" % rules.glow_low, glows.min() >= rules.glow_low - 0.001 and glows.max() <= 1.0 and glows.max() - glows.min() > 0.1
			and is_equal_approx((ember.material as ShaderMaterial).get_shader_parameter(&"strength"), piece.glow()), [glows.min(), glows.max()])
	var figure := kormos.visual.figure
	var frames := 0
	var layered := true
	for clip: GuardPieceClip in rules.piece.clips:
		var stand := figure.get_node(clip.pose) as Node2D
		var body := stand.get_node(^"Body") as Sprite2D
		var layers := [stand.get_child(body.get_index() + 1) as Sprite2D, stand.get_child(body.get_index() + 2) as Sprite2D]
		layered = layered and layers[0].name == &"Iron" and layers[1].name == &"IronGlow" and layers.all(func(layer: Sprite2D) -> bool:
			return layer.hframes == body.hframes and layer.vframes == body.vframes and layer.frame == body.frame and layer.visible and layer.material != material)
		layered = layered and clip.shoulders.size() <= body.hframes * body.vframes
		frames += clip.shoulders.size()
	_check("  her klipte ayri katman: alti resimde tas ve kor, govdeyle ayni sutun ve satir; 88 dolu kare", layered and rules.piece.clips.size() == 6 and frames == 88, frames)
	kormos.visual.hop(true)
	var walk := figure.get_node(^"Walk") as Node2D
	_check("    kareyi govdeyle birlikte yurutur", (walk.get_node(^"Iron") as Sprite2D).frame == (walk.get_node(^"Body") as Sprite2D).frame and (walk.get_node(^"IronGlow") as Sprite2D).frame == kormos.visual.step_poses.rise_frame
			and (walk.get_node(^"Iron") as Sprite2D).is_visible_in_tree(), (walk.get_node(^"Iron") as Sprite2D).frame)
	var spot := piece.shoulder() - kormos.global_position
	_check("    parcanin yeri kareye gore: omuzda", spot.y < -20.0 and spot.y > -45.0 and absf(spot.x) < 16.0, spot)
	kormos.visual.brace()
	_check("  siradan Kormos'ta parca yok: ne katman ne poz", plain.visual.guard_figure == null and _named(plain.visual.figure, [&"Iron", &"IronGlow", &"IronOld"]).is_empty()
			and _named(figure, [&"Iron", &"IronGlow"]).size() == 14, _named(figure, [&"Iron", &"IronGlow"]).size())
	var sounds := _sounds(kormos)
	var heard_bounce: Array[int] = []
	var heard_break: Array[int] = []
	sounds._bounce.played.connect(func(variant: int, _pitch: float, _db: float) -> void: heard_bounce.append(variant))
	sounds._break.played.connect(func(variant: int, _pitch: float, _db: float) -> void: heard_break.append(variant))
	_blow(kormos)
	_check("  sekmede kor bir an tam yanar", piece.glow() == 1.0 and piece._bump > 0.0)
	_check("  sekmede kucuk kivilcim ve kalin direnc sesi", look._sparks.is_playing() and heard_bounce.size() == 1 and heard_break.is_empty() and sounds._bounce._voices.any(func(voice: AudioStreamPlayer) -> bool: return voice.stream != null and voice.pitch_scale < 0.9), heard_bounce)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	await _frames(2)
	var shown := figure.get_children().filter(func(one: Node) -> bool: return (one as Node2D).visible and one.has_node(^"Body"))
	_check("    durus resmi biter; oteki resimde de parca omuzda", not look.is_posed() and shown.size() == 1 and (shown[0].get_node(^"Iron") as Sprite2D).is_visible_in_tree() and (shown[0].get_node(^"IronGlow") as Sprite2D).is_visible_in_tree(), shown)
	var from := piece.shoulder() - kormos.global_position
	kormos.parried(player, player.parry.feel_for(kormos))
	from += kormos.global_position               # parry Körmös'ü yerine oturtur; parça onunla gelir
	_check("  demir kirilinca kiymiklar omuzdan sacilir, catlama sesi", look._shards._shards.size() > 0 and heard_break.size() == 1 and from.y < kormos.global_position.y - 20.0 and look._shards._shards.all(func(shard: IronShards.Shard) -> bool: return shard.position.distance_to(from) < 12.0), look._shards._shards.size())
	var halves := _halves(kormos)
	_check("    parca ikiye ayrilir: iki yari omuzdan cikar, vurusun yonune", halves != null and halves.spots().size() == 2 and Array(halves.spots()).all(func(one: Vector2) -> bool: return one.distance_to(from) < 8.0)
			and halves._velocities.all(func(speed: Vector2) -> bool: return speed.x * breaks[0] > 0.0 and speed.y < 0.0), halves.spots() if halves else "yok")
	await _frames(2)
	_check("    katmanlar gizlenir: Kormos'un ustunde parca kalmaz", not piece.is_worn() and _named(figure, [&"Iron", &"IronGlow"]).all(func(layer: Node) -> bool: return not (layer as Sprite2D).visible))
	_check("    altta siradan omuz demiri kalir: govde resmi siradan Kormos'unki", (figure.get_node(^"Stance/Body") as Sprite2D).texture == (plain.visual.figure.get_node(^"Stance/Body") as Sprite2D).texture
			and (pose.get_node(^"IronOld") as Sprite2D).visible)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)
	var rested := await _until(halves.is_resting, 150)
	var lying := halves.spots()
	_check("    yarilar yere degince durur, birbirinden ayri", rested and Array(lying).all(func(one: Vector2) -> bool: return one.y > kormos.global_position.y - 8.0 and one.y <= kormos.global_position.y)
			and absf(lying[0].x - lying[1].x) > 6.0, lying)
	_check("    korlari soner (%.1f sn): tas kalir" % rules.cool_time, halves.heat() == 0.0 and halves._glow.get_shader_parameter(&"strength") == 0.0 and halves._stone.get_shader_parameter(&"strength") == 1.0, halves.heat())
	await _frames(4)
	_check("    yerde kipirdamaz", halves.spots() == lying)
	await _until(func() -> bool: return _halves(kormos) == null, roundi((rules.half_rest + rules.half_fade) * 60.0) + 30)
	_check("    %.1f sn sonra solar, silinir" % rules.half_rest, not is_instance_valid(halves) and _halves(kormos) == null)
	kormos = await _braced(40.0)
	breaks.clear()
	heard_break.clear()
	_sounds(kormos)._break.played.connect(func(variant: int, _pitch: float, _db: float) -> void: heard_break.append(variant))
	kormos.hp = 1
	_blow(kormos, -1.0)
	await _frames(3)
	halves = _halves(kormos)
	_check("  demir kirilmadan olurse parca havada asili kalmaz: katmanlar gizlenir, yarilar duser", kormos.dead and kormos.guard.has_iron() and halves != null
			and _named(kormos.visual.figure, [&"Iron", &"IronGlow"]).all(func(layer: Node) -> bool: return not (layer as Sprite2D).visible), [kormos.dead, halves != null])
	_check("    sessiz: kirilma sayilmaz, catlama sesi ve kiymik yok", breaks.is_empty() and heard_break.is_empty() and _look(kormos)._shards._shards.is_empty())
	_check("    yarilar yere iner", halves != null and await _until(halves.is_resting, 150))
